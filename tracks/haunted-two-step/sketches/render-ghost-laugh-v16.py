"""Add two original synthesized breaths to the exact V15 listening passage."""
from pathlib import Path
import importlib.util
import json
import shutil
import tempfile

import numpy as np
import soundfile as sf

TRACK = Path(__file__).resolve().parents[1]
PREVIOUS = TRACK/"renders/phantom-platform-v15-wple1f19"
RATE = 48000


def load(name, filename):
    spec = importlib.util.spec_from_file_location(name, TRACK/"sketches"/filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def rms(x):
    return np.sqrt(np.mean(x*x))


def main():
    h = load("studio_audio", "render-cohesion-v2.py")
    meter = load("mix_meter", "render-mix-levels-v14.py").loudness
    run = Path(tempfile.mkdtemp(prefix="ghost-laugh-v16-", dir=TRACK/"renders"))
    print(run, flush=True)
    bed = PREVIOUS/"phantom-platform.wav"
    prior = json.loads((PREVIOUS/"verification.json").read_text())
    assert h.sha(bed) == prior["outputs"][bed.name]
    bed = Path(shutil.copy2(bed,run))
    score = Path(shutil.copy2(TRACK/"sketches/ghost-laugh-v16.scd",run))
    shutil.copy2(__file__, run)
    ref = h.audio(bed,2)
    h.compile_score(run,"laugh",score,dict(HTS_LAUGH_BED=bed,HTS_LAUGH_SECONDS=len(ref)/RATE,
                                         HTS_LAUGH_OSC=run/"laugh.osc"))
    h.render(run,"laugh",4)
    raw=h.audio(run/"laugh.wav",4)[4800:4800+len(ref)]
    assert np.array_equal(raw[:,:2],ref)
    layer=raw[:,2:].copy()
    support=np.zeros(len(ref),dtype=bool)
    events=[]
    for start,last,relative_db in [(3.740,4.179,-16.5),(11.000,11.309,-19.0)]:
        a,b=round(start*RATE),round(last*RATE)
        gain=rms(ref[a:b])/rms(layer[a:b])*10**(relative_db/20)
        region=slice(a-2,b+round(.41*RATE))
        support[region]=True
        layer[region]*=gain
        assert abs(20*np.log10(rms(layer[a:b])/rms(ref[a:b]))-relative_db)<1e-6
        events.append(dict(start=start,body_end=last,level_relative_to_local_bed_db=relative_db))
    assert np.max(abs(layer[~support]))<1e-9
    candidate=run/"passing-laugh.wav"
    sf.write(candidate,ref+layer,RATE,subtype="PCM_24")
    before=meter(bed,run/"bed-loudness.log")
    after=meter(candidate,run/"new-loudness.log")
    revised=h.audio(candidate,2,len(ref)/RATE)
    assert abs(before["integrated_lufs"]-after["integrated_lufs"])<=0.15
    assert after["true_peak_dbtp"] < -1 and np.max(abs(revised[-1]))==0
    assert np.array_equal(revised[~support],ref[~support])
    gap=np.zeros((round(.75*RATE),2))
    pair=run/"before-then-passing-laugh.wav"
    sf.write(pair,np.vstack([ref,gap,revised]),RATE,subtype="PCM_24")
    joined=h.audio(pair,2,(len(ref)*2+len(gap))/RATE)
    assert np.array_equal(joined[:len(ref)],ref) and np.array_equal(joined[-len(ref):],revised)
    sf.write(run/"isolated-accents.wav",layer,RATE,subtype="FLOAT")
    info=dict(run=str(run.relative_to(TRACK)),passage="37–44",events=events,original=before,
              revision=after,playback_trim_db=0,reference_sha256=h.sha(bed),score_sha256=h.sha(score),
              renderer_sha256=h.sha(Path(__file__)),osc_sha256=h.sha(run/"laugh.osc"),
              note="Air and pitched excitation through three moving vowel formants. Seeds 261–265. Original synthesis.",
              comparison_second_pass_seconds=(len(ref)+len(gap))/RATE,
              outputs={p.name:h.sha(p) for p in (candidate,pair,run/"isolated-accents.wav")})
    (run/"verification.json").write_text(json.dumps(info,indent=2)+"\n")
    print(json.dumps(info,indent=2))


if __name__ == "__main__":
    main()
