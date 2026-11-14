"""Check the actual V3 event changes and pair new drums with frozen V1 music."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import struct

import numpy as np
import soundfile as sf


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def string(data, at):
    end = data.index(b"\0", at)
    return data[at:end].decode(), (end + 4) // 4 * 4


def packet(data, time=0):
    if data.startswith(b"#bundle\0"):
        seconds, fraction = struct.unpack_from(">II", data, 8)
        at, time = 16, seconds + fraction / 2**32
        while at < len(data):
            size, = struct.unpack_from(">I", data, at)
            at += 4
            yield from packet(data[at:at+size], time)
            at += size
        return
    address, at = string(data, 0)
    tags, at = string(data, at)
    args = []
    for tag in tags[1:]:
        if tag == "s":
            value, at = string(data, at)
        elif tag in "if":
            value, = struct.unpack_from(">"+tag, data, at)
            at += 4
        elif tag == "b":
            size, = struct.unpack_from(">I", data, at)
            at += 4
            value = {"bytes": size, "sha256": hashlib.sha256(data[at:at+size]).hexdigest()}
            at += (size+3)//4*4
        else:
            raise ValueError(tag)
        args.append(value)
    yield dict(seconds=time, address=address, args=args)


def read_osc(path):
    data, at, events = path.read_bytes(), 0, []
    while at < len(data):
        size, = struct.unpack_from(">I", data, at)
        at += 4
        events.extend(packet(data[at:at+size]))
        at += size
    assert at == len(data)
    return events


parser = argparse.ArgumentParser()
parser.add_argument("run", type=Path)
run = parser.parse_args().run.resolve()
manifest = json.loads((run/"input-manifest.json").read_text())
for name, record in manifest["inputs"].items():
    assert sha(run/"inputs"/name) == record["sha256"], name
for name in ["drums-language.log", "drums-render.log"]:
    assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan|inf detected",
                         (run/name).read_text(), re.I), name
assert "HTS_STUMBLE_V3_EXPORTED" in (run/"drums-language.log").read_text()
old = read_osc(run/"inputs/v1-score.osc")
new = read_osc(run/"drums-score.osc")
old_nodes = {e["args"][1]: e for e in old if e["address"] == "/s_new"}
new_nodes = {e["args"][1]: e for e in new if e["address"] == "/s_new"}
assert old_nodes.keys() == new_nodes.keys()
assert [e["args"] for e in old if e["address"] == "/d_recv"] == [
    e["args"] for e in new if e["address"] == "/d_recv"]
assert len([n for n in new_nodes if n >= 3000]) == 236
changes = []
for node, after in new_nodes.items():
    before = old_nodes[node]
    assert before["args"][0] == after["args"][0]
    if after["args"][0] != "htsHitV1":
        assert before == after, ("Non-drum event changed", node)
        continue
    a, b = before["args"].copy(), after["args"].copy()
    index = a.index("amp")+1
    old_amp, new_amp = a[index], b[index]
    b[index] = old_amp
    assert a == b, ("Drum control other than amplitude changed", node)
    delta = after["seconds"]-before["seconds"]
    ratio = new_amp/old_amp
    assert -.026 < delta < .041 and .50 < ratio < 1.25
    assert .35-1e-7 <= after["seconds"] < .35+32*60/132
    changes.append(dict(node=node,buffer=a[a.index("buf")+1],old_seconds=before["seconds"],
                        new_seconds=after["seconds"],delta_ms=delta*1000,
                        old_amp=old_amp,new_amp=new_amp,amplitude_ratio=ratio))
assert len(changes) == 175
assert sum(abs(c["delta_ms"]) > 1 for c in changes) > 150
assert sum(abs(c["amplitude_ratio"]-1) > .05 for c in changes) > 140
original, rate = sf.read(run/"inputs/v1-original-six-channel.wav", always_2d=True)
rhythm, new_rate = sf.read(run/"rhythm-six-channel.wav", always_2d=True)
assert rate == new_rate == 48000 and original.shape == rhythm.shape
assert original.shape[1] == 6 and np.isfinite(rhythm).all()
combined = np.concatenate([rhythm[:,2:4]+original[:,4:6], rhythm[:,2:4], original[:,4:6]], axis=1)
destination = run/"stumble-with-frozen-music-six-channel.wav"
sf.write(destination,combined,rate,subtype="FLOAT")
saved, _ = sf.read(destination, always_2d=True)
assert np.array_equal(saved[:,4:6],original[:,4:6])
assert not np.array_equal(saved[:,2:4],original[:,2:4])
report = dict(drum_events=len(changes),musical_events=236,non_drum_events_unchanged=True,
              source_synthdefs_unchanged=True,frozen_music_identical=True,
              source_sha256=sha(destination),changes=changes,
              timing_range_ms=[min(c["delta_ms"] for c in changes),max(c["delta_ms"] for c in changes)],
              mean_absolute_shift_ms=float(np.mean([abs(c["delta_ms"]) for c in changes])),
              amplitude_ratio_range=[min(c["amplitude_ratio"] for c in changes),max(c["amplitude_ratio"] for c in changes)])
(run/"timing-dynamics-checks.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps({k:v for k,v in report.items() if k != "changes"},indent=2))
