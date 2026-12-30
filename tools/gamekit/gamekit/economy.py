# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit economy: play a price list without playing it. How many minutes until each thing, and where does the player hit a wall?

{
  "income": 10,             money per minute at the start
  "money": 0,               money at the start
  "active": 0.7,            share of the time a normal player really earns (walking, reading and looking cost the rest)
  "minutes": 180,           how long to look
  "wall": 12,               more minutes than this without anything new is a wall
  "items": [
    {"name": "Axe 2", "price": 60, "income": 8},                                        adds income once
    {"name": "Bag", "price": 40, "growth": 1.4, "times": 10, "income": 2},              can be bought 10 times, each 1.4 times more expensive
    {"name": "Second island", "price": 5000, "needs": "Axe 2", "multiply": 2}           doubles all income, only after Axe 2
  ],
  "extra": [                everything else that gives money. Leave one out and the result is too slow
    {"name": "Welcome gift", "money": 200, "at": 2},                                    once, at minute 2
    {"name": "Playtime gift", "money": 100, "every": 10},                               again and again
    {"name": "Golden hour", "multiply": 2, "every": 60, "lasts": 10}                    all income doubled for a while
  ]
}
An item can also have "from": 30, when a level or a zone opens it at minute 30 and not money.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

WAYS = {
    "cheap": "always the cheapest thing next (most players)",
    "clever": "always what pays itself back fastest (the player who calculates)",
    "order": "in the order of the list, everything once, then the rest (the way you planned it)",
}


def read(path: Path) -> dict:
    plan = json.loads(path.read_text(encoding="utf-8"))
    items = plan.get("items")
    if not isinstance(items, list) or not items:
        raise ValueError("the file needs a list called items")
    if not plan.get("income", 0) > 0:
        raise ValueError("income at the start must be more than 0, or nobody can ever buy anything")
    if not 0 < plan.get("active", 0.7) <= 1:
        raise ValueError("active is a share between 0 and 1")
    names = [i.get("name") for i in items]
    if None in names or len(set(names)) != len(names):
        raise ValueError("every item needs its own name")
    for i in items:
        if not i.get("price", 0) > 0:
            raise ValueError(f"{i['name']}: price must be more than 0")
        if not i.get("growth", 1) > 0 or not i.get("multiply", 1) > 0:
            raise ValueError(f"{i['name']}: growth and multiply must be more than 0")
        if i.get("needs") and i["needs"] not in names:
            raise ValueError(f"{i['name']} needs {i['needs']}, which is not in the list")
    for e in plan.get("extra", []):
        name = e.get("name", "an extra")
        if not (e.get("money", 0) > 0 or e.get("multiply", 0) > 0):
            raise ValueError(f"{name}: give it money or multiply, more than 0")
        if e.get("multiply") and not e.get("lasts", 0) > 0:
            raise ValueError(f"{name}: a boost needs lasts, in minutes")
        if "at" not in e and not e.get("every", 0) > 0:
            raise ValueError(f"{name}: say when, with at or every")
    return plan


def _extras(plan: dict) -> tuple[list[tuple[float, float]], list[tuple[float, float, float]]]:
    """(gifts as minute and money, boosts as start, end and times) up to the end of the plan"""
    end, gifts, boosts = plan.get("minutes", 180), [], []
    for e in plan.get("extra", []):
        starts = [float(e["at"])] if "at" in e else []
        if e.get("every"):
            starts += [e["every"] * k for k in range(1, int(end / e["every"]) + 1)]
        gifts += [(t, float(e["money"])) for t in starts if e.get("money")]
        boosts += [(t, t + e["lasts"], float(e["multiply"])) for t in starts if e.get("multiply")]
    return sorted(gifts), sorted(boosts)


def play(plan: dict, way: str = "cheap") -> dict:
    items = plan["items"]
    share, end = plan.get("active", 0.7), plan.get("minutes", 180)
    money, base, times, minute = float(plan.get("money", 0)), float(plan["income"]), 1.0, 0.0
    level = {i["name"]: 0 for i in items}
    steps: list[dict] = []
    gifts, boosts = _extras(plan)
    edges = sorted({t for t, _ in gifts} | {t for a, b, _ in boosts for t in (a, b)})
    given, extra, total = 0, 0.0, money
    empty: list[tuple[float, float]] = []
    while given < len(gifts) and gifts[given][0] <= 0:
        money, extra, total, given = money + gifts[given][1], extra + gifts[given][1], total + gifts[given][1], given + 1

    def price(i: dict) -> float:
        return i["price"] * i.get("growth", 1) ** level[i["name"]]

    def gain(i: dict) -> float:
        return (base + i.get("income", 0)) * times * i.get("multiply", 1) - base * times

    def go(target: float, until: float) -> bool:
        """lets time pass until the money is there (True) or the minute is reached (False)"""
        nonlocal money, minute, given, extra, total
        while money < target - 1e-9:
            if minute >= until:
                return False
            plain = base * times * share
            boost = math.prod(x for a, b, x in boosts if a <= minute < b)
            stop = min(until, next((t for t in edges if t > minute), until))
            full = minute + (target - money) / (plain * boost)
            now = min(stop, full)
            earned = (now - minute) * plain * boost
            extra += (now - minute) * plain * (boost - 1)
            money, total, minute = target if full <= stop else money + earned, total + earned, now
            while given < len(gifts) and gifts[given][0] <= minute:
                money, extra, total, given = money + gifts[given][1], extra + gifts[given][1], total + gifts[given][1], given + 1
        return True

    while len(steps) <= 5000:
        left = [i for i in items if level[i["name"]] < i.get("times", 1) and (not i.get("needs") or level[i["needs"]])]
        free = [i for i in left if i.get("from", 0) <= minute]
        if not free:
            # nothing to buy: until something opens, or for the rest of the time
            before = minute
            go(math.inf, min([end, *(i["from"] for i in left)]))
            if minute > before:
                empty.append((before, minute))
            if minute >= end:
                break
            continue
        if way == "cheap":
            pick = min(free, key=price)
        elif way == "clever":
            def cost(i: dict) -> float:
                wait = max(0.0, price(i) - money) / (base * times * share)
                return wait + (price(i) / (gain(i) * share) if gain(i) > 0 else math.inf)
            pick = min(free, key=lambda i: (cost(i), price(i)))
        else:
            pick = next((i for i in free if not level[i["name"]]), free[0])
        before = minute
        if not go(price(pick), end):
            break
        money = max(0.0, money - price(pick))
        level[pick["name"]] += 1
        base += pick.get("income", 0)
        times *= pick.get("multiply", 1)
        steps.append({"minute": round(minute, 1), "name": pick["name"], "level": level[pick["name"]], "waited": round(minute - before, 1), "income": round(base * times, 1)})
    go(math.inf, end)
    return {"way": way, "steps": steps, "minutes": end, "never": [n for n, x in level.items() if not x], "money": round(money),
            "nothing": round(sum(b - a for a, b in empty) / end, 3), "empty": [(round(a, 1), round(b, 1)) for a, b in empty], "extra": round(extra / total, 3) if total else 0}


def walls(plan: dict, got: dict) -> list[tuple[float, float, str, str]]:
    """(from, to, thing before, thing after) where nothing new came for too long. After the last new thing it counts too, while the list still has more"""
    firsts = [{"minute": 0, "name": "the start"}, *(s for s in got["steps"] if s["level"] == 1)]
    if got["never"] and got["steps"]:
        firsts.append({"minute": got["minutes"], "name": ""})
    return [(a["minute"], b["minute"], a["name"], b["name"]) for a, b in zip(firsts, firsts[1:]) if b["minute"] - a["minute"] > plan.get("wall", 12)]


def judge(plan: dict, got: dict) -> list[str]:
    """What a designer should look at. Facts from the numbers, not taste."""
    steps = got["steps"]
    out = []
    if not steps:
        return ["nothing at all can be bought in this time"]
    if steps[0]["waited"] > 2:
        out.append(f"the first thing comes after {steps[0]['waited']:g} minutes. Many new players are gone by then, aim for under 2")
    firsts = [s for s in steps if s["level"] == 1]
    for a, b, old, new in walls(plan, got):
        out.append(f"wall: {b - a:.0f} minutes from {old} to {new} with nothing new" if new else f"wall: after {old} nothing new came for {b - a:.0f} minutes, until the end")
    last = firsts[-1]
    if len(firsts) == len(plan["items"]) and last["minute"] < got["minutes"] / 2:
        out.append(f"everything was seen after {last['minute']:.0f} minutes. What is the reason to come back tomorrow?")
    if got["nothing"] >= 0.1:
        out.append(f"{got['nothing']:.0%} of the time there is nothing left to buy")
    if got["extra"] > 0.4:
        out.append(f"{got['extra']:.0%} of all money comes from gifts, events and boosts. Playing itself should pay best")
    if got["never"]:
        out.append(f"never bought in {got['minutes']} minutes: {', '.join(got['never'])}. Fine for late goals, bad for things you want people to see")
    rush = [s for s in steps if s["waited"] == 0]
    if len(rush) > len(steps) * 0.5 and len(steps) > 6:
        out.append("more than half of the purchases need no waiting at all: prices grow slower than income")
    return out


INK, SOFT, LINE, PAPER = "#1B2433", "#5B6675", "#DDE3EA", "#FFFFFF"
GOOD, WALL, EMPTY, BOOST = "#2F6FD0", "#D9483B", "#B4BCC6", "#FFF1C9"


def picture(plan: dict, results: list[dict], out: Path) -> None:
    """One line of time for each kind of player: what comes when, walls, and time with nothing to buy."""
    from PIL import Image, ImageDraw, ImageFont

    plain = next((f for f in ("C:/Windows/Fonts/segoeui.ttf", "/System/Library/Fonts/Supplemental/Arial.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") if Path(f).exists()), None)
    wide, left, right, top, lane = 1800, 60, 60, 190, 230
    end = plan.get("minutes", 180)
    high = top + lane * len(results) + 70
    img = Image.new("RGB", (wide, high), PAPER)
    d = ImageDraw.Draw(img)
    big, mid, small = (ImageFont.truetype(plain, n) if plain else ImageFont.load_default(n) for n in (40, 28, 24))

    def x(minute: float) -> float:
        return left + (wide - left - right) * minute / end

    d.text((left, 34), "What a player can buy, and when", font=big, fill=INK)
    at = left
    for color, words in ((GOOD, "new things keep coming"), (WALL, f"wall: over {plan.get('wall', 12):g} minutes without anything new"), (EMPTY, "nothing left to buy"), (BOOST, "boost")):
        d.rounded_rectangle((at, 109, at + 34, 127), 6, fill=color, outline="#D8B95A" if color == BOOST else None)
        d.text((at + 46, 118), words, font=small, fill=SOFT, anchor="lm")
        at += 46 + d.textlength(words, font=small) + 44
    bottom = high - 62
    for a, b, _ in _extras(plan)[1]:
        d.rectangle((x(a), top - 20, x(min(b, end)), bottom), fill=BOOST)
    gap = next(g for g in (1, 2, 5, 10, 15, 30, 60, 120, 240, 480, 1440, 10080) if end / g <= 13 or g == 10080)
    for k in range(int(end // gap) + 1):
        d.line((x(k * gap), top - 20, x(k * gap), bottom), fill=LINE, width=2)
        d.text((x(k * gap), bottom + 12), f"{k * gap} min" if k else "start", font=small, fill=SOFT, anchor="ma" if k else "la")
    for n, got in enumerate(results):
        y = top + lane * n + 150
        d.text((left, y - 146), f"{got['way']}: {WAYS[got['way']]}", font=mid, fill=INK, stroke_width=6, stroke_fill=PAPER)
        firsts = [s for s in got["steps"] if s["level"] == 1]
        d.rounded_rectangle((x(0), y - 8, x(end), y + 8), 8, fill=GOOD)
        for a, b, color, words in [(a, b, WALL, "{:.0f} min") for a, b, *_ in walls(plan, got)] + [(a, b, EMPTY, "{:.0f} min") for a, b in got["empty"]]:
            d.rectangle((x(a), y - 8, x(b), y + 8), fill=color)
            if x(b) - x(a) > 90:
                d.text(((x(a) + x(b)) / 2, y + 20), words.format(b - a), font=small, fill=SOFT, anchor="ma", stroke_width=6, stroke_fill=PAPER)
        for s in got["steps"]:
            if s["level"] > 1:
                d.line((x(s["minute"]), y - 8, x(s["minute"]), y + 8), fill=PAPER, width=2)
        ends = [-1.0, -1.0]
        names = []
        for s in firsts:
            px, w = x(s["minute"]), d.textlength(s["name"], font=small)
            tx = min(max(px, left + w / 2), wide - right - w / 2)
            row = next((r for r in (0, 1) if tx - w / 2 > ends[r] + 14), None)
            if row is not None:
                ends[row] = tx + w / 2
                d.line((px, y - 18, px, y - 22 - 32 * row), fill=SOFT, width=2)
                names.append((tx, y - 26 - 32 * row, s["name"]))
            d.ellipse((px - 13, y - 13, px + 13, y + 13), fill=PAPER)
            d.ellipse((px - 10, y - 10, px + 10, y + 10), fill=INK)
        for tx, ty, words in names:
            d.text((tx, ty), words, font=small, fill=INK, anchor="md", stroke_width=5, stroke_fill=PAPER)
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
