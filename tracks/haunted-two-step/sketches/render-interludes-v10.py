"""Three song-derived interlude scenes, preserving the accepted V9 checkpoint."""
from datetime import datetime,timezone
from pathlib import Path
import importlib.util
import json
import math
import shutil
import subprocess
import tempfile
import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3];TRACK=ROOT/'tracks/haunted-two-step'
OLD=TRACK/'renders/compact-song-v9-_5b9ix4g'
BEAT=60/132;BAR=4*BEAT;RATE=48000
REFERENCE='chat:2026-11-14-v9-really-dig-save-github-try-interludes'
SCENES=[dict(name='reverse-postcard',bar=22,preview=20,synth='htsReversePostcardV10',duck=.56,target_db=-3),
    dict(name='pocket-fairground',bar=30,preview=28,synth='htsPocketFairgroundV10',duck=.45,target_db=1),
    dict(name='tape-trapdoor',bar=46,preview=44,synth='htsTapeTrapdoorV10',duck=.40,target_db=-3)]


def main():
    spec=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='interludes-v10-',dir=TRACK/'renders'));print('RUN '+str(run),flush=True)
    snap=run/'snapshot';samples=run/'sources';samples.mkdir()
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),source_reference=REFERENCE,
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        checkpoint_commit='ff7abf64a5e775b06c34224e45c20aff271887fe',source_hashes={})
    def freeze(p):
        rel=p.resolve().relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
            manifest['source_hashes'][str(rel)]=h.sha(p)
        return dest
    names=['full','fugue','core','shaker']
    paths=[OLD/f'haunted-two-step-compact-v9-{n}.wav' for n in names]
    files=paths+[OLD/'verification.json',OLD/'input-manifest.json',OLD/'checks/integration.json',
        TRACK/'sketches/interlude-scenes-v10.scd',Path(__file__),TRACK/'sketches/render-cohesion-v2.py',
        TRACK/'docs/interludes-v10-plan.md',TRACK/'docs/github-v9-checkpoint-receipt.json',
        TRACK/'samples/prepared-v1/latch.wav',TRACK/'samples/credits-v1.json',
        TRACK/'parts/fugue-v1.json',TRACK/'parts/fugue-v1.mid',TRACK/'parts/fugue-v1.musicxml',
        TRACK/'parts/compact-song-v9.scd',TRACK/'score.scd',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    files += [p for p in (ROOT/'nix').rglob('*') if p.is_file()]
    for p in files:freeze(p)
    old=json.loads((OLD/'verification.json').read_text())
    for p in paths:assert h.sha(p)==old['outputs'][p.name]['sha256']
    read=lambda p:h.audio(snap/p.relative_to(ROOT),2)
    reference=read(paths[0]);seconds=len(reference)/RATE
    def clip(p,bar,bars):
        a=round((.35+bar*BAR)*RATE);b=round((.35+(bar+bars)*BAR)*RATE)
        with sf.SoundFile(snap/p.relative_to(ROOT)) as f:
            f.seek(a);x=f.read(b-a,always_2d=True)
        assert len(x)==b-a and np.isfinite(x).all();return x
    def source(name,x,mono=False):
        if mono:x=np.mean(x,axis=1,keepdims=True)
        rms=float(np.sqrt(np.mean(x*x)));gain=min(.09/rms,.75/float(np.max(abs(x))))
        x=x*gain
        n=min(240,len(x)//10);x[:n]*=np.linspace(0,1,n)[:,None];x[-n:]*=np.linspace(1,0,n)[:,None]
        sf.write(samples/(name+'.wav'),x,RATE,subtype='FLOAT');return 20*math.log10(gain)
    shutil.copy2(snap/paths[0].relative_to(ROOT),samples/'master.wav')
    theme=clip(paths[1],8,4)
    preparations=dict(reverse=source('reverse',theme.copy()),grain=source('grain',theme.copy(),True),
        slosh=source('slosh',clip(paths[3],12,2)),tape=source('tape',clip(paths[2],42,2)))
    latch,rate=sf.read(snap/'tracks/haunted-two-step/samples/prepared-v1/latch.wav',always_2d=True)
    assert rate==RATE and latch.shape[1]==1
    sf.write(samples/'latch.wav',latch,RATE,subtype='FLOAT')
    cues=run/'cues.scd'
    cues.write_text('[\n'+',\n'.join('['+str(.35+s['bar']*BAR)+','+str(2*BAR)+',\\'+s['synth']+','+str(s['duck'])+']' for s in SCENES)+'\n]\n')
    h.compile_score(run,'scenes',snap/'tracks/haunted-two-step/sketches/interlude-scenes-v10.scd',
        dict(HTS_INTERLUDE_OSC=run/'scenes.osc',HTS_INTERLUDE_DIR=samples,
             HTS_INTERLUDE_CUES=cues,HTS_INTERLUDE_SECONDS=seconds))
    h.render(run,'scenes',10)
    raw=h.audio(run/'scenes.wav',10,seconds+.14)[4800:4800+len(reference)]
    assert np.array_equal(raw[:,:2],reference)
    events=h.read_osc(run/'scenes.osc')
    nodes=[x for x in events if x['address']=='/s_new'];assert len(nodes)==4
    loads=[x['args'] for x in events if x['address']=='/b_allocRead']
    assert loads==[[i,str(samples/(n+'.wav'))] for i,n in enumerate(['master','reverse','slosh','grain','tape','latch'])]
    assert [x['args'] for x in events if x['address']=='/b_free']==[[i] for i in range(6)]
    effects=np.zeros_like(reference);details=[];all_effects=[]
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    db=lambda x:20*math.log10(x)
    support=np.zeros(len(reference),dtype=bool)
    for i,s in enumerate(SCENES):
        start=.35+s['bar']*BAR;end=start+2*BAR
        n=next(x for x in nodes if x['args'][0]==s['synth'])
        assert abs(n['seconds']-(.1+start))<1e-7
        assert abs(h.controls(n)['hold']-2*BAR)<1e-6
        region=slice(round(start*RATE),round(end*RATE))
        x=raw[:,2+i*2:4+i*2].copy()
        gain=rms(reference[region])*10**(s['target_db']/20)/rms(x[region]);x*=gain
        assert np.max(abs(x[:round(start*RATE)-1]))<1e-8
        effects+=x;all_effects.append(x)
        support[max(0,round((start-.01)*RATE)):round((end+2.8)*RATE)]=True
        details.append(dict(s,start_seconds=start,end_seconds=end,effect_gain_db=db(gain),
            actual_effect_vs_reference_rms_db=db(rms(x[region])/rms(reference[region])),
            preview_start_seconds=.35+s['preview']*BAR,interlude_in_preview_seconds=2*BAR,
            handoff_in_preview_seconds=4*BAR))
    candidate=raw[:,8:10]+effects
    assert np.max(abs(candidate[~support]-reference[~support]))<1e-6
    ceiling=min(1,.84/max(float(np.max(abs(candidate))),float(np.max(abs(reference)))))
    outputs={}
    def deliver(name,x,edited=False):
        p=run/('haunted-two-step-interludes-v10-'+name+'.wav');sf.write(p,x,RATE,subtype='FLOAT')
        y=h.audio(p,2);peak=float(np.max(abs(y)));assert peak<.85
        if not edited:assert np.max(abs(y[-24000:]))<.0001
        else:assert np.max(abs(y[-1]))<1e-10
        outputs[p.name]=dict(path=str(p.relative_to(ROOT)),sha256=h.sha(p),seconds=len(y)/RATE,
            rate=RATE,channels=2,peak=peak,peak_dbfs=db(peak),edited_exit_seconds=.15 if edited else None)
    deliver('full-alternative',candidate*ceiling)
    deliver('reference',reference*ceiling);deliver('new-scenes',effects*ceiling)
    deliver('ducked-bed',raw[:,8:10]*ceiling)
    montage=[];gaps=np.zeros((round(.8*RATE),2))
    def excerpt(x,a,b):
        y=x[a:b].copy();first=round(.02*RATE);last=round(.15*RATE)
        y[:first]*=np.linspace(0,1,first)[:,None];y[-last:]*=np.linspace(1,0,last)[:,None];return y
    for d in details:
        a=round(d['preview_start_seconds']*RATE);b=round((d['preview_start_seconds']+8*BAR)*RATE)
        gain=rms(reference[a:b])/rms(candidate[a:b])
        common=min(1,.84/max(float(np.max(abs(reference[a:b]))),float(np.max(abs(candidate[a:b])))*gain))
        d['comparison_gain_db']=dict(reference=db(common),candidate=db(gain*common))
        before=excerpt(reference*common,a,b);after=excerpt(candidate*gain*common,a,b)
        deliver(d['name'],after,True);deliver(d['name']+'-reference',before,True)
        deliver(d['name']+'-before-after',np.concatenate([before,gaps,after]),True)
        montage.extend([after,gaps])
    deliver('three-scenes',np.concatenate(montage[:-1]),True)
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want and h.sha(snap/rel)==want,rel
    manifest['generated_sources']={p.name:h.sha(p) for p in samples.iterdir() if p.is_file()}
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    credits=dict(source_reference=REFERENCE,preparations_db=preparations,
        sources='Accepted V9 native-fugue/core/shaker stems; existing credited CC0 latch.',
        rights='Original transformed fugue/shaker; restricted drum derivatives remain local/ignored. Latch is CC0. No artist recordings sampled.',
        sample_paths=str(samples.relative_to(ROOT)))
    (run/'source-credits.json').write_text(json.dumps(credits,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=REFERENCE,checkpoint_commit=manifest['checkpoint_commit'],bpm=132,bars=96,
        scenes=details,outputs=outputs,common_ceiling_db=db(ceiling),
        original_reference_audio_identical=True,changes_bounded_to_declared_scenes_and_releases=True,
        preserved_score_entry_and_fugue_artifacts=True,source_hashes_unchanged=True,
        actual_scene_nodes=3,buffer_allocations_frees=6,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='One native10-channel offline render/export; exact reference, scene timing/routing, source/hash/audio/level checks. Main V9 score/master protected; new full alternative is not integrated or accepted.',
        musical_status='V9 accepted and saved to GitHub; three interlude scene auditions await listening.',
        credits=credits)
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/interludes-v10.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],scenes=details,ceiling_db=evidence['common_ceiling_db'],
        full=outputs['haunted-two-step-interludes-v10-full-alternative.wav']),indent=2),flush=True)


if __name__=='__main__':main()
