"""Retain the accepted sampled drum/kick sound without any earlier pitched backing."""
from pathlib import Path
import hashlib
import json
import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/"tracks/haunted-two-step"


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


v3=TRACK/"renders/stumble-v3-_3mvv5q1"
v4=TRACK/"renders/dub-v4-2olkmo8c"
v5=TRACK/"renders/kick-v5-tp3hu_xa"
drums,rate=sf.read(v3/"haunted-two-step-stumble-v3-drums.wav",always_2d=True)
extra,other_rate=sf.read(v5/"haunted-two-step-filthy-kick-v5-kick-return.wav",always_2d=True)
assert rate==other_rate==48000 and drums.shape==extra.shape and drums.shape[1]==2
v4data=json.loads((v4/"verification.json").read_text())
v5data=json.loads((v5/"verification.json").read_text())
gain=10**((v4data["gain_compensation_db"]+v5data["gain_compensation_db"])/20)
accepted=drums*gain+extra
directory=TRACK/"samples/private-tanzbar"
output=directory/"full-draft-accepted-drums.wav"
sf.write(output,accepted,rate,subtype="FLOAT")
record=dict(purpose="Accepted drum/kick source only for full-song first draft; no pitched backing or V4 wet return embedded.",
            sample_rate=rate,channels=2,seconds=len(accepted)/rate,source_start_seconds=.35,
            eight_bar_seconds=32*60/132,drum_gain=gain,
            source_files={str(p.relative_to(ROOT)):sha(p) for p in [
                v3/"haunted-two-step-stumble-v3-drums.wav",
                v5/"haunted-two-step-filthy-kick-v5-kick-return.wav",
                v4/"verification.json",v5/"verification.json"]},
            output=str(output.relative_to(ROOT)),sha256=sha(output),
            credits="Existing samples/credits-v1.json; recorded Wave Alchemy/CC0 drum and object material, procedural V5 kick noise. Restricted derivative remains local and ignored.")
(TRACK/"samples/full-draft-source-v1.json").write_text(json.dumps(record,indent=2)+"\n")
print(json.dumps(record,indent=2))
