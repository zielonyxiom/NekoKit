# ~ prepkit ~
#   /\_/\ ________
#  ( o.o )        \_/     @Zielonyziomek
#   \_=_/  ______  \      Roblox Prepkit
#     |_|_|     |_|_|     github.com/zielonyxiom/roblox-prepkit
# ~ ~ ~
"""Audio prep with FFmpeg: loudness-normalize and convert for Roblox (.ogg / .mp3).

Two passes: measure (volumedetect: mean ≈ RMS dBFS, max = peak), then apply one gain so RMS hits the
target without the peak going above the ceiling. One gain, no compression: the sound keeps its dynamics.
"""
from __future__ import annotations

import re
import shutil
import subprocess
from pathlib import Path


def ffmpeg() -> str:
    exe = shutil.which("ffmpeg")
    if not exe:
        raise RuntimeError("ffmpeg not found on PATH (winget install Gyan.FFmpeg)")
    return exe


def measure(src: Path) -> tuple[float, float]:
    """Returns (mean_dbfs, peak_dbfs)."""
    proc = subprocess.run(
        [ffmpeg(), "-hide_banner", "-nostats", "-i", str(src), "-af", "volumedetect", "-f", "null", "-"],
        capture_output=True, text=True,
    )
    mean = re.search(r"mean_volume:\s*(-?[\d.]+) dB", proc.stderr)
    peak = re.search(r"max_volume:\s*(-?[\d.]+) dB", proc.stderr)
    if not mean or not peak:
        raise RuntimeError(f"could not measure {src.name}: {proc.stderr.strip().splitlines()[-1:]}")
    return float(mean.group(1)), float(peak.group(1))


def gain_for(mean: float, peak: float, target_rms: float, ceiling: float) -> float:
    gain = target_rms - mean
    if peak + gain > ceiling:
        gain = ceiling - peak
    return round(gain, 2)


CODECS = {".ogg": ["-c:a", "libvorbis", "-q:a", "6"], ".mp3": ["-c:a", "libmp3lame", "-q:a", "2"],
          ".wav": ["-c:a", "pcm_s16le"], ".flac": ["-c:a", "flac"]}


def process(src: Path, dst: Path, target_rms: float = -14.0, ceiling: float = -1.0,
            mono: bool = False, rate: int | None = None, trim_silence: bool = False) -> dict:
    mean, peak = measure(src)
    gain = gain_for(mean, peak, target_rms, ceiling)
    filters = []
    if trim_silence:
        filters.append("silenceremove=start_periods=1:start_threshold=-60dB:stop_periods=1:stop_threshold=-60dB")
    filters.append(f"volume={gain}dB")
    cmd = [ffmpeg(), "-hide_banner", "-loglevel", "error", "-y", "-i", str(src), "-af", ",".join(filters)]
    if mono:
        cmd += ["-ac", "1"]
    if rate:
        cmd += ["-ar", str(rate)]
    cmd += CODECS.get(dst.suffix.lower(), []) + [str(dst)]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr.strip() or "ffmpeg failed")
    return {"mean_before": mean, "peak_before": peak, "gain_db": gain}
