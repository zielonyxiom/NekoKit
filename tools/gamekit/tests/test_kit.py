# ~ nekokit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      NekoKit
#     |_|_|     |_|_|     github.com/zielonyxiom/NekoKit
# ~ ~ ~
"""Run: python -m unittest discover -s tools/gamekit/tests   (needs Pillow, numpy; ffmpeg for the audio test)."""
from __future__ import annotations

import base64
import hashlib
import importlib.util
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import unittest
import wave
import zipfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from gamekit import (  # noqa: E402
    errors,
    page,
    patch,
    place,
    plugin,
    unpack,
    ai, audio, brain, check, color, economy, find, frames, images, lint, on, pack, pick, pixelfix, scaffold, state, systems, video,
)

# 260 names of parts, packed by the real Zstandard tool
ZSTD = (
    "KLUv/WDkC2UWAEbXPR9QT9IGU9Z39D6mv5Z/I0bAsbI3t2TJjs0k+YjZenOQSQAuAC8AiTUgcGVgdTABwSwJ5xyBqoQUiaZp0MRoIhiKh3OOsiyQiCMDAlkmfo8l4pBoHBYXCgWuhWkiDuechIEsEe"
    "axcM5RAJaKB0PACQ3N/a23dlX1amol3cS8tKyk1PyhsXD1+Nt9+hEknl0dnebtzFa2arRyN8wmbxKJSzcVn+bMxUMsQn3+v/v11cPb+eg2Dc2syBp5n+2y4q1cCFRLhVSNoyIwqiKFAnsn/m53na6X"
    "9ztfnaLdzLZO9NlcJmvly+eq8iqSTzayyUTeXNzbXVrN62mA6agBSbekTnbGMERADINmGyEIQoBQMAkVKVgKkoIkjQFXR6UgZtP35DzwTru603HGsz0MBj0yotFlE/YkdJTrpqnmLuazF/Hziijocx"
    "yKckB9DXcK6EskPf+kLqeqI/PPEhGxE9S5gYBP/EhJg3E38B4z1vwBcDMjhdOAnTr7d/TV0pNirhhLeYyEaip3tg7QI5dNkqfxjFNN7r2dBaSlAxRLp1cUQ/X5btYKAlJYq6WaHaiSXIQFgBB1/EsK"
    "E0pYVRDxCaJ1X9zNXshxLRPv9L5JzaDmeCQspLl9IPTa1okvxidAh9Pz9pIzoN8LFOy9V0yM9AsAJ5dU0Jz4UsQn+wwCXmJeD9rtkI4A1rMhvdeihr+ucUj2ZA1aOkaz3XCVtX0RIdIt5Gbq6k6kai"
    "JPW627gXuEWWPhEkeQeyjn0jC71K0p+aM48EB1cOpwDF4yS2tAcXz+ffUBZw7gZSUsdpHLnSop8wd9ekbX4hhS1KmJANANjdff/D0m0WysfAY5HoTL2TrjRbBZ8RFbZKFDgYJ4vTorCbmhX9RvTiq/"
    "GG8T94fWB5f5jHeTnQ1ojBpBPUC7SU5oK7cyNTduJ57JmsW8vJCndwwGJJ6GLVscCABG"
)


class PixelFix(unittest.TestCase):
    def test_fills_hidden_rgb_from_nearest_visible(self):
        a = np.zeros((8, 8, 4), np.uint8)  # transparent black everywhere
        a[3:5, 3:5] = (255, 0, 0, 255)      # red opaque core
        out = pixelfix.fix_array(a)
        self.assertTrue((out[..., 3] == a[..., 3]).all(), "alpha must not change")
        self.assertTrue((out[0, 0, :3] == (255, 0, 0)).all(), "far corner takes the edge color")

    def test_untouched_when_opaque(self):
        a = np.full((4, 4, 4), 200, np.uint8)
        a[..., 3] = 255
        self.assertTrue((pixelfix.fix_array(a) == a).all())


class Images(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        im = Image.new("RGB", (800, 600), (250, 250, 252))
        for i, c in enumerate([(255, 122, 168), (22, 22, 29), (122, 178, 255)]):
            im.paste(c, (i * 200 + 100, 150, i * 200 + 260, 450))
        self.src = self.tmp / "ref.png"
        im.save(self.src)

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_palette_finds_dominant_colors(self):
        cols = images.palette([self.src], k=4)
        self.assertEqual(cols[0]["hex"], "#FAFAFC")
        def near(h, target):
            return all(abs(int(h[i:i + 2], 16) - int(target[i:i + 2], 16)) <= 4 for i in (1, 3, 5))
        self.assertTrue(any(near(c["hex"], "#FF7AA8") for c in cols), cols)

    def test_icon_and_thumb_exports(self):
        info = images.icon(self.src, self.tmp / "icons", circle=True)
        self.assertTrue((self.tmp / "icons/ref_512.png").exists())
        self.assertTrue((self.tmp / "icons/ref_circle512.png").exists())
        self.assertIn("contrast", info["stats"])
        images.thumbnail(self.src, self.tmp / "th")
        with Image.open(self.tmp / "th/ref_1920x1080.png") as t:
            self.assertEqual(t.size, (1920, 1080))

    def test_sheet_map(self):
        srcs = []
        for i in range(5):
            p = self.tmp / f"s{i}.png"
            Image.new("RGBA", (64, 64), (i * 40, 0, 0, 255)).save(p)
            srcs.append(p)
        info = images.sheet(srcs, self.tmp / "sheet.png")
        self.assertEqual(info["sprites"], 5)
        self.assertIn('["s4"]', (self.tmp / "sheet.luau").read_text())

    def test_slot_is_filled_and_centered_by_what_you_see(self):
        from gamekit.images import slot
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "sword.png"
            im = Image.new("RGBA", (400, 200))  # long thing, far from the middle of its picture
            ImageDraw.Draw(im).rectangle((20, 30, 319, 59), fill="red")
            im.save(f)
            for tilt in (0, -35, 90, None):
                got = slot(f, (100, 80), tilt, 0.9)
                w, h = (round(v * 4) for v in got["size"])
                big = im.resize((w, h)).rotate(-got["rotation"], expand=True, resample=Image.Resampling.BICUBIC)
                page = Image.new("RGBA", (2000, 2000))
                page.alpha_composite(big, (round(1000 + got["shift"][0] * 4 - big.width / 2), round(1000 + got["shift"][1] * 4 - big.height / 2)))
                x0, y0, x1, y1 = page.getchannel("A").point(lambda v: 255 * (v > 128)).getbbox()
                self.assertLess(abs(x0 + x1 - 2000), 12, tilt)
                self.assertLess(abs(y0 + y1 - 2000), 12, tilt)
                self.assertAlmostEqual(max((x1 - x0) / 400, (y1 - y0) / 320), 0.9, delta=0.02)
            self.assertNotEqual(slot(f, (100, 100), None)["rotation"], 0)
            self.assertGreater(slot(f, (100, 100), None)["bigger_than_untilted"], 1.15)
            Image.new("RGBA", (9, 9)).save(f)
            with self.assertRaises(ValueError):
                slot(f, (9, 9))


class Lint(unittest.TestCase):
    def test_rules(self):
        tmp = Path(tempfile.mkdtemp())
        bad = tmp / "server" / "Bad.luau"
        bad.parent.mkdir()
        bad.write_text(
            'local x = f(1)\n(function() end)()\nlocal r = Instance.new("RemoteEvent")\nwait(1)\n'
            "while true do\n  x += 1\nend\nr:FireAllClients()\n-- TODO later\n"
            'local s = "(not code) wait("\n'
        )
        rules = sorted({f.rule for f in lint.lint([tmp], tmp)})
        self.assertEqual(rules, ["V001", "V002", "V003", "V004", "V005", "V006", "V008"])
        shutil.rmtree(tmp)

    def test_mesh_finds_a_missing_face(self):
        import json
        import struct
        from gamekit import glb
        tmp = Path(tempfile.mkdtemp())
        corners = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
        sides = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]

        def write(name, faces):
            # every face brings its own four points, the way exports split hard edges
            points = [corners[i] for f in faces for i in f]
            order = [k * 4 + i for k in range(len(faces)) for i in (0, 1, 2, 0, 2, 3)]
            a, b = b"".join(struct.pack("<3f", *p) for p in points), struct.pack(f"<{len(order)}I", *order)
            doc = {"asset": {"version": "2.0"}, "buffers": [{"byteLength": len(a + b)}],
                   "bufferViews": [{"buffer": 0, "byteLength": len(a)}, {"buffer": 0, "byteOffset": len(a), "byteLength": len(b)}],
                   "accessors": [{"bufferView": 0, "componentType": 5126, "count": len(points), "type": "VEC3"},
                                 {"bufferView": 1, "componentType": 5125, "count": len(order), "type": "SCALAR"}],
                   "meshes": [{"primitives": [{"attributes": {"POSITION": 0}, "indices": 1}]}],
                   "nodes": [{"name": "group", "translation": [10, 0, 0], "children": [1]}, {"name": "cube", "mesh": 0, "scale": [2, 2, 2]}]}
            text = json.dumps(doc).encode()
            text += b" " * (-len(text) % 4)
            body = struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(a + b), b"BIN\0") + a + b
            (tmp / name).write_bytes(struct.pack("<4sII", b"glTF", 2, 12 + len(body)) + body)
            return tmp / name

        whole, broken = glb.read(write("whole.glb", sides))[0], glb.read(write("broken.glb", sides[:-1]))[0]
        self.assertEqual((whole["name"], whole["triangles"], whole["open"]), ("cube", 12, 0))
        self.assertEqual((whole["size"], whole["middle"]), ([2, 2, 2], [11, 1, 1]))
        self.assertEqual((broken["triangles"], broken["open"]), (10, 4))

        def cube(size, x):
            points = [tuple(size * k for k in c) for c in corners]
            points = [(p[0] + x, p[1] + (4 - size) / 2, p[2] + (4 - size) / 2) for p in points]
            return [tuple(points[i] for i in t) for f in sides for t in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))]

        # one inside the other, one that touches, one in the air
        model = [("body", cube(4, 0)), ("heart", cube(1, 1.5)), ("hat", cube(2, 4)), ("drop", cube(1, 9))]
        said = glb.loose([t for _, c in model for t in c], [n for n, c in model for _ in c])
        self.assertEqual([(x["parts"], x["middle"]) for x in said], [(["drop"], [9.5, 2, 2])])
        (tmp / "no.glb").write_text("this is not a model at all")
        with self.assertRaises(ValueError):
            glb.read(tmp / "no.glb")
        shutil.rmtree(tmp)

    def test_bundle_packs_pictures_by_name(self):
        import struct
        import zlib
        from gamekit import bundle, glb
        tmp = Path(tempfile.mkdtemp())

        def png(name, side=2):
            def chunk(kind, data):
                return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
            rows = b"".join(b"\0" + bytes([len(name), 0, 0, 128]) * side for _ in range(side))
            f = tmp / "in" / name
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", side, side, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))
            return f

        files = [png(f"icon_{i}.png") for i in range(5)] + [png("wide.png", 1030)]
        said = bundle.bundle(tmp / "in", tmp / "out/pics.glb", most=4)
        self.assertEqual([f["pictures"] for f in said["files"]], [4, 2])
        self.assertEqual(len(said["notes"]), 1)
        self.assertEqual({r["name"] for f in said["files"] for r in glb.read(Path(f["file"]))}, {p.stem for p in files})
        # every plane still has its own picture, byte for byte
        for f in said["files"]:
            doc, body = glb.load(Path(f["file"]))
            for node in doc["nodes"]:
                material = doc["materials"][doc["meshes"][node["mesh"]]["primitives"][0]["material"]]
                view = doc["bufferViews"][doc["images"][material["pbrMetallicRoughness"]["baseColorTexture"]["index"]]["bufferView"]]
                self.assertEqual(body[view["byteOffset"]:view["byteOffset"] + view["byteLength"]], (tmp / "in" / f"{node['name']}.png").read_bytes())
        png("more/icon_1.png")
        with self.assertRaises(ValueError):
            bundle.bundle(tmp / "in", tmp / "out/pics.glb")
        shutil.rmtree(tmp)

    def test_faults_finds_what_no_test_notices(self):
        from gamekit import faults
        tmp = Path(tempfile.mkdtemp())
        (tmp / "logic.lua").write_text('-- a < b\ntype A = { x: number }\nlocal s = "1 == 1"\nif gold >= price then return true end\n', encoding="utf-8")
        found = faults.find((tmp / "logic.lua").read_text(encoding="utf-8"))
        self.assertEqual([(f.line, f.old, f.new) for f in found], [(4, ">=", ">"), (4, "true", "false")])
        # a "test" that only looks at the first of the two
        (tmp / "t.py").write_text('import sys\nsys.exit(">=" not in open("logic.lua").read())\n', encoding="utf-8")
        said = faults.probe(tmp, [tmp / "logic.lua"], f'"{sys.executable}" t.py')
        self.assertEqual((said["tried"], said["caught"]), (2, 1))
        self.assertEqual(said["missed"][0]["change"], "true to false")
        self.assertIn(">=", (tmp / "logic.lua").read_text(encoding="utf-8"))
        with self.assertRaises(ValueError):
            faults.probe(tmp, [tmp / "logic.lua"], f'"{sys.executable}" -c "raise SystemExit(1)"')
        # a test may start through any script, only heavy files stay behind, and it says which
        (tmp / "run.sh").write_text("exit 0\n", encoding="utf-8")
        (tmp / "big.png").write_bytes(b"x")
        look = f'"{sys.executable}" -c "import os; raise SystemExit(0 if os.path.exists(\'run.sh\') else 1)"'
        self.assertEqual(faults.probe(tmp, [tmp / "logic.lua"], look)["caught"], 0)
        with self.assertRaisesRegex(ValueError, "big.png"):
            faults.probe(tmp, [tmp / "logic.lua"], f'"{sys.executable}" -c "raise SystemExit(1)"')
        shutil.rmtree(tmp)

    def test_faults_leaves_out_lines_that_write(self):
        from gamekit import faults
        text = ("local a = 1\ndata.Coins += 5\nstate.list[id], b.c = nil, nil\ntable.insert(list, x)\nData:Set(player, { \"A\" }, true)\n"
                "part.Color = if x\n\tthen y\n\telse z\nx.fn = function()\nend\nlocal t = {\n\ta = 1,\n}\nif a.b == c then\nend\nx.y = z -- gone\n")
        left = [(f.line, f.old) for f in faults.find(text) if not f.new]
        self.assertEqual(left, [(2, "data.Coins += 5"), (3, "state.list[id], b.c = nil, nil"), (4, "table.insert(list, x)"), (5, 'Data:Set(player, { "A" }, true)'), (16, "x.y = z")])
        self.assertEqual({f.line for f in faults.find(text, writes=True)}, {2, 3, 4, 5, 16})

    def test_open_bracket_like_luau_reads_it(self):
        def bad(before):
            return "V002" in [f.rule for f in lint.lint_text(f"--!strict\n{before}\n(x :: any).y = 1\n", "A.luau")]
        for before in ("local a = b", "local a = b[1]", 'print("a")', "print{1}", 'print"a"'):
            self.assertTrue(bad(before), before)
        for before in ("local a = 1", 'local a = "b"', "local a = {}", "local a = true", "end", "pcall(function()",
                       "local function a(b: number)", "function A.b(c): (number, any)", "a = 0.5", "}", "f(", "if a then"):
            self.assertFalse(bad(before), before)

    def test_endless_loop(self):
        def bad(body):
            return "V005" in [f.rule for f in lint.lint_text(f"--!strict\nwhile true do\n{body}\nend\n", "A.luau")]
        self.assertTrue(bad("\tx += 1"))
        for body in ("\ttask.wait(1)", "\tx += 1\n\tif x > 5 then\n\t\tbreak\n\tend", "\tbutton.Activated:Wait()", "\twaitForRound()",
                     "\tlocal page = pages:AdvanceToNextPageAsync()"):
            self.assertFalse(bad(body), body)

    @unittest.skipUnless((Path(__file__).resolve().parents[3] / "base").exists(), "only in the full kit folder")
    def test_sentences_on_the_front_page_are_understood(self):
        from gamekit import pick
        page = (Path(__file__).resolve().parents[3] / "README.md").read_text(encoding="utf-8")
        said = re.findall(r'<b>Say:</b> "([^"]+)"', page)
        self.assertGreater(len(said), 6)
        self.assertEqual([x for x in said if not pick.pick(x)], [])

    def test_new_rules(self):
        def rules(text, rel):
            return [f.rule for f in lint.lint_text("--!strict\n" + text, rel)]
        self.assertEqual(rules('store:SetAsync("a", 1)\n', "src/server/A.luau"), ["V011"])
        self.assertEqual(rules('pcall(function()\n\tstore:SetAsync("a", 1)\nend)\n', "src/server/A.luau"), [])
        self.assertEqual(rules('local b = Instance.new("BodyVelocity")\n', "src/A.luau"), ["V012"])
        self.assertEqual(rules("part.Touched:connect(f)\npart.Touched:Connect(f)\nself:connect2()\n", "src/A.luau"), ["V012"])
        self.assertEqual(rules('local s = game:GetService("ServerStorage")\n', "src/client/A.luau"), ["V013"])
        self.assertEqual(rules('local s = game:GetService("ServerStorage")\n-- Players.LocalPlayer\n', "src/server/A.luau"), [])
        self.assertEqual(rules("local me = Players.LocalPlayer\n", "src/server/A.luau"), ["V014"])
        self.assertEqual(rules("local me = Players.LocalPlayer\n", "src\\server\\A.luau"), ["V014"])
        # a script that waits for its own end
        self.assertEqual(rules("script.Parent.Destroying:Connect(f)\nlocal gui = script.Parent :: ScreenGui\ngui.AncestryChanged:Connect(f)\n", "src/client/A.luau"), ["V016", "V016"])
        self.assertEqual(rules("local gui = script.Parent.Window\ngui.Destroying:Connect(f)\npart.Destroying:Once(f)\nplayerGui.ChildRemoved:Connect(f)\n", "src/client/A.luau"), [])
        # a closed purchase window is no purchase
        window = "MarketplaceService.PromptGamePassPurchaseFinished:Connect(give)\n"
        self.assertEqual(rules(window, "src/server/A.luau"), ["V017"])
        self.assertEqual(rules(window.replace("GamePass", "Product"), "src/server/A.luau"), ["V017"])
        self.assertEqual(rules(window, "src/client/A.luau"), [])
        self.assertEqual(rules(window + "local ok = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, 1, 2)\n", "src/server/A.luau"), [])
        # a variable below its first use
        self.assertEqual(rules("local function show()\n\tprint(coins)\nend\nlocal coins = 0\nshow()\n", "src/A.luau"), ["V015"])
        self.assertEqual(rules("local function a()\n\tb()\nend\nlocal function b() end\na()\n", "src/A.luau"), ["V015"])
        for fine in ("local coins\nlocal function show()\n\tprint(coins)\nend\ncoins = 0\n", "local function f(coins)\n\tprint(coins)\nend\nlocal coins = 0\n",
                     "print(x.coins, { coins = 1 })\nlocal coins = 0\n", "local function f(\n\tcoins: number,\n\tb: any\n)\n\tprint(coins)\nend\nlocal coins = 0\n",
                     "type T = { make: (Coins) -> () }\nlocal t = {\n\tgo = nil :: ((Coins) -> ())?,\n}\nlocal Coins = {}\n", "print('coins') -- coins\nlocal coins = 0\n"):
            self.assertEqual(rules(fine, "src/A.luau"), [], fine)
        # an own function may be called wait, Roblox's old one not
        self.assertEqual(rules("local function wait(n: number)\n\ttask.wait(n)\nend\nwait(1)\n", "src/A.luau"), [])
        self.assertEqual(rules("wait(1)\n", "src/A.luau"), ["V004"])
        self.assertEqual(rules("local me = Players.LocalPlayer\n", "src/client/A.luau"), [])

    def test_paren_argument_is_not_a_statement(self):
        tmp = Path(tempfile.mkdtemp())
        ok = tmp / "Ok.luau"
        ok.write_text("--!strict\ntable.insert(\n\tlist,\n\t(card(1))\n)\nif x then\n\t(y :: any):z()\nend\n")
        self.assertEqual([f.rule for f in lint.lint([tmp], tmp)], [])
        shutil.rmtree(tmp)


FULL_KIT = (Path(__file__).resolve().parents[3] / "base").exists()


@unittest.skipUnless(FULL_KIT, "only in the full kit folder, not inside a game")
class Scaffold(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_names_people_really_use(self):
        for n, (name, plain) in enumerate((("Don't Chop!", "DontChop"), ("Żółty Kot", "ZoltyKot"), ("99 Nights", "99Nights"), ("猫の店", "Game"))):
            d = self.tmp / f"n{n}"
            scaffold.new_game(d, name, 34880)
            self.assertIn(f'"{plain}_PlayerData_v1"', (d / "src/shared/Config/Game.luau").read_text(encoding="utf-8"))
            self.assertEqual(json.loads((d / "default.project.json").read_text(encoding="utf-8"))["name"], plain)
            self.assertTrue((d / "README.md").read_text(encoding="utf-8").startswith(f"# {name}\n"))
        for bad in ("", "a", "<b>", "!!!", "x" * 51):
            with self.assertRaises(ValueError):
                scaffold.new_game(self.tmp / "bad", bad, 34880)

    def test_new_game_is_complete(self):
        d = self.tmp / "g"
        scaffold.new_game(d, "Sky Farm", 34880)
        for f in ("AGENTS.md", ".codex/config.toml", ".agents/skills/roblox-start-game/SKILL.md", "docs/GDD.md",
                  "docs/playbook/01-RULES.md", "tools/studio/Audit.luau", "src/client/Kit/Stage.luau", "tools/gamekit/run.py"):
            self.assertTrue((d / f).exists(), f)
        self.assertIn("Sky Farm", (d / "docs/GDD.md").read_text(encoding="utf-8"))
        self.assertIn("SkyFarm_PlayerData_v1", (d / "src/shared/Config/Game.luau").read_text(encoding="utf-8"))
        with self.assertRaises(FileExistsError):
            scaffold.new_game(d, "Sky Farm", 34880)

    def test_every_ai_gets_everything(self):
        import tomllib
        from gamekit import ai
        d = self.tmp / "g"
        scaffold.new_game(d, "Sky Farm", 34880)
        skills = {p.parent.name for p in d.glob(".agents/skills/*/SKILL.md")}
        roles = {p.stem for p in d.glob(".agents/agents/*.md")}
        self.assertEqual(skills, {p.parent.name for p in d.glob(".claude/skills/*/SKILL.md")})
        for where in (".claude/agents/*.md", ".gemini/agents/*.md", ".opencode/agents/*.md", ".github/agents/*.agent.md"):
            self.assertEqual(roles, {p.name.split(".")[0] for p in d.glob(where)}, where)
        self.assertEqual(roles, {tomllib.loads(p.read_text(encoding="utf-8"))["name"] for p in d.glob(".codex/agents/*.toml")})
        self.assertIn("@AGENTS.md", (d / "CLAUDE.md").read_text(encoding="utf-8"))
        self.assertEqual(ai.sync(d, ai.pick("all"), check=True)[0], [])
        # a changed role goes to every tool, a file of the owner stays
        role = d / ".agents/agents/qa.md"
        role.write_text(role.read_text(encoding="utf-8").replace("You test.", "You test twice."), encoding="utf-8")
        (d / ".claude/agents/modeler.md").write_text("mine")
        changed, _, notes = ai.sync(d, ai.pick("claude,codex"))
        self.assertEqual(sorted(changed), [".claude/agents/qa.md", ".codex/agents/qa.toml"])
        self.assertEqual(len(notes), 1)
        self.assertEqual((d / ".claude/agents/modeler.md").read_text(), "mine")
        with self.assertRaises(ValueError):
            ai.pick("skynet")

    def test_only_the_chosen_ai(self):
        d = self.tmp / "old"
        d.mkdir()
        (d / "CLAUDE.md").write_text("my rules")
        _, _, steps = scaffold.add_to_game(d, "claude")
        self.assertEqual((d / "CLAUDE.md").read_text(), "my rules")
        self.assertTrue(any("@AGENTS.md" in s for s in steps))
        self.assertFalse((d / ".gemini").exists())

    def test_add_never_overwrites(self):
        d = self.tmp / "old"
        (d / "docs").mkdir(parents=True)
        (d / "AGENTS.md").write_text("mine")
        (d / "docs/GDD.md").write_text("my design")
        (d / "code.luau").write_text("return 1")
        scaffold.add_to_game(d)
        self.assertEqual((d / "AGENTS.md").read_text(), "mine")
        self.assertEqual((d / "docs/GDD.md").read_text(), "my design")
        self.assertTrue((d / "docs/playbook/AGENTS-TO-MERGE.md").exists())
        self.assertTrue((d / "tools/client/Ui.luau").exists())
        self.assertFalse((d / "src").exists(), "an existing game keeps its own code layout")


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg not installed")
class Frames(unittest.TestCase):
    def test_video_to_board(self):
        tmp = Path(tempfile.mkdtemp())
        src = tmp / "clip.mp4"
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc=duration=2:size=320x180:rate=10", str(src)], check=True)
        info = frames.frames(src, tmp / "out", 6, 0, None, 3, 160)
        self.assertEqual(info["pictures"], 6)
        self.assertTrue(Path(info["file"]).exists())
        shutil.rmtree(tmp)


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg not installed")
class Audio(unittest.TestCase):
    def test_normalizes_to_target(self):
        tmp = Path(tempfile.mkdtemp())
        src = tmp / "tone.wav"
        with wave.open(str(src), "w") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(44100)
            frames = b"".join(struct.pack("<h", int(3000 * math.sin(2 * math.pi * 440 * i / 44100))) for i in range(44100))
            w.writeframes(frames)
        dst = tmp / "tone.ogg"
        info = audio.process(src, dst, target_rms=-14, ceiling=-1)
        mean, peak = audio.measure(dst)
        self.assertLess(abs(mean - (-14)), 1.5)
        self.assertLessEqual(peak, -0.5)
        self.assertGreater(info["gain_db"], 0)
        shutil.rmtree(tmp)


class Color(unittest.TestCase):
    def test_round_trip_and_ends(self):
        for c in ("#000000", "#FFFFFF", "#2F7DF6", "#FFD23F", "#7A4A2B"):
            self.assertEqual(color.to_hex(color.from_oklab(color.to_oklab(color.parse(c)))), c)
        r = color.ramp("#2F7DF6", "#FFD23F", 6, "wheel")
        self.assertEqual((r[0], r[-1], len(r)), ("#2F7DF6", "#FFD23F", 6))

    def test_wheel_keeps_the_middle_colorful(self):
        def strength(h):
            _, a, b = color.to_oklab(color.parse(h))
            return math.hypot(a, b)
        plain = color.to_hex(tuple((x + y) / 2 for x, y in zip(color.parse("#2F7DF6"), color.parse("#FFD23F"))))
        self.assertGreater(strength(color.ramp("#2F7DF6", "#FFD23F", 3, "wheel")[1]), 2 * strength(plain))

    def test_contrast_and_bad_input(self):
        self.assertAlmostEqual(color.contrast("#FFFFFF", "#000000"), 21, places=1)
        self.assertLess(color.contrast("#FFFFFF", "#FFD23F"), 3)
        with self.assertRaises(ValueError):
            color.ramp("red", "#000000", 5, "lab")
        with self.assertRaises(ValueError):
            color.ramp("#000000", "#FFFFFF", 21, "lab")


class Swirl(unittest.TestCase):
    def test_seamless_and_repeatable(self):
        import numpy as np
        from gamekit.swirl import swirl
        a = np.asarray(swirl(["#101040", "#2040C0", "#80E0FF"], 256, 3), float)
        self.assertTrue((a == np.asarray(swirl(["#101040", "#2040C0", "#80E0FF"], 256, 3), float)).all())
        inside = np.abs(np.diff(a, axis=1)).mean()
        self.assertLess(np.abs(a[:, 0] - a[:, -1]).mean(), inside * 2)
        self.assertLess(np.abs(a[0] - a[-1]).mean(), np.abs(np.diff(a, axis=0)).mean() * 2)
        with self.assertRaises(ValueError):
            swirl(["#101040"])


class Keep(unittest.TestCase):
    def test_pins(self):
        from gamekit.keep import check
        tmp = Path(tempfile.mkdtemp())
        try:
            (tmp / "docs").mkdir()
            (tmp / "src/shared/Config").mkdir(parents=True)
            (tmp / "src/shared/Config/Move.luau").write_text(
                "return {\n\t-- DashSpeed = 1\n\tDashSpeed = 60,\n\tJump = 7.5,\n\tAxe = { Price = 5 },\n\tHat = { Price = 9 },\n}\n", encoding="utf-8")
            (tmp / "docs/BRIEF.md").write_text(
                "## Keep\n`- example · pins: Move.Nope 1`\n- dash *(owner)* · pins: Move.DashSpeed 60, Move.Jump 7.50\n- cheap · pins: Move.Axe.Price 5, Move.Hat.Price 8\n"
                "- x · pins: Move.Gone 1, Move.Price 5\n## Avoid\n- y · pins: Move.Other 3\n", encoding="utf-8")
            fine, moved = check(tmp)
            self.assertEqual(fine, ["Move.DashSpeed 60", "Move.Jump 7.50", "Move.Axe.Price 5"])
            self.assertEqual(len(moved), 3, moved)
        finally:
            shutil.rmtree(tmp)


class Brain(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_copy_keeps_own_notes_and_the_empty_vault_is_clean(self):
        vault = self.tmp / "Second Brain"
        vault.mkdir()
        (vault / "Home.md").write_text("mine", encoding="utf-8")
        _, kept = brain.make(vault)
        self.assertEqual(kept, ["Home.md"])
        self.assertEqual((vault / "Home.md").read_text(encoding="utf-8"), "mine")
        self.assertTrue((vault / ".obsidian/graph.json").exists())
        fresh = self.tmp / "fresh"
        brain.make(fresh)
        self.assertEqual(brain.check(fresh), [])

    def test_check_finds_what_is_wrong(self):
        for name, text in (("A.md", "[[B|see]] [[Nowhere#x]] `[[code]]` [[#here]]"), ("B.md", "[[A]]"), ("Alone.md", ""), ("x/B.md", "")):
            (self.tmp / name).parent.mkdir(exist_ok=True)
            (self.tmp / name).write_text(text, encoding="utf-8")
        said = brain.check(self.tmp)
        self.assertEqual(len(said), 3, said)


class Pack(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.src = self.tmp / "art"
        for folder, box in (("2-monsters", (300, 300, 700, 700)), ("places", (0, 0, 1024, 1024))):
            (self.src / folder).mkdir(parents=True)
            im = Image.new("RGB", (1024, 1024), (130, 130, 130))
            im.paste((200, 60, 40), box)
            im.save(self.src / folder / "One Thing.png")

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_folder_zip_and_readme(self):
        import zipfile
        out = self.tmp / "export/pack"
        info = pack.pack(self.src, "My Game", out)
        names = zipfile.ZipFile(info["zip"]).namelist()
        self.assertEqual(sorted(names), ["pack/0-overview.png", "pack/1-monsters/one-thing.png", "pack/2-places/one-thing.png", "pack/READ-ME-FIRST.md"])
        self.assertIn("`1-monsters/one-thing.png`", (out / "READ-ME-FIRST.md").read_text(encoding="utf-8"))

    def test_never_overwrites_a_filled_readme(self):
        out = self.tmp / "pack"
        pack.pack(self.src, "My Game", out)
        (out / "READ-ME-FIRST.md").write_text("mine `1-monsters/one-thing.png`", encoding="utf-8")
        info = pack.pack(self.src, "My Game", out)
        self.assertTrue((out / "READ-ME-FIRST.md").read_text(encoding="utf-8").startswith("mine"))
        self.assertTrue(any("2-places/one-thing.png: new" in n for n in info["notes"]))

    def test_warns_about_bad_pictures(self):
        bad = self.src / "2-monsters/bad.png"
        im = Image.new("RGB", (300, 300), (12, 12, 14))
        im.save(bad)
        self.assertEqual(len(pack.look(bad)), 2, pack.look(bad))
        cut = self.src / "2-monsters/cut.png"
        im = Image.new("RGB", (1024, 1024), (130, 130, 130))
        im.paste((250, 220, 40), (300, 600, 700, 1024))
        im.save(cut)
        self.assertTrue(any("border" in n for n in pack.look(cut)))

    def test_refuses_to_write_into_the_source(self):
        with self.assertRaises(ValueError):
            pack.pack(self.src, "My Game", self.src / "out")


@unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg not installed")
class Video(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc=s=640x360:r=30:d=2", "-f", "lavfi", "-i", "sine=440:d=2",
                        "-shortest", str(self.tmp / "clip.mp4")], check=True)
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", "sine=220:d=1", str(self.tmp / "music.wav")], check=True)
        Image.new("RGB", (400, 300), (200, 40, 40)).save(self.tmp / "still.png")

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def plan(self, **more):
        import json
        p = {"size": [180, 320], "shots": [
            {"file": "clip.mp4", "start": 0.5, "length": 0.7, "x": [0.2, 0.8], "zoom": [1, 1.2], "effect": "punch", "sound_db": -6},
            {"file": "still.png", "length": 0.35, "effect": "shake"}, {"file": "clip.mp4", "length": 0.35, "effect": "flash"}],
            "captions": [{"at": 0.1, "end": 0.6, "text": "NEVER open", "key": "never"}], "music": "music.wav", "voice": "music.wav", **more}
        f = self.tmp / "cut.json"
        f.write_text(json.dumps(p), encoding="utf-8")
        return f

    def test_length_size_and_sound(self):
        out = self.tmp / "o.mp4"
        info = video.render(self.plan(), out)
        self.assertAlmostEqual(frames._duration(out), 1.4, delta=0.08)
        self.assertTrue(video._streams_audio(out))
        self.assertEqual(info["notes"], [])

    def test_stills_and_roblox_rules(self):
        info = video.render(self.plan(**{"for": "roblox"}), self.tmp / "s.mp4", stills=True)
        self.assertTrue((self.tmp / "s/board.png").exists())
        self.assertFalse((self.tmp / "s.mp4").exists())
        self.assertEqual(len([n for n in info["notes"] if "Roblox" in n]), 2, info["notes"])

    def make(self, name, rate, *more):
        subprocess.run(["ffmpeg", "-v", "error", "-f", "lavfi", "-i", f"testsrc2=s=640x360:r={rate}:d=2", *more, str(self.tmp / name)], check=True)
        return self.tmp / name

    def test_a_recording_that_is_almost_30_does_not_stutter(self):
        good = self.make("studio.mp4", 29)
        self.assertEqual(frames.clip(good)[1], [])
        # saved again with 30: one picture a second is there twice
        again = self.make("again.mp4", 29, "-vf", "fps=30")
        self.assertEqual(len(frames.still(again)["doubles"]), 1 if frames._rate(again) < 30 else 2)
        self.assertIn("doubled", frames.clip(again)[1][0])
        out = self.tmp / "o.mp4"
        info = video.render(self.plan(shots=[{"file": "studio.mp4", "length": 1.5, "zoom": [1, 1.1]}], captions=[], voice=None, bars=2.39, size=[640, 360]), out)
        self.assertEqual(frames.still(out)["doubles"], [])
        self.assertEqual(info["notes"], [])

    def test_study_measures_cuts_sounds_and_the_zone(self):
        from gamekit import study
        src = self.tmp / "game.mp4"  # three scenes of two seconds, a beep each second, a counter that jumps at second 3
        draw = ",".join(f"drawbox=x={20 + 40 * i}:y=150:w=30:h=20:color=white:t=fill:enable='gte(t,{3 + i * 0.5})'" for i in range(3))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "color=red:s=320x180:r=30:d=2", "-f", "lavfi", "-i", "color=blue:s=320x180:r=30:d=2",
                        "-f", "lavfi", "-i", "color=green:s=320x180:r=30:d=2", "-f", "lavfi", "-i", "aevalsrc='0.6*sin(6000*t)*lt(mod(t,1),0.08)*gt(t,0.5)':d=6",
                        "-filter_complex", f"[0][1][2]concat=n=3:v=1,{draw}[v]", "-map", "[v]", "-map", "3:a", "-pix_fmt", "yuv420p", str(src)], check=True)
        info, said = study.study(src, self.tmp / "out", zone=(0, 0.75, 0.6, 0.25))
        self.assertEqual([round(t) for t in info["cuts"]], [2, 4])
        self.assertEqual([round(t) for t in info["sounds"]], [1, 2, 3, 4, 5])
        self.assertTrue(Path(info["first"]).exists() and Path(info["zone"]).exists())
        self.assertIn("gameplay in one piece", said[0])
        with self.assertRaises(ValueError):
            study.study(src, self.tmp / "out", zone=(0.5, 0.5, 0.6, 0.6))

    def test_curve_finds_the_rule_behind_prices(self):
        from gamekit import study
        info, said = study.curve([10, 25, 60, 150, 375], [0, 1, 3, 7, 15])
        self.assertEqual(info["rule"], "times")
        self.assertEqual(info["waits"], [1, 2, 4, 8])
        self.assertEqual(study.curve([100, 400, 900, 1600, 2500])[0]["rule"], "power")
        self.assertEqual(study.curve([100, 150, 200, 250])[0]["rule"], "plus")
        self.assertIn("a wall", " ".join(study.curve([10, 20, 40, 800, 1600])[1]))
        for bad in ([5, 10], [0, 5, 10]):
            with self.assertRaises(ValueError):
                study.curve(bad)

    def test_clip_names_what_is_wrong(self):
        bad = self.make("bad.mp4", 30, "-vf", "loop=10:1:20,fade=out:st=1.9:d=0.05")
        said = " ".join(frames.clip(bad)[1])
        self.assertIn("stands still from 0.6", said)
        self.assertIn("black", said)

    def test_sounds_late_music_bars_and_dissolve(self):
        import array
        out = self.tmp / "o.mp4"
        plan = self.plan(size=[320, 180], voice=None, captions=[], bars=2.39, music_at=1.4, music_db=0, sounds=[{"file": "music.wav", "at": 0.6, "length": 0.2, "db": 0, "pan": 1}],
                         shots=[{"file": "clip.mp4", "length": 1}, {"file": "still.png", "length": 1, "dissolve": 0.5}])
        video.render(plan, out)
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(out), "-f", "s16le", "-ar", "8000", "-ac", "2", "-"], capture_output=True, check=True).stdout
        a = array.array("h", raw)

        def loud(t0, t1, side):
            return max(abs(v) for v in a[int(t0 * 8000) * 2 + side:int(t1 * 8000) * 2:2])
        self.assertLess(loud(0.1, 0.5, 1), 300, "nothing before the first sound")
        self.assertGreater(loud(0.62, 0.78, 1), 3000)
        self.assertLess(loud(0.62, 0.78, 0), 300, "pan 1 is only on the right")
        self.assertLess(loud(0.95, 1.3, 1), 300, "no music yet")
        self.assertGreater(loud(1.5, 1.9, 0), 3000, "now the music")
        for t, red in ((0.9, False), (1.25, None), (1.8, True)):
            shot = self.tmp / "x.png"
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(t), "-i", str(out), "-frames:v", "1", str(shot)], check=True)
            with Image.open(shot) as im:
                im = im.convert("RGB")
                self.assertLess(max(im.getpixel((160, 8))), 20, "bar")
                r, g, _ = im.getpixel((20, 90))
                if red is not None:
                    self.assertEqual(r > 180 and g < 70, red)
        for wrong in ({"bars": 1.2}, {"sounds": [{"file": "no.wav", "at": 1}]}, {"shots": [{"file": "clip.mp4", "length": 1, "dissolve": 0.2}]}):
            with self.assertRaises(ValueError):
                video.load(self.plan(**{"size": [320, 180], **wrong}))

    def test_all_faults_at_once(self):
        with self.assertRaises(ValueError) as e:
            video.load(self.plan(shots=[{"file": "nope.mp4", "length": 1}, {"file": "clip.mp4", "start": 1.5, "length": 3}]))
        self.assertIn("shot 1", str(e.exception))
        self.assertIn("shot 2", str(e.exception))


class Gui(unittest.TestCase):
    def test_presets_are_complete_and_never_overwrite(self):
        from gamekit import gui
        if not (gui.KIT / "gui-styles").is_dir():
            self.skipTest("not the kit")
        page = (gui.KIT / "gui-styles/README.md").read_text(encoding="utf-8")
        for name, info in gui.presets().items():
            self.assertIn(f"]({name}/README.md)", page)
            self.assertTrue((gui.KIT / "gui-styles" / name / f"{info['folder']}.rbxmx").exists())
            with tempfile.TemporaryDirectory() as t:
                made, kept, _ = gui.put(name, Path(t))
                self.assertIn(f"src/client/{info['folder']}/Start.client.luau", made)
                self.assertEqual(kept, [])
                again, kept, _ = gui.put(name, Path(t))
                self.assertEqual((again, len(kept)), ([], len(made)))
        with self.assertRaises(ValueError):
            gui.put("nope", Path("."))


class FrontPage(unittest.TestCase):
    """tools/readme.py, only in the kit itself: games don't get it"""

    def test_new_entries_show_up_and_a_second_run_changes_nothing(self):
        path = Path(__file__).resolve().parents[3] / "tools/readme.py"
        if not path.exists():
            self.skipTest("not the kit")
        spec = importlib.util.spec_from_file_location("readme", path)
        readme = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(readme)
        readme._last_change = lambda: "January 1, 2027"
        page = (path.parent.parent / "docs/CONTENTS.md").read_text(encoding="utf-8")
        page = "\n".join(line for line in page.split("\n") if "36-ANY-AI.md) |" not in line and not line.startswith("| `qa` |"))
        page = page.replace("| `keep` |", "| x |")
        fresh = readme.build(page)
        for text in ("changed January 1, 2027", "| [36 ", "| `qa` | ", "| `keep` | "):
            self.assertIn(text, fresh)
        self.assertEqual(readme.build(fresh), fresh)


class Checks(unittest.TestCase):
    """The part that must work without the memory of a model"""

    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())
        self.games = state.GAMES
        state.GAMES = self.tmp / "games.json"
        self.game = self.tmp / "My Game"  # with a space, like on real PCs
        scaffold.new_game(self.game, "My Game", 34872)

    def tearDown(self):
        state.GAMES = self.games
        for f in self.tmp.rglob("*"):
            if f.is_file():
                f.chmod(0o600)  # git makes files read-only, Windows doesn't delete those
        shutil.rmtree(self.tmp)

    def hook(self, what, tool="claude", **event):
        run = subprocess.run([sys.executable, str(self.game / "tools/gamekit/hook.py"), what, tool], input=json.dumps({"session_id": "s", **event}),
                             capture_output=True, text=True, timeout=30, cwd=self.tmp)
        self.assertEqual(run.returncode, 0, run.stderr)
        return json.loads(run.stdout or "{}")

    def write(self, text, name="Bad"):
        f = self.game / f"src/server/Services/{name}.luau"
        f.write_text(text, encoding="utf-8")
        later = time.time() + 2  # the clock of some disks is coarse
        os.utime(f, (later, later))
        return f

    def test_the_sign_is_a_test_and_not_a_claim(self):
        rows = on.look(self.game)
        self.assertEqual([r for r in rows if r[0] == "bad"], [])
        good, line, _ = on.sign(self.game)
        self.assertTrue(good)
        self.assertEqual(self.hook("start")["systemMessage"], line, "person and AI must see the same sign")
        (self.game / ".agents/skills/roblox-ui/SKILL.md").unlink()
        good, line, wrong = on.sign(self.game)
        self.assertFalse(good)
        self.assertIn("roblox-ui", " ".join(wrong))
        self.assertNotIn("is ON", line)

    def test_hello_comes_once(self):
        self.assertIn("neko-hello", self.hook("start")["hookSpecificOutput"]["additionalContext"])
        (self.game / ".nekokit/hello").write_text("x")
        self.assertNotIn("neko-hello", self.hook("start")["hookSpecificOutput"]["additionalContext"])

    def test_a_mistake_comes_back_at_once_and_ends_after_three_tries(self):
        self.hook("start")
        self.assertEqual(self.hook("edit"), {}, "nothing changed, nothing to say")
        self.write("--!strict\nwhile true do\n\tlocal a = 1\nend\n")
        said = self.hook("edit")
        self.assertEqual(said["decision"], "block")
        self.assertIn("Bad.luau:2", said["reason"])
        self.assertEqual(self.hook("stop")["decision"], "block")
        self.assertEqual(self.hook("stop")["decision"], "block")
        self.assertIn("a person has to look", self.hook("stop").get("systemMessage", ""))
        self.assertEqual(self.hook("stop"), {}, "no endless loop, no endless talk")

    def test_state_and_review_are_asked_for_once(self):
        for f in self.game.rglob("*"):  # a game from yesterday, not one made in this very second
            if f.is_file() and ".git" not in f.parts:
                os.utime(f, (time.time() - 86400,) * 2)
        self.hook("start")
        self.write("--!strict\nlocal store = DataStoreService\nreturn store\n", "Saver")
        self.assertIn("migration", self.hook("edit")["hookSpecificOutput"]["additionalContext"])
        said = self.hook("stop")["reason"]
        self.assertIn("STATE.md", said)
        self.assertIn("reviewer", said)
        self.assertEqual(self.hook("stop"), {})

    def test_light_and_off(self):
        self.hook("start")
        self.write("--!strict\nlocal store = DataStoreService\nreturn store\n", "Saver")
        know = state.load(self.game)
        know["checks"] = "light"
        state.save(self.game, know)
        self.assertEqual(self.hook("stop"), {}, "light never asks for more work")
        know["checks"] = "off"
        state.save(self.game, know)
        self.assertEqual(self.hook("start"), {})

    def test_every_tool_gets_its_own_form(self):
        self.write("--!strict\nloadstring(x)()\n")
        self.assertIn("additional_context", self.hook("start", "cursor"))
        self.assertIn("injectSteps", self.hook("start", "antigravity"))
        self.write("--!strict\nloadstring(x)()\n")
        self.assertIn("followup_message", self.hook("stop", "cursor", session_id="c") or self.fresh("cursor"))
        self.assertEqual(self.fresh("gemini")["decision"], "deny")
        self.assertEqual(self.fresh("antigravity")["decision"], "continue")

    def fresh(self, tool):
        self.hook("start", tool, session_id=tool)
        self.write("--!strict\nloadstring(x)()\n")
        return self.hook("stop", tool, session_id=tool)

    def test_a_message_gets_its_skill_once(self):
        self.hook("start")
        self.assertEqual(self.hook("ask", prompt="the shop gui overlaps on my phone"), {}, "first the hello")
        (self.game / ".nekokit/hello").write_text("")
        said = self.hook("ask", prompt="the shop gui overlaps on my phone")["hookSpecificOutput"]
        self.assertEqual(said["hookEventName"], "UserPromptSubmit")
        self.assertIn("skills/roblox-ui/SKILL.md", said["additionalContext"])
        self.assertEqual(self.hook("ask", prompt="the shop gui overlaps again"), {})
        self.hook("start", source="compact")
        self.assertTrue(self.hook("ask", prompt="the shop gui overlaps again"))
        self.assertEqual(self.hook("ask", "gemini", session_id="g", prompt="its so laggy")["hookSpecificOutput"]["hookEventName"], "BeforeAgent")
        self.assertIn("injectSteps", self.hook("ask", "antigravity", session_id="a", lastUserInput="its so laggy"))
        self.assertNotIn("laggy", (self.game / ".nekokit/session.json").read_text(), "their words are not kept")

    def test_own_settings_stay(self):
        path = self.game / ".claude/settings.json"
        path.write_text(json.dumps({"model": "mine", "hooks": {"Stop": [{"hooks": [{"type": "command", "command": "bell"}]}]}}))
        ai.sync(self.game, ["claude"])
        ai.sync(self.game, ["claude"])
        now = json.loads(path.read_text())
        self.assertEqual(now["model"], "mine")
        self.assertEqual(len(now["hooks"]["Stop"]), 2)
        self.assertIn("bell", json.dumps(now))
        path.write_text("{ // a comment\n}")
        _, _, notes = ai.sync(self.game, ["claude"])
        self.assertEqual(path.read_text(), "{ // a comment\n}")
        self.assertTrue(notes)

    def test_old_mistakes_and_keys(self):
        f = self.write("--!strict\nloadstring(x)()\n")
        git = lambda *a: subprocess.run(["git", "-c", "user.name=a", "-c", "user.email=a@b.c", *a], cwd=self.game, check=False, capture_output=True, text=True)  # noqa: E731
        git("add", "-A")
        done = git("commit", "-qm", "a")
        self.assertNotEqual(done.returncode, 0, "git must refuse it")
        self.assertIn("dynamic code", done.stdout + done.stderr)
        git("commit", "-qnm", "a")
        f.write_text(f.read_text() + "local b = 2\nreturn b\n")
        self.assertEqual(check.errors(self.game, [f]), [], "a mistake from before is not today's fault")
        note = self.game / "docs/note.md"
        note.write_text("key ghp_" + "a" * 36)
        self.assertTrue(check.errors(self.game, [note]))

    def test_update_keeps_what_is_yours(self):
        mine = self.game / "docs/playbook/08-UI.md"
        mine.write_text("mine")
        gone = self.game / "docs/playbook/22-WEBSITE.md"
        gone.unlink()
        old = self.game / "docs/playbook/09-WORLD-AND-LOADING.md"
        old.write_text("an older kit")
        know = state.load(self.game)
        know["files"]["docs/playbook/09-WORLD-AND-LOADING.md"] = state.digest(b"an older kit")
        state.save(self.game, know)
        _, renewed, kept, _ = scaffold.update_game(self.game)
        self.assertEqual(kept, ["docs/playbook/08-UI.md"])
        self.assertEqual(renewed, ["docs/playbook/09-WORLD-AND-LOADING.md"])
        self.assertEqual(mine.read_text(), "mine")
        self.assertFalse(gone.exists(), "what you deleted stays deleted")
        self.assertTrue((self.game / ".nekokit/new/docs/playbook/08-UI.md").is_file())

    def test_backup_can_be_opened(self):
        path, count = state.backup(self.game)
        with zipfile.ZipFile(path) as z:
            self.assertEqual(len(z.namelist()), count)
            self.assertIn("AGENTS.md", z.namelist())
        with self.assertRaises(ValueError):
            state.backup(self.game, self.game / "inside")


@unittest.skipUnless(FULL_KIT, "only in the full kit folder, not inside a game")
class Map(unittest.TestCase):
    def test_map_is_fresh(self):
        from gamekit import gui
        got = subprocess.run([sys.executable, str(gui.KIT / "tools/kitmap.py"), "--check"], capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(got.returncode, 0, got.stdout + got.stderr)

    def test_doctor_sees_a_sleeping_tool(self):
        from unittest import mock
        from gamekit import doctor
        said = subprocess.CompletedProcess([], 1, "", "ERROR Failed to find tool 'stylua' in any project manifest file")
        with mock.patch.object(doctor.shutil, "which", return_value="x"), mock.patch.object(doctor.subprocess, "run", return_value=said):
            row = next(r for r in doctor.check() if r["tool"] == "stylua")
        self.assertFalse(row["ok"])
        self.assertIn("rokit install", row["fix"])

    def test_one_version(self):
        from gamekit import __version__, gui
        newest = next(line for line in (gui.KIT / "CHANGELOG.md").read_text(encoding="utf-8").splitlines() if line.startswith("## "))
        self.assertEqual(newest.split()[1], __version__, "tools/gamekit/gamekit/__init__.py and CHANGELOG.md")

    def test_example_economy(self):
        from gamekit import economy, gui
        self.assertTrue(economy.play(economy.read(gui.KIT / "tools/gamekit/example-economy.json")))


class Pick(unittest.TestCase):
    """Nobody has to type the name of a skill"""

    def test_every_skill_is_found_by_normal_words(self):
        for name, words in pick.SAY.items():
            self.assertEqual(pick.pick(words)[:1], [name], words)

    @unittest.skipUnless(FULL_KIT, "only in the full kit folder, not inside a game")
    def test_every_skill_has_words_and_a_row(self):
        from gamekit import gui
        have = {p.parent.name for p in (gui.KIT / "agent/.agents/skills").glob("*/SKILL.md")}
        self.assertEqual(have, set(pick.WORDS))
        self.assertEqual(have, set(pick.SAY))
        rules = (gui.KIT / "agent/AGENTS.md").read_text(encoding="utf-8")
        self.assertEqual([s for s in have if s not in rules], [])

    def test_small_talk_is_left_alone(self):
        for words in ("ok", "yes do it", "thanks!", "no, the red one", "continue", "do the second option", "report what you did", "how old are you", "/roblox-ui shop"):
            self.assertEqual(pick.pick(words), [], words)

    def test_typing_mistakes_and_polish(self):
        self.assertIn("roblox-thumbnail-pack", pick.pick("make thumbnials for me"))
        self.assertIn("roblox-bug-hunt", pick.pick("nie działa zapis gry"))
        self.assertIn("roblox-start-game", pick.pick("chcę zrobić grę o rybach"))


class Studio(unittest.TestCase):
    def test_every_system_and_set_exists(self):
        have = systems.every()
        self.assertTrue(all(have.values()))
        for name, parts in systems.SETS.items():
            self.assertLessEqual(set(parts), set(have), name)

    def test_put_never_overwrites(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            made, _, steps = systems.put("tycoon,quests", tmp)
            self.assertIn("src/shared/Systems/Quests.luau", made)
            again, kept, _ = systems.put("Quests", tmp)
            self.assertEqual((again, kept), ([], ["src/shared/Systems/Quests.luau"]))
            with self.assertRaises(ValueError):
                systems.put("nonsense", tmp)
        finally:
            shutil.rmtree(tmp)

    def test_economy_by_hand(self):
        plan = {"income": 10, "active": 0.5, "minutes": 100, "wall": 12,
                "items": [{"name": "A", "price": 20, "income": 10}, {"name": "B", "price": 200, "needs": "A"}]}
        got = economy.play(plan)
        # 20 money at 5 a minute = 4 minutes, then 200 at 10 a minute = 20 more
        self.assertEqual([(s["name"], s["minute"]) for s in got["steps"]], [("A", 4.0), ("B", 24.0)])
        self.assertTrue(any("wall" in h for h in economy.judge(plan, got)))

    def test_economy_with_gifts_boosts_and_nothing_to_buy(self):
        plan = {"income": 10, "active": 1, "minutes": 40, "items": [{"name": "A", "price": 100}, {"name": "B", "price": 10, "from": 20}],
                "extra": [{"name": "Gift", "money": 30, "at": 2}, {"name": "Happy hour", "multiply": 3, "every": 4, "lasts": 1}]}
        got = economy.play(plan)
        # 20 at minute 2, 30 as a gift, 70 at minute 4, then 30 a minute: 100 at minute 5. B opens at 20
        self.assertEqual([(s["name"], s["minute"]) for s in got["steps"]], [("A", 5.0), ("B", 20.0)])
        # 15 minutes until B opens, 20 after it, of 40
        self.assertEqual(got["nothing"], 0.875)
        # normal play 400, gift 30, nine boosts of 20 more each (the tenth starts at the end)
        self.assertEqual(got["extra"], round(210 / 610, 3))
        self.assertEqual(got["money"], 500)
        self.assertTrue(any("nothing left to buy" in h for h in economy.judge(plan, got)))
        self.assertEqual(economy.play({**plan, "extra": []})["steps"][0]["minute"], 10.0)

    def test_economy_sees_the_wall_at_the_end_and_draws(self):
        plan = {"income": 10, "active": 1, "minutes": 60, "wall": 12,
                "items": [{"name": "A", "price": 10, "growth": 1.5, "times": 20}, {"name": "B", "price": 5000}, {"name": "C", "price": 6000}]}
        got = economy.play(plan)
        self.assertEqual(economy.walls(plan, got)[-1], (1.0, 60, "A", ""))
        self.assertTrue(any("until the end" in h for h in economy.judge(plan, got)))
        # everything once, then the levels
        plan["items"][1]["price"], plan["items"][2]["price"] = 20, 30
        self.assertEqual([s["name"] for s in economy.play(plan, "order")["steps"]][:4], ["A", "B", "C", "A"])
        tmp = Path(tempfile.mkdtemp())
        try:
            economy.picture(plan, [economy.play(plan, w) for w in economy.WAYS], tmp / "new" / "p.png")
            with Image.open(tmp / "new" / "p.png") as img:
                self.assertEqual(img.size, (1800, 950))
        finally:
            shutil.rmtree(tmp)

    def test_better_example_has_no_walls(self):
        plan = economy.read(Path(__file__).resolve().parents[1] / "example-economy-better.json")
        for way in economy.WAYS:
            self.assertEqual(economy.judge(plan, economy.play(plan, way)), [], way)

    def test_reading_only_the_first_lines_is_fine(self):
        run = subprocess.Popen([sys.executable, str(Path(__file__).resolve().parents[1] / "run.py"), "system"], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        run.stdout.close()
        self.assertNotIn(b"Traceback", run.stderr.read())
        run.stderr.close()
        run.wait()

    def _xml(self, where: Path, body: str) -> Path:
        where.write_text(f'<roblox version="4">{body}</roblox>', encoding="utf-8")
        return where

    @staticmethod
    def _item(cls: str, name: str, inside: str = "", source: str = "", more: str = "") -> str:
        code = f'<ProtectedString name="Source"><![CDATA[{source}]]></ProtectedString>' if source else ""
        return f'<Item class="{cls}"><Properties><string name="Name">{name}</string>{code}{more}</Properties>{inside}</Item>'

    def test_patch_does_all_or_nothing(self):
        tmp = Path(tempfile.mkdtemp())
        game = tmp / "game"
        (game / "Server").mkdir(parents=True)
        main, config = game / "Server/Main.server.luau", game / "Config.luau"
        main.write_bytes(b"local a = 1\r\nlocal data = 10\r\nif a then\r\n\tgive()\r\nend\r\ngive2()\r\nx()\r\nx()\r\n")
        config.write_bytes("return { Name = \"Żółty\" }\n".encode())
        (game / "SCRIPTS.txt").write_text("file\tchecksum\tlines\tplace\nServer/Main.server.luau\tx\t1\tServerScriptService.Main\n", encoding="utf-8")

        def one(file: str, old: str, new: str, times: str = "") -> str:
            return f"{file}\n<<<<<<< SEARCH{times}\n{old}{chr(10) if old else ''}=======\n{new}{chr(10) if new else ''}>>>>>>> REPLACE\n"

        def plan(*parts: str) -> dict:
            return patch.plan(game, patch.read("# My update\n\n" + "\n".join(parts)))

        good = [one("### `Server/Main.server.luau`", "local a = 1", "local a = 2"), one("", "\tgive()", "\tgive()\n\tthank()"), one("ServerScriptService.Main", "x()", "y()", " x2"),
                one("Server/Main.server.luau", "give2()", ""), one("New/Extra.luau", "", "return {}")]
        try:
            before = main.read_bytes()
            got = plan(*good, one("Config.luau", "return { Name = \"Green\" }", "x"))
            self.assertEqual((len(got["done"]), len(got["wrong"])), (5, 1))
            self.assertEqual(main.read_bytes(), before, "planning writes nothing")
            self.assertIn("different", plan(one("Server/Main.server.luau", "if a then\n\ttake()", "x"))["wrong"][0]["why"])
            self.assertIn("only spaces", plan(one("Server/Main.server.luau", "  give()", "x"))["wrong"][0]["why"])
            self.assertIn("found 2 times", plan(one("Server/Main.server.luau", "x()", "y()"))["wrong"][0]["why"])
            self.assertEqual(len(plan(one("Server/Main.server.luau", "a = 1", "a = 3"))["wrong"]), 1, "whole lines only")
            # 'end' stands there anyway: that doesn't mean the change is in already
            self.assertEqual(len(plan(one("Server/Main.server.luau", "\tgive()\nend", "end"))["done"]), 1)
            got = plan(*good)
            self.assertFalse(got["wrong"])
            patch.write(game, got["files"], tmp / "copy")
            self.assertEqual(main.read_bytes(), before)
            patch.write(game, got["files"])
            self.assertEqual(main.read_bytes(), b"local a = 2\r\nlocal data = 10\r\nif a then\r\n\tgive()\r\n\tthank()\r\nend\r\ny()\r\ny()\r\n")
            self.assertEqual((tmp / "copy/Server/Main.server.luau").read_bytes(), main.read_bytes())
            self.assertEqual((game / patch.UNDO / "Server/Main.server.luau").read_bytes(), before)
            self.assertEqual((game / "New/Extra.luau").read_text(encoding="utf-8"), "return {}\n")
            # a second time: what is in stays, and what was only taken out can't be proven
            again = plan(*good[:3], good[4])
            self.assertEqual((len(again["already"]), len(again["done"]), again["files"]), (4, 0, {}))
            self.assertEqual(len(plan(good[3])["wrong"]), 1)
            for bad in ("nothing", "a.luau\n<<<<<<< SEARCH\nx\n=======\ny", "a.luau\n<<<<<<< SEARCH\nx\n>>>>>>> REPLACE", "<<<<<<< SEARCH\nx\n=======\ny\n>>>>>>> REPLACE"):
                with self.assertRaises(ValueError):
                    patch.read(bad)
            with self.assertRaises(ValueError):
                plan(one("../outside.luau", "", "x"))
        finally:
            shutil.rmtree(tmp)

    def test_place_reads_what_studio_packs(self):
        self.assertEqual(unpack.lz4(b"\x35abc\x03\x00\x10!", 13), b"abcabcabcabc!")
        with self.assertRaises(ValueError):
            unpack.lz4(b"\x35abc\x09\x00\x10!", 13)
        # 260 names, packed by the real Zstandard tool
        packed = base64.b64decode(ZSTD)
        names = unpack.slow_zstd(packed, 3300)
        self.assertEqual(len(names), 3300)
        self.assertEqual(hashlib.sha256(names).hexdigest()[:16], "20d2d6904c1c4ff2")
        for bad in (packed[:300], packed[:200] + b"\0\0\0" + packed[203:]):
            with self.assertRaises((ValueError, IndexError)):
                if unpack.slow_zstd(bad, 3300) != names:
                    raise ValueError("other data")

        def rows(numbers: list[int]) -> bytes:
            steps = [b - a for a, b in zip([0, *numbers], numbers)]
            four = [(s << 1 ^ s >> 31) & 0xFFFFFFFF for s in steps]
            return b"".join(bytes(v >> shift & 255 for v in four) for shift in (24, 16, 8, 0))

        def text(s: str) -> bytes:
            return struct.pack("<I", len(s.encode())) + s.encode()

        def chunk(name: bytes, body: bytes, how: str = "") -> bytes:
            size = len(body)
            if how == "lz4":  # only letters, no repeats
                left, head = size - 15, bytearray([0xF0])
                while left >= 255:
                    head.append(255)
                    left -= 255
                body = bytes(head) + bytes([left]) + body
            return name + struct.pack("<III", len(body) if how else 0, 3300 if how == "zstd" else size, 0) + body

        code = "print('Żółty kot')\r\nreturn 1"
        data = (b"<roblox!\x89\xff\r\n\x1a\n" + struct.pack("<Hiiq", 0, 2, 262, 0)
                + chunk(b"INST", struct.pack("<I", 0) + text("Part") + b"\0" + struct.pack("<I", 260) + rows(list(range(10, 270))))
                + chunk(b"INST", struct.pack("<I", 1) + text("Workspace") + b"\1" + struct.pack("<I", 1) + rows([3]) + b"\1")
                + chunk(b"INST", struct.pack("<I", 2) + text("ModuleScript") + b"\0" + struct.pack("<I", 1) + rows([-7]))
                + chunk(b"PROP", packed, "zstd")
                + chunk(b"PROP", struct.pack("<I", 0) + text("SomethingNew") + b"\x63" + b"??")
                + chunk(b"PROP", struct.pack("<I", 1) + text("Name") + b"\1" + text("Workspace"))
                + chunk(b"PROP", struct.pack("<I", 2) + text("Name") + b"\1" + text("Menu\x1b[2J"), "lz4")
                + chunk(b"PROP", struct.pack("<I", 2) + text("Source") + b"\1" + text(code), "lz4")
                + chunk(b"PRNT", b"\0" + struct.pack("<I", 262) + rows([*range(10, 270), 3, -7]) + rows([3] * 260 + [-1, 12]))
                + chunk(b"END\0", b"</roblox>"))
        tmp = Path(tempfile.mkdtemp())
        try:
            file = tmp / "a.rbxl"
            file.write_bytes(data)
            top = place.read(file)
            self.assertEqual(place.overview(top)["parts"], 260)
            menu, = place.scripts(top)
            self.assertEqual(menu.source, code.replace("\r", ""))
            self.assertEqual(menu.path(), f"Workspace.{top.inside[0].inside[2].name}.Menu?[2J")
            for cut in (len(data) - 40, 400, 20):
                file.write_bytes(data[:cut])
                with self.assertRaises(ValueError):
                    place.read(file)
        finally:
            shutil.rmtree(tmp)

    def test_place_finds_hidden_code_and_scripts_that_never_start(self):
        i = self._item
        bad = [
            "require(4623941230)", "require( 0x1139a2fe )", "local a = require(tonumber('12'))", "getfenv()['x']()", "loadstring(x)()",
            "game:GetService('InsertService'):LoadAsset(1)", "local s = '" + "\\104" * 14 + "'", "print('hi')" + " " * 200 + "evil()",
            "local function a() local b = 1 return b end " * 60,
        ]
        fine = [
            "require(script.Parent.Config)", "-- require(4623941230) was here", "--[[\nloadstring(x)()\n]]\nprint(1)", "local map = '" + "0123456789" * 900 + "'",
            "local require2 = 5", "local words = 'local function return then'",
        ]
        tmp = Path(tempfile.mkdtemp())
        try:
            body = "".join(i("ModuleScript", f"Bad{n}", source=s) for n, s in enumerate(bad)) + "".join(i("ModuleScript", f"Fine{n}", source=s) for n, s in enumerate(fine))
            found = place.hidden(place.scripts(place.read(self._xml(tmp / "a.rbxmx", i("Folder", "All", body)))))
            self.assertEqual({f["path"] for f in found}, {f"All.Bad{n}" for n in range(len(bad))})
            client = '<token name="RunContext">2</token>'
            top = place.read(self._xml(tmp / "b.rbxlx", i("Workspace", "Workspace", i("LocalScript", "No", source="a()") + i("LocalScript", "Off", source="a()", more='<bool name="Disabled">true</bool>')
                             + i("Tool", "Axe", i("LocalScript", "Swing", source="a()")) + i("Script", "Yes", source="a()") + i("Script", "Mine", source="a()", more=client))
                             + i("StarterGui", "StarterGui", i("ScreenGui", "Shop", i("Script", "Never", source="a()") + i("LocalScript", "Open", source="a()")))))
            self.assertEqual([f["path"] for f in place.idle(place.scripts(top))], ["Workspace.No", "StarterGui.Shop.Never"])
            self.assertIn("Workspace/Mine.client.luau", place.files(top))
        finally:
            shutil.rmtree(tmp)

    def test_place_says_what_got_lost_since_an_older_save(self):
        i = self._item
        long = "\n".join(f"print({n})" for n in range(100))
        tree = i("Model", "Tree", i("Part", "Trunk") + i("Part", "Crown"))
        old = self._item("Workspace", "Workspace", i("Folder", "Map", i("Model", "Shop", i("Part", "Wall") * 9) + tree * 5)) \
            + i("ServerScriptService", "ServerScriptService", i("Script", "Main", source=long) + i("Script", "Money", source="a()\nb()") + i("Script", "Old", source="old()"))
        new = i("Workspace", "Workspace", i("Folder", "Map", tree * 3 + i("Part", "Sign"))) \
            + i("ServerScriptService", "ServerScriptService", i("Script", "Main", source=long[:300]) + i("Folder", "Shop", i("Script", "Money", source="a()\nb()")))
        tmp = Path(tempfile.mkdtemp())
        try:
            before, after = place.read(self._xml(tmp / "old.rbxlx", old)), place.read(self._xml(tmp / "new.rbxlx", new))
            r = place.compare(before, after)
            self.assertEqual(r["gone"][0], {"path": "Workspace.Map.Shop", "before": 1, "after": 0, "things": 10})
            self.assertIn({"path": "Workspace.Map.Tree", "before": 5, "after": 3, "things": 6}, r["gone"])
            self.assertEqual([s["path"] for s in r["scripts_gone"]], ["ServerScriptService.Old"])
            self.assertEqual(r["scripts_moved"], [{"path": "ServerScriptService.Money", "to": "ServerScriptService.Shop.Money"}])
            self.assertTrue(r["changed"][0]["cut"])
            same = place.compare(before, before)
            self.assertFalse(any(same.values()))
            # the files on the disk follow the newest save, but never over somebody's work
            out = tmp / "scripts"
            self.assertEqual(place.write(before, out), {"files": 3, "gone": 0})
            self.assertEqual(place.write(after, out), {"files": 2, "gone": 2})
            self.assertFalse((out / "ServerScriptService/Old.server.luau").exists())
            (out / "ServerScriptService/Main.server.luau").write_text("mine", encoding="utf-8")
            with self.assertRaises(ValueError):
                place.write(before, out)
            with self.assertRaises(ValueError):
                place.write(before, tmp)
            evil = place.read(self._xml(tmp / "evil.rbxlx", i("Folder", "..", i("ModuleScript", "../../out", source="x") + i("ModuleScript", "con", source="x") + i("ModuleScript", "CON", source="y"))))
            self.assertEqual(len(place.files(evil)), 3)
            place.write(evil, tmp / "evil")
            self.assertEqual({p.resolve().parent.parent for p in (tmp / "evil").rglob("*.luau")}, {(tmp / "evil").resolve()})
        finally:
            shutil.rmtree(tmp)

    def test_studio_panel_is_put_together(self):
        import xml.etree.ElementTree as ET
        tmp = Path(tempfile.mkdtemp())
        try:
            kit = Path(__file__).resolve().parents[3]
            root = ET.parse(plugin.put(kit, tmp)).getroot()
            top = root.find("Item")
            self.assertEqual(top.get("class"), "Script")
            names = {i.find("Properties/string").text for i in top.iter("Item")}
            self.assertLessEqual({"NekoKit", "WorldCheck", "Audit", "UiCheck", "Presets", "Hex", "Palettes", "Lighting"}, names)
            # every module it asks for is inside
            for want in re.findall(r"require\(script\.(\w+)\)", (kit / "tools/plugin/Panel.server.luau").read_text(encoding="utf-8")):
                self.assertIn(want, names)
            self.assertTrue(plugin.remove(tmp))
            self.assertFalse(plugin.remove(tmp))
        finally:
            shutil.rmtree(tmp)

    def test_page_shows_the_game(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            (tmp / "docs").mkdir()
            (tmp / "src").mkdir()
            (tmp / "docs/STATE.md").write_text("# State of Cat Cafe\n\n## Works (seen running)\n- Shop with **four** cards <b>\n\n## Broken or half done\n\n## Next\n1. Second room\n\n## Not tested yet\nphones\n", encoding="utf-8")
            (tmp / "docs/PRODUCTS.md").write_text("# P\n\n| Name | Robux |\n|---|---|\n| 2x coins | 99 |\n\n| Badge |\n|---|\n| x |\n", encoding="utf-8")
            (tmp / "docs/prices.json").write_text((Path(__file__).resolve().parents[1] / "example-economy.json").read_text(encoding="utf-8"), encoding="utf-8")
            (tmp / "src/A.luau").write_text("--!strict\nwhile true do\n\tprint(1)\nend\n", encoding="utf-8")
            file = page.write(tmp)
            text = file.read_text(encoding="utf-8")
            for want in ("<h1>Cat Cafe</h1>", "<b>four</b> cards &lt;b&gt;", "<li>Second room</li>", "<td>2x coins</td>", "data:image/png;base64,", "src/A.luau:2"):
                self.assertIn(want, text)
            self.assertNotIn("<td>x</td>", text)
            self.assertNotIn("http", text)
            self.assertEqual((file.parent / ".gitignore").read_text(), "*\n")
            # an empty form is no news
            self.assertEqual(page.part("## Next\n1.\n<date>\n| a | b |\n", "Next"), [])
        finally:
            shutil.rmtree(tmp)

    def test_errors_in_plain_words(self):
        # what Luau really says, word for word
        for text in ("attempt to index nil with 'y'", "attempt to call a nil value", "attempt to call missing method 'foo' of table",
                     "attempt to perform arithmetic (add) on number and nil", "attempt to compare number < string", "attempt to concatenate string with nil",
                     "attempt to get length of a nil value", "missing argument #1", "attempt to modify a readonly table", "attempt to iterate over a nil value",
                     "table index is NaN", "invalid argument #1 to 'insert' (table expected, got nil)", "stack overflow", "invalid value (table) at index 1 in table for 'concat'"):
            got = errors.explain(text)
            self.assertIsNotNone(got, text)
            self.assertNotIn("{0", got["means"] + got["do"], text)
        for look, means, do, guide in errors.KNOWN:
            self.assertTrue(list((Path(__file__).resolve().parents[3] / "docs/playbook").glob(guide + "-*.md")), guide)

    def test_errors_counts_and_finds_the_line(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            (tmp / "src/server").mkdir(parents=True)
            (tmp / "src/server/Shop.luau").write_text("local a = nil\nprint(a.Name)\n")
            log = "\n".join([
                "  17:04:12.101  hello  -  Server - Shop:1",
                "  17:04:12.310  ServerScriptService.Server.Shop:2: attempt to index nil with 'Name'  -  Server - Shop:2",
                "  17:04:12.310  Stack Begin  -  Studio", "  17:04:12.310  Script 'ServerScriptService.Server.Shop', Line 2  -  Studio - Shop:2", "  17:04:12.310  Stack End  -  Studio",
                "  17:04:13.1  Infinite yield possible on 'Players.A.PlayerGui:WaitForChild(\"Shop\")'  -  Studio",
                "  17:04:13.2  Infinite yield possible on 'Players.B.PlayerGui:WaitForChild(\"Shop\")'  -  Studio",
                "  17:04:14.0  ServerScriptService.Server.Shop:1: strange  -  Server - Shop:1"])
            found, other = errors.read(log)
            self.assertEqual([(p["times"], p["known"]) for p in found], [(1, True), (2, True), (1, False)])
            self.assertEqual(other, 1)
            self.assertEqual(errors.source(found[0]["at"], found[0]["line"], tmp), ("src/server/Shop.luau", "print(a.Name)"))
            # no place in the message itself: the first line of the stack says it
            bare = "17:00:01.0  Leaf is not a valid member of Folder  -  Server\n17:00:01.0  Stack Begin  -  Studio\n17:00:01.0  Script 'Workspace.Tree', Line 7  -  Studio - Tree:7\n"
            self.assertEqual([(p["at"], p["line"]) for p in errors.read(bare)[0]], [("Workspace.Tree", 7)])
            self.assertEqual(errors.read("all is well\n"), ([], 1))
        finally:
            shutil.rmtree(tmp)

    def test_economy_refuses_nonsense(self):
        tmp = Path(tempfile.mkdtemp())
        try:
            for bad in ({"income": 0, "items": [{"name": "A", "price": 1}]}, {"income": 1, "items": []}, {"income": 1, "items": [{"name": "A", "price": 1, "needs": "C"}]},
                        {"income": 1, "items": [{"name": "A", "price": 1}], "extra": [{"name": "Boost", "multiply": 2, "every": 5}]},
                        {"income": 1, "items": [{"name": "A", "price": 1}], "extra": [{"name": "Gift", "money": 2}]}):
                (tmp / "p.json").write_text(json.dumps(bad))
                with self.assertRaises(ValueError):
                    economy.read(tmp / "p.json")
        finally:
            shutil.rmtree(tmp)

    def test_find(self):
        self.assertIn("security", find.search("exploit remote")[0]["path"].lower())
        self.assertEqual(find.search("qqqqzzzz"), [])


if __name__ == "__main__":
    unittest.main()
