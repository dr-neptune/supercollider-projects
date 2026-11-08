"""Freeze, render and check the actual native Bloom score (no VST substitution)."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import time

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/lattice-bloom"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--start-bar", type=int, default=1)
    parser.add_argument("--bars", type=int, default=104)
    parser.add_argument("--name", default="lattice-bloom-full-ecology-v1")
    parser.add_argument("--ffmpeg", default=shutil.which("ffmpeg"))
    args = parser.parse_args()
    if not 1 <= args.start_bar <= 104 or args.bars < 1:
        parser.error("choose bars in 1..104")
    if not re.fullmatch(r"[a-z0-9-]+", args.name):
        parser.error("name must contain lowercase letters, numbers and hyphens")
    args.bars = min(args.bars, 105 - args.start_bar)
    renders = TRACK / "renders"
    renders.mkdir(exist_ok=True)
    evidence = renders / ("." + args.name)
    evidence.mkdir()  # Keep every previous take, including failed diagnostics.
    frozen = evidence / "source"
    frozen.mkdir()
    inputs = {}
    paths = [TRACK / "score.scd", TRACK / "bloom.orca",
             TRACK / "docs/bloom-trace.tsv", TRACK / "docs/bloom-trace.json"]
    paths += sorted((TRACK / "parts").glob("*.scd"))
    paths += [TRACK / "sketches" / n for n in
              ("warm-corridor-glass-voices.scd", "warm-corridor-voices.scd")]
    paths += [TRACK / "samples" / n for n in
              ("corridor-glass/glass.wav", "warm-corridor/vowel-uw.wav",
               "warm-corridor/vowel-aa.wav", "ecology-v1/ironface-c3-body-loop.wav",
               "ecology-v1/water-step-soft.wav")]
    paths += sorted((TRACK / "samples").glob("*/credits.json"))
    for path in paths:
        target = frozen / path.relative_to(TRACK)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, target)
        inputs[str(path.relative_to(ROOT))] = digest(target)
    for path in [ROOT / "flake.nix", ROOT / "flake.lock", ROOT / "bin/sclang",
                 ROOT / "nix/runtime.nix", ROOT / "nix/flucoma.nix", Path(__file__)]:
        inputs[str(path.relative_to(ROOT))] = digest(path)
    (evidence / "inputs.json").write_text(json.dumps(inputs, indent=2) + "\n")
    (evidence / "revision.txt").write_text(subprocess.check_output(
        ["git", "rev-parse", "HEAD"], cwd=ROOT, text=True) +
        "Uncommitted music and shared runtime inputs; content hashes above are authoritative.\n")
    # Snapshot the same filtered packaging input for language and server. Use
    # an exact copy of the project launcher with those immutable recipes.
    source_command = ["nix", "--extra-experimental-features", "nix-command flakes",
                      "eval", "--impure", "--raw", "--file", "nix/runtime.nix",
                      "--argstr", "projectRoot", str(ROOT), "source"]
    runtime_source = subprocess.check_output(source_command, cwd=ROOT, text=True).strip()
    runtime = evidence / "runtime"
    shutil.copytree(runtime_source, runtime)
    runtime.chmod(0o755)
    (runtime / "bin").mkdir()
    shutil.copy2(ROOT / "bin/sclang", runtime / "bin/sclang")
    env = os.environ.copy()
    for key in ("LB_OSC_PORT", "LB_LEGACY", "LB_TRACE", "LB_ENGINE_PATH", "LB_SETUP_ONLY"):
        env.pop(key, None)
    env.update(QT_QPA_PLATFORM="offscreen", LB_SCORE_OSC=str(evidence / "score.osc"),
               LB_START_BAR=str(args.start_bar), LB_BAR_COUNT=str(args.bars))
    raw = evidence / "raw.wav"
    commands = [
        [str(runtime / "bin/sclang"), "-D", str(frozen / "score.scd")],
        ["nix", "--extra-experimental-features", "nix-command flakes", "develop",
         "--impure", "--file", str(runtime / "nix/runtime.nix"), "--argstr", "projectRoot", str(runtime),
         "devShell", "-c", "scsynth", "-N", str(evidence / "score.osc"), "_", str(raw),
         "48000", "WAV", "float", "-i", "0", "-o", "2", "-D", "0",
         "-m", "262144", "-w", "2048"],
    ]
    (evidence / "runtime-source.txt").write_text(runtime_source + "\n")
    (evidence / "commands.json").write_text(json.dumps([source_command] + commands, indent=2) + "\n")
    timings = {}
    for phase, command in zip(("language", "render"), commands):
        before = time.monotonic()
        log = evidence / (phase + ".log")
        with log.open("w") as stream:
            subprocess.run(command, cwd=ROOT, env=env, stdout=stream,
                           stderr=subprocess.STDOUT, check=True, timeout=1200)
        timings[phase] = time.monotonic() - before
        text = log.read_text(errors="replace")
        if re.search(r"ERROR:|FAILURE IN SERVER|UGen.*not installed|exception in real time", text):
            raise RuntimeError(f"Inspect {log}")
        if phase == "language" and "LB_BLOOM_EXPORTED" not in text:
            raise RuntimeError(f"Score did not export; inspect {log}")
    audio, rate = sf.read(raw, dtype="float32", always_2d=True)
    expected = .35 + args.bars * 4 * 60 / 72 + 17.2
    peak = float(np.max(np.abs(audio)))
    rms = float(np.sqrt(np.mean(audio.astype(np.float64) ** 2)))
    ending = float(np.max(np.abs(audio[-rate // 2:])))
    assert rate == 48000 and audio.shape[1] == 2
    assert np.isfinite(audio).all() and peak > .01 and rms > .002
    assert peak < .90 and abs(len(audio) / rate - expected) < .003
    assert ending < .00001, f"Unclean ending: {ending}"
    output = renders / (args.name + ".wav")
    if output.exists():
        raise FileExistsError(output)
    shutil.copy2(raw, output)
    report = dict(name=args.name, start_bar=args.start_bar, bars=args.bars,
                  sample_rate=rate, channels=2, format=sf.info(output).subtype,
                  frames=len(audio), seconds=len(audio)/rate,
                  peak=peak, peak_dbfs=20*np.log10(peak), rms=rms,
                  ending_half_second_peak=ending, finite=True,
                  wav=str(output.relative_to(ROOT)), wav_sha256=digest(output),
                  score_sha256=digest(evidence / "score.osc"),
                  frozen_runtime_source=runtime_source,
                  timings_seconds=timings, musical_acceptance="pending user listening")
    if args.ffmpeg:
        mp3 = renders / (args.name + ".mp3")
        command = [args.ffmpeg, "-v", "error", "-n", "-i", str(output),
                   "-c:a", "libmp3lame", "-q:a", "1", "-metadata", "title=Lattice Bloom",
                   "-metadata", "artist=SuperCollider project", str(mp3)]
        subprocess.run(command, check=True, timeout=120)
        commands.append(command)
        report.update(mp3=str(mp3.relative_to(ROOT)), mp3_sha256=digest(mp3))
    (evidence / "commands.json").write_text(json.dumps([source_command] + commands, indent=2) + "\n")
    (evidence / "verification.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2), flush=True)


if __name__ == "__main__":
    main()
