#!/usr/bin/env python3
"""Render the reflected arpeggio arrangement with the project's pinned instruments."""
import argparse
import subprocess
import sys
import warnings
from pathlib import Path

import numpy as np
from scipy.io import wavfile

SOURCE_ROOT = Path(__file__).resolve().parents[4]
SKETCH = Path(__file__).resolve().parent.relative_to(SOURCE_ROOT)
TRACK = SKETCH.parent.parent


# Edit lengths are checked against the bar map by the SuperCollider entry.
EDIT_BARS = {"crossing-lines-short": 102, "crossing-lines-album": 152,
             "half-light-bridge": 102, "half-light-extended": 110, "glimpse-grains": 110, "first-minute-lift": 110,
             "short-return": 102}


def dependencies(arrangement="reflected-arp"):
    sketches = SKETCH.parent
    sources = [SKETCH / name for name in ("render.py", "score.scd", "voices.scd", "phrases.scd", "play.scd")]
    sources += [sketches / "lamp-return" / name for name in
                ("score.scd", "form.scd", "harmony.scd", "rhythm.scd", "voices.scd")]
    sources += [sketches / name for name in ("lamp-instrument/flourishes.scd", "long-way-remix/voices.scd",
                "cloud-remix/voices.scd", "footwork-dub/voices.scd", "footwork-dub/rhythm.scd")]
    # The inherited arranger validates these files at setup. The instrumental score
    # strips all six inherited buffer reads. The granular cut loads its own pickup below.
    sources += [TRACK / "samples" / name for name in ("same-way-home-diffsinger.wav",
                "same-way-home-lamp-answer.wav", "same-way-home-swell-return.wav",
                "same-way-home-door-echo.wav", "tape/global-piano-d5.wav", "footwork-dub/cloud-motif-wet.wav")]
    if arrangement == "crossing-lines-full" or arrangement in EDIT_BARS:
        sources += [sketches / name for name in ("crossing-lines-full/score.scd",
                    "crossing-lines-full/pulse.scd", "crossing-lines-full/peaks.scd",
                    "suspended-strings/score.scd", "suspended-strings/voices.scd",
                    "encounter-pulse/phrase.scd", "encounter-heat/line.scd")]
    if arrangement in EDIT_BARS:
        sources += [sketches / "crossing-lines-edit" / name for name in ("score.scd", "map.scd")]
    if arrangement in EDIT_BARS and arrangement != "crossing-lines-album":
        sources += [sketches / "crossing-lines-edit" / name for name in ("first-crossing.scd", "second-crossing.scd")]
    uses_lift = arrangement in ("first-minute-lift", "short-return")
    uses_grains = arrangement == "glimpse-grains" or uses_lift
    extended_bridge = arrangement == "half-light-extended" or uses_grains
    if arrangement == "half-light-bridge" or extended_bridge:
        entry_files = ("extended.scd", "answer.scd") if extended_bridge else ("score.scd",)
        sources += [sketches / "half-light-bridge" / name for name in (*entry_files, "melody.scd", "backing.scd")]
    if extended_bridge:
        sources += [sketches / "string-room" / name for name in ("routing.scd", "room.scd")]
    if uses_grains:
        sources += [sketches / name for name in ("early-light/score.scd", "glimpse-grains/score.scd",
                    "glimpse-grains/phrases.scd")]
        sources.append(TRACK / "samples/grains/opening-c6.wav")
    if uses_lift:
        sources += [sketches / "first-minute-lift" / name for name in ("score.scd", "melody.scd", "drums.scd")]
    if arrangement == "short-return":
        sources += [sketches / name / "score.scd" for name in ("underlift", "close-wide", arrangement)]
    return sources + [Path("instruments/synthetic-drums.scd")]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=Path, default=SOURCE_ROOT)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--start-bar", type=int, default=1)
    parser.add_argument("--bars", type=int, help="defaults to the rest of the selected arrangement")
    parser.add_argument("--arrangement", choices=("reflected-arp", "crossing-lines-full", *EDIT_BARS),
                        default="reflected-arp")
    parser.add_argument("--layer", choices=("mix", "backing", "lead"), default="mix")
    args = parser.parse_args()
    total = EDIT_BARS.get(args.arrangement, 160)
    if args.bars is None:
        args.bars = total + 1 - args.start_bar
    if not 1 <= args.start_bar <= total or not 1 <= args.bars <= total + 1 - args.start_bar:
        parser.error(f"choose a passage within bars 1–{total}")
    work, project = args.work.resolve(), args.project.resolve()
    work.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0, str(project / "tools"))
    from studio.runtime import Session, binaries, clean_environment, execute
    from studio.storage import atomic_json, freeze_inputs, sha

    snapshot = work / "snapshot"
    folder = "crossing-lines-edit" if args.arrangement in ("crossing-lines-short", "crossing-lines-album") else args.arrangement
    entry = SKETCH.parent / folder / "score.scd"
    if args.arrangement == "half-light-extended":
        entry = SKETCH.parent / "half-light-bridge" / "extended.scd"
    hashes = freeze_inputs(SOURCE_ROOT, snapshot, dependencies(args.arrangement))
    compiler, server = binaries(project, work)
    runtime_hashes = {name: sha(project / name) for name in
                      ("bin/sclang", "flake.nix", "flake.lock", "nix/runtime.nix", "tools/studio/runtime.py")}
    atomic_json(work / "inputs.json", dict(entry=str(entry), arrangement=args.arrangement, start_bar=args.start_bar, bars=args.bars, layer=args.layer,
        bpm=156, source_hashes=hashes, runtime_hashes=runtime_hashes, server=server,
        source_revision=subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=SOURCE_ROOT, text=True).strip()))

    osc, wav = work / "score.osc", work / "same-way-home.wav"
    prefix = "SWS" if args.arrangement == "crossing-lines-full" else "SWN"
    settings = {"SWN_LAYER": args.layer}
    if args.arrangement in EDIT_BARS:
        prefix = "SWE"
        settings["SWE_VERSION"] = "album" if args.arrangement == "crossing-lines-album" else "short"
    settings.update({f"{prefix}_SCORE_OSC": osc, f"{prefix}_START_BAR": args.start_bar,
                     f"{prefix}_BARS": args.bars})
    env = clean_environment(settings)
    with Session(work / "compile-state") as session:
        session.run([compiler, "-u", session.ports[0], "-D", snapshot / entry],
                    work / "compile.log", cwd=project, env=env, timeout=90)
    if f"{prefix}_EXPORTED" not in (work / "compile.log").read_text() or not osc.is_file():
        raise RuntimeError("missing score export")
    execute([server, "-N", osc, "_", wav, "48000", "WAV", "float", "-i", "0",
             "-o", "2", "-m", "131072", "-D", "0", "-V", "-1"], work / "render.log",
            cwd=project, env=env, timeout=240)
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", wavfile.WavFileWarning)
        rate, audio = wavfile.read(wav)
    peak = float(np.max(np.abs(audio)))
    end_peak = float(np.max(np.abs(audio[-rate // 2:])))
    duration = len(audio) / rate
    expected = 0.12 + args.bars * 4 * 60 / 156 + 12
    if (rate != 48000 or audio.ndim != 2 or audio.shape[1] != 2 or not np.isfinite(audio).all()
            or abs(duration - expected) > 0.01 or not 0.001 < peak < 0.98 or end_peak > 0.0001):
        raise ValueError(f"audio check failed for {wav}")
    if any(sha(SOURCE_ROOT / name) != digest for name, digest in hashes.items()):
        raise RuntimeError("a source changed during this take")
    result = dict(seconds=duration, sample_rate=rate, channels=2, peak_dbfs=float(20*np.log10(peak)),
                  ending_peak=end_peak, audio_sha256=sha(wav), osc_sha256=sha(osc))
    atomic_json(work / "verification.json", result)
    print(result)


if __name__ == "__main__":
    main()
