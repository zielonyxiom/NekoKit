"""Run: python -m unittest discover -s tools/gamekit/tests   (needs Pillow, numpy; ffmpeg for the audio test)."""
from __future__ import annotations

import math
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import wave
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from gamekit import audio, frames, images, lint, pixelfix, scaffold  # noqa: E402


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


class Lint(unittest.TestCase):
    def test_rules(self):
        tmp = Path(tempfile.mkdtemp())
        bad = tmp / "server" / "Bad.luau"
        bad.parent.mkdir()
        bad.write_text(
            'local x = 1\n(function() end)()\nlocal r = Instance.new("RemoteEvent")\nwait(1)\n'
            "while true do\n  x += 1\nend\nr:FireAllClients()\n-- TODO later\n"
            'local s = "(not code) wait("\n'
        )
        rules = sorted({f.rule for f in lint.lint([tmp], tmp)})
        self.assertEqual(rules, ["V001", "V002", "V003", "V004", "V005", "V006", "V008"])
        shutil.rmtree(tmp)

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


if __name__ == "__main__":
    unittest.main()
