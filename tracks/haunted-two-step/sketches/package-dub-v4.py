"""Verify a strictly additive effects pass and prepare matched V3/V4 listening."""
from pathlib import Path
from datetime import datetime,timezone
import argparse
import hashlib
import json
import math
import re
import shutil
import sys

import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/"tracks/haunted-two-step"
sys.path.insert(0,str(ROOT))
from tools.studio.audio import read_wav,validate_audio


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rms(data):
    return float(np.sqrt(np.mean(data*data)))


parser=argparse.ArgumentParser()
parser.add_argument("run",type=Path)
run=parser.parse_args().run.resolve()
manifest=json.loads((run/"input-manifest.json").read_text())
for name,record in manifest["inputs"].items():
    assert sha(run/"inputs"/name)==record["sha256"],name
for relative,expected in manifest["source_hashes"].items():
    assert sha(run/"snapshot"/relative)==expected,relative
assert sha(run/"inputs/v3-six-channel.wav")==manifest["packed_input_sha256"]
assert sha(run/"throw-cues.scd")==manifest["cue_source_sha256"]
for name in ["language.log","render.log"]:
    assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan|inf detected",
                         (run/name).read_text(),re.I),name
assert "HTS_DUB_V4_EXPORTED" in (run/"language.log").read_text()
source,rate=sf.read(run/"inputs/v3-six-channel.wav",always_2d=True)
raw,raw_rate=sf.read(run/"raw-six-channel.wav",always_2d=True)
assert rate==raw_rate==48000 and source.shape[1]==raw.shape[1]==6
assert np.isfinite(raw).all()
offset=round(.1*rate)
take=raw[offset:offset+len(source)]
assert take.shape==source.shape
assert np.array_equal(take[:,2:4],source[:,:2]),"Dry V3 performance changed"
addition_error=float(np.max(np.abs(take[:,:2]-take[:,2:4]-take[:,4:6])))
assert addition_error<2e-7
assert np.array_equal(take[:round(1.9*rate),:2],take[:round(1.9*rate),2:4])
active=slice(round(.35*rate),round((.35+32*60/132)*rate))
reference=take[:,2:4]
gain=rms(reference[active])/rms(take[active,:2])
gain_db=20*math.log10(gain)
candidate=take[:,:2]*gain
wet=take[:,4:6]*gain
assert abs(rms(candidate[active])-rms(reference[active]))<1e-10
assert np.max(np.abs(candidate))<.85
gap=np.zeros((round(.8*rate),2))
comparison=np.concatenate([reference,gap,candidate])
outputs={}
for name,data in [("mix",candidate),("effects",wet),("reference",reference),("before-after",comparison)]:
    path=run/("haunted-two-step-dub-v4-"+name+".wav")
    if path.exists():
        saved,saved_rate=sf.read(path,always_2d=True)
        assert saved_rate==rate and np.array_equal(saved,data.astype(np.float32))
    else:
        sf.write(path,data,rate,subtype="FLOAT")
    metrics=validate_audio(read_wav(path),expected_seconds=len(data)/rate,
                           active_range=(.35,.35+32*60/132))
    outputs[name]=dict(path=str(path.relative_to(ROOT)),sha256=sha(path),**metrics)
wet_peak=np.max(np.abs(wet),axis=1)
audible=np.flatnonzero(wet_peak>1e-4)
assert len(audible)>100
cues=json.loads((run/"throw-cues.json").read_text())
assert len(cues["cues"])==12 and len(cues["annotations"])==6
changes=[relative for relative,expected in manifest["source_hashes"].items()
         if not (ROOT/relative).is_file() or sha(ROOT/relative)!=expected]
evidence=dict(
    created_utc=datetime.now(timezone.utc).isoformat(),track="haunted-two-step",version=4,
    bpm=132,bars=8,seconds=len(source)/rate,music_start=.35,music_end=.35+32*60/132,
    user_feedback=manifest["feedback"],source_reference=manifest["source_reference"],
    base_commit=manifest["base_commit"],input_manifest="input-manifest.json",
    dry_reference_sample_identical_to_v3=True,source_playback_offset_seconds=.1,
    candidate_equals_dry_plus_new_effects_max_error=addition_error,
    exact_dry_before_1_9_seconds=True,first_effect_above_1e_4_seconds=float(audible[0])/rate,
    wet_active_rms_relative_dry_db=20*math.log10(rms(take[active,4:6])/rms(reference[active])),
    gain_compensation_db=gain_db,reference_gain_db=0,
    matching="Single candidate gain matches V3 active-passage stereo RMS; wet diagnostic receives the same gain. Equal measured level does not establish equal perceived loudness.",
    comparison_second_pass_seconds=(len(reference)+len(gap))/rate,
    second_pass_groove_seconds=(len(reference)+len(gap))/rate+.35+.0035,
    assistant_choices="Four selected backbeat throws into dark drifting cross-feedback echoes, two lower pitched music blooms, ducked wet return, exact automation/windows/levels. Original V3 timing, dynamics, tone, melody and bass remain in the bit-identical dry input.",
    settings=dict(seed=64192,drum_feed_band_hz=[550,4200],music_feed_band_hz=[430,3200],
        primary_delays_seconds=[.340909,.227273],feedback_base=.56,feedback_warp_depth=.10,
        primary_return_band_hz=[330,3100],drift_sine_seconds=.0013,drift_noise_seconds=.0008,
        lower_pitch_semitones=-12,pitch_warp_semitones=.55,grain_window_seconds=.11,
        secondary_delays_seconds=[.227273,.681818],secondary_feedback=.38,
        secondary_return_band_hz=[260,2400],room_t60=3.1,wet_level=1.8,
        duck_minimum=.5,output_fade_seconds=.65,final_quiet_seconds=.55),
    effect_cues=cues,outputs=outputs,source_changes_since_freeze=changes,
    source_sha256=manifest["packed_input_sha256"],raw_sha256=sha(run/"raw-six-channel.wav"),
    osc_sha256=sha(run/"score.osc"),packager_sha256=sha(Path(__file__)),
    logs={name:sha(run/name) for name in ["language.log","render.log"]},
    failed_attempt=manifest.get("failed_export_attempt"),
    export_correction=manifest.get("correction"),
    scope="Pinned SC3.14.1 native offline effect export/render; exact dry identity and additive-return checks; finite stereo48kfloat/duration/headroom/tail/matched-level checks. No supported studio preview/compare adapter, full-song/live/Emacs/loading/reevaluation/emergency-stop/runtime-tier claim.",
    musical_acceptance="V3 groove received positive feedback and is preserved. V4 effect type/amount awaits listening; specific settings are assistant choices.",
    rights="Existing V3 sample/voice credits apply; no new sample, library, engine or plugin acquisition. Restricted raw one-shots stay local and ignored.",
)
(run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
(TRACK/"docs/dub-character-eight-bars-v4.json").write_text(json.dumps(evidence,indent=2)+"\n")
shutil.copy2(Path(__file__),run/"package-dub-v4.py")
print(json.dumps(dict(gain_compensation_db=gain_db,first_echo_seconds=evidence["first_effect_above_1e_4_seconds"],
                     wet_relative_db=evidence["wet_active_rms_relative_dry_db"],dry_exact=True,
                     addition_error=addition_error,outputs=outputs,source_changes=changes),indent=2))
