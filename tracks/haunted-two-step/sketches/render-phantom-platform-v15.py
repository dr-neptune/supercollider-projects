"""Eight bars of V14 with distinct near/far reflections from the existing music."""
from pathlib import Path
import hashlib
import importlib.util
import json
import shutil
import tempfile
import numpy as np
import soundfile as sf

TRACK = Path(__file__).resolve().parents[1]
SKETCHES = TRACK / "sketches"
V14 = TRACK / "renders/mix-levels-v14-lbuv3i3a"
V9 = TRACK / "renders/compact-song-v9-_5b9ix4g"
RATE, BEAT = 48000, 60/132


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def frame(bar):
    return round((.35+(bar-1)*4*BEAT)*RATE)


def main():
    h = load("audio_tools", SKETCHES / "render-cohesion-v2.py")
    loudness = load("mix_tools", SKETCHES / "render-mix-levels-v14.py").loudness
    run = Path(tempfile.mkdtemp(prefix="phantom-platform-v15-", dir=TRACK/"renders"))
    print(run, flush=True)
    start, end = frame(33), frame(45)
    first = frame(37)-start
    offset = 4800+32  # blend setup + V14's half-block-early buffer start
    evidence = {"passage":"bars 37–44, V14 development, four bars of preroll",
                "run":str(run), "inputs":{}, "editorial_fades_seconds":[.018,.18]}
    def read(path, advance=0):
        x, rate = sf.read(path, start=start+advance, frames=end-start, always_2d=True)
        assert rate == RATE and len(x) == end-start and np.isfinite(x).all()
        evidence["inputs"][str(path.relative_to(TRACK))] = {
            "first_frame":start+advance,"frames":len(x),
            "sample_hash": hashlib.sha256(x.astype("<f4").tobytes()).hexdigest()}
        return x

    v14 = json.loads((V14/"verification.json").read_text())
    v9 = json.loads((V9/"verification.json").read_text())
    master, drums, fugue, room, rainbow = [
        read(V14/f"haunted-two-step-mix-v14-{name}.wav")
        for name in ["full","drums","fugue","shared-room","rainbow"]]
    assert np.max(abs((drums+fugue+room+rainbow)-master)) < 2e-7
    blend = read(V9/"blend.wav",offset)
    total_db = (v9["music_calibration_db"]+v14["base_delivery_gain_db"]+
                v14["normalization_gain_db"]-1.0380912334481305)
    dry = blend[:,6:8]*10**((total_db-8)/20)
    wet = blend[:,8:10]*10**((total_db-5)/20)
    # Send the final 1.25 beats of the upper line's sustained D/A and F#.
    t = np.arange(end-start)/RATE
    gate = np.zeros_like(t)
    for end_bar in [35.5,37,39.5,41,43.5,45]:
        at = (end_bar-33)*4*BEAT
        gate = np.maximum(gate,np.interp(t,[at-1.25*BEAT,at-.55*BEAT,at-.055,at+.075],[0,1,1,0]))
    source = run/"source.wav"
    sf.write(source,np.column_stack((master,drums,dry,wet,room,rainbow,gate)),RATE,subtype="FLOAT")
    sc = run/"phantom-platform-v15.scd"
    shutil.copy2(SKETCHES/sc.name,sc)
    shutil.copy2(Path(__file__),run/Path(__file__).name)
    h.compile_score(run,"platform",sc,dict(HTS_PLATFORM_SOURCE=source,HTS_PLATFORM_OSC=run/"platform.osc",
                                         HTS_PLATFORM_SECONDS=(end-start)/RATE))
    h.render(run,"platform",8)
    audio=h.audio(run/"platform.wav",8)[4800:4800+end-start]
    assert np.array_equal(audio[:,:2],master)
    ref, proposed, reconstructed, new_space=np.hsplit(audio[first:],4)
    def rms(x):
        return float(np.sqrt(np.mean(x*x)))
    evidence["reconstruction_error_db_relative_to_fugue"]=20*np.log10(rms(reconstructed-ref)/rms(fugue[first:]))
    assert evidence["reconstruction_error_db_relative_to_fugue"] < -60, evidence
    assert rms(new_space) > .001 and rms(proposed-ref) > .001
    fade = np.ones(len(ref))
    for side,seconds in [('in',.018),('out',.18)]:
        count=round(seconds*RATE)
        if side=='in': fade[:count]=np.linspace(0,1,count)
        else: fade[-count:]=np.linspace(1,0,count)
    def write(name,x):
        path=run/(name+".wav")
        sf.write(path,x,RATE,subtype="PCM_24")
        return path
    old=write("current",ref*fade[:,None]); before=loudness(old,run/"current-meter.log")
    untrimmed=write("new-before-match",proposed*fade[:,None])
    initial=loudness(untrimmed,run/"before-match-meter.log")
    gain=before["integrated_lufs"]-initial["integrated_lufs"]
    candidate=write("phantom-platform",proposed*fade[:,None]*10**(gain/20))
    after=loudness(candidate,run/"new-meter.log")
    assert abs(after["integrated_lufs"]-before["integrated_lufs"])<=.15 and after["true_peak_dbtp"]<-1
    a,b=[h.audio(p,2,len(ref)/RATE) for p in [old,candidate]]
    pair=write("current-then-phantom-platform",np.vstack((a,np.zeros((36000,2)),b)))
    pair_audio=h.audio(pair,2)
    assert np.array_equal(pair_audio[:len(a)],a) and np.array_equal(pair_audio[-len(b):],b)
    assert np.max(np.abs(b[-1])) == 0 and np.max(abs(b)) < .9
    evidence.update(before=before,after=after,comparison_gain_db=gain,pass_seconds=len(ref)/RATE,
                    comparison_second_pass_seconds=len(ref)/RATE+.75,outputs={p.name:h.sha(p) for p in (old,candidate,pair)},
                    source_hash=h.sha(source),score_hash=h.sha(sc),renderer_hash=h.sha(Path(__file__)),
                    compiled_hash=h.sha(run/"platform.osc"))
    (run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
    print(json.dumps({k:v for k,v in evidence.items() if k!='inputs'},indent=2))


if __name__ == "__main__":
    main()
