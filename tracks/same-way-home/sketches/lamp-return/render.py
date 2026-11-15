#!/usr/bin/env python3
"""Freeze, render and check a 156 BPM full cloud/footwork take or passage."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent
SOURCE_ROOT = HERE.parents[3]
RELATIVE = HERE.relative_to(SOURCE_ROOT)
SOURCES = [RELATIVE / name for name in (
    "score.scd", "form.scd", "harmony.scd", "rhythm.scd", "voices.scd", "live-check.scd", "checks.scd", "render.py")]
SOURCES += [RELATIVE.parent / sketch / "voices.scd" for sketch in (
    "cloud-remix", "long-way-remix", "footwork-dub")]
SOURCES += [RELATIVE.parent / "footwork-dub/rhythm.scd", Path("instruments/synthetic-drums.scd")]
SAMPLES = [Path("tracks/same-way-home/samples") / name for name in (
    "same-way-home-diffsinger.wav", "same-way-home-lamp-answer.wav",
    "same-way-home-swell-return.wav", "same-way-home-door-echo.wav",
    "tape/global-piano-d5.wav", "footwork-dub/cloud-motif-wet.wav")]



def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def save(path, value):
    Path(path).write_text(json.dumps(value, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", choices=("prepare", "capture", "lifecycle", "finish", "all"))
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--project", type=Path, default=SOURCE_ROOT)
    parser.add_argument("--start-bar", type=int, default=1)
    parser.add_argument("--bars", type=int, default=160)
    args = parser.parse_args()
    project, work = args.project.resolve(), args.work.resolve()
    sys.path.insert(0, str(project / "tools"))
    from studio.runtime import Session, clean_environment, execute
    base_environment = {key: value for key, value in clean_environment({}).items()
                        if not key.startswith(("SWR_", "SWF_", "SWT_", "SWP_", "SWX_", "SWI_"))}
    if args.start_bar < 1 or args.bars < 1 or args.start_bar + args.bars > 161:
        parser.error("choose a complete passage within bars 1–160")

    if args.stage in ("prepare", "all"):
        started = time.monotonic()
        work.mkdir(parents=True, exist_ok=False)
        snapshot = work / "snapshot"
        hashes = {}
        for relative in SOURCES + SAMPLES:
            source, target = SOURCE_ROOT / relative, snapshot / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, target)
            hashes[str(relative)] = sha(target)
        runtime_hashes = {}
        runtime_paths = [Path("bin/sclang"), Path("tools/studio/runtime.py"),
                         Path("flake.nix"), Path("flake.lock")]
        runtime_paths += [p.relative_to(project) for p in (project / "nix").rglob("*") if p.is_file()]
        for relative in runtime_paths:
            source, target = project / relative, work / "runtime-snapshot" / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, target)
            runtime_hashes[str(relative)] = sha(target)
        nix = ["nix", "--extra-experimental-features", "nix-command flakes", "eval", "--raw",
               "--impure", "--file", str(project / "nix/runtime.nix"), "--argstr", "projectRoot", str(project)]
        runtime = subprocess.check_output(nix + ["studio.outPath"], text=True).strip()
        config = dict(source_root=str(SOURCE_ROOT), project=str(project), source_hashes=hashes,
                      revision=subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=SOURCE_ROOT, text=True).strip(),
                      runtime=runtime, start_bar=args.start_bar, bars=args.bars, bpm=156,
                      expected_seconds=0.12 + args.bars * 4 * 60 / 156 + 12,
                      runtime_helper_sha256=sha(project / "tools/studio/runtime.py"),
                      runtime_input_hashes=runtime_hashes)
        save(work / "inputs.json", config)
        checks_command = [project / "bin/sclang", "-D", snapshot / RELATIVE / "checks.scd"]
        with Session(work / "checks-state") as session:
            checks_command[1:1] = ["-u", str(session.ports[0])]
            session.run(checks_command, work / "checks.log", cwd=project,
                        env=dict(base_environment,
                                 SWI_TEST_SCORE=str(snapshot / RELATIVE / "score.scd")), timeout=120)
        checks_log = (work / "checks.log").read_text()
        if "SWI_CHECKS_PASSED" not in checks_log or "SWI_CHECKS_FAILED" in checks_log:
            raise RuntimeError("score checks did not complete")
        config["score_checks"] = {"command": list(map(str, checks_command)),
                                  "log_sha256": sha(work / "checks.log"), "passed": True}
        env = dict(base_environment, SWI_SCORE_OSC=str(work / "score.osc"),
                   SWI_START_BAR=str(args.start_bar), SWI_BARS=str(args.bars))
        with Session(work / "compile-state") as session:
            command = [project / "bin/sclang", "-u", str(session.ports[0]), "-D",
                       snapshot / RELATIVE / "score.scd"]
            session.run(command, work / "compile.log", cwd=project, env=env, timeout=120)
        if not (work / "score.osc").is_file():
            raise RuntimeError("score export did not create an OSC file")
        config["osc_sha256"] = sha(work / "score.osc")
        config["compile_command"] = list(map(str, command))
        config["compile_log_sha256"] = sha(work / "compile.log")
        config["prepare_seconds"] = time.monotonic() - started
        save(work / "inputs.json", config)
        print("Prepared", work, flush=True)

    config = json.loads((work / "inputs.json").read_text())
    if config["source_hashes"].get(str(RELATIVE / "render.py"), sha(__file__)) != sha(__file__):
        raise RuntimeError("use the renderer revision that prepared this take")
    for relative, expected in config["source_hashes"].items():
        if sha(work / "snapshot" / relative) != expected:
            raise RuntimeError("frozen source changed: " + relative)
    for relative, expected in config["runtime_input_hashes"].items():
        if sha(work / "runtime-snapshot" / relative) != expected:
            raise RuntimeError("frozen runtime input changed: " + relative)
    # The launcher and helper remain project-local; require the recorded versions.
    for relative in ("bin/sclang", "tools/studio/runtime.py"):
        if sha(project / relative) != config["runtime_input_hashes"][relative]:
            raise RuntimeError("runtime launcher/helper changed: " + relative)
    if sha(work / "compile.log") != config["compile_log_sha256"]:
        raise RuntimeError("compile log changed")
    if sha(work / "score.osc") != config["osc_sha256"]:
        raise RuntimeError("compiled score changed")

    if args.stage in ("capture", "all"):
        started = time.monotonic()
        (work / "capture.json").unlink(missing_ok=True)
        command = [Path(config["runtime"]) / "bin/scsynth", "-N", work / "score.osc", "_",
                   work / "full.wav", "48000", "WAV", "float", "-i", "0", "-o", "2",
                   "-m", "131072", "-D", "0", "-V", "-1"]
        execute(command, work / "render.log", cwd=project, env=base_environment, timeout=600)
        save(work / "capture.json", {"inputs_sha256": sha(work / "inputs.json"),
                                     "audio_sha256": sha(work / "full.wav"),
                                     "log_sha256": sha(work / "render.log"),
                                     "command": list(map(str, command)),
                                     "render_seconds": time.monotonic() - started})
        print("Rendered", work / "full.wav", flush=True)

    if args.stage in ("lifecycle", "all"):
        import numpy as np
        from scipy.io import wavfile
        started = time.monotonic()
        (work / "lifecycle.json").unlink(missing_ok=True)
        with Session(work / "live-state") as session:
            env = dict(base_environment,
                       SWI_TEST_SCORE=str(work / "snapshot" / RELATIVE / "score.scd"),
                       SWI_TEST_PORT=str(session.ports[1]), SWI_LIVE_AUDIO=str(work / "live.wav"))
            session.start_audio(env)
            command = [project / "bin/sclang", "-u", str(session.ports[0]), "-D",
                       work / "snapshot" / RELATIVE / "live-check.scd"]
            session.run(command, work / "lifecycle.log", cwd=project, env=env, timeout=120)
        log = (work / "lifecycle.log").read_text()
        if "SWI_LIFECYCLE_PASSED" not in log or "SWI_LIFECYCLE_FAILED" in log:
            raise RuntimeError("live checks did not complete")
        rate, live_audio = wavfile.read(work / "live.wav")
        if rate != 48000 or live_audio.ndim != 2 or live_audio.shape[1] != 2 or not np.isfinite(live_audio).all():
            raise RuntimeError("expected finite stereo 48 kHz live audio")
        live_peak = float(np.max(np.abs(live_audio)))
        if not 0.001 < live_peak < 0.95 or not 7.5 < len(live_audio) / rate < 8.5:
            raise RuntimeError("live audio duration or headroom check failed")
        save(work / "lifecycle.json", {"inputs_sha256": sha(work / "inputs.json"),
                                       "log_sha256": sha(work / "lifecycle.log"),
                                       "audio_sha256": sha(work / "live.wav"),
                                       "audio_peak": live_peak, "audio_seconds": len(live_audio) / rate,
                                       "command": list(map(str, command)),
                                       "lifecycle_seconds": time.monotonic() - started,
                                       "passed": True, "interactive_emacs_keypress": False,
                                       "scope": "24 bars starting at bar 65: loading interruption, reevaluation, invalid range, stop, emergency stop, and natural completion; 8-second live audio capture"})
        print("Live loading, restart, stop and natural-completion checks passed", flush=True)

    if args.stage in ("finish", "all"):
        import numpy as np
        from scipy.io import wavfile
        import warnings
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", wavfile.WavFileWarning)
            rate, audio = wavfile.read(work / "full.wav")
        capture = json.loads((work / "capture.json").read_text())
        if capture["inputs_sha256"] != sha(work / "inputs.json") or capture["audio_sha256"] != sha(work / "full.wav"):
            raise RuntimeError("capture no longer matches its frozen inputs/audio")
        if capture["log_sha256"] != sha(work / "render.log"):
            raise RuntimeError("render log changed after capture")
        if config["score_checks"]["log_sha256"] != sha(work / "checks.log"):
            raise RuntimeError("score check log changed after preparation")
        if rate != 48000 or audio.ndim != 2 or audio.shape[1] != 2 or not np.isfinite(audio).all():
            raise RuntimeError("expected finite stereo 48 kHz audio")
        seconds, peak = len(audio) / rate, float(np.max(np.abs(audio)))
        ending = float(np.max(np.abs(audio[-rate // 2:])))
        if abs(seconds - config["expected_seconds"]) > 0.05 or not 0.001 < peak < 0.95 or ending > 0.0001:
            raise RuntimeError(f"audio verification failed: duration {seconds}, peak {peak}, ending {ending}")
        rms = float(np.sqrt(np.mean(audio.astype(np.float64) ** 2)))
        levels = []
        for bar in range(config["bars"]):
            first = round((0.12 + bar * 4 * 60 / 156) * rate)
            last = round((0.12 + (bar + 1) * 4 * 60 / 156) * rate)
            power = float(np.sqrt(np.mean(audio[first:last].astype(np.float64) ** 2)))
            levels.append(20 * np.log10(max(power, 1e-12)))
        result = dict(status="technically verified listening draft", seconds=seconds,
                      sample_rate=rate, channels=2, peak=peak, peak_dbfs=20 * np.log10(peak),
                      rms_dbfs=20 * np.log10(rms), ending_half_second_peak=ending,
                      bar_rms_dbfs=levels, source=config, audio_sha256=sha(work / "full.wav"),
                      limitations=["Listening feedback determines musical fit.",
                                   "Live checks, when present, cover a selected 24-bar passage and do not simulate interactive Emacs keys or full-song live completion."])
        if (work / "lifecycle.json").exists():
            life = json.loads((work / "lifecycle.json").read_text())
            if life["inputs_sha256"] != sha(work / "inputs.json"):
                raise RuntimeError("lifecycle evidence belongs to different inputs")
            if life["log_sha256"] != sha(work / "lifecycle.log") or life["audio_sha256"] != sha(work / "live.wav"):
                raise RuntimeError("live evidence changed after verification")
            result["lifecycle"] = life
        save(work / "verification.json", result)
        print(json.dumps({key: result[key] for key in ("seconds", "peak_dbfs", "rms_dbfs", "ending_half_second_peak")}))


if __name__ == "__main__":
    main()
