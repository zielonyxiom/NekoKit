# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Unpacks the two formats inside Roblox files, LZ4 and Zstandard, with nothing but Python.
Written from the public descriptions (RFC 8878 and the LZ4 block format). A faster library is used when one is there."""
from __future__ import annotations

try:
    from compression.zstd import decompress as _fast  # Python 3.14 and newer
except ImportError:
    try:
        from zstandard import ZstdDecompressor

        def _fast(data: bytes) -> bytes:
            return ZstdDecompressor().decompressobj().decompress(data)
    except ImportError:
        _fast = None

MAGIC = b"\x28\xb5\x2f\xfd"
MOST = 1 << 30  # a broken or evil file must not fill the memory


def lz4(data: bytes, size: int) -> bytes:
    out = bytearray()
    at, end = 0, len(data)
    while at < end:
        token = data[at]
        at += 1
        run = token >> 4
        if run == 15:
            while True:
                more = data[at]
                at += 1
                run += more
                if more != 255:
                    break
        out += data[at:at + run]
        at += run
        if at >= end:
            break
        back = data[at] | data[at + 1] << 8
        at += 2
        run = token & 15
        if run == 15:
            while True:
                more = data[at]
                at += 1
                run += more
                if more != 255:
                    break
        _copy(out, back, run + 4)
        if len(out) > size:
            raise ValueError("more data than the file promised")
    return bytes(out)


def _copy(out: bytearray, back: int, run: int) -> None:
    start = len(out) - back
    if back <= 0 or start < 0:
        raise ValueError("points before the start of the data")
    if back >= run:
        out += out[start:start + run]
    else:
        piece = bytes(out[start:])
        out += (piece * (run // back + 1))[:run]


class _Back:
    """Bits read from the end of the data to its start, as Zstandard writes them"""

    def __init__(self, data: bytes) -> None:
        if not data or not data[-1]:
            raise ValueError("a stream without its end mark")
        self.data = data
        self.at = len(data) * 8 - 9 + data[-1].bit_length()

    def take(self, n: int) -> int:
        if n == 0:
            return 0
        self.at -= n
        at = self.at
        if at >= 0:
            return int.from_bytes(self.data[at >> 3:(at >> 3) + 8], "little") >> (at & 7) & ((1 << n) - 1)
        if at <= -n:
            return 0
        # past the start there are only zeros
        return int.from_bytes(self.data[:8], "little") << -at & ((1 << n) - 1)


def _counts(data: bytes, at: int, most: int) -> tuple[list[int], int, int]:
    """The table description of FSE: how often each symbol comes. (counts, table log, bytes used)"""
    bits = int.from_bytes(data[at:at + 512], "little")
    log = (bits & 15) + 5
    if log > most:
        raise ValueError("table too large")
    pos, left, counts = 4, (1 << log) + 1, []
    while left > 1:
        n = left.bit_length()
        value = bits >> pos & ((1 << n) - 1)
        low = (1 << (n - 1)) - 1
        small = (1 << n) - 1 - left
        if value & low < small:
            value &= low
            pos += n - 1
        else:
            if value > low:
                value -= small
            pos += n
        count = value - 1
        left -= abs(count)
        counts.append(count)
        if count == 0:
            while True:
                again = bits >> pos & 3
                pos += 2
                counts += [0] * again
                if again != 3:
                    break
        if len(counts) > 256:
            raise ValueError("too many symbols")
    return counts, log, (pos + 7) >> 3


def _table(counts: list[int], log: int) -> list[tuple[int, int, int]]:
    """(symbol, bits to read, base of the next state) for every state"""
    size = 1 << log
    symbols = [0] * size
    high = size - 1
    following = []
    for s, c in enumerate(counts):
        if c == -1:
            symbols[high] = s
            high -= 1
            following.append(1)
        else:
            following.append(c)
    step, at = (size >> 1) + (size >> 3) + 3, 0
    for s, c in enumerate(counts):
        for _ in range(max(c, 0)):
            symbols[at] = s
            at = (at + step) & (size - 1)
            while at > high:
                at = (at + step) & (size - 1)
    out = []
    for s in symbols:
        n = following[s]
        following[s] += 1
        bits = log - n.bit_length() + 1
        out.append((s, bits, (n << bits) - size))
    return out


def _tree(data: bytes, at: int) -> tuple[list[tuple[int, int]], int, int]:
    """The Huffman table: (symbol, bits) for every pattern. (table, longest code, bytes used)"""
    head = data[at]
    if head >= 128:
        n = head - 127
        raw = data[at + 1:at + 1 + (n + 1) // 2]
        weights = [raw[i // 2] >> (0 if i % 2 else 4) & 15 for i in range(n)]
        used = 1 + (n + 1) // 2
    else:
        counts, log, skip = _counts(data, at + 1, 7)
        table = _table(counts, log)
        bits = _Back(data[at + 1 + skip:at + 1 + head])
        one, two = bits.take(log), bits.take(log)
        weights = []
        while True:
            s, n, base = table[one]
            weights.append(s)
            if bits.at < n:
                weights.append(table[two][0])
                break
            one = base + bits.take(n)
            one, two = two, one
            if len(weights) > 255:
                raise ValueError("too many weights")
        used = 1 + head
    total = sum(1 << (w - 1) for w in weights if w)
    if not total:
        raise ValueError("an empty Huffman table")
    longest = total.bit_length()
    rest = (1 << longest) - total
    if rest & (rest - 1) or longest > 12:
        raise ValueError("a broken Huffman table")
    weights.append(rest.bit_length())
    out: list[tuple[int, int]] = []
    for w in range(1, longest + 1):
        for s, mine in enumerate(weights):
            if mine == w:
                out += [(s, longest + 1 - w)] * (1 << (w - 1))
    return out, longest, used


def _letters(data: bytes, table: list[tuple[int, int]], longest: int, size: int) -> bytes:
    bits = _Back(data)
    at, out = bits.at, bytearray()
    mask, add = (1 << longest) - 1, out.append
    while len(out) < size:
        # 64 bits at once hold several codes
        start = max(at - 64, 0) >> 3
        have = at - start * 8
        window = int.from_bytes(data[start:(at + 7) >> 3], "little") & ((1 << have) - 1)
        safe = longest if start else 0
        while have >= safe and len(out) < size:
            shift = have - longest
            s, n = table[(window >> shift if shift >= 0 else window << -shift) & mask]
            add(s)
            have -= n
        if have < 0:
            raise ValueError("letters end too early")
        at = start * 8 + have
    return bytes(out)


LL_BASE = [*range(16), 16, 18, 20, 22, 24, 28, 32, 40, 48, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536]
LL_BITS = [0] * 16 + [1, 1, 1, 1, 2, 2, 3, 3, 4, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
ML_BASE = [*range(3, 35), 35, 37, 39, 41, 43, 47, 51, 59, 67, 83, 99, 131, 259, 515, 1027, 2051, 4099, 8195, 16387, 32771, 65539]
ML_BITS = [0] * 32 + [1, 1, 1, 1, 2, 2, 3, 3, 4, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
USUAL = {
    "ll": ([4, 3, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 2, 1, 1, 1, 1, 1, -1, -1, -1, -1], 6),
    "of": ([1, 1, 1, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1, -1, -1, -1, -1], 5),
    "ml": ([1, 4, 3, 2, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
            -1, -1, -1, -1, -1, -1, -1], 6),
}
LARGEST = {"ll": 9, "of": 8, "ml": 9}


def zstd(data: bytes, size: int) -> bytes:
    if _fast:
        return _fast(data)
    return slow_zstd(data, size)


def slow_zstd(data: bytes, size: int) -> bytes:
    if data[:4] != MAGIC:
        raise ValueError("not Zstandard")
    head = data[4]
    at = 5 + (0 if head & 32 else 1) + (0, 1, 2, 4)[head & 3]
    at += (1 if head & 32 else 0, 2, 4, 8)[head >> 6]
    out = bytearray()
    know: dict = {"tree": None, "back": [1, 4, 8]}
    last = 0
    while not last:
        block = int.from_bytes(data[at:at + 3], "little")
        at += 3
        last, kind, long = block & 1, block >> 1 & 3, block >> 3
        if kind == 1:
            out += data[at:at + 1] * long
            at += 1
            continue
        piece = data[at:at + long]
        if len(piece) < long or kind == 3:
            raise ValueError("the data ends too early")
        at += long
        if kind == 0:
            out += piece
        else:
            _block(piece, out, know)
        if len(out) > size:
            raise ValueError("more data than the file promised")
    return bytes(out)


def _block(data: bytes, out: bytearray, know: dict) -> None:
    kind, form = data[0] & 3, data[0] >> 2 & 3
    if kind < 2:
        n = (1, 2, 1, 3)[form]
        long = int.from_bytes(data[:n], "little") >> (4 if n > 1 else 3)
        at = n
        if kind == 0:
            letters = data[at:at + long]
            at += long
        else:
            letters = data[at:at + 1] * long
            at += 1
    else:
        n, wide = ((3, 10), (3, 10), (4, 14), (5, 18))[form]
        value = int.from_bytes(data[:n], "little") >> 4
        long, packed = value & ((1 << wide) - 1), value >> wide
        at, end = n, n + packed
        if kind == 2:
            table, longest, used = _tree(data, at)
            know["tree"] = table, longest
            at += used
        if not know["tree"]:
            raise ValueError("no Huffman table yet")
        table, longest = know["tree"]
        if form == 0:
            letters = _letters(data[at:end], table, longest, long)
        else:
            sizes = [data[at + i] | data[at + i + 1] << 8 for i in (0, 2, 4)]
            at += 6
            each = (long + 3) // 4
            parts = []
            for i in range(4):
                stop = at + sizes[i] if i < 3 else end
                parts.append(_letters(data[at:stop], table, longest, each if i < 3 else long - 3 * each))
                at = stop
            letters = b"".join(parts)
        at = end
    many = data[at]
    at += 1
    if many == 0:
        out += letters
        return
    if many == 255:
        many = (data[at] | data[at + 1] << 8) + 0x7F00
        at += 2
    elif many >= 128:
        many = (many - 128 << 8) + data[at]
        at += 1
    modes = data[at]
    at += 1
    for name, shift in (("ll", 6), ("of", 4), ("ml", 2)):
        mode = modes >> shift & 3
        if mode == 0:
            counts, log = USUAL[name]
            know[name] = _table(counts, log), log
        elif mode == 1:
            know[name] = [(data[at], 0, 0)], 0
            at += 1
        elif mode == 2:
            counts, log, used = _counts(data, at, LARGEST[name])
            know[name] = _table(counts, log), log
            at += used
        elif name not in know:
            raise ValueError("no table yet")
    (ll, ll_log), (of, of_log), (ml, ml_log) = know["ll"], know["of"], know["ml"]
    bits = _Back(data[at:])
    take, back, used = bits.take, know["back"], 0
    a, b, c = take(ll_log), take(of_log), take(ml_log)
    for i in range(many):
        lit, lit_n, lit_base = ll[a]
        code, off_n, off_base = of[b]
        run, run_n, run_base = ml[c]
        value = (1 << code) + take(code)
        length = ML_BASE[run] + take(ML_BITS[run])
        text = LL_BASE[lit] + take(LL_BITS[lit])
        if value > 3:
            far = value - 3
            back[:] = [far, back[0], back[1]]
        else:
            which = value - 1 + (text == 0)
            if which == 0:
                far = back[0]
            else:
                far = back[which] if which < 3 else back[0] - 1
                back[:] = [far, back[0], back[2] if which == 1 else back[1]]
        out += letters[used:used + text]
        used += text
        _copy(out, far, length)
        if i < many - 1:
            a = lit_base + take(lit_n)
            c = run_base + take(run_n)
            b = off_base + take(off_n)
    if bits.at < 0:
        raise ValueError("sequences end too early")
    out += letters[used:]
