#!/usr/bin/env python3
"""Freeze and render the short drum comparison through the project runtime."""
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
RELATIVE = HERE.relative_to(ROOT)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def save(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--project", type=Path, required=True)
    args = parser.parse_args()
    project, work = args.project.resolve(), args.work.resolve()
    work.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0, str(project / "tools"))
    from studio.runtime import Session, clean_environment

    base = Path("tracks/same-way-home/sketches/lamp-return")
    sources = [RELATIVE / "score.scd", RELATIVE / "render.py"]
    sources += [base / name for name in ("score.scd", "form.scd", "harmony.scd", "rhythm.scd", "voices.scd")]
    sources += [base.parent / sketch / "voices.scd" for sketch in ("cloud-remix", "long-way-remix", "footwork-dub")]
    sources += [base.parent / "footwork-dub/rhythm.scd", Path("instruments/synthetic-drums.scd")]
    sources += [Path("tracks/same-way-home/samples") / name for name in (
        "same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav", "same-way-home-swell-return.wav",
        "same-way-home-door-echo.wav", "tape/global-piano-d5.wav", "footwork-dub/cloud-motif-wet.wav")]
    hashes = {}
    for relative in sources:
        target = work / "snapshot" / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / relative, target)
        hashes[str(relative)] = digest(target)
    runtime = subprocess.check_output([
        "nix", "--extra-experimental-features", "nix-command flakes", "eval", "--raw", "--impure",
        "--file", str(project / "nix/runtime.nix"), "--argstr", "projectRoot", str(project), "studio.outPath"
    ], text=True).strip()
    env = {key: value for key, value in clean_environment({}).items()
           if not key.startswith(("SWI_", "SWX_", "SWR_", "SWF_", "SWT_", "SWK_"))}
    inputs = dict(source_hashes=hashes, source_parent=subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(), runtime=runtime,
        runtime_hashes={str(p): digest(project / p) for p in map(Path, (
            "bin/sclang", "flake.nix", "flake.lock", "nix/runtime.nix", "tools/studio/runtime.py"))},
        start_bar=81, bars=10, bpm=156, modified_bars=8)
    save(work / "inputs.json", inputs)
    audio = {}
    for mode in ("control", "candidate"):
        osc = work / (mode + ".osc")
        with Session(work / (mode + "-state")) as session:
            session.run([project / "bin/sclang", "-u", str(session.ports[0]), "-D",
                         work / "snapshot" / RELATIVE / "score.scd"], work / (mode + "-compile.log"),
                        cwd=project, env=dict(env, SWK_MODE=mode, SWK_SCORE_OSC=str(osc)), timeout=120)
            session.run([Path(runtime) / "bin/scsynth", "-N", osc, "_", work / (mode + "-raw.wav"),
                         "48000", "WAV", "float", "-i", "0", "-o", "2", "-m", "131072", "-D", "0", "-V", "-1"],
                        work / (mode + "-render.log"), cwd=project, env=env, timeout=120)
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", wavfile.WavFileWarning)
            rate, samples = wavfile.read(work / (mode + "-raw.wav"))
        expected = 0.12 + 40 * 60 / 156 + 12
        assert rate == 48000 and samples.ndim == 2 and samples.shape[1] == 2
        assert np.isfinite(samples).all() and abs(len(samples) / rate - expected) < 0.01
        assert 0.001 < np.max(np.abs(samples)) < 0.95
        assert np.max(np.abs(samples[-rate // 2:])) < 0.0001
        audio[mode] = samples

    # Equal active-passage RMS, preserving the relative dynamics inside each take.
    start, end = round(0.12 * rate), round((0.12 + 40 * 60 / 156) * rate)
    levels = {mode: float(np.sqrt(np.mean(samples[start:end].astype(np.float64) ** 2)))
              for mode, samples in audio.items()}
    gains = {"control": 1.0, "candidate": levels["control"] / levels["candidate"]}
    peak = max(float(np.max(np.abs(audio[mode]))) * gain for mode, gain in gains.items())
    common_gain = min(1.0, 0.85 / peak)
    reports = {}
    for mode, samples in audio.items():
        gain = gains[mode] * common_gain
        matched = (samples * gain).astype(np.float32)
        path = work / (mode + ".wav")
        wavfile.write(path, rate, matched)
        reports[mode] = dict(path=path.name, seconds=len(matched) / rate,
                            peak=float(np.max(np.abs(matched))), gain_db=20 * math.log10(gain),
                            active_rms=float(np.sqrt(np.mean(matched[start:end].astype(np.float64) ** 2))),
                            last_half_second_peak=float(np.max(np.abs(matched[-rate // 2:]))),
                            sha256=digest(path))
    silence = np.zeros((round(0.8 * rate), 2), dtype=np.float32)
    combined = np.concatenate([audio["control"] * gains["control"] * common_gain, silence,
                               audio["candidate"] * gains["candidate"] * common_gain])
    wavfile.write(work / "current-then-flourishes.wav", rate, combined.astype(np.float32))
    for relative, expected in hashes.items():
        assert digest(work / "snapshot" / relative) == expected
    save(work / "verification.json", dict(inputs=inputs, audio=reports,
         combined_candidate_start_seconds=len(audio["control"]) / rate + 0.8,
         combined_sha256=digest(work / "current-then-flourishes.wav"),
         active_rms_delta_db=20 * math.log10(reports["candidate"]["active_rms"] / reports["control"]["active_rms"]),
         checks="Frozen offline audition, source-event preservation, cadence arithmetic, finite stereo 48 kHz, duration, headroom, clean endings",
         scope="Short offline drum audition. Musical acceptance awaits listening feedback."))
    print(json.dumps(reports, indent=2))


if __name__ == "__main__":
    main()
