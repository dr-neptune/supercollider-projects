"""Compare reset bursts and continuous bead motion with fixed musical context."""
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
PREV=TRACK/'renders/shared-pulse-v4-odwpmhwi'
COH=TRACK/'renders/cohesion-v2-9jb9q948'
BAL=TRACK/'renders/fugue-balance-v3-jac47z1p'
BEAT=60/132
END=.35+48*BEAT
DURATION=END+7.24


def load(path,name):
    spec=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    return m


def main():
    h=load(TRACK/'sketches/render-cohesion-v2.py','old_tools')
    model=load(TRACK/'sketches/slosh-shaker-model-v5.py','motion')
    run=Path(tempfile.mkdtemp(prefix='slosh-shaker-v5-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snap=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-09-shakers-liked-need-sloshy-motion-algorithm',source_hashes={})
    def freeze(p):
        p=p.resolve();rel=p.relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
            manifest['source_hashes'][str(rel)]=h.sha(p)
        return dest
    files=[Path(__file__),TRACK/'sketches/slosh-shaker-model-v5.py',TRACK/'sketches/slosh-shaker-v5.scd',
        TRACK/'sketches/render-cohesion-v2.py',TRACK/'sketches/worn-shuffle-eight-bars-v2.scd',
        TRACK/'docs/slosh-shaker-v5-plan.md',ROOT/'tests/test_slosh_shaker.py',TRACK/'samples/credits-v1.json',
        PREV/'shaker.osc',PREV/'pulse-drums.osc',PREV/'verification.json',
        PREV/'haunted-two-step-shaker-v4-original-phrasing.wav',PREV/'haunted-two-step-shaker-v4-drums.wav',
        COH/'sparse-kick.osc',COH/'verification.json',BAL/'verification.json',
        BAL/'haunted-two-step-fugue-balance-v3-music.wav',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    files += [TRACK/'parts'/name for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]
    for p in files:freeze(p)
    for p in (ROOT/'nix').rglob('*'):
        if p.is_file():freeze(p)
    h.run_command(run,'algorithm-tests',[str(Path('/nix/store/vkba1hqcapx48dgdh33cbvggv5xm5c33-python3-3.14.10-env/bin/python3')),
        '-m','unittest','discover','-s','tests','-p','test_slosh_shaker.py'])
    def extend(events,oldfinish,newfinish,types,lead):
        out=[]
        for e in events:
            n=dict(e,args=e['args'].copy())
            if n['seconds']>oldfinish-.11:n['seconds']=n['seconds']-oldfinish+newfinish
            if n['address']=='/s_new':
                ctl=h.controls(n)
                if n['args'][0]=='htsPrintV1':n['args'][n['args'].index('duration')+1]=newfinish-.04
                if n['args'][0]=='htsKickPrintV5':n['args'][n['args'].index('seconds')+1]=DURATION
                if n['args'][0] in types and e['seconds']<lead+16*BEAT-1e-7:
                    clone=dict(e,args=e['args'].copy(),seconds=e['seconds']+32*BEAT)
                    clone['args'][1]+=20000
                    out.append(clone)
            if n['address']=='/b_allocRead':n['args'][1]=str(freeze(Path(n['args'][1])))
            out.append(n)
        return out
    oldcomponent=h.read_osc(PREV/'shaker.osc')
    oldcomponent=extend(oldcomponent,.35+32*BEAT+7.2,DURATION,['htsShakerV4'],.35)
    strokes=sorted([e for e in oldcomponent if e['address']=='/s_new'],key=lambda e:e['seconds'])
    assert len(strokes)==192
    times=[e['seconds'] for e in strokes]
    accents=[h.controls(e)['amp']/.105 for e in strokes]
    motion=model.simulate(times,accents,DURATION,seed=805132)
    excitation=model.excitation(motion,DURATION,seed=805133)
    source=run/'continuous-bead-excitation-four-channel.wav'
    sf.write(source,excitation,48000,subtype='FLOAT')
    (run/'collision-events.json').write_text(json.dumps(motion['collisions'])+'\n')
    np.savez_compressed(run/'motion-trace.npz',time=motion['time'],energy=motion['energy'],
        slide=motion['slide'],hand_acceleration=motion['hand_acceleration'],mean_velocity=motion['mean_velocity'])
    print('motion '+str(len(motion['collisions']))+' resolved collisions; continuous192 strokes',flush=True)
    h.compile_score(run,'slosh-component',snap/'tracks/haunted-two-step/sketches/slosh-shaker-v5.scd',
        dict(HTS_SLOSH_OSC=run/'slosh-component.osc',HTS_SLOSH_EXCITATION=source))
    component=h.read_osc(run/'slosh-component.osc')
    solo_defs=[e for e in component if e['address']=='/d_recv']
    def solo_score(parts,stem):
        rows=parts+solo_defs+[
            dict(seconds=.02,address='/g_new',args=[1000,0,0]),
            dict(seconds=.021,address='/s_new',args=['htsShakerSoloV5',1001,1,1000]),
            dict(seconds=DURATION-.08,address='/n_free',args=[1000]),
            dict(seconds=DURATION,address='/c_set',args=[0,0])]
        if any(e['address']=='/b_allocRead' for e in rows):rows.append(dict(seconds=DURATION-.04,address='/b_free',args=[40]))
        h.write_osc(run/(stem+'.osc'),rows);h.render(run,stem,2)
    solo_score(oldcomponent,'old-solo')
    solo_score(component,'new-solo')
    oldsolo=h.audio(run/'old-solo.wav',2,DURATION)
    newsolo=h.audio(run/'new-solo.wav',2,DURATION)
    active_full=slice(round((.35+16*BEAT)*48000),round(END*48000))
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    calibration=rms(oldsolo[active_full])/rms(newsolo[active_full])
    assert .0001<calibration<100
    base=h.read_osc(PREV/'pulse-drums.osc')
    base=extend(base,.35+32*BEAT+7.2,DURATION,['htsHitV1','htsShakerV4'],.35)
    oldhits=[e for e in base if e['address']=='/s_new' and e['args'][0]=='htsHitV1']
    assert len(oldhits)==60
    new=[]
    for e in base:
        if e['address']=='/s_new' and e['args'][0]=='htsShakerV4':continue
        new.append(e)
    for e in component:
        n=dict(e,args=e['args'].copy())
        if n['address']=='/s_new':n['args'][n['args'].index('amp')+1]=calibration
        new.append(n)
    new.append(dict(seconds=DURATION-.04,address='/b_free',args=[40]))
    # Old and new have identical sampled hit controls/times and existing DSP.
    assert [e for e in new if e['address']=='/s_new' and e['args'][0]=='htsHitV1']==oldhits
    for stem,events in [('old-drums',base),('new-drums',new)]:
        h.write_osc(run/(stem+'.osc'),events);h.render(run,stem,6)
    wear=(snap/'tracks/haunted-two-step/sketches/worn-shuffle-eight-bars-v2.scd').read_text()
    assert wear.count('duration=22.096')==1
    entry=run/'worn-twelve-bars.scd'
    entry.write_text(wear.replace('duration=22.096',f'duration={DURATION:.12f}'))
    for tag in ['old','new']:
        h.compile_score(run,tag+'-worn',entry,dict(HTS_MUD_OSC=run/(tag+'-worn.osc'),HTS_SOURCE_RAW=run/(tag+'-drums.wav')))
        h.render(run,tag+'-worn',8)
    kick=extend(h.read_osc(COH/'sparse-kick.osc'),22.236,DURATION+.14,['htsKickFilthV5'],.45)
    h.write_osc(run/'kick-return.osc',kick);h.render(run,'kick-return',6)
    kicks=[e for e in kick if e['address']=='/s_new' and e['args'][0]=='htsKickFilthV5']
    assert len(kicks)==24
    n=round(DURATION*48000)
    added=h.audio(run/'kick-return.wav',6)[4800:4800+n,4:6]
    coh=json.loads((COH/'verification.json').read_text())
    bg=10**(coh['drum_source_gains']['worn_v3_v4_v5_db']/20)
    kg=10**(coh['drum_source_gains']['added_v5_db']/20)
    balance=json.loads((BAL/'verification.json').read_text())
    vg=10**(balance['gain_compensation_db']['candidate_from_raw']/20)
    at=round(16*BEAT*48000)
    drum_parts=[]
    for tag in ['old','new']:
        w=h.audio(run/(tag+'-worn.wav'),8)[4800:4800+n,4:6]
        d=lfilter([1,-1],[1,-.995],(w*bg+added*kg)*.52,axis=0)*vg
        drum_parts.append(d[at:])
    length=len(drum_parts[0]);assert len(drum_parts[1])==length
    music=h.audio(BAL/'haunted-two-step-fugue-balance-v3-music.wav',2)
    music=np.pad(music,((0,length-len(music)),(0,0)))
    previous=h.audio(PREV/'haunted-two-step-shaker-v4-drums.wav',2)
    prev=json.loads((PREV/'verification.json').read_text())
    previous/=10**(prev['comparison_gains_db']['relaxed_phrasing']/20)
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    drum_gain=rms(previous[active])/rms(drum_parts[0][active])
    drum_parts=[d*drum_gain for d in drum_parts]
    mixes=[d+music for d in drum_parts]
    target=balance['active_rms']['candidate']
    gains=[target/rms(x[active]) for x in mixes]
    common=min(1,.84/max(float(np.max(abs(x)))*g for x,g in zip(mixes,gains)))
    gains=[g*common for g in gains]
    outputs={}
    def deliver(name,data):
        p=run/name;sf.write(p,data,48000,subtype='FLOAT')
        saved=h.audio(p,2);peak=float(np.max(abs(saved)));ending=float(np.max(abs(saved[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(p.relative_to(ROOT)),sha256=h.sha(p),seconds=len(saved)/48000,
            rate=48000,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-slosh-v5-mix.wav',mixes[1]*gains[1])
    deliver('haunted-two-step-slosh-v5-reference.wav',mixes[0]*gains[0])
    deliver('haunted-two-step-slosh-v5-drums.wav',drum_parts[1]*gains[1])
    deliver('haunted-two-step-slosh-v5-fixed-music.wav',music*gains[1])
    gap=np.zeros((38400,2))
    deliver('haunted-two-step-slosh-v5-context-before-after.wav',np.concatenate([mixes[0]*gains[0],gap,mixes[1]*gains[1]]))
    # Raised, matched four-bar solo excerpts, with an edited80ms exit.
    solo_end=round((.35+16*BEAT)*48000)
    solo_pair=[];solo_gains=[]
    for raw in [oldsolo,newsolo*calibration]:
        clip=raw[at:at+solo_end].copy()
        sg=min(.04/rms(clip[round(.35*48000):]),.8/np.max(abs(clip)))
        clip*=sg;solo_gains.append(20*math.log10(sg))
        fade=3840;clip[-fade:]*=np.linspace(1,0,fade)[:,None]
        solo_pair.append(np.concatenate([clip,np.zeros((28800,2))]))
    deliver('haunted-two-step-slosh-v5-shaker-alone-before-after.wav',np.concatenate([solo_pair[0],gap,solo_pair[1]]))
    def shape_stats(raw):
        widths=[];late=[]
        for a,b in zip(times[64:191],times[65:192]):
            energy=np.sum(raw[round(a*48000):round(b*48000)]**2,axis=1)
            if np.sum(energy)<1e-12:continue
            cumulative=np.cumsum(energy)/np.sum(energy)
            widths.append((np.searchsorted(cumulative,.9)-np.searchsorted(cumulative,.1))/48)
            late.append(float(np.sum(energy[len(energy)*2//3:])/np.sum(energy)))
        return dict(median_10_90_energy_span_ms=float(np.median(widths)),late_third_energy_fraction=float(np.mean(late)))
    stats=[shape_stats(oldsolo),shape_stats(newsolo)]
    assert stats[1]['late_third_energy_fraction']>.06,stats
    assert stats[1]['median_10_90_energy_span_ms']>stats[0]['median_10_90_energy_span_ms']*1.75,stats
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want,rel
        assert h.sha(snap/rel)==want,rel
    manifest['generated_sources']={p.name:h.sha(p) for p in [source,entry,run/'collision-events.json',run/'motion-trace.npz']}
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        base_commit=manifest['base_commit'],source_reference=manifest['source_reference'],bpm=132,bars=8,
        model=motion['parameters'],excitation_parameters=dict(scatter_seconds=.018,contacts_per_catch=7,reservoir_gain=.55),
        model_limit='Independent1D bead cloud plus statistical unresolved rattle; not measured/calibrated full granular mechanics.',
        collision_count=len(motion['collisions']),gestures=192,selected_strokes=128,simulation_keeps_state_between_strokes=True,
        max_particle_position=motion['max_position'],shape_statistics=dict(old=stats[0],new=stats[1]),
        non_shaker_sampled_hits_unchanged=True,source_prefix_sampled_hits=60,kick_body_events=24,
        original_phrasing_music_fixed=True,phrasing_choice='Original phrasing held fixed; previous relaxed variant still undecided.',
        shaker_calibration_db=20*math.log10(calibration),common_drum_calibration_db=20*math.log10(drum_gain),
        comparison_gain_db=dict(reference=20*math.log10(gains[0]),candidate=20*math.log10(gains[1]),
            relative=20*math.log10(gains[1]/gains[0]),common_ceiling=20*math.log10(common)),
        solo_gain_db=solo_gains,solo_edited_exit_seconds=.08,solo_added_silence_seconds=.6,
        solo_new_pass_seconds=len(solo_pair[0])/48000+.8,context_new_pass_seconds=length/48000+.8,
        music_start=.35,lower_voice_entry=.35+16*BEAT,
        active_rms=dict(reference=rms(mixes[0][active]*gains[0]),candidate=rms(mixes[1][active]*gains[1])),
        outputs=outputs,source_inputs_unchanged_at_verification=True,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='Native offline shaker algorithm/audition, with behavioral tests and frozen comparison. No full-song/live/runtime/guitar engine or physical-realism certification.',
        inspiration='https://github.com/thestk/stk/blob/master/include/Shakers.h',
        source_status='Original model; no STK code copied or added engine/sample. Existing restricted drum recordings remain local/ignored.',
        musical_status='Shaker role/pattern liked; new slosh motion/realism pending listening.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/slosh-shaker-v5.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],collisions=evidence['collision_count'],shape=stats,
        gains=evidence['comparison_gain_db'],solo_starts=evidence['solo_new_pass_seconds'],outputs=outputs),indent=2),flush=True)


if __name__=='__main__':main()
