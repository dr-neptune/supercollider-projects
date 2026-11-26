"""Recorded harp and lighter processing in the exact rejected miniature's slot."""
from pathlib import Path
from datetime import datetime,timezone
import importlib.util,json,math,shutil,subprocess,tempfile
import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3];TRACK=ROOT/'tracks/haunted-two-step'
OLD=TRACK/'renders/interludes-v10-ccgc2iwx';HARP=ROOT/'tracks/lattice-bloom/samples/harp-v1'
BEAT=60/132;BAR=4*BEAT;RATE=48000
REFERENCE='chat:2026-11-14-v10-idea-there-both-sources-and-processing-low-quality'


def main():
    spec=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='interlude-quality-v11-',dir=TRACK/'renders'));print('RUN '+str(run),flush=True)
    snap=run/'snapshot';samples=run/'sources';samples.mkdir()
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),source_reference=REFERENCE,
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),source_hashes={})
    def freeze(p):
        rel=p.resolve().relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest);manifest['source_hashes'][str(rel)]=h.sha(p)
        return dest
    selected=['KSHarp_E5_mf.wav','KSHarp_G5_mf.wav','KSHarp_B5_mf.wav','KSHarp_D6_mf.wav']
    dest=TRACK/'samples/interlude-harp-v11';dest.mkdir(exist_ok=True)
    for name in selected+['LICENSE-CC0.txt','map.tsv']:
        p=dest/name
        if p.exists():assert h.sha(p)==h.sha(HARP/name)
        else:shutil.copy2(HARP/name,p)
    files=[Path(__file__),TRACK/'sketches/interlude-harp-v11.scd',TRACK/'docs/interlude-quality-v11-plan.md',
        TRACK/'sketches/render-cohesion-v2.py',HARP/'credits.json',HARP/'measurements.json',
        ROOT/'nix/lattice-bloom-harp.nix',OLD/'verification.json',OLD/'input-manifest.json',
        OLD/'haunted-two-step-interludes-v10-full-alternative.wav',OLD/'haunted-two-step-interludes-v10-ducked-bed.wav',
        OLD/'haunted-two-step-interludes-v10-new-scenes.wav',OLD/'haunted-two-step-interludes-v10-pocket-fairground.wav',
        TRACK/'parts/fugue-v1.json',TRACK/'score.scd',TRACK/'parts/compact-song-v9.scd',
        ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    files += [dest/n for n in selected+['LICENSE-CC0.txt','map.tsv']]
    files += [p for p in (ROOT/'nix').rglob('*') if p.is_file()]
    for p in files:freeze(p)
    prior=json.loads((OLD/'verification.json').read_text());oldscene=prior['scenes'][1]
    for n in ['full-alternative','ducked-bed','new-scenes','pocket-fairground']:
        p=OLD/f'haunted-two-step-interludes-v10-{n}.wav';assert h.sha(p)==prior['outputs'][p.name]['sha256']
    start=round(oldscene['preview_start_seconds']*RATE);frames=round((oldscene['preview_start_seconds']+8*BAR)*RATE)-start
    def read(n):
        with sf.SoundFile(OLD/f'haunted-two-step-interludes-v10-{n}.wav') as f:f.seek(start);return f.read(frames,always_2d=True)
    old,bed,oldfx=read('full-alternative'),read('ducked-bed'),read('new-scenes')
    assert np.max(abs(old-bed-oldfx))<2e-7
    def edit(x):
        x=x.copy();a=round(.02*RATE);b=round(.15*RATE)
        x[:a]*=np.linspace(0,1,a)[:,None];x[-b:]*=np.linspace(1,0,b)[:,None];return x
    # Old source and bed use exactly the same edited exit, then1s of quiet release.
    old,bed=[np.pad(edit(x),((0,RATE),(0,0))) for x in [old,bed]]
    for name,x in [('old',old),('bed',bed)]:sf.write(samples/(name+'.wav'),x,RATE,subtype='FLOAT')
    # Compare actual stored float32 samples, not the pre-write float64 edit curve.
    old,bed=[h.audio(samples/(name+'.wav'),2) for name in ['old','bed']]
    mapping=[]
    for line in (dest/'map.tsv').read_text().splitlines():
        name,midi,hz=line.split('\t')
        if name in selected:mapping.append((name,int(midi),float(hz)))
    rows=[];notes=[];onset=2*BAR
    subject=json.loads((TRACK/'parts/fugue-v1.json').read_text())['subject']
    velocity=[.85,.68,.72,.75,.62,.70,.90]
    for i,(at,midi,length) in enumerate(subject):
        target=midi+12;name,root,hz=min(mapping,key=lambda x:abs(x[1]-target));ratio=440*2**((target-69)/12)/hz
        assert abs(target-root)<=2
        idx=2+selected.index(name);duration=sf.info(dest/name).duration
        notes.append(dict(seconds=onset+at*.5*BEAT,source_subject_beat=at,midi=target,source=name,
            buffer=idx,rate=ratio,source_seconds=duration,amp=velocity[i],source_root_hz=hz))
        rows.append([onset+at*.5*BEAT,idx,ratio,duration,velocity[i]])
    for name in selected:shutil.copy2(dest/name,samples/name)
    data=run/'notes.scd';data.write_text(json.dumps(rows)+'\n')
    seconds=len(old)/RATE
    h.compile_score(run,'harp',snap/'tracks/haunted-two-step/sketches/interlude-harp-v11.scd',
        dict(HTS_HARP11_OSC=run/'harp.osc',HTS_HARP11_DIR=samples,HTS_HARP11_NOTES=data,HTS_HARP11_SECONDS=seconds))
    h.render(run,'harp',10)
    raw=h.audio(run/'harp.wav',10,seconds+.14)[4800:4800+len(old)]
    assert np.array_equal(raw[:,:2],old) and np.array_equal(raw[:,2:4],bed)
    events=h.read_osc(run/'harp.osc');actual=[x for x in events if x['address']=='/s_new' and x['args'][0]=='htsRecordedHarpV11']
    assert len(actual)==len(notes)==7
    for event,n in zip(actual,notes):
        c=h.controls(event);assert abs(event['seconds']-(.1+n['seconds']))<1e-7
        assert c['buf']==n['buffer'] and abs(c['rate']-n['rate'])<1e-7 and abs(c['amp']-n['amp'])<1e-7
    assert [x['args'][0] for x in events if x['address']=='/b_allocRead']==list(range(6))
    assert [x['args'] for x in events if x['address']=='/b_free']==[[i] for i in range(6)]
    region=slice(round(onset*RATE),round((onset+2*BAR)*RATE));rms=lambda x:float(np.sqrt(np.mean(x*x)));db=lambda x:20*math.log10(x)
    dry=raw[:,4:6];room=raw[:,6:8].copy();reverse=raw[:,8:10].copy()
    roomgain=rms(dry[region])*10**(-18/20)/rms(room[region]);room*=roomgain
    reversegain=rms(dry[region])*10**(-20/20)/rms(reverse[region]);reverse*=reversegain
    target=rms(oldfx[region]);naturalgain=target/rms(dry[region]);treatedgain=target/rms((dry+room+reverse)[region])
    natural=bed+dry*naturalgain;treated=bed+(dry+room+reverse)*treatedgain
    oldPlayback=10**(oldscene['comparison_gain_db']['candidate']/20)
    match=[oldPlayback,oldPlayback*rms(old)/rms(natural),oldPlayback*rms(old)/rms(treated)]
    ceiling=min(1,.84/max(float(np.max(abs(x)))*g for x,g in zip([old,natural,treated],match)))
    match=[g*ceiling for g in match]
    outputs={}
    def deliver(name,x):
        p=run/('haunted-two-step-interlude-quality-v11-'+name+'.wav');sf.write(p,x,RATE,subtype='FLOAT')
        a=h.audio(p,2);peak=float(np.max(abs(a)));tail=float(np.max(abs(a[-24000:])))
        assert peak<.85 and tail<.0001,(name,peak,tail)
        outputs[p.name]=dict(path=str(p.relative_to(ROOT)),sha256=h.sha(p),seconds=len(a)/RATE,
            rate=RATE,channels=2,peak=peak,peak_dbfs=db(peak),ending_peak=tail)
    deliver('old',old*match[0]);deliver('natural',natural*match[1]);deliver('ghosted',treated*match[2])
    deliver('dry-strings',dry*naturalgain*match[1]);deliver('new-room',room*treatedgain*match[2])
    deliver('reverse-breath',reverse*treatedgain*match[2]);deliver('fixed-bed',bed*match[2])
    deliver('treated-strings',(dry+room+reverse)*treatedgain*match[2])
    gap=np.zeros((round(.8*RATE),2))
    deliver('old-vs-rebuilt',np.concatenate([old*match[0],gap,treated*match[2]]))
    deliver('natural-vs-ghosted',np.concatenate([natural*match[1],gap,treated*match[2]]))
    for rel,want in manifest['source_hashes'].items():assert h.sha(ROOT/rel)==want and h.sha(snap/rel)==want,rel
    manifest['generated_sources']={p.name:h.sha(p) for p in samples.iterdir()}
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    credits=dict(library='VSCO2CE',publisher='Versilian Studios / Sam Gossner, Simon Dalzell; cutting Elan Hickler',
        commit='440300901dfe9275fd84e0b7763af1f8443ae62e',license='CC0-1.0',
        source='Existing pinned four stereo recordings from Lattice Bloom; unmodified byte copies.',
        map='Measured root Hz, maximum2semitone nominal transposition; natural stereo/tails retained.',
        processing='Native stereo PlayBuf; gentle70Hz/8.5k filters. No new plugin/library version.',
        sample_hashes={n:h.sha(dest/n) for n in selected},status='Audition only; target-track musical fit pending.')
    (dest/'credits.json').write_text(json.dumps(credits,indent=2)+'\n')
    (run/'source-credits.json').write_text(json.dumps(credits,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),source_reference=REFERENCE,
        source_passage='Same bars29–36, recorded phrase in31–32;1s extra release',notes=notes,
        source_family='Recorded stereo harp',source_artifacts_unchanged=True,old_reference_and_bed_identical=True,
        processing=dict(room_t60=.75,predelay=.012,room_rms_relative_direct_db=-18,reverse_rms_relative_direct_db=-20,
            room_calibration_db=db(roomgain),reverse_calibration_db=db(reversegain)),
        gains_db=dict(natural_scene=db(naturalgain),treated_scene=db(treatedgain),
            old_playback=db(match[0]),natural_playback=db(match[1]),ghosted_playback=db(match[2]),ceiling=db(ceiling)),
        matched_rms={n:rms(x*g) for n,x,g in zip(['old','natural','ghosted'],[old,natural,treated],match)},
        scene_start_seconds=onset,handoff_seconds=4*BAR,comparison_second_pass_seconds=seconds+.8,
        outputs=outputs,source_hashes_unchanged_at_verification=True,credits=credits,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='One native10-channel render/export with7 sampled notes, exact old context/bed, source/rate/buffer/audio/hash checks. Short quality audition only, main V9/master/GitHub checkpoint unchanged.',
        musical_status='V10 source/effect quality rejected by user; recorded-source and restrained-processing V11 await listening.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/interlude-quality-v11.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],gains=evidence['gains_db'],matched_rms=evidence['matched_rms'],
        ghosted=outputs['haunted-two-step-interlude-quality-v11-ghosted.wav']),indent=2),flush=True)


if __name__=='__main__':main()
