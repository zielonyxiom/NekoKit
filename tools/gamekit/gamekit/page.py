# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit page: your whole game on one page. What works, what is next, mistakes in the code, prices, products, last changes.

It reads the docs your AI keeps, the code and git. One HTML file in .nekokit/page, nothing leaves the PC.
"""
from __future__ import annotations

import base64
import html
import re
import subprocess
import tempfile
from datetime import date
from pathlib import Path

from . import economy
from .check import STARTER, code_files
from .lint import lint_text

CSS = """
:root{--bg:#F1F4F9;--card:#fff;--ink:#1B2433;--soft:#5B6675;--line:#DDE3EA;--indigo:#22406F;--red:#B9341F;--green:#1F7A4A;--amber:#8A5B00}
@media(prefers-color-scheme:dark){:root{--bg:#101726;--card:#1A2438;--ink:#E8EDF6;--soft:#A9B8D3;--line:#2C3A56;--red:#FF8A75;--green:#7FD6A2;--amber:#F3C969}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.5 "Segoe UI",system-ui,sans-serif}
header{background:var(--indigo);color:#fff;padding:26px 5vw 22px;border-bottom:4px dashed #5F7FB0}header h1{margin:0;font-size:32px;line-height:1.2}header p{margin-top:4px;color:#CBD8EE}
pre.cat{float:right;margin:0;font:700 15px/1.15 Consolas,monospace;color:#FF9B85}
main{padding:22px 5vw 50px;display:grid;gap:18px;grid-template-columns:repeat(auto-fit,minmax(min(100%,390px),1fr));align-items:start;max-width:1500px}
section{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:16px 20px;min-width:0}section.wide{grid-column:1/-1}
h2{margin:0 0 8px;font-size:18px}ul,ol{margin:0;padding-left:20px}p{margin:0}section p+p,img+p,ul+p,ol+p{margin-top:8px}li{margin:4px 0;overflow-wrap:anywhere}.soft{color:var(--soft)}
.nums{display:flex;flex-wrap:wrap;gap:10px 34px}.nums b{display:block;font-size:26px;line-height:1.1}.nums span{color:var(--soft);font-size:14px}
.bad{color:var(--red)}.good{color:var(--green)}.look{color:var(--amber)}code{font:14px Consolas,monospace;overflow-wrap:anywhere}
.scroll{overflow-x:auto}table{border-collapse:collapse;width:100%;font-size:14.5px}th,td{text-align:left;padding:6px 10px 6px 0;border-top:1px solid var(--line);vertical-align:top}th{border:0;color:var(--soft);font-weight:600}
img{max-width:100%;border-radius:8px;display:block}.shots{display:grid;gap:10px;grid-template-columns:repeat(auto-fill,minmax(220px,1fr))}
"""


def _text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace") if path.is_file() else ""


def _plain(row: str) -> str:
    row = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", row)
    row = html.escape(row.strip())
    row = re.sub(r"`([^`]+)`", r"<code>\1</code>", row)
    return re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", row)


def part(doc: str, title: str) -> list[str]:
    """The lines under a heading, without empty ones and forms nobody filled in"""
    m = re.search(rf"^##\s+{re.escape(title)}.*?$(.*?)(?=^##\s|\Z)", doc, re.M | re.S)
    rows = [re.sub(r"^\s*(?:[-*]|\d+\.)\s*", "", r).strip() for r in (m[1] if m else "").splitlines()]
    return [r for r in rows if r and not re.fullmatch(r"<[^>]*>|\|.*", r)]


def table(doc: str) -> tuple[list[str], list[list[str]]]:
    """The first table that has rows"""
    head: list[str] = []
    rows: list[list[str]] = []
    for line in doc.splitlines():
        if line.lstrip().startswith("|"):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if not head:
                head = cells
            elif not all(re.fullmatch(r":?-+:?", c) for c in cells):
                rows.append(cells)
        elif rows:
            break
        else:
            head = []
    return head, rows


def _git(game: Path, *words: str) -> list[str]:
    try:
        got = subprocess.run(["git", "-C", str(game), *words], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=20)
    except (OSError, subprocess.TimeoutExpired):
        return []
    return got.stdout.splitlines() if got.returncode == 0 else []


def _list(rows: list[str], empty: str, tag: str = "ul", most: int = 12) -> str:
    if not rows:
        return f'<p class="soft">{empty}</p>'
    more = f'<p class="soft">and {len(rows) - most} more</p>' if len(rows) > most else ""
    return f"<{tag}>" + "".join(f"<li>{_plain(r)}</li>" for r in rows[:most]) + f"</{tag}>{more}"


def _table(head: list[str], rows: list[list[str]], most: int = 8) -> str:
    def line(cells: list[str], tag: str) -> str:
        return "<tr>" + "".join(f"<{tag}>{_plain(c)}</{tag}>" for c in cells) + "</tr>"

    return '<div class="scroll"><table>' + line(head, "th") + "".join(line(r, "td") for r in rows[:most]) + "</table></div>"


def _prices(game: Path) -> tuple[str, Path] | None:
    """The first price list for gamekit economy in docs/, drawn"""
    for file in sorted((game / "docs").rglob("*.json")):
        try:
            plan = economy.read(file)
            got = [economy.play(plan, way) for way in economy.WAYS]
            with tempfile.TemporaryDirectory() as tmp:
                out = Path(tmp) / "p.png"
                economy.picture(plan, got, out)
                return base64.b64encode(out.read_bytes()).decode(), file
        except (ValueError, KeyError, TypeError, AttributeError, OSError, ImportError):
            continue
    return None


def build(game: Path, name: str = "") -> str:
    docs = game / "docs"
    state, code = _text(docs / "STATE.md"), code_files(game)
    title = name or (m[1].strip() if (m := re.search(r"^# State of (?!<)(.+)$", state, re.M)) else game.resolve().name)
    starter = (game / "src/shared/Net").is_dir()
    found = [f for p in code for f in lint_text(p.read_text(encoding="utf-8", errors="replace"), p.relative_to(game).as_posix())]
    bad = [f for f in found if f.severity == "error" and (starter or f.rule not in STARTER)]
    lines = sum(len(_text(p).splitlines()) for p in code)
    commits = _git(game, "log", "-12", "--format=%cs  %s")
    week = _git(game, "log", "--since=7 days ago", "--format=%h")
    m_head, m_rows = table(_text(docs / "MISTAKES.md"))
    p_head, p_rows = table(_text(docs / "PRODUCTS.md"))
    systems = [p.stem for p in (game / "src/shared/Systems").glob("*.luau")] if (game / "src/shared/Systems").is_dir() else []
    out: list[str] = []

    def card(head: str, body: str, wide: bool = False) -> None:
        out.append(f'<section{" class=wide" if wide else ""}><h2>{head}</h2>{body}</section>')

    nums = [(len(code), "code files"), (f"{lines:,}", "lines"), (len(systems), "ready systems"), (len(p_rows), "products"), (len(week), "saves in 7 days"), (len(bad), "mistakes to fix")]
    out.append('<section class="wide nums">' + "".join(f"<div><b>{n}</b><span>{w}</span></div>" for n, w in nums) + "</section>")
    card("Next", _list(part(state, "Next"), "Nothing written yet. Say to your AI: write down what comes next.", "ol"))
    card("Broken or half done", _list(part(state, "Broken or half done"), "Nothing written down."))
    card("Works", _list(part(state, "Works"), "Nothing written yet. Say to your AI: update the state of the game."))
    card("Not tested yet", _list(part(state, "Not tested yet"), "Nothing written down."))
    if code:
        rows = [f"`{f.path}:{f.line}` {f.message}" for f in bad]
        card("Mistakes in the code", _list(rows, "None that the scripts know.") if rows else '<p class="good">✓ None that the scripts know.</p>')
    prices = _prices(game)
    if prices:
        card("Prices", f'<img alt="What a player can buy, and when" src="data:image/png;base64,{prices[0]}"><p class="soft">from <code>{html.escape(prices[1].relative_to(game).as_posix())}</code></p>', True)
    if p_rows:
        card("Products", _table(p_head, p_rows, 30), True)
    if m_rows:
        card("Learned from mistakes", _table(m_head, m_rows), True)
    pictures = sorted((p for p in docs.rglob("*") if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp")), key=lambda p: -p.stat().st_mtime)[:8] if docs.is_dir() else []
    if pictures:
        card("Newest pictures", '<div class="shots">' + "".join(f'<img loading="lazy" alt="{html.escape(p.stem)}" src="{p.resolve().as_uri()}">' for p in pictures) + "</div>", True)
    card("Last changes", _list(commits, "No git history here."), True)
    cat = " /\\_/\\\n( o.o )\n &gt; ^ &lt;"
    return (f'<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{html.escape(title)}</title><style>{CSS}</style>'
            f'<header><pre class="cat">{cat}</pre><h1>{html.escape(title)}</h1><p>{date.today():%B %d, %Y}, made by NekoKit from docs, code and git</p></header><main>{"".join(out)}</main></html>\n')


def write(game: Path, out: Path | None = None) -> Path:
    file = out or game / ".nekokit/page/index.html"
    file.parent.mkdir(parents=True, exist_ok=True)
    if not out:
        (file.parent / ".gitignore").write_text("*\n", encoding="utf-8")
    file.write_text(build(game), encoding="utf-8")
    return file
