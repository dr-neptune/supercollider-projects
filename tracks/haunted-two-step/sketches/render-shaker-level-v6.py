"""One post-colour fader for the accepted slosh, with fixed background audio."""
from pathlib import Path
from datetime import datetime,timezone
import importlib.util
import json
import math
import shutil
import subprocess
import tempfile

import numpy as np
import soundfile as sf
from scipy.signal import lfilter

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
OLD=TRACK/'renders/slosh-shaker-v5-z56r3rd4'
COH=TRACK/'renders/cohesion-v2-9jb9q948'
BAL=TRACK/'renders/fugue-balance-v3-jac47z1p'
BEAT=60/132
DURATION=.35+48*BEAT+7.24


def main():
    spec=importlib.util.spec_from_file_location('tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='shaker-level-v6-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snap=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-09-slosh-motion-accepted-raise-shaker-level',source_hashes={})
    def freeze(p):
        p=p.resolve();rel=p.relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
            manifest['source_hashes'][str(rel)]=h.sha(p)
        return dest
    inputs=[Path(__file__),TRACK/'sketches/shaker-level-v6.scd',TRACK/'sketches/render-cohesion-v2.py',
        TRACK/'sketches/slosh-shaker-model-v5.py',TRACK/'sketches/slosh-shaker-v5.scd',
        TRACK/'docs/shaker-level-v6-plan.md',OLD/'new-drums.osc',OLD/'new-worn.wav',OLD/'verification.json',
        OLD/'input-manifest.json',OLD/'continuous-bead-excitation-four-channel.wav',OLD/'worn-twelve-bars.scd',
        OLD/'haunted-two-step-slosh-v5-mix.wav',OLD/'haunted-two-step-slosh-v5-fixed-music.wav',
        COH/'verification.json',BAL/'verification.json',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    inputs += [TRACK/'parts'/name for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]
    for p in inputs:freeze(p)
    for p in (ROOT/'nix').rglob('*'):
        if p.is_file():freeze(p)
    old=json.loads((OLD/'verification.json').read_text())
    frozen=json.loads((OLD/'input-manifest.json').read_text())
    for rel in ['tracks/haunted-two-step/sketches/slosh-shaker-model-v5.py',
                'tracks/haunted-two-step/sketches/slosh-shaker-v5.scd']:
        assert h.sha(ROOT/rel)==frozen['source_hashes'][rel]
    assert h.sha(OLD/'continuous-bead-excitation-four-channel.wav')==frozen['generated_sources']['continuous-bead-excitation-four-channel.wav']
    source_events=h.read_osc(OLD/'new-drums.osc')
    nodes=[e for e in source_events if e['address']=='/s_new' and e['args'][0]=='htsSloshShakerV5']
    assert len(nodes)==1
    no=[]
    for e in source_events:
        if e in nodes:continue
        if e['address'] in ['/b_allocRead','/b_free'] and e['args'][0]==40:continue
        n=dict(e,args=e['args'].copy())
        if n['address']=='/b_allocRead':n['args'][1]=str(freeze(Path(n['args'][1])))
        no.append(n)
    hits=lambda events:[e for e in events if e['address']=='/s_new' and e['args'][0]=='htsHitV1']
    assert hits(no)==hits(source_events) and len(hits(no))==60
    h.write_osc(run/'no-shaker.osc',no);h.render(run,'no-shaker',6)
    h.compile_score(run,'no-shaker-worn',snap/str((OLD/'worn-twelve-bars.scd').relative_to(ROOT)),
        dict(HTS_MUD_OSC=run/'no-shaker-worn.osc',HTS_SOURCE_RAW=run/'no-shaker.wav'))
    h.render(run,'no-shaker-worn',8)
    count=round(DURATION*48000)
    with_shaker=h.audio(OLD/'new-worn.wav',8)[4800:4800+count,4:6]
    without=h.audio(run/'no-shaker-worn.wav',8)[4800:4800+count,4:6]
    assert with_shaker.shape==without.shape
    coh=json.loads((COH/'verification.json').read_text())
    balance=json.loads((BAL/'verification.json').read_text())
    factor=.52*10**((coh['drum_source_gains']['worn_v3_v4_v5_db']+
        balance['gain_compensation_db']['candidate_from_raw']+old['common_drum_calibration_db'])/20)
    contribution=lfilter([1,-1],[1,-.995],(with_shaker-without)*factor,axis=0)
    at=round(16*BEAT*48000)
    contribution=contribution[at:]*10**(old['comparison_gain_db']['candidate']/20)
    reference=h.audio(OLD/'haunted-two-step-slosh-v5-mix.wav',2)
    music=h.audio(OLD/'haunted-two-step-slosh-v5-fixed-music.wav',2)
    assert len(contribution)==len(reference)==len(music)
    assert h.sha(OLD/'haunted-two-step-slosh-v5-mix.wav')==old['outputs']['haunted-two-step-slosh-v5-mix.wav']['sha256']
    background=reference-contribution
    prepared=np.concatenate([reference,background,contribution,music],axis=1)
    source=run/'accepted-reference-background-shaker-fugue-eight-channel.wav'
    sf.write(source,prepared,48000,subtype='FLOAT')
    seconds=len(reference)/48000
    h.compile_score(run,'level',snap/'tracks/haunted-two-step/sketches/shaker-level-v6.scd',
        dict(HTS_LEVEL_OSC=run/'level.osc',HTS_LEVEL_SOURCE=source,HTS_LEVEL_SECONDS=seconds))
    h.render(run,'level',10)
    raw=h.audio(run/'level.wav',10,seconds+.14)[4800:4800+len(reference)]
    p=h.audio(source,8,seconds)
    assert np.array_equal(raw[:,2:4],reference)
    assert np.array_equal(raw[:,4:6],p[:,2:4])
    assert np.array_equal(raw[:,8:10],music)
    boost=10**(8/20)
    assert np.max(abs(raw[:,6:8]-p[:,4:6]*boost))<1e-7
    assert np.max(abs(raw[:,:2]-raw[:,4:6]-raw[:,6:8]))<2e-7
    score=h.read_osc(run/'level.osc')
    gain_nodes=[e for e in score if e['address']=='/s_new']
    assert len(gain_nodes)==1 and h.controls(gain_nodes[0])['shakerDb']==8
    assert [e['args'] for e in score if e['address']=='/b_allocRead']==[[0,str(source)]]
    assert [e['args'] for e in score if e['address']=='/b_free']==[[0]]
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    newgain=rms(reference[active])/rms(raw[active,:2])
    ceiling=min(1,.84/max(np.max(abs(reference)),np.max(abs(raw[:,:2]))*newgain))
    refgain=ceiling;newgain*=ceiling
    outputs={}
    def deliver(name,data):
        dest=run/name;sf.write(dest,data,48000,subtype='FLOAT')
        a=h.audio(dest,2);peak=float(np.max(abs(a)));ending=float(np.max(abs(a[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(dest.relative_to(ROOT)),sha256=h.sha(dest),seconds=len(a)/48000,
            channels=2,rate=48000,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-shaker-level-v6-mix.wav',raw[:,:2]*newgain)
    deliver('haunted-two-step-shaker-level-v6-reference.wav',reference*refgain)
    deliver('haunted-two-step-shaker-level-v6-shaker.wav',raw[:,6:8]*newgain)
    deliver('haunted-two-step-shaker-level-v6-fixed-background.wav',raw[:,4:6]*newgain)
    deliver('haunted-two-step-shaker-level-v6-fixed-fugue.wav',music*newgain)
    deliver('haunted-two-step-shaker-level-v6-before-after.wav',np.concatenate([reference*refgain,
        np.zeros((38400,2)),raw[:,:2]*newgain]))
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want,rel
        assert h.sha(snap/rel)==want,rel
    manifest['generated_source']=dict(path=source.name,sha256=h.sha(source))
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=manifest['source_reference'],base_commit=manifest['base_commit'],bpm=132,bars=8,
        shaker_motion_model_and_excitation_unchanged=True,source_sampled_hits_unchanged=60,
        contribution_method='Difference of accepted with-shaker and source-removed renders through identical shared drum space/wear. Includes small nonlinear interactions attributable to shaker; not an isolated raw instrument claim.',
        gain_change_db=8,actual_measured_gain_db=20*math.log10(rms(raw[active,6:8])/rms(p[active,4:6])),
        non_shaker_background_and_fugue_identical_before_matching=True,
        music_start=.35,lower_voice_entry=.35+16*BEAT,comparison_new_pass_seconds=seconds+.8,
        comparison_new_music_seconds=seconds+1.15,
        gains_db=dict(reference=20*math.log10(refgain),candidate=20*math.log10(newgain),
            common_ceiling=20*math.log10(ceiling)),
        active_rms=dict(reference=rms(reference[active]*refgain),candidate=rms(raw[active,:2]*newgain)),
        shaker_to_fugue_rms_db=dict(previous=20*math.log10(rms(contribution[active])/rms(music[active])),
                                  candidate=20*math.log10(rms(raw[active,6:8])/rms(music[active]))),
        outputs=outputs,source_inputs_unchanged_at_verification=True,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='Pinned native short post-colour shaker-level audition; source-removal control, exact background/fugue identity and audio/event checks. No motion/model/notes/engine/full-song/live-runtime changes.',
        musical_status='Slosh motion accepted. Assistant+8dB shaker fader choice awaits listening.',
        rights='Same original shaker/guide and existing private credited samples; no new acquisition.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/shaker-level-v6.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],gain=evidence['actual_measured_gain_db'],
        relative_rms=evidence['shaker_to_fugue_rms_db'],comparison_gain=evidence['gains_db'],outputs=outputs),indent=2),flush=True)


if __name__=='__main__':main()
