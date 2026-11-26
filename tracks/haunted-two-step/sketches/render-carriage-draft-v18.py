"""Build the full carriage arrangement from this track's retained performances."""
from pathlib import Path
import importlib.util
import json
import shutil
import subprocess
import tempfile
import hashlib

import numpy as np
import soundfile as sf
from scipy.signal import butter, sosfilt

TRACK = Path(__file__).resolve().parents[1]
ROOT = TRACK.parents[1]
R = TRACK / "renders"
BASE = R / "compact-song-v9-_5b9ix4g"
MIX = R / "mix-levels-v14-lbuv3i3a"
SPACE = R / "phantom-platform-v15-wple1f19"
LAUGH = R / "carriage-cackle-v17-nqeu63p0"
FIRST_GUIDE = R / "fugue-v1-gglwnia3"
RATE, BEAT = 48000, 60/132
BAR = 4*BEAT
LENGTH = round((.35+96*BAR+10.24)*RATE)
PREFIX = "haunted-two-step-v18"


def load(name, path):
    spec = importlib.util.spec_from_file_location(name,path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()


def read_json(path):
    return json.loads(path.read_text())


def bar(number):
    return round((.35+(number-1)*BAR)*RATE)


def amp(db):
    return 10**(db/20)


def read(path, start=0, count=-1):
    x,rate=sf.read(path,start=start,frames=count,dtype="float32",always_2d=True)
    assert rate==RATE and np.isfinite(x).all(),path
    return x


def fade(n, attack, release):
    gate=np.ones(n,dtype="float32")
    for count,rise in [(round(attack*RATE),True),(round(release*RATE),False)]:
        if count:
            ramp=np.sin(np.linspace(0,np.pi/2,count))**2
            if rise: gate[:count]=ramp
            else: gate[-count:]=ramp[::-1]
    return gate[:,None]


def render_music(run, h, form):
    source_events=h.read_osc(BASE/"guide.osc")
    events=[e for e in source_events if not (e["address"]=="/s_new" and e["args"][0]=="htsFugueGuideV1")]
    notes=form.arrange(read_json(BASE/"arranged-notes.json"))
    for i,n in enumerate(notes):
        events.append(dict(seconds=.35+n["beat"]*BEAT,address="/s_new",
            args=["htsFugueGuideV1",5000+i,0,1000,"out",16+2*n["voice"],"freq",440*2**((n["midi"]-69)/12),
                  "seconds",n["duration"]*BEAT,"amp",n["amp"],"pan",n["pan"]]))
    (run/"arranged-notes.json").write_text(json.dumps(notes,indent=2)+"\n")
    h.write_osc(run/"guide.osc",events)
    actual=[e for e in h.read_osc(run/"guide.osc") if e["address"]=="/s_new" and e["args"][0]=="htsFugueGuideV1"]
    assert len(actual)==len(notes)
    for e,n in zip(actual,notes):
        controls=h.controls(e)
        assert abs(e["seconds"]-(.35+n["beat"]*BEAT))<1e-6
        assert controls["out"]==16+2*n["voice"]
        assert abs(69+12*np.log2(controls["freq"]/440)-n["midi"])<.001
    h.render(run,"guide",12)
    delivery=amp(read_json(FIRST_GUIDE/"verification.json")["delivery_gain_db"])
    guide_input=run/"guide-for-blend.wav"
    with sf.SoundFile(guide_input,"w",RATE,6,subtype="FLOAT") as f:
        for x in sf.blocks(run/"guide.wav",blocksize=65536,dtype="float32",always_2d=True):
            music=x[:,4:6]*delivery
            f.write(np.column_stack([music,np.zeros_like(music),music]))
    seconds=.35+96*BAR+10.24
    h.compile_score(run,"blend",run/"fugue-blend-v2.scd",
                    dict(HTS_BLEND_OSC=run/"blend.osc",HTS_BLEND_SOURCE=guide_input,HTS_BLEND_SECONDS=seconds))
    h.render(run,"blend",10)
    with sf.SoundFile(run/"music.wav","w",RATE,2,subtype="FLOAT") as out:
        for x in sf.blocks(run/"blend.wav",start=4800+round(.27*RATE),blocksize=65536,always_2d=True):
            out.write((x[:,6:8]*amp(-8)+x[:,8:10]*amp(-5))*amp(read_json(BASE/"verification.json")["music_calibration_db"]))
    for n in ["core","shaker"]:
        shutil.copy2(MIX/"sources"/(n+".wav"),run/(n+".wav"))
    h.compile_score(run,"foundation",run/"compact-levels-v14.scd",dict(
        HTS_COMPACT_OSC=run/"foundation.osc",HTS_COMPACT_DIR=run,HTS_COMPACT_CUES=run/"cues.scd"))
    h.render(run,"foundation",14)
    return notes


def assemble(run, old, current):
    data=read(MIX/"haunted-two-step-mix-v14-full.wav")
    assert len(data)==LENGTH
    clock=[]
    def mark(name,frame):
        clock.append(dict(name=name,seconds=frame/RATE))
    # Patch complete, newly performed phrases through the same mixing chain.
    # Work at pre-normalization phase and restore V14 outside their tails.
    scale=amp(current["base_delivery_gain_db"]+current["normalization_gain_db"])
    for first,last,description in [(25,33,"low subject and high answer"),(81,87,"high subject and opening fifth")]:
        a,b=bar(first),bar(last)+round(1.4*RATE)
        new=read(run/"foundation.wav",4800+a,b-a)[:,:2]
        ref=read(MIX/"foundation.wav",4800+a,b-a)[:,:2]
        delta=(new-ref)*scale*fade(b-a,.012,.6)
        assert np.max(abs(delta))>.02
        data[a:b]+=delta
        mark(description,a)
    # Use the unfaded platform print, keeping the original full-band performance
    # audible at both excerpt seams. The cackle comes from the accepted dry stem.
    a,b=bar(37),bar(45)
    platform=read(SPACE/"platform.wav",4800+a-bar(33),b-a)
    assert np.max(abs(platform[:,:2]-data[a:b]))<1e-6
    revised=platform[:,2:4]*amp(read_json(SPACE/"verification.json")["comparison_gain_db"])
    revised+=read(LAUGH/"isolated-cackle.wav")
    v17=read(LAUGH/"carriage-cackle.wav")
    assert np.max(abs(revised[1000:-9000]-v17[1000:-9000]))<6e-7
    data[a:b]+=(revised-data[a:b])*fade(b-a,.22,.45)
    mark("platform reflections and first laugh",a+round(3.74*RATE))
    mark("answering laugh",a+round(11*RATE))
    # Bring the return up close by drawing down the three existing wet paths.
    # Bed, stereo kit, and the long tail are already at V14 playback gain.
    a,b=bar(65),bar(71)
    wet=read(BASE/"blend.wav",4800+32+a,b-a)[:,8:10]
    wet*=amp(old["music_calibration_db"]+current["base_delivery_gain_db"]+
            current["normalization_gain_db"]-5-1.0380912334481305)
    room=read(MIX/"haunted-two-step-mix-v14-shared-room.wav",a,b-a)
    color=read(MIX/"haunted-two-step-mix-v14-rainbow.wav",a,b-a)
    data[a:b]-=fade(b-a,.22,2*BAR)*(.76*room+.69*color+.55*wet)
    mark("close statement of fugue",a)
    # One stereo reply made from the first upper voice phrase ending at bar 70.
    # The original guide exposes the separate upper voice on channels 7–8.
    end=bar(70); first=end-round(1.35*BEAT*RATE); n=end-first
    upper=read(run/"guide.wav",first,n)[:,6:8].mean(axis=1)
    answer=sosfilt(butter(2,[260,3900],fs=RATE,btype="bandpass",output="sos"),upper)*fade(n,.10,.08)[:,0]
    answer*=.029/np.max(abs(answer))
    k=end+round(.24*BEAT*RATE)
    for ch,delay,gain in [(0,0,.53),(1,.042,1)]:
        pos=k+round(delay*RATE);data[pos:pos+n,ch]+=answer*gain
    mark("single stereo reply from the upper voice",k)
    # A pair, six rim accents in quarter-beat groups of 3+3+2, a lone last knock.
    rim=read(TRACK/"samples/private-tanzbar/rim.wav")[:,0]
    def knock(k,peak,pan,cutoff,far=False):
        sound=sosfilt(butter(2,[210,cutoff],btype="bandpass",fs=RATE,output="sos"),rim)
        sound*=fade(len(rim),.001,.03)[:,0]
        sound*=peak/np.max(abs(sound))
        pos=(pan+1)*np.pi/4
        stereo=np.column_stack([sound*np.cos(pos),sound*np.sin(pos)])
        data[k:k+len(sound)]+=stereo
        tap=k+round((.079 if far else .048)*RATE)
        data[tap:tap+len(sound)]+=stereo[:,::-1]*(.23 if far else .11)
    first=bar(2)+round(.64*BEAT*RATE)
    for offset,peak,pan,cutoff,far in [(0,.088,-.24,5300,False),(.298,.062,.46,2900,True)]:
        knock(first+round(offset*RATE),peak,pan,cutoff,far)
    mark("two opening knocks",first)
    for i,beat in enumerate([0,3,6,8,11,14]):
        k=bar(57)+round(beat*BEAT*RATE)
        knock(k,[.128,.105,.091][i%3],[-.15,.28,.10][i%3],[4400,3900,3600][i%3],i%3==2)
        mark("warp rim accent",k)
    last=bar(97)+round(1.15*RATE)
    knock(last,.059,-.30,3700)
    mark("lone closing knock",last)
    assert np.max(abs(data[-RATE//2:]))<1e-4
    return data,sorted(clock,key=lambda row:row["seconds"])


def main():
    run=Path(tempfile.mkdtemp(prefix="carriage-draft-v18-",dir=R))
    print("RUN",run,flush=True)
    def snapshot(path):
        shutil.copy2(path,run/path.name)
    helpers=TRACK/"sketches"
    inputs=[Path(__file__),TRACK/"parts/carriage-form-v18.py",helpers/"fugue-blend-v2.scd",
            helpers/"compact-levels-v14.scd",MIX/"cues.scd",helpers/"render-cohesion-v2.py",
            helpers/"render-mix-levels-v14.py",helpers/"check-mix-levels-v14.py",
            ROOT/"bin/sclang",ROOT/"flake.lock",ROOT/"flake.nix",ROOT/"nix/runtime.nix",
            TRACK/"samples/private-tanzbar/rim.wav",TRACK/"samples/credits-v1.json",
            BASE/"arranged-notes.json",BASE/"guide.osc",BASE/"blend.wav",BASE/"verification.json",
            FIRST_GUIDE/"verification.json",MIX/"foundation.wav",MIX/"sources/shaker.wav",MIX/"sources/core.wav",
            SPACE/"platform.wav",SPACE/"verification.json",LAUGH/"carriage-cackle.wav",LAUGH/"isolated-cackle.wav",
            LAUGH/"verification.json",MIX/"verification.json"]
    names=["full","shared-room","rainbow"]
    inputs += [MIX/("haunted-two-step-mix-v14-"+n+".wav") for n in names]
    hashes={str(p.relative_to(ROOT)):digest(p) for p in inputs}
    for p in inputs[:5]: snapshot(p)
    (run/"inputs.json").write_text(json.dumps(hashes,indent=2)+"\n")
    h=load("helpers",helpers/"render-cohesion-v2.py")
    m=load("mix",helpers/"render-mix-levels-v14.py")
    checks=load("levels",helpers/"check-mix-levels-v14.py")
    form=load("form",run/"carriage-form-v18.py")
    current=read_json(MIX/"verification.json");old=read_json(BASE/"verification.json")
    for n in names:
        name="haunted-two-step-mix-v14-"+n+".wav"
        assert digest(MIX/name)==current["outputs"][name]["sha256"]
    for name in ["carriage-cackle.wav","isolated-cackle.wav"]:
        assert digest(LAUGH/name)==read_json(LAUGH/"verification.json")["outputs"][name]
    notes=render_music(run,h,form)
    data,clock=assemble(run,old,current)
    premaster=run/"pre-trim.wav"
    sf.write(premaster,data,RATE,subtype="FLOAT")
    meter=m.loudness(premaster,run/"pre-meter.log")
    gain_db=min(-18-meter["integrated_lufs"],-1.5-meter["true_peak_dbtp"])
    data*=amp(gain_db)
    wav=run/(PREFIX+"-full.wav");mp3=wav.with_suffix(".mp3")
    sf.write(wav,data,RATE,subtype="PCM_24")
    assert np.max(abs(read(wav)-data))<2e-7
    levels=checks.metrics(wav);checks.check(levels)
    loud=m.loudness(wav,run/"final-meter.log")
    assert abs(loud["integrated_lufs"]+18)<=.25 and loud["true_peak_dbtp"]<-1.4
    h.run_command(run,"mp3",[str(m.FFMPEG),"-nostdin","-loglevel","error","-i",str(wav),
                            "-codec:a","libmp3lame","-q:a","2",str(mp3)])
    h.run_command(run,"decode",[str(m.FFMPEG),"-nostdin","-loglevel","error","-i",str(mp3),
                               "-c:a","pcm_f32le",str(run/"decoded.wav")])
    decoded=h.audio(run/"decoded.wav",2,LENGTH/RATE)
    assert np.max(abs(decoded))<1
    excerpts=[]
    for first in (25,81):
        chunk=data[bar(first):bar(first+4)]
        excerpts.append(chunk*fade(len(chunk),.015,.12))
    pair=run/"theme-in-dub-and-return.wav"
    sf.write(pair,np.vstack([excerpts[0],np.zeros((24000,2)),excerpts[1]]),RATE,subtype="PCM_24")
    assert np.array_equal(h.audio(pair,2)[1000:8000],read(wav,bar(25)+1000,7000))
    assert all(digest(ROOT/p)==v for p,v in hashes.items())
    report=dict(run=str(run.relative_to(ROOT)),bpm=132,bars=96,seconds=len(data)/RATE,
                master_trim_db=gain_db,loudness=loud,levels=levels,note_events=len(notes),
                arrangement=clock,source_sha256=hashes,outputs={p.name:digest(p) for p in (wav,mp3,pair)},
                decoded_peak=float(np.max(abs(decoded))),edit_origin="Own recorded track sources and original V17 laugh. Rim is the existing private Tanzbar kit item.",
                reference="chat:2026-11-14-implement-full-structural-draft")
    (run/"verification.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps({k:report[k] for k in ["run","loudness","seconds","note_events","arrangement"]},indent=2),flush=True)


if __name__=="__main__":
    main()
