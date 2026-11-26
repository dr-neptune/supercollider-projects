"""Replace the two laughs in bars 37–44. Use the approved V16 take for the A/B."""
from pathlib import Path
import importlib.util
import json
import shutil
import tempfile

import numpy as np
import soundfile as sf
from scipy.signal import sosfilt

SKETCHES = Path(__file__).resolve().parent
TRACK = SKETCHES.parent
V16 = TRACK / "renders/ghost-laugh-v16-q11_y0n4"
RATE = 48000


def module(name, filename):
    spec = importlib.util.spec_from_file_location(name, SKETCHES / filename)
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


def weighted_power(audio):
    # Standard 48 kHz K-weighting. Compare ungated short gestures.
    sections = [[1.53512485958697,-2.69169618940638,1.19839281085285,1,-1.69065929318241,.73248077421585],
                [1,-2,1,1,-1.99004745483398,.99007225036621]]
    return np.mean(sosfilt(sections,audio,axis=0)**2)


def main():
    h = module("helpers", "render-cohesion-v2.py")
    meter = module("meters", "render-mix-levels-v14.py").loudness
    run = Path(tempfile.mkdtemp(prefix="carriage-cackle-v17-",dir=TRACK/"renders"))
    print(run,flush=True)
    prior = json.loads((V16/"verification.json").read_text())
    paths = [V16/name for name in ["phantom-platform.wav","passing-laugh.wav","isolated-accents.wav","laugh.osc"]]
    hashes = {p.name:h.sha(p) for p in paths}
    assert list(hashes.values()) == [prior["reference_sha256"],prior["outputs"]["passing-laugh.wav"],
                                     prior["outputs"]["isolated-accents.wav"],prior["osc_sha256"]]
    bed, previous, old_layer = [h.audio(p,2) for p in paths[:3]]
    assert np.max(abs(previous-bed-old_layer)) < 2e-7
    notes = [e for e in h.read_osc(paths[3]) if e["address"]=="/s_new" and e["args"][0]=="htsLaughBreath"]
    keys=["freq","length","open","amp","pan","seed"]
    cues=[[e["seconds"],*[h.controls(e)[k] for k in keys]] for e in notes]
    assert len(cues)==5
    cue_path=run/"performance.scd"
    cue_path.write_text(json.dumps(cues)+"\n")
    score=Path(shutil.copy2(SKETCHES/"carriage-cackle-v17.scd",run))
    shutil.copy2(Path(__file__),run)
    h.compile_score(run,"voice",score,dict(HTS_CACKLE_OSC=run/"voice.osc",HTS_CACKLE_CUES=cue_path,
                                           HTS_CACKLE_SECONDS=len(bed)/RATE))
    h.render(run,"voice",2)
    new_notes=[e for e in h.read_osc(run/"voice.osc") if e["address"]=="/s_new"]
    assert [[e["seconds"],*[h.controls(e)[k] for k in keys]] for e in new_notes]==cues
    accent=h.audio(run/"voice.wav",2)[4800:4800+len(bed)].copy()
    support=np.zeros(len(bed),bool)
    for event in prior["events"]:
        start=round(event["start"]*RATE)-2
        stop=round(event["body_end"]*RATE)+2
        region=slice(start,stop+round(.41*RATE))
        local=slice(start,stop)
        accent[region]*=np.sqrt(weighted_power(old_layer[local])/weighted_power(accent[local]))
        support[region]=True
        assert abs(10*np.log10(weighted_power(accent[local])/weighted_power(old_layer[local])))<.01
    assert not np.any(accent[~support]) and np.max(abs(accent[-24000:]))==0
    new=run/"carriage-cackle.wav"
    sf.write(new,bed+accent,RATE,subtype="PCM_24")
    revised=h.audio(new,2,len(bed)/RATE)
    assert np.array_equal(previous[~support],revised[~support]) and np.max(abs(revised[-1]))==0
    old_meter=meter(paths[1],run/"previous-loudness.log")
    new_meter=meter(new,run/"revised-loudness.log")
    assert abs(old_meter["integrated_lufs"]-new_meter["integrated_lufs"])<=.15 and new_meter["true_peak_dbtp"]<-1
    pair=run/"breathy-then-carriage-cackle.wav"
    sf.write(pair,np.vstack([previous,np.zeros((36000,2)),revised]),RATE,subtype="PCM_24")
    audio=h.audio(pair,2)
    assert np.array_equal(audio[:len(bed)],previous) and np.array_equal(audio[-len(bed):],revised)
    sf.write(run/"isolated-cackle.wav",accent,RATE,subtype="FLOAT")
    report=dict(run=str(run.relative_to(TRACK)),passage="37–44",events=cues,params=keys,inputs=hashes,
                score=h.sha(score),renderer=h.sha(Path(__file__)),compiled=h.sha(run/"voice.osc"),
                original=old_meter,revised=new_meter,ab_gain_db=0,local_match="V16 K-weighted body power, both gestures",
                outputs={p.name:h.sha(p) for p in [new,pair,run/"isolated-cackle.wav"]})
    (run/"verification.json").write_text(json.dumps(report,indent=2)+"\n")
    print(report["revised"],flush=True)


if __name__=="__main__":
    main()
