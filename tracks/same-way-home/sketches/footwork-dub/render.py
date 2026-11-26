#!/usr/bin/env python3
"""Freeze and audition the forty-second shoegaze, footwork and dub sketch."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import time
import warnings

HERE = Path(__file__).resolve().parent
SOURCE_ROOT = HERE.parents[3]
RELATIVE = HERE.relative_to(SOURCE_ROOT)
SOURCES = [RELATIVE / name for name in (
    "score.scd", "rhythm.scd", "voices.scd", "print-motif.scd", "render.py", "live-check.scd")]
SOURCES += [RELATIVE.parent / sketch / "voices.scd" for sketch in (
    "cloud-remix", "long-way-remix")]
SOURCES += [Path("instruments/synthetic-drums.scd")]
SAMPLES = [Path("tracks/same-way-home/samples") / name for name in (
    "same-way-home-diffsinger.wav", "footwork-dub/cloud-motif-wet.wav")]


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + "\n")


def read_audio(path):
    import numpy as np
    from scipy.io import wavfile

    with warnings.catch_warnings():
        warnings.simplefilter("ignore", wavfile.WavFileWarning)
        rate, audio = wavfile.read(path)
    if rate != 48000 or audio.ndim != 2 or audio.shape[1] != 2 or not np.isfinite(audio).all():
        raise RuntimeError(f"expected finite stereo 48 kHz audio in {path}")
    peak = float(np.max(np.abs(audio)))
    if not 0.001 < peak < 0.95:
        raise RuntimeError(f"audio has insufficient signal or headroom in {path}: {peak}")
    return rate, audio, peak


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", choices=("prepare", "capture", "lifecycle", "finish", "all"))
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--project", type=Path, default=SOURCE_ROOT)
    args = parser.parse_args()
    project, work = args.project.resolve(), args.work.resolve()
    sys.path.insert(0, str(project / "tools"))
    from studio.runtime import Session, clean_environment, execute

    environment = {key: value for key, value in clean_environment({}).items()
                   if not key.startswith(("SWR_", "SWF_", "SWT_", "SWP_"))}
    if args.stage in ("prepare", "all"):
        started = time.monotonic()
        work.mkdir(parents=True, exist_ok=False)
        snapshot, hashes = work / "snapshot", {}
        for relative in SOURCES + SAMPLES:
            target = snapshot / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(SOURCE_ROOT / relative, target)
            hashes[str(relative)] = sha(target)
        command = ["nix", "--extra-experimental-features", "nix-command flakes", "eval", "--raw",
                   "--impure", "--file", str(project / "nix/runtime.nix"),
                   "--argstr", "projectRoot", str(project), "studio.outPath"]
        runtime = subprocess.check_output(command, text=True).strip()
        config = dict(source_root=str(SOURCE_ROOT), project=str(project), source_hashes=hashes,
                      revision=subprocess.check_output(["git", "rev-parse", "HEAD"],
                                                       cwd=SOURCE_ROOT, text=True).strip(),
                      runtime=runtime, expected_seconds=40.0, bpm=156,
                      runtime_helper_sha256=sha(project / "tools/studio/runtime.py"),
                      runtime_input_hashes={str(path.relative_to(project)): sha(path) for path in (
                          project / "flake.nix", project / "flake.lock", project / "nix/runtime.nix",
                          project / "bin/sclang")})
        save(work / "inputs.json", config)
        with Session(work / "compile-state") as session:
            command = [project / "bin/sclang", "-u", str(session.ports[0]), "-D",
                       snapshot / RELATIVE / "score.scd"]
            session.run(command, work / "compile.log", cwd=project,
                        env=dict(environment, SWT_SCORE_OSC=str(work / "score.osc")), timeout=120)
        if not (work / "score.osc").is_file():
            raise RuntimeError("score export did not create an OSC file")
        config.update(osc_sha256=sha(work / "score.osc"), compile_command=list(map(str, command)),
                      compile_log_sha256=sha(work / "compile.log"),
                      prepare_seconds=time.monotonic() - started)
        save(work / "inputs.json", config)
        print("Prepared", work, flush=True)

    config = json.loads((work / "inputs.json").read_text())
    if config["source_hashes"][str(RELATIVE / "render.py")] != sha(__file__):
        raise RuntimeError("use the renderer revision that prepared this take")
    for relative, expected in config["source_hashes"].items():
        if sha(work / "snapshot" / relative) != expected:
            raise RuntimeError("frozen source changed: " + relative)
    if sha(work / "score.osc") != config["osc_sha256"]:
        raise RuntimeError("compiled score changed")
    if sha(work / "compile.log") != config["compile_log_sha256"]:
        raise RuntimeError("compile log changed")

    if args.stage in ("capture", "all"):
        started = time.monotonic()
        (work / "capture.json").unlink(missing_ok=True)
        command = [Path(config["runtime"]) / "bin/scsynth", "-N", work / "score.osc", "_",
                   work / "preview.wav", "48000", "WAV", "float", "-i", "0", "-o", "2",
                   "-m", "131072", "-D", "0", "-V", "-1"]
        execute(command, work / "render.log", cwd=project, env=environment, timeout=120)
        save(work / "capture.json", dict(inputs_sha256=sha(work / "inputs.json"),
                                         audio_sha256=sha(work / "preview.wav"),
                                         log_sha256=sha(work / "render.log"),
                                         command=list(map(str, command)),
                                         render_seconds=time.monotonic() - started))
        print("Rendered", work / "preview.wav", flush=True)

    if args.stage in ("lifecycle", "all"):
        started = time.monotonic()
        (work / "lifecycle.json").unlink(missing_ok=True)
        with Session(work / "live-state") as session:
            env = dict(environment, SWT_TEST_SCORE=str(work / "snapshot" / RELATIVE / "score.scd"),
                       SWT_TEST_PORT=str(session.ports[1]), SWT_LIVE_AUDIO=str(work / "live.wav"))
            session.start_audio(env)
            command = [project / "bin/sclang", "-u", str(session.ports[0]), "-D",
                       work / "snapshot" / RELATIVE / "live-check.scd"]
            session.run(command, work / "lifecycle.log", cwd=project, env=env, timeout=120)
        log = (work / "lifecycle.log").read_text()
        if "SWT_LIFECYCLE_PASSED" not in log or "SWT_LIFECYCLE_FAILED" in log:
            raise RuntimeError("live checks did not complete")
        rate, audio, peak = read_audio(work / "live.wav")
        if not 7.5 < len(audio) / rate < 8.5:
            raise RuntimeError("unexpected live recording duration")
        save(work / "lifecycle.json", dict(inputs_sha256=sha(work / "inputs.json"),
                                           log_sha256=sha(work / "lifecycle.log"),
                                           audio_sha256=sha(work / "live.wav"),
                                           audio_peak=peak, audio_seconds=len(audio) / rate,
                                           command=list(map(str, command)),
                                           lifecycle_seconds=time.monotonic() - started,
                                           passed=True, interactive_emacs_keypress=False))
        print("Live loading, restart, stop and natural-completion checks passed", flush=True)

    if args.stage in ("finish", "all"):
        import numpy as np

        rate, audio, peak = read_audio(work / "preview.wav")
        capture = json.loads((work / "capture.json").read_text())
        if capture["inputs_sha256"] != sha(work / "inputs.json") or capture["audio_sha256"] != sha(work / "preview.wav"):
            raise RuntimeError("capture no longer matches its frozen inputs/audio")
        if capture["log_sha256"] != sha(work / "render.log"):
            raise RuntimeError("render log changed after capture")
        seconds = len(audio) / rate
        ending = float(np.max(np.abs(audio[-rate // 2:])))
        if abs(seconds - config["expected_seconds"]) > 0.05 or ending > 0.0001:
            raise RuntimeError(f"audio duration or ending check failed: {seconds}s, ending peak {ending}")
        rms = float(np.sqrt(np.mean(audio.astype(np.float64) ** 2)))
        sections = []
        for name, first, last in (("cloud", 0, 16), ("chops", 16, 24), ("footwork", 24, 48),
                                  ("dub dropout", 48, 56), ("return", 56, 88), ("tail", 88, 104)):
            segment = audio[round(first * 60 / 156 * rate):round(last * 60 / 156 * rate)]
            power = float(np.sqrt(np.mean(segment.astype(np.float64) ** 2)))
            sections.append(dict(name=name, first_beat=first, last_beat=last,
                                 rms_dbfs=20 * np.log10(max(power, 1e-12))))
        result = dict(status="technically verified listening draft", seconds=seconds,
                      sample_rate=rate, channels=2, peak=peak, peak_dbfs=20 * np.log10(peak),
                      rms_dbfs=20 * np.log10(rms), ending_half_second_peak=ending,
                      section_levels=sections, source=config, audio_sha256=sha(work / "preview.wav"),
                      limitations=["Listening feedback determines musical fit.",
                                   "Live checks, when run, use the project interpreter without interactive Emacs keys."])
        if (work / "lifecycle.json").exists():
            life = json.loads((work / "lifecycle.json").read_text())
            if life["inputs_sha256"] != sha(work / "inputs.json"):
                raise RuntimeError("lifecycle evidence belongs to different inputs")
            if life["log_sha256"] != sha(work / "lifecycle.log") or life["audio_sha256"] != sha(work / "live.wav"):
                raise RuntimeError("live evidence changed after verification")
            result["lifecycle"] = life
        save(work / "verification.json", result)
        print(json.dumps({key: result[key] for key in (
            "seconds", "peak_dbfs", "rms_dbfs", "ending_half_second_peak")}))


if __name__ == "__main__":
    main()
