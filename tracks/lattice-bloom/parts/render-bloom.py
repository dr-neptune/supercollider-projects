"""Freeze, render and verify a passage or complete edition of Lattice Bloom."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/lattice-bloom"
NIX = ["nix", "--extra-experimental-features", "nix-command flakes"]
EDITIONS = {"rework": 72, "ecology": 104}
RATE = 48000
BAR_SECONDS = 4 * 60 / 72
LEAD = .35
TAIL = 17.2
TOLERANCE = .003  # The server rounds its final packet to an audio block.


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def runtime_source_command():
    return NIX + ["eval", "--impure", "--raw", "--file", str(ROOT / "nix/runtime.nix"),
                  "--argstr", "projectRoot", str(ROOT), "source"]


def package_command(source, package):
    # source is the filtered flake from nix/runtime.nix, never the working tree.
    expression = ("let project = builtins.getFlake " + json.dumps("path:" + str(source))
                  + "; pkgs = import project.inputs.nixpkgs { system = builtins.currentSystem; }; in "
                  + package)
    return NIX + ["build", "--impure", "--no-link", "--print-out-paths", "--expr", expression]


def load_audio_libraries():
    # A stock Python can launch the renderer on a checkout with only Nix installed.
    try:
        import numpy
        import soundfile
    except ModuleNotFoundError:
        source = subprocess.check_output(runtime_source_command(), cwd=ROOT, text=True).strip()
        command = package_command(source, "pkgs.python3.withPackages (ps: [ ps.numpy ps.soundfile ])")
        package = subprocess.check_output(command, cwd=ROOT, text=True).strip()
        python = str(Path(package) / "bin/python3")
        if sys.executable == python:
            raise
        os.execv(python, [python, *sys.argv])
    return numpy, soundfile


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--edition", choices=EDITIONS, default="rework", help="default: rework (72 bars); ecology has 104")
    parser.add_argument("--start-bar", type=int, default=1, help="first bar, counted from 1")
    parser.add_argument("--bars", type=int, help="bars to render, up to the end of the selected edition")
    parser.add_argument("--name", help="WAV/MP3 basename; otherwise allocate a numbered take")
    encoder = parser.add_mutually_exclusive_group()
    encoder.add_argument("--ffmpeg", help="use this encoder instead of the pinned FFmpeg")
    encoder.add_argument("--no-mp3", action="store_true", help="deliver only the stereo WAV")
    parser.add_argument("--diagnostics", action="store_true", help="retain and check rework mix, dry and wet stereo pairs")
    parser.add_argument("--match-to", type=Path, help="match the active RMS of the same bars in a full WAV of this edition")
    args = parser.parse_args()
    total = EDITIONS[args.edition]
    if not 1 <= args.start_bar <= total or (args.bars is not None and args.bars < 1):
        parser.error(f"choose a first bar in 1..{total} and a positive bar count")
    remaining = total - args.start_bar + 1
    args.bars = remaining if args.bars is None else min(args.bars, remaining)
    if args.name is not None and not re.fullmatch(r"[a-z0-9-]+", args.name):
        parser.error("name must contain lowercase letters, numbers and hyphens")
    if args.diagnostics and args.edition != "rework":
        parser.error("the rework score provides --diagnostics")
    if args.ffmpeg:
        encoder_path = shutil.which(args.ffmpeg)
        if not encoder_path:
            parser.error(f"cannot execute FFmpeg at {args.ffmpeg}")
        args.ffmpeg = str(Path(encoder_path).resolve())
    return args


def reserve_take(renders, args):
    total = EDITIONS[args.edition]
    last = args.start_bar + args.bars - 1
    passage = "full" if args.bars == total else f"bars{args.start_bar:02d}-{last:02d}"
    version = 1
    while True:
        name = args.name or f"lattice-bloom-{passage}-{args.edition}-v{version}"
        evidence = renders / ("." + name)
        try:
            for ext in (".wav", ".mp3"):
                if (renders / (name + ext)).exists():
                    raise FileExistsError(renders / (name + ext))
            evidence.mkdir()  # Atomic reservation, including failed takes.
        except FileExistsError:
            if args.name:
                raise
            version += 1
        else:
            return name, evidence


def freeze_sources(evidence, source):
    frozen = evidence / "source"
    paths = [TRACK / name for name in (
        "score.scd", "bloom.orca", "parts/render-bloom.py", "parts/make-bloom-orca.py",
        "sketches/warm-corridor-glass-voices.scd", "sketches/warm-corridor-voices.scd",
        "sketches/bowed-pad-growth.orca", "sketches/make-bowed-pad-growth.py",
        "sketches/harp-build.orca", "sketches/make-harp-build.py",
        "samples/corridor-glass/glass.wav", "samples/warm-corridor/vowel-uw.wav",
        "samples/warm-corridor/vowel-aa.wav", "samples/ecology-v1/ironface-c3-body-loop.wav",
        "samples/ecology-v1/water-step-soft.wav", "samples/ecology-v1/string-cyborgs-CC0-LICENSE.txt",
        "samples/ecology-v1/string-cyborgs-upstream-readme.txt")]
    paths += sorted((TRACK / "parts").glob("*.scd"))
    paths += [TRACK / "docs" / (name + suffix) for name in ("bloom-trace", "bowed-pad-growth-trace", "harp-build-trace")
              for suffix in (".json", ".tsv")]
    paths += sorted((TRACK / "samples").glob("*/credits.json"))
    paths += sorted(path for path in (TRACK / "samples/harp-v1").iterdir() if path.is_file())
    inputs = {}
    for path in dict.fromkeys(paths):
        target = frozen / path.relative_to(TRACK)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, target)
        inputs[str(path.relative_to(ROOT))] = digest(target)
    runtime = evidence / "runtime"
    shutil.copytree(source, runtime)
    runtime.chmod(0o755)
    (runtime / "bin").mkdir()
    shutil.copy2(ROOT / "bin/sclang", runtime / "bin/sclang")
    for path in sorted(runtime.rglob("*")):
        if path.is_file():
            inputs[str(path.relative_to(runtime))] = digest(path)
    write_json(evidence / "inputs.json", inputs)
    (evidence / "runtime-source.txt").write_text(str(source) + "\n")
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True)
    (evidence / "revision.txt").write_text(revision + "Frozen input hashes include working-tree changes.\n")
    return frozen, runtime


def level_reference(path, args, np, sf):
    if path is None:
        return None
    path = path.resolve()
    with sf.SoundFile(path) as stream:
        expected = LEAD + EDITIONS[args.edition] * BAR_SECONDS + TAIL
        if (stream.format not in ("WAV", "WAVEX", "RF64") or stream.channels != 2 or stream.samplerate != RATE
                or abs(stream.frames / RATE - expected) >= TOLERANCE):
            raise ValueError(f"--match-to requires a full stereo 48 kHz {args.edition} WAV ({expected:.2f} s): {path}")
        start = round((LEAD + (args.start_bar - 1) * BAR_SECONDS) * RATE)
        count = round(args.bars * BAR_SECONDS * RATE)
        stream.seek(start)
        reference_audio = stream.read(count, dtype="float32", always_2d=True)
    rms = rms_level(reference_audio, np)
    if len(reference_audio) != count or not np.isfinite(rms) or rms <= 0:
        raise ValueError(f"level reference passage is incomplete, nonfinite or silent: {path}")
    return dict(path=str(path), sha256=digest(path), edition=args.edition,
                sample_rate=RATE, channels=2, start_frame=start, frames=count, active_rms=rms)


def rms_level(samples, np):
    return float(np.sqrt(np.mean(np.square(samples, dtype="float64"))))


def mixdown(raw, wav, args, reference, np, sf):
    raw_audio, rate = sf.read(raw, dtype="float32", always_2d=True)
    channels = 6 if args.diagnostics else 2
    frames = len(raw_audio)
    duration = LEAD + args.bars * BAR_SECONDS + TAIL
    if rate != RATE or raw_audio.shape[1] != channels or abs(frames / rate - duration) >= TOLERANCE:
        raise ValueError(f"expected {duration:.3f} s, {channels} channels and {RATE} Hz; received {sf.info(raw)}")
    if not np.isfinite(raw_audio).all():
        raise ValueError(f"nonfinite samples in {raw}")
    ending = float(np.max(np.abs(raw_audio[-rate//2:])))
    if ending >= 1e-5:
        raise ValueError(f"unclean final half second of raw audio: {ending:g}")
    stems = {}
    if args.diagnostics:
        for first, label in ((2, "dry"), (4, "wet")):
            stem = raw_audio[:, first:first+2]
            peak = float(np.max(np.abs(stem)))
            if peak <= 0:
                raise ValueError(f"silent {label} diagnostic pair in {raw}")
            stems[label] = dict(channels=[first, first + 1], peak=peak, rms=rms_level(stem, np))
    mix = raw_audio[:, :2]
    raw_peak = float(np.max(np.abs(mix)))
    active_start = round(LEAD * RATE)
    active_frames = round(args.bars * BAR_SECONDS * RATE)
    raw_active_rms = rms_level(mix[active_start:active_start+active_frames], np)
    raw_rms = rms_level(mix, np)
    if not (.01 < raw_peak < .90 and raw_rms > .002 and raw_active_rms > 0):
        raise ValueError(f"unexpected mix levels: peak {raw_peak:g}, RMS {raw_rms:g}, active RMS {raw_active_rms:g}")
    gain = 1.0
    if reference:
        if digest(Path(reference["path"])) != reference["sha256"]:
            raise ValueError("level reference changed during rendering")
        gain = reference["active_rms"] / raw_active_rms
        mix = mix * gain
    peak = float(np.max(np.abs(mix)))
    ending = float(np.max(np.abs(mix[-rate//2:])))
    if peak >= .90 or ending >= 1e-5:
        raise ValueError(f"unexpected delivery levels: peak {peak:g}, ending {ending:g}")
    if args.diagnostics or reference:
        sf.write(wav, mix, RATE, subtype="FLOAT")
    else:
        shutil.copy2(raw, wav)
    info = sf.info(wav)
    if (info.samplerate, info.channels, info.frames, info.subtype) != (RATE, 2, frames, "FLOAT"):
        raise ValueError(f"invalid stereo WAV: {info}")
    return dict(sample_rate=RATE, channels=2, format=info.subtype, frames=frames, seconds=frames / RATE,
                peak=peak, peak_dbfs=float(20*np.log10(peak)), rms=raw_rms*gain,
                ending_half_second_peak=ending, finite=True, raw_peak=raw_peak, raw_active_rms=raw_active_rms,
                active_rms=raw_active_rms*gain, applied_gain=gain, applied_gain_db=float(20*np.log10(gain)),
                level_reference=reference, raw=str(raw.relative_to(ROOT)), raw_channels=channels,
                raw_sha256=digest(raw), diagnostic_pairs=stems)


def main():
    args = parse_args()
    np, sf = load_audio_libraries()
    reference = level_reference(args.match_to, args, np, sf)
    renders = TRACK / "renders"
    renders.mkdir(exist_ok=True)
    name, evidence = reserve_take(renders, args)
    print(f"Take and logs: {evidence}", flush=True)
    commands, timings = [], {}

    def run(phase, command, *, env=None, timeout=300):
        commands.append(command)
        write_json(evidence / "commands.json", commands)
        log = evidence / (phase + ".log")
        before = time.monotonic()
        with log.open("w") as stream:
            subprocess.run(command, cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT,
                           timeout=timeout, check=True)
        timings[phase] = time.monotonic() - before
        return log.read_text(errors="replace")

    source = run("runtime-source", runtime_source_command()).strip().splitlines()[-1]
    frozen, runtime = freeze_sources(evidence, source)
    encoder = args.ffmpeg
    if not args.no_mp3 and not encoder:
        package = run("ffmpeg-build", package_command(source, "pkgs.ffmpeg-headless.bin")).strip().splitlines()[-1]
        encoder = str(Path(package) / "bin/ffmpeg")
    settings = dict(QT_QPA_PLATFORM="offscreen", LB_SCORE_OSC=str(evidence / "score.osc"),
                    LB_EDITION=args.edition, LB_START_BAR=str(args.start_bar), LB_BAR_COUNT=str(args.bars))
    if args.diagnostics:
        settings["LB_MIX_DIAGNOSTICS"] = "1"
    for key in ("XDG_CONFIG_HOME", "XDG_DATA_HOME", "XDG_CACHE_HOME", "XDG_RUNTIME_DIR"):
        directory = evidence / key.lower()
        directory.mkdir(mode=0o700)
        settings[key] = str(directory)
    env = {key: val for key, val in os.environ.items() if not key.startswith("LB_")}
    env.update(settings)
    write_json(evidence / "environment.json", settings)
    write_json(evidence / "invocation.json", dict(argv=[sys.executable, *sys.argv], cwd=str(Path.cwd()),
               python=sys.version, numpy=np.__version__, soundfile=sf.__version__, libsndfile=sf.__libsndfile_version__))
    language = run("language", [str(runtime / "bin/sclang"), "-u", "0", "-D", str(frozen / "score.scd")],
                   env=env, timeout=120)
    check_log(language, evidence / "language.log")
    marker = re.search(r"\[LB_BLOOM_EXPORTED,\s*(\d+),\s*(\d+),\s*([\d.]+),\s*edition,\s*(\w+)\]", language)
    expected = LEAD + args.bars * BAR_SECONDS + TAIL
    if (not marker or (int(marker[1]), int(marker[2]), marker[4]) != (args.start_bar, args.bars, args.edition)
            or abs(float(marker[3]) - expected) >= TOLERANCE):
        raise RuntimeError(f"score did not export the requested edition, bars and duration; inspect {evidence / 'language.log'}")
    raw = evidence / "raw.wav"
    channels = 6 if args.diagnostics else 2
    server = NIX + ["develop", "--impure", "--file", str(runtime / "nix/runtime.nix"), "--argstr",
                    "projectRoot", str(runtime), "devShell", "-c", "scsynth", "-N", settings["LB_SCORE_OSC"],
                    "_", str(raw), str(RATE), "WAV", "float", "-i", "0", "-o", str(channels),
                    "-D", "0", "-m", "262144", "-w", "2048"]
    check_log(run("render", server, env=env, timeout=1200), evidence / "render.log")
    wav = renders / (name + ".wav")
    report = mixdown(raw, wav, args, reference, np, sf)
    report.update(name=name, edition=args.edition, start_bar=args.start_bar, bars=args.bars,
                  wav=str(wav.relative_to(ROOT)), wav_sha256=digest(wav), score_sha256=digest(evidence / "score.osc"),
                  frozen_runtime_source=source, timings_seconds=timings, musical_acceptance="pending user listening")
    if not args.no_mp3:
        mp3 = wav.with_suffix(".mp3")
        run("encode", [encoder, "-v", "error", "-n", "-i", str(wav), "-c:a", "libmp3lame", "-q:a", "1",
                       "-metadata", "title=Lattice Bloom", "-metadata", "artist=SuperCollider project", str(mp3)], timeout=120)
        with sf.SoundFile(mp3) as stream:
            if (stream.format, stream.samplerate, stream.channels, stream.frames) != ("MP3", RATE, 2, report["frames"]):
                raise ValueError(f"MP3 format, channels, sampling rate or frame count mismatch: {mp3}")
            mp3_peak = 0.
            for block in stream.blocks(blocksize=65536, dtype="float32"):
                if not np.isfinite(block).all():
                    raise ValueError(f"nonfinite samples in decoded {mp3}")
                mp3_peak = max(mp3_peak, float(np.max(np.abs(block))))
            stream.seek(-RATE//2, os.SEEK_END)
            mp3_ending = float(np.max(np.abs(stream.read(dtype="float32"))))
        if not 0 < mp3_peak < 1 or mp3_ending >= 1e-5:
            raise ValueError(f"unexpected decoded MP3 peak {mp3_peak:g} or ending {mp3_ending:g}: {mp3}")
        report.update(mp3=str(mp3.relative_to(ROOT)), mp3_sha256=digest(mp3),
                      mp3_decoded_peak=mp3_peak, mp3_decoded_ending_half_second_peak=mp3_ending)
    write_json(evidence / "verification.json", report)
    print(json.dumps(report, indent=2), flush=True)


def check_log(log, path):
    if re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|UGen.*not installed|exception in (real time|GraphDef)", log):
        raise RuntimeError(f"audio process reported an error; inspect {path}")


if __name__ == "__main__":
    main()
