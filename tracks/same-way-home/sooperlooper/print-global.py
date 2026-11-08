#!/usr/bin/env python3
"""Record the global tape performance. Run with `nix develop path:. -c python3 ...`.

Uses a private PipeWire instance and fixed, dedicated OSC ports. The result is
an unnormalized 3-channel WAV (stereo tape + one timing marker), plus a native
SooperLooper session and the performed cue timing log. Sample provenance and
the measured normalization live in samples/same-way-home-tape-global.json.
"""
import os
from pathlib import Path
import shutil
import socket
import struct
import subprocess
import tempfile
import time
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/same-way-home"


def osc(path, *args, port=9986):
    def string(value):
        data = value.encode() + b"\0"
        return data + b"\0" * (-len(data) % 4)
    tags = "," + "".join("s" if isinstance(v, str) else "i" if isinstance(v, int) else "f" for v in args)
    body = b"".join(string(v) if isinstance(v, str) else struct.pack(">i" if isinstance(v, int) else ">f", v) for v in args)
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.sendto(string(path) + string(tags) + body, ("127.0.0.1", port))


def main():
    # Fail before starting any audio process if another copy owns an OSC port.
    for port in (9986, 59920, 59922, 59924):
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as probe:
            probe.bind(("127.0.0.1", port))
    work = Path(tempfile.mkdtemp(prefix="swh-tape-global-print-", dir="/tmp"))
    runtime = Path(tempfile.mkdtemp(prefix="swh-tape-global-pipewire-", dir="/tmp"))
    env = os.environ.copy()
    env.update(PIPEWIRE_RUNTIME_DIR=str(runtime), PIPEWIRE_REMOTE="pipewire-0",
               QT_QPA_PLATFORM="offscreen", SWH_TAPE_WORK=str(work))
    processes, streams = [], []

    def start(args, name):
        stream = (work / name).open("w")
        streams.append(stream)
        proc = subprocess.Popen(args, cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT)
        processes.append(proc)
        return proc

    print(f"Tape print and logs: {work}", flush=True)
    try:
        start(["pipewire"], "pipewire.log")
        deadline = time.monotonic() + 90
        while not (runtime / "pipewire-0").exists():
            if time.monotonic() > deadline:
                raise TimeoutError("Private PipeWire failed to start")
            time.sleep(.05)
        sl = start(["pw-jack", "sooperlooper", "-l", "4", "-c", "2", "-t", "30",
                    "-p", "9986", "-j", "swhGlobalTape"], "looper.log")
        sc = start([str(ROOT / "bin/sclang"), "-u", "59920", "-D",
                    str(TRACK / "sketches/tape-performance.scd")], "language.log")
        while not (work / "ready").exists():
            if sc.poll() is not None or sl.poll() is not None:
                raise RuntimeError(f"Audio process stopped during setup; see {work}")
            if time.monotonic() > deadline:
                raise TimeoutError(f"Audio setup timed out; see {work}")
            time.sleep(.1)
        for source, dest in [("SuperCollider:out_4", "swhGlobalTape:loop0_in_1"),
                             ("SuperCollider:out_5", "swhGlobalTape:loop0_in_2"),
                             ("swhGlobalTape:common_out_1", "SuperCollider:in_1"),
                             ("swhGlobalTape:common_out_2", "SuperCollider:in_2")]:
            subprocess.run(["pw-link", source, dest], env=env, check=True)
        for name, value in [("dry", 0.), ("wet", 1.), ("input_gain", 1.), ("tempo", 116.)]:
            osc("/set", name, value)
        names = ["guitar-loop.wav", "vowel-loop.wav", "global-piano-d5.wav", "global-guitar-ending.wav"]
        for loop, name in enumerate(names):
            osc(f"/sl/{loop}/load_loop", str(TRACK / "samples/tape" / name),
                "osc.udp://127.0.0.1:59920", "/tape/error")
            time.sleep(.15)
            for key, value in [("dry", 0.), ("wet", 0.), ("input_gain", 1.), ("quantize", 0.),
                               ("round", 0.), ("use_common_ins", 0.), ("use_common_outs", 1.),
                               ("fade_samples", 384.), ("feedback", .98 if loop == 1 else .88),
                               ("use_feedback_play", 0.), ("rate", 1.), ("use_rate", 1.)]:
                osc(f"/sl/{loop}/set", key, value)
            osc(f"/sl/{loop}/hit", "mute_on")
        # Include native audio files until successful capture; then point the
        # editable session back to the existing project sources.
        session = TRACK / "sooperlooper/same-way-home-global.slsess"
        osc("/save_session", str(session),
            "osc.udp://127.0.0.1:59920", "/tape/error", 1)
        time.sleep(.3)
        osc("/tape/start", port=59920)
        if sc.wait(timeout=180) != 0:
            raise RuntimeError(f"Tape performance failed; see {work}")
        log = (work / "language.log").read_text()
        if "GLOBAL_TAPE_PRINT_COMPLETE" not in log or "ERROR:" in log or "FAILURE" in log:
            raise RuntimeError(f"Tape performance did not verify; see {work}")
        tree = ET.parse(session)
        for loop, name, wet in zip(tree.findall(".//Looper"), names, [.9, .22, 0, 0]):
            loop.set("loop_audio", str(TRACK / "samples/tape" / name))
            for control in loop.findall("./Controls/Control"):
                if control.get("name") == "wet":
                    control.set("value", str(wet))
        tree.write(session, encoding="unicode", xml_declaration=True)
        for duplicate in session.parent.glob(session.name + "_loop_*.wav"):
            duplicate.unlink()
        print(f"Recorded complete performance: {work / 'raw-tape.wav'}", flush=True)
    finally:
        for proc in reversed(processes):
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
        for stream in streams:
            stream.close()
        shutil.rmtree(runtime)


if __name__ == "__main__":
    main()
