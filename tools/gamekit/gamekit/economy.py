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
    "order": "in the order of the list (the way you planned it)",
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
    given, extra, total, nothing = 0, 0.0, money, 0.0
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
            nothing += minute - before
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
            pick = free[0]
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
            "nothing": round(nothing / end, 3), "extra": round(extra / total, 3) if total else 0}


def judge(plan: dict, got: dict) -> list[str]:
    """What a designer should look at. Facts from the numbers, not taste."""
    steps, wall = got["steps"], plan.get("wall", 12)
    out = []
    if not steps:
        return ["nothing at all can be bought in this time"]
    if steps[0]["waited"] > 2:
        out.append(f"the first thing comes after {steps[0]['waited']:g} minutes. Many new players are gone by then, aim for under 2")
    firsts = [s for s in steps if s["level"] == 1]
    for a, b in zip([{"minute": 0, "name": "the start"}, *firsts], firsts):
        if b["minute"] - a["minute"] > wall:
            out.append(f"wall: {b['minute'] - a['minute']:.0f} minutes from {a['name']} to {b['name']} with nothing new")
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
