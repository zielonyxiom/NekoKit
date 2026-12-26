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
  ]
}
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
    return plan


def play(plan: dict, way: str = "cheap") -> dict:
    items = plan["items"]
    share, end = plan.get("active", 0.7), plan.get("minutes", 180)
    money, base, times, minute = float(plan.get("money", 0)), float(plan["income"]), 1.0, 0.0
    level = {i["name"]: 0 for i in items}
    steps: list[dict] = []

    def price(i: dict) -> float:
        return i["price"] * i.get("growth", 1) ** level[i["name"]]

    def gain(i: dict) -> float:
        return (base + i.get("income", 0)) * times * i.get("multiply", 1) - base * times

    while True:
        free = [i for i in items if level[i["name"]] < i.get("times", 1) and (not i.get("needs") or level[i["needs"]])]
        if not free:
            break
        if way == "cheap":
            pick = min(free, key=price)
        elif way == "clever":
            def cost(i: dict) -> float:
                wait = max(0.0, price(i) - money) / (base * times * share)
                return wait + (price(i) / (gain(i) * share) if gain(i) > 0 else math.inf)
            pick = min(free, key=lambda i: (cost(i), price(i)))
        else:
            pick = free[0]
        wait = max(0.0, price(pick) - money) / (base * times * share)
        if minute + wait > end or len(steps) > 5000:
            break
        minute += wait
        money = max(0.0, money + wait * base * times * share - price(pick))
        level[pick["name"]] += 1
        base += pick.get("income", 0)
        times *= pick.get("multiply", 1)
        steps.append({"minute": round(minute, 1), "name": pick["name"], "level": level[pick["name"]], "waited": round(wait, 1), "income": round(base * times, 1)})
    return {"way": way, "steps": steps, "minutes": end, "never": [n for n, x in level.items() if not x], "money": round(money + max(0.0, end - minute) * base * times * share)}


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
    if got["never"]:
        out.append(f"never bought in {got['minutes']} minutes: {', '.join(got['never'])}. Fine for late goals, bad for things you want people to see")
    rush = [s for s in steps if s["waited"] == 0]
    if len(rush) > len(steps) * 0.5 and len(steps) > 6:
        out.append("more than half of the purchases need no waiting at all: prices grow slower than income")
    return out
