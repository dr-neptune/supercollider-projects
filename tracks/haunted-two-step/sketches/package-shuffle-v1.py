"""Inspect the actual exported score/audio and write same-gain listening stems."""
from collections import Counter
from pathlib import Path
import argparse
import hashlib
import json
import math
import re
import struct
import sys

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
sys.path.insert(0, str(ROOT))
from tools.studio.audio import read_wav, validate_audio


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def osc_string(data, at):
    end = data.index(b"\0", at)
    return data[at:end].decode(), (end + 4) // 4 * 4


def packet(data, timestamp=0):
    if data.startswith(b"#bundle\0"):
        seconds, fraction = struct.unpack_from(">II", data, 8)
        timestamp, at = seconds + fraction / 2**32, 16
        while at < len(data):
            size, = struct.unpack_from(">I", data, at)
            at += 4
            yield from packet(data[at:at + size], timestamp)
            at += size
        return
    address, at = osc_string(data, 0)
    tags, at = osc_string(data, at)
    args = []
    for tag in tags[1:]:
        if tag == "s":
            value, at = osc_string(data, at)
        elif tag in "if":
            value, = struct.unpack_from(">" + tag, data, at)
            at += 4
        elif tag == "b":
            size, = struct.unpack_from(">I", data, at)
            at += 4
            value = {"bytes": size, "sha256": hashlib.sha256(data[at:at + size]).hexdigest()}
            at += (size + 3) // 4 * 4
        else:
            raise ValueError(tag)
        args.append(value)
    yield dict(seconds=timestamp, address=address, args=args)


def read_osc(path):
    data, at, result = path.read_bytes(), 0, []
    while at < len(data):
        size, = struct.unpack_from(">I", data, at)
        at += 4
        result.extend(packet(data[at:at + size]))
        at += size
    assert at == len(data)
    return result


parser = argparse.ArgumentParser()
parser.add_argument("run", type=Path)
args = parser.parse_args()
run = args.run.resolve()
manifest = json.loads((run / "input-manifest.json").read_text())
for path, expected in manifest["source_hashes"].items():
    assert sha(run / "snapshot" / path) == expected, ("Frozen input changed", path)

for name in ["language.log", "render.log"]:
    text = (run / name).read_text()
    assert not re.search(r"ERROR:|FAILURE IN SERVER|exception|alloc failed|nan|inf detected", text, re.I), name
assert "HTS_EXPORTED" in (run / "language.log").read_text()

events = read_osc(run / "score.osc")
notes = [event for event in events if event["address"] == "/s_new" and event["args"][1] >= 3000]
assert len(notes) == 236, len(notes)
for event in notes:
    assert .35 - 1e-6 <= event["seconds"] < .35 + 32 * 60 / 132
loaded = [event["args"][0] for event in events if event["address"] == "/b_allocRead"]
freed = [event["args"][0] for event in events if event["address"] == "/b_free"]
assert loaded == freed == list(range(12))

trace = [line.split("\t") for line in (run / "events.tsv").read_text().splitlines()[1:]]
actual = sorted(notes, key=lambda event: (event["seconds"], event["args"][0]))
expected = sorted(trace, key=lambda row: (float(row[0]), row[2]))
assert len(actual) == len(expected)
for event, row in zip(actual, expected):
    assert abs(event["seconds"] - float(row[0])) < 1e-5
    assert event["args"][0] == row[2]
roles = Counter(row[3] for row in trace)
assert roles["backbeat"] == 16 and roles["chord"] == 16 and roles["bass"] == 32
assert roles["threeStepOrbit"] > 12 and roles["keyRattle"] == 7
backbeats = [float(row[0]) for row in trace if row[3] == "backbeat"]
for index, time in enumerate(backbeats):
    target = .35 + (index // 2 * 4 + [1, 3][index % 2]) * 60 / 132 + .007
    assert abs(time-target) < 1e-6, (time, target)

raw, rate = sf.read(run / "raw-six-channel.wav", always_2d=True)
duration = .35 + 32 * 60 / 132 + 7.2
assert raw.shape[1] == 6 and rate == 48000
assert np.isfinite(raw).all()
assert abs(len(raw)/rate-duration) < 64/rate
sum_error = float(np.max(np.abs(raw[:, :2] - raw[:, 2:4] - raw[:, 4:6])))
assert sum_error < 2e-7

outputs = {}
for name, channel in [("mix", 0), ("drums", 2), ("music", 4)]:
    destination = run / ("haunted-two-step-eight-bars-v1-" + name + ".wav")
    sf.write(destination, raw[:, channel:channel+2], rate, subtype="FLOAT")
    measured = validate_audio(read_wav(destination), expected_seconds=duration,
                              active_range=(.35, .35 + 32 * 60 / 132))
    assert measured["peak"] < .85
    outputs[name] = dict(path=str(destination.relative_to(ROOT)), sha256=sha(destination), **measured)

# Record source state again without replacing the frozen input manifest.
current = {path: sha(ROOT / path) if (ROOT / path).is_file() else None
           for path in manifest["source_hashes"]}
changes = [path for path, original in manifest["source_hashes"].items() if current[path] != original]
evidence = dict(
    track="haunted-two-step", version=1, bpm=132, bars=8, lead_in=.35,
    music_end=.35+32*60/132, release=7.2, expected_seconds=duration,
    question="Does the interweaving sampled groove have the desired loose, haunted shuffle?",
    source="chat:2026-11-08-haunted-two-step-request-after-archangel",
    user_brief="Eight-bar haunted two-step; user especially likes Archangel's shuffling drums and requests drum samples interwoven with SuperCollider rhythms.",
    assistant_choices="132 BPM, F#m9/Dmaj9/Amaj9/E6-9 fields, exact sample crops, bass/vowel notes, 62% sixteenth swing, phrase-gated 3-in-16 cycle, second-half key layer, and mix/effects amounts.",
    source_manifest="input-manifest.json", base_commit=manifest["base_commit"],
    osc_sha256=sha(run / "score.osc"), raw_sha256=sha(run / "raw-six-channel.wav"),
    logs={name: sha(run/name) for name in ["language.log", "render.log"]},
    actual_notes=len(notes), roles=dict(roles), source_buffers_loaded=loaded,
    source_buffers_freed=freed, output_sum_max_error=sum_error,
    gain_compensation_db=0, outputs=outputs, shared_files_changed_since_snapshot=changes,
    scope="Pinned SC 3.14.1 native offline compilation/render and audition-level event/audio checks. No studio adapter exists for this new sketch. No full-song, live Emacs, loading interruption, reevaluation, emergency-stop or runtime-tier result claimed.",
    musical_acceptance="Awaiting the user's first listening response; accepted brief is not acceptance of this take.",
    new_engine_or_sample_acquisition="None; existing recorded kit/break/object/voice sources prepared locally. Restricted machine one-shots remain ignored.",
)
(run / "verification.json").write_text(json.dumps(evidence, indent=2) + "\n")
(run / "actual-score-events.json").write_text(json.dumps(events, indent=2) + "\n")
(TRACK / "docs").mkdir(exist_ok=True)
(TRACK / "docs/shuffle-eight-bars-v1.json").write_text(json.dumps(evidence, indent=2) + "\n")
print(json.dumps(dict(run=str(run), roles=dict(roles), outputs=outputs,
                     source_changes=changes, stem_sum_max_error=sum_error), indent=2))
