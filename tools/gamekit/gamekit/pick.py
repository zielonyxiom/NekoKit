# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""gamekit pick: which skill fits what the person just wrote? They never have to know a skill by name.

The hook "ask" runs this on every message and hands the AI at most two names. It only suggests: the AI reads the message and decides.
No match means no words. English and Polish words, typing mistakes are fine. Any other language: the AI chooses from the list in AGENTS.md.

A new skill needs a row here and one sentence in SAY. A test plays all of them.
"""
from __future__ import annotations

import re
import unicodedata
from difflib import SequenceMatcher

# skill: (words that nearly decide it, words that only help). The beginning of a word is enough, "~" may stand for up to three words between
WORDS: dict[str, tuple[str, str]] = {
    "neko-hello": ("what is neko, what is this kit, what can you do, what can u do, who are you, co to jest neko, co umiesz, co potrafisz", "nekokit"),
    "roblox-start-game": ("new game, make a ~ game, build a ~ game, create a ~ game, make ~ a game, make ~ game about, create ~ game, build ~ game about, start a ~ game, i want a game, game from scratch, nowa gra, nowa gre, zrob gre, zrobic gre, stworz gre", "game about, simulator game, obby game, tycoon game"),
    "roblox-brainrot-game": ("brainrot, brain rot, brainrots, steal a ~ game, creatures ~ passive, catch ~ fill a pen, collecting game, brainrot template, gra brainrot", "collect, creatures, catch, pen, rarity, mutations, passive income, hatch"),
    "roblox-prototype": ("prototype, first playable, quick test of, try out ~ mechanic, test ~ mechanic, test ~ idea, after playing, prototyp", "playable, mechanic"),
    "roblox-adopt-game": ("my old game, existing game, renovate, my game already, game i already have, take over ~ game, look at my game, learn my game, stara gra, moja stara gre, mam juz gre, odnow", "already have, understand the code"),
    "roblox-deep-research": ("game idea, what should ~ build, what should ~ make, what game should, no idea, ideas for, give me ideas, which game would, find ~ ideas, research ~ ideas, what is popular, what's popular, trending, pomysl na gre, pomysly na gre, jaka gre", "research, ideas, trend, viral"),
    "roblox-deep-analysis": ("should we add, should we, should our game, should i add, is it worth, is it a good idea, think deep, deep analysis, analyze deep, analyse deep, came back again, happened again, still broken after, third time, rewrite everything, przeanalizuj, czy warto, dokladna analiza", "risk, architecture, migrate, big change, analysis"),
    "roblox-game-teardown": ("teardown, why is ~ so popular, why is ~ popular, how does ~ make money, analyze ~ game called, study ~ game, study ~ recording, reverse engineer, take ~ apart, learn from ~ game, what makes ~ good, what keeps players, dlaczego ~ popularna", "competitor, popular game, genre"),
    "roblox-references": ("reference, like in this picture, like this picture, like this screenshot, like this video, like on this picture, looks like this, same as this picture, tak jak na tym, jak na zdjeciu, jak na obrazku", "picture, screenshot, video, style of"),
    "roblox-project-docs": ("write docs, update docs, update state, update the docs, the docs are, documentation, design document, gdd, state.md, end of the day, end of day, that's it for today, overview of my game, how far is my game, where are we, what is next, przeglad gry, co dalej, dokumentacj, koniec na dzis", "docs, write down, document"),
    "roblox-balance": ("too easy, too hard, too grindy, grindy, grind, balance, overpowered, too expensive, too cheap, inflation, takes too long to, op weapon, za latwe, za latwo, za trudne, za trudno, za drogie, balans, my prices, price list, nothing to buy, nothing left to buy, moje ceny, cennik", "damage, prices, cost, income, drop chance, odds, nerf, buff"),
    "roblox-gate": ("are we ready, are we done, what's next, what is next, what now, what should we do next, where are we, good enough, is it ready, co dalej, czy jestesmy gotowi, co teraz", "ready, next step"),
    "roblox-cut": ("what to cut, what do we cut, leave out, finish the game, finish my game, never finish, too many ideas, too many features, freeze, co wyciac, skonczyc gre, dokonczyc gre", "deadline, finish, cut"),
    "roblox-system": ("daily reward, boss fight, boss battle, daily login, login reward, quest, inventory, trading system, trade system, leaderboard, save system, saving system, round system, rebirth, pet system, pets, upgrade system, code system, add ~ system, make ~ system, checkpoint, team system, spawn system, crafting, shop system, matchmaking, levels system, xp, script ~ that, write ~ script, misje, zadania dzienne, nagrody dzienne, ekwipunek, ranking, zapis gry, dodaj system, zwierzaki", "system, script, feature, mechanic, remote, save, reward, spawn, upgrade, enemy, weapon, round, skrypt, dodaj"),
    "roblox-ui": ("gui, ui, hud, menu, shop screen, redo my shop, redo ~ menu, redo ~ screen, main menu, loading screen, button, popup, pop-up, health bar, off center, off-center, overlap, notification, the shop looks, shop look, screen looks, settings screen, inventory screen, item icons, icons for my items, icons for the, make icons, make ~ icons, jelly pop, night harbor, sunny patch, pixel keep, tip off, neon arena, przycisk, ekran, interfejs, sklep wyglada, zrob sklep", "shop, screen, icon, frame, text, layout, scroll, tab, sklep, phone"),
    "roblox-modeling": ("3d model, model of, make ~ model, model a, model an, make ~ sword, make ~ axe, make ~ gun, make ~ car, make ~ tree, make ~ house, make ~ monster, make ~ weapon, build ~ sword, better model, models look, mesh, blender, low poly, low-poly, zrob model, model 3d", "model, prop, sword, axe, gun, vehicle, creature, monster, tree, building, weapon, tool, furniture, skin, aura"),
    "blockforge-model": ("blockforge, modelkit, model from ~ picture, model from ~ image, block model, stud style, picture into a model, picture to model, model ze zdjecia, model z obrazka", "blocky, studs, voxel"),
    "roblox-world": ("nekokit panel, neko panel, panel into, map, lobby, terrain, lighting, skybox, too bright, too dark, island, make ~ world, build ~ city, build ~ town, day and night, floating, invisible wall, mape, mapa, wyspa, oswietlenie, teren", "place, forest, city, village, biome, light, sky, road, water, fog, night, scenery"),
    "roblox-level-design": ("level design, grey block, gray block, obby, parkour, race track, racetrack, arena, dungeon, maze, stage 1, levels too, players get lost, get lost, poziom gry, labirynt, tor wyscig", "level, stage, path, jump, layout, checkpoint, map"),
    "roblox-style-lab": ("art style, own style, a style, visual style, looks generic, look generic, looks like every, looks like all, unique look, color palette, colour palette, palette, gradient, which colors, styl graficzny, wlasny styl, kolorystyk, paleta", "style, look, colors, colours, mood, aesthetic, theme, kolory"),
    "roblox-game-feel": ("satisfying, feels weak, feel weak, feels stiff, feels bad, feels off, feels boring, feel better, game feel, no impact, juicy, juice, screen shake, camera, hit effect, hitting feels, animation, knockback, dash, recoil, jumpscare, scarier, smooth, animacj, kamera, slabo sie czuje, uderzenie", "hit, swing, punch, effect, particle, movement, feel, attack, combat, drive, explosion, vfx, efekt"),
    "roblox-sound": ("sound, music, audio, sfx, ambience, too loud, too quiet, silent, footstep, dzwiek, muzyk, za glosno", "volume, loud, song, noise, voice"),
    "roblox-asset-prep": ("dark edge, dark fringe, white edge, black edge, prepare ~ upload, before upload, convert ~ ogg, compress, sprite sheet, resize, image size, przygotuj do wgrania", "upload, png, ogg, mp3, pixel, transparent"),
    "roblox-bug-hunt": ("bug, error, dont open, don't open, doesn't open, doesnt open, won't open, wont open, anymore, wrong number, shows wrong, is gone, are gone, doesn't work, doesnt work, does not work, dont work, don't work, not working, isn't working, isnt working, stopped working, broken, broke, crash, stuck, fix this, fix it, nothing happens, glitch, disappears, infinite yield, attempt to index, nil, nie dziala, blad, zepsut, zepsulo, napraw", "wrong, fix, weird, why does, why is, sometimes, red text, output, console"),
    "roblox-playtest": ("players leave, people leave, everyone leaves, nobody stays, playtest, play test, test the game, test my game, test everything, test it, does it work on, try the game, check everything works, przetestuj, testuj", "test, tablet, controller, new player, console, check"),
    "roblox-performance": ("lag, lags, laggy, lagging, fps, slow, loads slowly, loading time, long loading, takes forever to load, load faster, memory leak, ping, performance, optimize, optimise, freezes, stutter, runs bad, laguje, tnie sie, zacina, wolno, zoptymalizuj, dlugo sie laduje", "loading, faster, phone, server, late, ladowanie"),
    "roblox-security-review": ("exploit, exploiter, attack my game, attack our game, try to cheat, hacker, hack, cheater, cheating, anti cheat, anticheat, anti-cheat, secure, security, safe from, game safe, dupe, duplicate items, backdoor, virus, haker, oszust, zabezpiecz", "remote, cheat, steal, safe"),
    "roblox-polish": ("polish the, ugly, looks cheap, look cheap, feels cheap, cheapest, sloppy, slop, make it better, make ~ better, looks bad, look bad, looks boring, improve the game, improve my game, more quality, high quality, higher quality, more professional, brzydk, ulepsz, popraw wyglad, lepiej wyglada", "better, improve, boring, quality, nicer, cheap"),
    "roblox-improve": ("clean up ~ code, clean the code, messy code, code is ~ messy, code is a mess, scripts are ~ mess, spaghetti, refactor, tidy ~ code, improve ~ code, improve ~ scripts, find something to improve, something worth fixing, in four places, in many places, dead code, unused code, too many saves, too many remotes, too many requests, would the tests, tests notice, better tests, weak tests, keeps forgetting, keep forgetting, posprzataj ~ kod, popraw kod, balagan w kodzie", "code, scripts, tests, waste, simpler"),
    "neko-teacher": ("teach me, tutor me, quiz me, drill me, learn scripting, learn luau, learn lua, learn to script, learn how to script, learn to code, want to learn, wanna learn, help me understand, naucz mnie, chce sie nauczyc, nauka", "learn, lesson, explain, understand"),
    "roblox-monetization": ("robux, gamepass, game pass, gamepasses, dev product, developer product, nobody buys, buys anything, more sales, monetiz, earn money, make money, sell, starter pack, premium, subscription, receipt, vip, donat, zarabiac, zarobic, sprzedaw", "shop, price, buy, purchase, offer, sale, kupi"),
    "roblox-release": ("release, publish, launch, go live, upload my game, upload the game, game description, game page, update log, patch notes, wypusc, opublik, opis gry, wydac gre", "update, description, title, badge, public, restart the servers, shut down servers, error report, live config, translate, translation, languages, tlumacz"),
    "roblox-thumbnail-pack": ("thumbnail, game icon, icon for the game, icon for my game, logo, key art, art pack, chatgpt picture, miniatur, ikona gry", "icon, cover, banner"),
    "roblox-video": ("trailer, youtube short, yt short, shorts, a short, tiktok, clip, make ~ video, edit ~ video, zwiastun, film o grze, filmik", "video, film, record, captions, montage"),
    "roblox-ads": ("ads, ad campaign, campaign, advertis, ads manager, sponsor, ctr, cost per play, reklam, kampani", "budget, clicks, impressions"),
    "game-website": ("website, web page, webpage, web site, landing page, press page, wiki, strona internetowa, strone internetowa, strone www", "site, online, domain"),
    "github-repo": ("github, git, repo, repository, commit, pull request, readme, repozytorium", "push, license, branch"),
    "second-brain": ("obsidian, second brain, my notes, my vault, moje notatki, drugi mozg", "notes, vault, remember"),
}

# How people really write. The test uses these, and so can you
SAY: dict[str, str] = {
    "neko-hello": "hey what can u do?",
    "roblox-start-game": "i want to make a fishing game where the fish are ghosts",
    "roblox-brainrot-game": "make a brainrot game with frogs",
    "roblox-prototype": "can we do a quick prototype of a hook that pulls you",
    "roblox-adopt-game": "i already have a game, can you renovate it",
    "roblox-deep-research": "i have no idea what game to make",
    "roblox-deep-analysis": "should we add trading or is it a bad idea",
    "roblox-game-teardown": "why is that garden game so popular",
    "roblox-references": "make it look like this picture",
    "roblox-project-docs": "thats enough, end of the day, write down where we are",
    "roblox-balance": "level 5 is way too grindy and the last sword is overpowered",
    "roblox-gate": "ok what now, are we ready?",
    "roblox-cut": "i never finish my games, there are too many ideas",
    "roblox-system": "add daily login rewards with coins",
    "roblox-ui": "the shop gui overlaps on my phone",
    "roblox-modeling": "make me a cool sword",
    "blockforge-model": "turn this picture to model with blockforge",
    "roblox-world": "build a snowy lobby with nice lighting",
    "roblox-level-design": "i need a obby with 20 stages",
    "roblox-style-lab": "my game looks like every other game, i want my own style",
    "roblox-game-feel": "hitting the tree feels weak",
    "roblox-sound": "there is no music and it is so silent",
    "roblox-asset-prep": "my icons have a dark edge when i upload the png",
    "roblox-bug-hunt": "i click buy and nothing happens",
    "roblox-playtest": "test my game like a new player",
    "roblox-performance": "its so laggy on mobile",
    "roblox-security-review": "a exploiter gave himself 1m cash",
    "roblox-polish": "everything looks so ugly, make it better",
    "roblox-improve": "the scripts are a mess, clean up the code",
    "neko-teacher": "teach me luau, i want to script by myself",
    "roblox-monetization": "what gamepasses should i sell for robux",
    "roblox-release": "i want to publish it on friday",
    "roblox-thumbnail-pack": "i need a thumbnail",
    "roblox-video": "make a tiktok from my gameplay",
    "roblox-ads": "my ads get clicks but nobody plays",
    "game-website": "can you make a website for it",
    "github-repo": "put it on github",
    "second-brain": "look in my obsidian what i wrote about lobbies",
}
ENOUGH = 3.0


def _plain(text: str) -> str:
    text = text.replace("ł", "l").replace("Ł", "l").replace("\u2019", "'")
    text = "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c)).lower()
    return " ".join(re.findall(r"[^\W_]+(?:['.-][^\W_]+)*", text))


def _near(word: str, want: str) -> bool:
    if want in ("game", "repo", "clip"):
        return word in (want, want + "s")  # not gameplay, not report
    if word == want or (len(want) >= 4 and word.startswith(want)) or word in (want + "s", want + "es"):
        return True
    # a typing mistake: long words only, same first letter, one or two letters different
    return len(want) >= 6 and abs(len(word) - len(want)) <= 2 and word[0] == want[0] and SequenceMatcher(None, word, want).ratio() >= 0.82


def _has(words: list[str], phrase: list[str]) -> bool:
    # "make a website for my game" is not a new game
    new = phrase[-1] == "game" and phrase[0] in ("make", "build", "create", "start")

    def go(i: int, j: int) -> bool:
        if j == len(phrase):
            return True
        if phrase[j] == "~":
            return any(go(k, j + 1) for k in range(i, min(i + 4, len(words) + 1)) if not (new and {"the", "my", "our", "this"} & set(words[i:k])))
        return i < len(words) and _near(words[i], phrase[j]) and go(i + 1, j + 1)
    return any(go(i, 0) for i in range(len(words)))


def scores(text: str) -> dict[str, float]:
    # the wish stands at the beginning. Long pastes, logs and code would only add noise
    text = re.sub(r"```.*?(```|$)", " ", text, flags=re.S)
    words = _plain(text[:1500]).split()
    out: dict[str, float] = {}
    for name, (strong, weak) in WORDS.items():
        n = 0.0
        for phrase in strong.split(","):
            parts = phrase.split()
            if _has(words, parts):
                n += 3 + 0.5 * sum(p != "~" for p in parts[1:])
        n += sum(1.0 for phrase in weak.split(",") if _has(words, phrase.split()))
        if n:
            out[name] = n
    return out


def pick(text: str, have: set[str] | None = None) -> list[str]:
    """At most two skills, best first. Nothing when it isn't clear"""
    if re.match(r"\s*[/$][a-z]", text):
        return []  # they named one themselves
    found = {k: v for k, v in scores(text).items() if v >= ENOUGH and (have is None or k in have)}
    rows = sorted(found, key=lambda k: -found[k])
    return [k for k in rows if found[k] >= 0.7 * found[rows[0]]][:2]
