"""Verify actual kick events, retained V4 audio and the matched listening files."""
from pathlib import Path
from datetime import datetime,timezone
import argparse
import hashlib
import json
import math
import re
import shutil
import struct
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


def string(data,at):
    end=data.index(b"\0",at)
    return data[at:end].decode(),(end+4)//4*4


def packet(data,time=0):
    if data.startswith(b"#bundle\0"):
        sec,frac=struct.unpack_from(">II",data,8)
        at,time=16,sec+frac/2**32
        while at<len(data):
            size,=struct.unpack_from(">I",data,at);at+=4
            yield from packet(data[at:at+size],time);at+=size
        return
    address,at=string(data,0);tags,at=string(data,at);args=[]
    for tag in tags[1:]:
        if tag=="s":value,at=string(data,at)
        elif tag in "if":value,=struct.unpack_from(">"+tag,data,at);at+=4
        elif tag=="b":
            size,=struct.unpack_from(">I",data,at);at+=4
            value={"bytes":size,"sha256":hashlib.sha256(data[at:at+size]).hexdigest()};at+=(size+3)//4*4
        else:raise ValueError(tag)
        args.append(value)
    yield dict(seconds=time,address=address,args=args)


parser=argparse.ArgumentParser();parser.add_argument("run",type=Path)
run=parser.parse_args().run.resolve()
manifest=json.loads((run/"input-manifest.json").read_text())
for name,record in manifest["inputs"].items():assert sha(run/"inputs"/name)==record["sha256"],name
for relative,expected in manifest["source_hashes"].items():assert sha(run/"snapshot"/relative)==expected,relative
assert sha(run/"kick-cues.scd")==manifest["cue_source_sha256"]
for name in ["language.log","render.log"]:
    assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan|inf detected",(run/name).read_text(),re.I),name
assert "HTS_FILTHY_KICK_V5_EXPORTED" in (run/"language.log").read_text()
credits=json.loads((run/"inputs/sample-credits.json").read_text())
assert next(r["sha256"] for r in credits["files"] if r["name"]=="kick")==sha(run/"inputs/kick.wav")
data,at,events=(run/"score.osc").read_bytes(),0,[]
while at<len(data):
    size,=struct.unpack_from(">I",data,at);at+=4
    events.extend(packet(data[at:at+size]));at+=size
assert at==len(data)
notes=sorted([e for e in events if e["address"]=="/s_new" and e["args"][0]=="htsKickFilthV5"],key=lambda e:e["seconds"])
cues=json.loads((run/"kick-cues.json").read_text())
assert len(notes)==len(cues["annotations"])==26
for note,cue in zip(notes,cues["annotations"]):
    controls=dict(zip(note["args"][4::2],note["args"][5::2]))
    assert abs(note["seconds"]-(.1+cue["seconds"]))<1e-6
    for name in ["amp","rate","tail"]:assert abs(controls[name]-cue[name])<1e-6
    assert controls["seed"]==71000+cue["source_node"]
assert [e["args"][0] for e in events if e["address"]=="/b_allocRead"]==[0,1]
assert [e["args"][0] for e in events if e["address"]=="/b_free"]==[0,1]
source,rate=sf.read(run/"inputs/v4-delivered-mix.wav",always_2d=True)
raw,raw_rate=sf.read(run/"raw-six-channel.wav",always_2d=True)
assert rate==raw_rate==48000 and source.shape[1]==2 and raw.shape[1]==6
assert np.isfinite(raw).all()
take=raw[4800:4800+len(source)]
assert take.shape==(len(source),6) and np.array_equal(take[:,2:4],source)
addition_error=float(np.max(np.abs(take[:,:2]-take[:,2:4]-take[:,4:6])))
assert addition_error<2e-7
active=slice(round(.35*rate),round((.35+32*60/132)*rate))
gain=rms(source[active])/rms(take[active,:2]);gain_db=20*math.log10(gain)
candidate=take[:,:2]*gain;layer=take[:,4:6]*gain
assert np.max(np.abs(candidate))<.85
assert abs(rms(candidate[active])-rms(source[active]))<1e-10
first=cues["annotations"][0]["seconds"]
late=rms(layer[round((first+.30)*rate):round((first+.50)*rate)])
assert late>1e-4,"No measurable added late decay"
gap=np.zeros((round(.8*rate),2));comparison=np.concatenate([source,gap,candidate])
outputs={}
for name,audio in [("mix",candidate),("kick-return",layer),("reference",source),("before-after",comparison)]:
    path=run/("haunted-two-step-filthy-kick-v5-"+name+".wav")
    if path.exists():
        saved,sr=sf.read(path,always_2d=True);assert sr==rate and np.array_equal(saved,audio.astype(np.float32))
    else:sf.write(path,audio,rate,subtype="FLOAT")
    metrics=validate_audio(read_wav(path),expected_seconds=len(audio)/rate,active_range=(.35,.35+32*60/132))
    outputs[name]=dict(path=str(path.relative_to(ROOT)),sha256=sha(path),**metrics)
changes=[relative for relative,expected in manifest["source_hashes"].items()
         if not (ROOT/relative).is_file() or sha(ROOT/relative)!=expected]
evidence=dict(
    created_utc=datetime.now(timezone.utc).isoformat(),track="haunted-two-step",version=5,
    bpm=132,bars=8,seconds=len(source)/rate,music_start=.35,music_end=.35+32*60/132,
    user_feedback=manifest["feedback"],source_reference=manifest["source_reference"],base_commit=manifest["base_commit"],
    input_manifest="input-manifest.json",dry_v4_reference_sample_identical=True,source_playback_offset_seconds=.1,
    addition_max_error=addition_error,actual_kick_events=26,kick_cues=cues,
    first_added_tail_300_500ms_rms=late,gain_compensation_db=gain_db,reference_gain_db=0,
    matching="Single gain matches V4 active-passage stereo RMS; added-kick diagnostic shares that gain. Equal measured RMS does not establish equal perceived loudness.",
    comparison_second_pass_seconds=(len(source)+len(gap))/rate,second_pass_groove_seconds=(len(source)+len(gap))/rate+.3535,
    assistant_choices="Kick-locked additive sample-excited resonant body, filtered pink-noise rasp and soft drive. Original V4 kick attacks/performance/dub effects remain in the exact dry recording. Exact amounts and tail lengths are listening proposals.",
    settings=dict(layer_level=.55,added_layer_arrival_seconds=.008,arrival_rise_seconds=.004,
        pink_noise_amplitude=.18,noise_filter_start_hz=1700,noise_filter_end_hz=280,noise_filter_seconds=.14,
        noise_decay_seconds=.15,noise_rq=.8,resonator_hz=[108,161,283],resonator_t60=[1.2,.8,.5],
        resonator_excitation=.09,resonator_levels=[1,.3,.15],dry_drive=4.5,mode_drive=2.6,noise_drive=3.4,
        saturation_divisor=3.2,return_highpass_hz=62,return_lowpass_start_hz=1350,return_lowpass_end_hz=330,
        filter_decay_seconds=.29,tail_range_seconds=[min(c[3] for c in cues["cues"]),max(c[3] for c in cues["cues"])],
        tail_rule="min(.52,max(.22,next kick gap-.035)); last kick gap1s",hold_seconds=.08,release_curve=-1.8,
        seeds="71000 plus original V3 kick node ID"),
    outputs=outputs,source_changes_since_freeze=changes,prior_undelivered_take=manifest.get("prior_undelivered_take"),
    tail_revision=manifest.get("tail_revision"),osc_sha256=sha(run/"score.osc"),raw_sha256=sha(run/"raw-six-channel.wav"),
    logs={name:sha(run/name) for name in ["language.log","render.log"]},packager_sha256=sha(Path(__file__)),
    scope="Pinned SC3.14.1 native offline export/render; actual26 kick event/amp/rate/tail/seed checks, two buffer allocations/frees, exact V4 dry identity/additive return, finite stereo48kfloat/duration/headroom/ending and level-match checks. No supported studio preview/compare adapter or whole-song/live/Emacs/loading/reevaluation/emergency-stop/runtime-tier claim.",
    musical_acceptance="V4 dub effects accepted; V5 kick noise/body/decay awaits user listening.",
    rights="Existing Wave Alchemy kick and V4 recording; source credits apply. Restricted kick remains local/ignored. Noise is procedural. No new source, library, plugin or engine.",
)
(run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
(run/"actual-score-events.json").write_text(json.dumps(events,indent=2)+"\n")
(TRACK/"docs/filthy-kick-eight-bars-v5.json").write_text(json.dumps(evidence,indent=2)+"\n")
shutil.copy2(Path(__file__),run/"package-filthy-kick-v5.py")
print(json.dumps(dict(gain_compensation_db=gain_db,kicks=26,dry_exact=True,late_kick_rms=late,
                     addition_error=addition_error,outputs=outputs,source_changes=changes),indent=2))
