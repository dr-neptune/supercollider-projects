#!/usr/bin/env python3
"""Freeze and render a passage or the full instrumental draft."""
import argparse
import hashlib
import json
import math
from pathlib import Path
import shutil
import subprocess
import sys
import warnings

import numpy as np
from scipy.io import wavfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
SKETCH = HERE.relative_to(ROOT)
SOURCES = [SKETCH / name for name in ("score.scd", "flourishes.scd", "phrases.scd", "resonator.scd", "render.py")]
SOURCES += [SKETCH.parent / "lamp-return" / name for name in ("score.scd", "form.scd", "harmony.scd", "rhythm.scd", "voices.scd")]
SOURCES += [SKETCH.parent / version / "voices.scd" for version in ("cloud-remix", "long-way-remix", "footwork-dub")]
SOURCES += [SKETCH.parent / "footwork-dub/rhythm.scd", Path("instruments/synthetic-drums.scd")]
SOURCES += [Path("tracks/same-way-home/samples") / name for name in (
    "same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav", "same-way-home-swell-return.wav",
    "same-way-home-door-echo.wav", "tape/global-piano-d5.wav", "footwork-dub/cloud-motif-wet.wav")]


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path, default=ROOT)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--start-bar", type=int, default=1)
    parser.add_argument("--bars", type=int, default=160)
    args = parser.parse_args()
    if not (1 <= args.start_bar <= 160 and 1 <= args.bars <= 161 - args.start_bar):
        parser.error("select a passage within bars 1–160")
    project, work = args.project.resolve(), args.work.resolve()
    work.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0, str(project / "tools"))
    from studio.runtime import Session, binaries, clean_environment

    snapshot = work / "snapshot"
    hashes = {}
    for relative in SOURCES:
        target = snapshot / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / relative, target)
        hashes[str(relative)] = sha(target)
    compiler, server = binaries(project, work)
    runtime_hashes = {str(path): sha(project / path) for path in map(Path, (
        "bin/sclang", "flake.nix", "flake.lock", "nix/runtime.nix", "tools/studio/runtime.py"))}
    manifest = dict(source_parent=subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        source_hashes=hashes, runtime_hashes=runtime_hashes, server=server,
        start_bar=args.start_bar, bars=args.bars, bpm=156)
    (work / "inputs.json").write_text(json.dumps(manifest, indent=2) + "\n")

    osc, wav = work / "score.osc", work / "same-way-home.wav"
    env = {key: value for key, value in clean_environment({}).items()
           if not key.startswith(("SWI_", "SWJ_", "SWR_", "SWF_", "SWT_"))}
    with Session(work / "compile-state") as session:
        command = [compiler, "-u", str(session.ports[0]), "-D", snapshot / SKETCH / "score.scd"]
        session.run(command, work / "compile.log", cwd=project, timeout=120,
                    env=dict(env, SWJ_SCORE_OSC=str(osc), SWJ_START_BAR=str(args.start_bar), SWJ_BARS=str(args.bars)))
    if "SWJ_EXPORTED" not in (work / "compile.log").read_text():
        raise RuntimeError("score export did not report completion")
    with Session(work / "render-state") as session:
        session.run([server, "-N", osc, "_", wav, "48000", "WAV", "float",
                     "-i", "0", "-o", "2", "-m", "131072", "-D", "0", "-V", "-1"],
                    work / "render.log", cwd=project, env=env, timeout=240)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", wavfile.WavFileWarning)
        rate, audio = wavfile.read(wav)
    expected = 0.12 + args.bars * 4 * 60 / 156 + 12
    peak = float(np.max(np.abs(audio)))
    ending_peak = float(np.max(np.abs(audio[-rate // 2:])))
    if (rate != 48000 or audio.ndim != 2 or audio.shape[1] != 2
            or not np.isfinite(audio).all() or abs(len(audio) / rate - expected) > 0.01
            or not 0.001 < peak < 0.95 or ending_peak > 0.0001):
        raise RuntimeError(f"audio check failed for {wav}")
    if any(sha(snapshot / name) != digest or sha(ROOT / name) != digest for name, digest in hashes.items()):
        raise RuntimeError("a source changed during rendering")
    result = dict(seconds=len(audio) / rate, channels=2, sample_rate=rate, peak=peak,
                  peak_dbfs=20 * math.log10(peak), ending_half_second_peak=ending_peak,
                  checks="Frozen source, compile and server logs, finite audio, duration, stereo, headroom and ending",
                  audio_sha256=sha(wav), osc_sha256=sha(osc), inputs_sha256=sha(work / "inputs.json"))
    (work / "verification.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result))


if __name__ == "__main__":
    main()
