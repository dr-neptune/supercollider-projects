"""Freeze, render and audit the short harmonic/density listening alternative."""
from pathlib import Path
from collections import Counter
from datetime import datetime, timezone
import argparse
import hashlib
import json
import math
import os
import re
import shutil
import struct
import subprocess
import tempfile

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
BEAT = 60 / 132
LENGTH = .35 + 32 * BEAT + 7.2


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def osc_string(data, at):
    end = data.index(b"\0", at)
    return data[at:end].decode(), (end + 4) // 4 * 4


def decode(data, time=0):
    if data.startswith(b"#bundle\0"):
        seconds, fraction = struct.unpack_from(">II", data, 8)
        at, time = 16, seconds + fraction / 2**32
        while at < len(data):
            size, = struct.unpack_from(">I", data, at)
            at += 4
            yield from decode(data[at:at+size], time)
            at += size
        return
    address, at = osc_string(data, 0)
    tags, at = osc_string(data, at)
    args = []
    for tag in tags[1:]:
        if tag == "s":
            value, at = osc_string(data, at)
        elif tag in "if":
            value, = struct.unpack_from(">"+tag, data, at)
            at += 4
        elif tag == "b":
            size, = struct.unpack_from(">I", data, at)
            at += 4
            value = data[at:at+size]
            at += (size+3)//4*4
        else:
            raise ValueError(tag)
        args.append(value)
    assert at == len(data)
    yield dict(seconds=time, address=address, args=args)


def read_osc(path):
    data, at, events = path.read_bytes(), 0, []
    while at < len(data):
        size, = struct.unpack_from(">I", data, at)
        at += 4
        events.extend(decode(data[at:at+size]))
        at += size
    assert at == len(data)
    return events


def enc_string(value):
    data = value.encode()+b"\0"
    return data+b"\0"*((-len(data))%4)


def encode(address, args):
    tags, data = ",", b""
    for value in args:
        if isinstance(value, str):
            tags += "s"
            data += enc_string(value)
        elif isinstance(value, bytes):
            tags += "b"
            data += struct.pack(">I",len(value))+value+b"\0"*((-len(value))%4)
        elif isinstance(value, int):
            tags += "i"
            data += struct.pack(">i", value)
        else:
            tags += "f"
            data += struct.pack(">f", value)
    return enc_string(address)+enc_string(tags)+data


def write_osc(path, events):
    with path.open("wb") as file:
        for event in sorted(events, key=lambda e:e["seconds"]):
            time = event["seconds"]
            seconds = math.floor(time)
            fraction = round((time-seconds)*2**32)
            msg = encode(event["address"],event["args"])
            bundle = b"#bundle\0"+struct.pack(">II",seconds,fraction)+struct.pack(">I",len(msg))+msg
            file.write(struct.pack(">I",len(bundle))+bundle)


def controls(event):
    return dict(zip(event["args"][4::2], event["args"][5::2]))


def run_command(run, label, command, env=None):
    with (run/(label+".log")).open("w") as file:
        result = subprocess.run(command,cwd=ROOT,env=env,stdout=file,stderr=subprocess.STDOUT,timeout=180)
    log = (run/(label+".log")).read_text()
    assert result.returncode == 0, (label,result.returncode,log[-2500:])
    assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan detected|inf detected",log,re.I),(label,log[-2500:])
    print(label+" complete",flush=True)


def render(run, stem, channels):
    run_command(run,stem+"-render",[
        "nix","--extra-experimental-features","nix-command flakes","develop","--impure",
        "--file","nix/runtime.nix","--argstr","projectRoot",str(ROOT),"devShell","-c",
        "scsynth","-m","65536","-N",str(run/(stem+".osc")),"_",str(run/(stem+".wav")),
        "48000","WAV","float","-i","0","-o",str(channels),"-D","0"])


def compile_score(run, stem, entry, variables):
    env = dict(os.environ,QT_QPA_PLATFORM="offscreen",**{k:str(v) for k,v in variables.items()})
    run_command(run,stem+"-language",[str(ROOT/"bin/sclang"),"-D",str(entry)],env)


def audio(path, channels=None, seconds=None):
    data, rate = sf.read(path,always_2d=True)
    assert rate == 48000 and np.isfinite(data).all(),path
    if channels is not None:
        assert data.shape[1] == channels,(path,data.shape)
    if seconds is not None:
        assert abs(len(data)/rate-seconds)<.004,(path,len(data)/rate,seconds)
    assert np.max(abs(data)) > .001,path
    return data


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--run",type=Path)
    args=parser.parse_args()
    run=args.run or Path(tempfile.mkdtemp(prefix="cohesion-v2-",dir=TRACK/"renders"))
    run=run.resolve()
    run.mkdir(parents=True,exist_ok=True)
    print("RUN "+str(run),flush=True)
    snapshot=run/"snapshot"
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip(),
        source_reference="chat:2026-11-08-full-v1-misaligned-melody-arpeggiation-more-space",
        passage="full-song V1 bars9–16, first complete refrain; fresh FX initialization for both auditions",
        bpm=132,bars=8,lead=.35,tail=7.2,source_hashes={},frozen_hashes={},commands_scope="offline audition")

    def freeze(path):
        path=path.resolve()
        rel=path.relative_to(ROOT)
        destination=snapshot/rel
        if not destination.exists():
            destination.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(path,destination)
            manifest["source_hashes"][str(rel)]=sha(path)
            manifest["frozen_hashes"][str(rel)]=sha(destination)
        return destination

    for path in [ROOT/"bin/sclang",ROOT/"flake.nix",ROOT/"flake.lock",
                 TRACK/"parts/full-draft-voices-v1.scd",TRACK/"parts/full-draft-form-v1.scd",
                 TRACK/"parts/cohesion-voices-v2.scd",TRACK/"sketches/full-song-v1.scd",
                 TRACK/"sketches/cohesion-eight-bars-v2.scd",TRACK/"sketches/worn-shuffle-eight-bars-v2.scd",
                 TRACK/"samples/credits-v1.json",Path(__file__),TRACK/"docs/cohesion-eight-bars-v2.md"]:
        freeze(path)
    for path in (ROOT/"nix").rglob("*"):
        if path.is_file():freeze(path)
    for path in (TRACK/"samples").rglob("*.wav"):
        freeze(path)
    v3=TRACK/"renders/stumble-v3-_3mvv5q1"
    v5=TRACK/"renders/kick-v5-tp3hu_xa"
    source=read_osc(freeze(v3/"drums-score.osc"))
    hits=[e for e in source if e["address"]=="/s_new" and e["args"][0]=="htsHitV1"]
    assert len(hits)==175
    # Pair existing role/timing records to actual node ids; never infer a pushed
    # bar-opening kick's bar from a rounded floating-point time.
    rows=[line.split("\t") for line in freeze(v3/"events.tsv").read_text().splitlines()[1:]]
    roles={}
    for event in hits:
        matches=[r for r in rows if r[2]=="htsHitV1" and abs(float(r[0])-event["seconds"])<1e-7
                 and int(re.search(r"\bbuf, (\d+)",r[4]).group(1))==controls(event)["buf"]]
        assert len(matches)==1,(event["seconds"],matches)
        roles[event["args"][1]]=matches[0][3]
    selected=[]
    for bar in range(8):
        in_bar=[e for e in hits if abs(((e["seconds"]-.35)/BEAT)-bar*4)<.075 or
                bar*4+.075<((e["seconds"]-.35)/BEAT)<(bar+1)*4-.075]
        by_role=lambda role:sorted([e for e in in_bar if roles[e["args"][1]]==role],key=lambda e:e["seconds"])
        kicks=by_role("kick")
        selected += [kicks[0], min(kicks[1:],key=lambda e:abs((e["seconds"]-.35)/BEAT-bar*4-2.5))]
        selected += by_role("backbeat")
        selected += by_role("clap")[1:2]
        hats=by_role("shuffledHat")
        selected += [hats[i] for i in [0,2,4,6] if i<len(hats)]
        if bar%2:
            selected += by_role("breakAnswer")[:1]
        if bar in [3,7]:
            selected += by_role("openHat")[:1]+by_role("keyRattle")[:1]
        if bar==7:
            selected += by_role("ghostSnare")[:1]
    ids={e["args"][1] for e in selected}
    assert len(ids)==len(selected)
    kickids={e["args"][1] for e in selected if roles[e["args"][1]]=="kick"}
    assert len(kickids)==16
    filtered=[]
    for event in source:
        if event["address"]=="/s_new" and event["args"][1]>=3000 and event["args"][1] not in ids:
            continue
        if event["address"]=="/b_allocRead":
            event=dict(event,args=event["args"].copy())
            event["args"][1]=str(freeze(Path(event["args"][1])))
        filtered.append(event)
    write_osc(run/"sparse-dry.osc",filtered)
    actual=[e for e in read_osc(run/"sparse-dry.osc") if e["address"]=="/s_new" and e["args"][0]=="htsHitV1"]
    assert sorted(actual,key=lambda e:e["args"][1])==sorted(selected,key=lambda e:e["args"][1])
    render(run,"sparse-dry",6)
    compile_score(run,"sparse-worn",snapshot/"tracks/haunted-two-step/sketches/worn-shuffle-eight-bars-v2.scd",
                  dict(HTS_MUD_OSC=run/"sparse-worn.osc",HTS_SOURCE_RAW=run/"sparse-dry.wav"))
    render(run,"sparse-worn",8)
    kicksource=read_osc(freeze(v5/"score.osc"))
    kickfiltered=[]
    for event in kicksource:
        if event["address"]=="/s_new" and event["args"][0]=="htsKickFilthV5":
            if controls(event)["seed"]-71000 not in kickids:continue
        if event["address"]=="/b_allocRead":
            event=dict(event,args=event["args"].copy())
            event["args"][1]=str(freeze(Path(event["args"][1])))
        kickfiltered.append(event)
    write_osc(run/"sparse-kick.osc",kickfiltered)
    newkick=[e for e in read_osc(run/"sparse-kick.osc") if e["address"]=="/s_new" and e["args"][0]=="htsKickFilthV5"]
    oldkick=[e for e in kicksource if e["address"]=="/s_new" and e["args"][0]=="htsKickFilthV5" and controls(e)["seed"]-71000 in kickids]
    assert newkick==oldkick and len(newkick)==16
    render(run,"sparse-kick",6)
    worn=audio(run/"sparse-worn.wav",8)
    added=audio(run/"sparse-kick.wav",6)
    assert worn.shape[0]==added.shape[0]
    v3gain=json.loads(freeze(v3/"verification.json").read_text())["gain_compensation_db"]
    v4gain=json.loads(freeze(TRACK/"renders/dub-v4-2olkmo8c/verification.json").read_text())["gain_compensation_db"]
    v5gain=json.loads(freeze(v5/"verification.json").read_text())["gain_compensation_db"]
    gain_drums=10**((v3gain+v4gain+v5gain)/20)
    gain_added=10**(v5gain/20)
    # Both processors have a100ms setup; recover original musical timeline.
    n=round(22.096*48000)
    sparse=worn[4800:4800+n,4:6]*gain_drums+added[4800:4800+n,4:6]*gain_added
    drumfile=run/"cohesion-sparse-drums-v2.wav"
    sf.write(drumfile,sparse,48000,subtype="FLOAT")
    compile_score(run,"candidate",snapshot/"tracks/haunted-two-step/sketches/cohesion-eight-bars-v2.scd",
        dict(HTS_COHESION_OSC=run/"candidate.osc",HTS_COHESION_DRUMS=drumfile,HTS_COHESION_TRACE=run/"candidate-events.tsv"))
    render(run,"candidate",6)
    compile_score(run,"reference",snapshot/"tracks/haunted-two-step/sketches/full-song-v1.scd",
        dict(HTS_FULL_OSC=run/"reference.osc",HTS_FULL_EVENTS=run/"reference-events.tsv",HTS_FULL_START_BAR=9,HTS_FULL_BARS=8))
    render(run,"reference",4)
    candidate=audio(run/"candidate.wav",6,LENGTH)
    reference=audio(run/"reference.wav",4,LENGTH)
    assert candidate.shape[0]==reference.shape[0]
    assert np.max(abs(candidate[:,:2]-(candidate[:,2:4]+candidate[:,4:6])))<2e-6
    actualscore=read_osc(run/"candidate.osc")
    arps=[e for e in actualscore if e["address"]=="/s_new" and e["args"][0]=="htsArpV2"]
    pads=[e for e in actualscore if e["address"]=="/s_new" and e["args"][0]=="htsPadV2"]
    bass=[e for e in actualscore if e["address"]=="/s_new" and e["args"][0]=="htsBassV1"]
    assert len(arps)==24 and len(pads)==16 and len(bass)==12
    chord_pcs=[{6,9,1,4},{2,6,9,1},{9,1,4,8},{4,8,11,6}]
    for event in arps+pads+bass:
        field=min(3,int((event["seconds"]-.35+.00001)//(8*BEAT)))
        midi=round(69+12*math.log2(controls(event)["freq"]/440))
        assert midi%12 in chord_pcs[field],(field,midi)
        if event in pads:
            assert event["seconds"]+.28+controls(event)["hold"]+.38<.35+(field+1)*8*BEAT
    for field in range(4):
        for offset in [0,4]:
            assert any(abs(e["seconds"]-(.35+(field*8+offset)*BEAT))<1e-6 for e in arps)
    loaded=[e["args"][0] for e in actualscore if e["address"]=="/b_allocRead"]
    freed=[e["args"][0] for e in actualscore if e["address"]=="/b_free"]
    assert sorted(loaded)==sorted(freed)==list(range(13))
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    rms=lambda a:float(np.sqrt(np.mean(a*a)))
    # Both mixes target the old master's first-refrain RMS, with shared ceiling.
    target=.12959*10**(.46874865/20)
    ref_gain=target/rms(reference[active,:2])
    cand_gain=target/rms(candidate[active,:2])
    ceiling=min(1,.84/max(np.max(abs(reference[:,:2]))*ref_gain,np.max(abs(candidate[:,:2]))*cand_gain))
    ref_gain*=ceiling
    cand_gain*=ceiling
    outputs={}
    def deliver(name,data):
        path=run/name
        sf.write(path,data,48000,subtype="FLOAT")
        saved=audio(path,2)
        peak=float(np.max(abs(saved)))
        ending=float(np.max(abs(saved[-24000:])))
        assert peak<.86 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(path.relative_to(ROOT)),sha256=sha(path),seconds=len(saved)/48000,
                           channels=2,rate=48000,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver("haunted-two-step-cohesion-v2-mix.wav",candidate[:,:2]*cand_gain)
    deliver("haunted-two-step-cohesion-v2-pitched.wav",candidate[:,4:6]*cand_gain)
    deliver("haunted-two-step-cohesion-v2-drums.wav",candidate[:,2:4]*cand_gain)
    deliver("haunted-two-step-full-v1-refrain-reference.wav",reference[:,:2]*ref_gain)
    gap=np.zeros((round(.8*48000),2))
    deliver("haunted-two-step-cohesion-v2-before-after.wav",np.concatenate([reference[:,:2]*ref_gain,gap,candidate[:,:2]*cand_gain]))
    manifest["frozen_hashes"]["generated/cohesion-sparse-drums-v2.wav"]=sha(drumfile)
    for rel,expected in manifest["source_hashes"].items():
        assert sha(ROOT/rel)==expected,("Source changed during render",rel)
        assert sha(snapshot/rel)==manifest["frozen_hashes"][rel],rel
    (run/"input-manifest.json").write_text(json.dumps(manifest,indent=2)+"\n")
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=manifest["source_reference"],base_commit=manifest["base_commit"],
        bpm=132,bars=8,source_passage="original full V1 bars9–16",music_start=.35,music_end=.35+32*BEAT,
        progression=["F#m7","Dmaj7","Amaj7","E(add9)"],
        original_drum_events=175,retained_drum_events=len(actual),retained_role_counts=dict(Counter(roles[e["args"][1]] for e in actual)),
        drum_event_controls_and_times_identical=True,kick_treatment_events_identical=True,kicks=16,
        kick_settings="Original selected V5 times/amplitudes/rates/tails/seeds retained; no added kick hits.",
        drum_source_gains=dict(worn_v3_v4_v5_db=v3gain+v4gain+v5gain,added_v5_db=v5gain),
        arp_notes=24,pad_notes=16,bass_notes=12,previous_bass_notes=32,
        pitch_checks="All actual exported arp/pad/bass pitch classes belong to stated chord. Each bar's first arp is anchored. Dry pads finish before chord changes.",
        sound_changes="23ms lead attack retained;120ms release vs360ms; sends.24 vs.9; pad release.38s vs1.8s; single dotted-eighth reflection plus shorter/lower room. Existing worn processor and selective dark dub.",
        buffer_loads_and_frees=loaded,gain_db=dict(candidate=20*math.log10(cand_gain),reference=20*math.log10(ref_gain),common_ceiling=20*math.log10(ceiling)),
        active_rms=dict(candidate=rms(candidate[active,:2]*cand_gain),reference=rms(reference[active,:2]*ref_gain)),
        comparison_new_pass_seconds=len(reference)/48000+.8,comparison_new_music_seconds=len(reference)/48000+1.15,
        outputs=outputs,source_inputs_unchanged=True,
        scope="Pinned native offline eight-bar audition. Both reference and candidate start fresh effects; no master-excerpt identity, full-song integration or live runtime/lifecycle claim.",
        rights="Existing Wave Alchemy/CC0 recordings and credited vowel cycles only. Restricted drum sources/derived sparse groove remain local in ignored render directories; no new acquisition/engine.",
        musical_status="Awaiting listening; new composition, density and processing are assistant choices.")
    (run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
    (TRACK/"docs/cohesion-eight-bars-v2.json").write_text(json.dumps(evidence,indent=2)+"\n")
    print(json.dumps(evidence,indent=2),flush=True)


if __name__=="__main__":main()
