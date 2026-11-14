"""Render the approved96-bar form from accepted notes, engines and rhythm stems."""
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

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
V7=TRACK/'renders/drum-body-v7-w0h995fa'
V8=TRACK/'renders/fugue-ghost-v8-n22pc70o'
FUGUE=TRACK/'renders/fugue-v1-gglwnia3'
BEAT=60/132;BAR=4*BEAT;LEAD=.35;TAIL=10.24;SECONDS=LEAD+96*BAR+TAIL;RATE=48000
REFERENCE='chat:2026-11-14-compact96-form-approved-build'
FFMPEG=Path('/nix/store/vjxi9938pbj85yzlq71hhas4wyvglp6d-ffmpeg-headless-9.0.2-bin/bin/ffmpeg')
SECTIONS=[(0,8,'arrival'),(8,16,'groove'),(24,8,'dub'),(32,16,'development'),
          (48,16,'warp'),(64,24,'return'),(88,8,'dissolve')]
# The last block is deliberately continuous across the return/outro boundary.
BLOCKS=[(0,8,0,[.28,.50,0]),(8,16,0,[1,1,1]),(24,8,16,[.03,.16,.95]),
        (32,16,12,[.82,.90,.90]),(48,16,16,[.65,.8,1]),(64,32,0,[1,1,1])]


def load_helper():
    s=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(s);s.loader.exec_module(h);return h


def note_map(source):
    result=[]
    for block,(destination,bars,start,levels) in enumerate(BLOCKS):
        for voice,(name,notes) in enumerate(source['voices'].items()):
            for index,n in enumerate(notes):
                a=max(n['beat'],start*4);b=min(n['beat']+n['duration'],(start+bars)*4)
                if b<=a:continue
                result.append(dict(beat=destination*4+a-start*4,voice=voice,midi=n['midi'],
                    duration=b-a,amp=[.115,.125,.15][voice]*levels[voice],pan=[-.25,.20,0][voice],
                    block=block,source_voice=name,source_index=index,source_beat=n['beat'],
                    source_duration=n['duration'],boundary_edit=(a!=n['beat'] or b-a!=n['duration'])))
    return sorted(result,key=lambda n:(n['beat'],n['voice']))


def controls():
    cues=[]
    def at(bar,**values):cues.append(dict(seconds=LEAD+bar*BAR-.08,bar=bar,controls=values))
    def second(t,**values):cues.append(dict(seconds=t,controls=values))
    at(0,coreLevel=0,shakerLevel=.85,musicLevel=.75,coreRate=1,cutoff=9000,
       warp=0,pitchSemitones=0,magic=.14,fxLevel=1.35,pitchBend=0)
    at(4,shakerLevel=.95,musicLevel=.9,fxLevel=1.2)
    at(8,coreLevel=1,shakerLevel=1,musicLevel=1,cutoff=14000,fxLevel=1,magic=.14)
    at(24,coreLevel=.22,shakerLevel=1.05,musicLevel=.75,cutoff=7500,fxLevel=1.5,magic=.30)
    at(28,coreLevel=.32,magic=.38)
    at(32,coreLevel=.9,shakerLevel=1,musicLevel=1,cutoff=14000,fxLevel=1.05,magic=.14)
    for bar in [35,43]:
        second(LEAD+(bar*4+3)*BEAT,coreLevel=.12)
        at(bar+1,coreLevel=.9)
    second(LEAD+(39*4+3.5)*BEAT,magic=.58,fxLevel=1.6,pitchBend=1.2)
    second(LEAD+(40*4+1)*BEAT,magic=.14,fxLevel=1.05,pitchBend=0)
    at(48,coreLevel=.62,shakerLevel=.70,musicLevel=.82,
       cutoff=1700,warp=.92,pitchSemitones=-7,magic=.65,fxLevel=2,pitchBend=-.25)
    # Gain/filter openings include the80ms source lead; rate changes anchor to
    # musical downbeats so the half-speed loop does not gain an80ms phase lag.
    second(LEAD+48*BAR,coreRate=.5)
    at(56,musicLevel=.8,cutoff=2400,warp=.72,pitchSemitones=-4,magic=.55,fxLevel=1.9)
    at(60,musicLevel=.95,cutoff=4500,warp=.4,pitchSemitones=-2,magic=.36,fxLevel=1.6,pitchBend=0)
    at(62,musicLevel=1,cutoff=8500,warp=.12,pitchSemitones=-.5,magic=.28,fxLevel=1.3)
    second(LEAD+255*BEAT,coreLevel=0,shakerLevel=0,musicLevel=0,fxLevel=.8)
    at(64,coreLevel=1,shakerLevel=1,musicLevel=1,cutoff=14000,
       warp=0,pitchSemitones=0,magic=.30,fxLevel=1.15,pitchBend=0)
    second(LEAD+64*BAR,coreRate=1)
    at(68,magic=.14,fxLevel=1)
    second(LEAD+(83*4+3)*BEAT,magic=.36,fxLevel=1.3,pitchBend=.6)
    at(84,magic=.14,fxLevel=1,pitchBend=0)
    at(88,coreLevel=.6,shakerLevel=.9,musicLevel=.85,fxLevel=1.25)
    at(92,coreLevel=.25,shakerLevel=.75,musicLevel=.65,magic=.24)
    at(94,coreLevel=0,shakerLevel=.45,musicLevel=.45,fxLevel=1.4)
    at(95,shakerLevel=.2,musicLevel=.32)
    at(96,coreLevel=0,shakerLevel=0)
    second(LEAD+384*BEAT+.1,musicLevel=0)
    return sorted(cues,key=lambda c:c['seconds'])


def main():
    h=load_helper();run=Path(tempfile.mkdtemp(prefix='compact-song-v9-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snap=run/'snapshot';sources=run/'sources';sources.mkdir()
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference=REFERENCE,source_hashes={})
    def freeze(path):
        rel=path.resolve().relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,dest)
            manifest['source_hashes'][str(rel)]=h.sha(path)
        return dest
    files=[Path(__file__),TRACK/'score.scd',TRACK/'parts/compact-song-v9.scd',
        TRACK/'docs/compact-song-v9-design.md',TRACK/'docs/compact-song-v9-plan.md',
        TRACK/'sketches/render-cohesion-v2.py',TRACK/'sketches/check-compact-song-v9.py',
        TRACK/'sketches/fugue-blend-v2.scd',
        TRACK/'sketches/fugue-ghost-v8.scd',TRACK/'samples/credits-v1.json',
        FUGUE/'fugue.osc',FUGUE/'verification.json',FUGUE/'input-manifest.json',
        V7/'verification.json',V8/'verification.json',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    files += [TRACK/'parts'/n for n in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]
    files += [V7/f'haunted-two-step-drum-body-v7-{n}.wav' for n in ['dry-core','parallel-body','shaker','fugue']]
    files += [V8/'haunted-two-step-fugue-ghost-v8-mix.wav',V8/'haunted-two-step-fugue-ghost-v8-drums.wav']
    files += [p for p in (ROOT/'nix').rglob('*') if p.is_file()]
    for p in files:freeze(p)
    f=json.loads((FUGUE/'input-manifest.json').read_text())
    for n in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']:
        rel=str((TRACK/'parts'/n).relative_to(ROOT));assert h.sha(ROOT/rel)==f['source_hashes'][rel]
    v7=json.loads((V7/'verification.json').read_text());v8=json.loads((V8/'verification.json').read_text())
    for folder,e in [(V7,v7),(V8,v8)]:
        for p in files:
            if p.parent==folder and p.suffix=='.wav':assert h.sha(p)==e['outputs'][p.name]['sha256']
    read7=lambda n:h.audio(snap/(V7/f'haunted-two-step-drum-body-v7-{n}.wav').relative_to(ROOT),2)
    v8gain=10**(v8['comparison_gain_db']['candidate']/20)
    core=(read7('dry-core')+read7('parallel-body'))*v8gain
    shaker=read7('shaker')*v8gain
    olddrums=h.audio(V8/'haunted-two-step-fugue-ghost-v8-drums.wav',2)
    assert np.max(abs(core+shaker-olddrums[:len(core)]))<2e-7
    loopframes=round(8*BAR*RATE);prefix=round((LEAD-.08)*RATE);seam=round(.006*RATE)
    rotation=round(4*BAR*RATE)
    seam_reports={}
    for name,data in [('core',core),('shaker',shaker)]:
        loop=data[prefix:prefix+loopframes].copy();before=loop.copy()
        difference=(loop[0]-loop[-1])/2
        loop[:seam]-=np.linspace(1,0,seam)[:,None]*difference
        loop[-seam:]+=np.linspace(0,1,seam)[:,None]*difference
        assert np.array_equal(loop[seam:-seam],before[seam:-seam])
        assert np.max(abs(loop[0]-loop[-1]))<1e-12
        # Accepted excerpt is source bars5–12; rotate so songbar1 uses sourcebar1.
        loop=np.roll(loop,-rotation,axis=0)
        sf.write(sources/(name+'.wav'),loop,RATE,subtype='FLOAT')
        seam_reports[name]=dict(frames=loopframes,seam_seconds=.006,source_start=LEAD-.08,
            rotated_frames=rotation,only_seam_samples_changed=True,
            max_change=float(np.max(abs(loop-np.roll(before,-rotation,axis=0)))))
    scoredata=json.loads((TRACK/'parts/fugue-v1.json').read_text());notes=note_map(scoredata)
    (run/'arranged-notes.json').write_text(json.dumps(notes,indent=2)+'\n')
    assert sum(n['boundary_edit'] for n in notes)==2
    final=[(n['beat']-256,n['voice'],n['midi'],n['duration']) for n in notes if n['block']==5]
    original=[(n['beat'],i,n['midi'],n['duration']) for i,ns in enumerate(scoredata['voices'].values()) for n in ns]
    assert sorted(final)==sorted(original) and len(final)==158
    for voice in range(3):
        line=sorted([n for n in notes if n['voice']==voice],key=lambda n:n['beat'])
        assert all(a['beat']+a['duration']<=b['beat']+1e-9 for a,b in zip(line,line[1:]))
    old=h.read_osc(FUGUE/'fugue.osc');defs=[e for e in old if e['address']=='/d_recv']
    events=defs+[dict(seconds=.02,address='/g_new',args=[1000,0,0])]
    for name,node in [('htsFugueCollectV1',1001),('htsFullMusicWearV1',1002),('htsFuguePrintV1',1003)]:
        args=[name,node,1,1000]
        if node==1003:args+=['duration',SECONDS-.04]
        events.append(dict(seconds=.04,address='/s_new',args=args))
    for i,n in enumerate(notes):
        events.append(dict(seconds=LEAD+n['beat']*BEAT,address='/s_new',args=['htsFugueGuideV1',5000+i,0,1000,
            'out',16+n['voice']*2,'freq',440*2**((n['midi']-69)/12),'seconds',n['duration']*BEAT,
            'amp',n['amp'],'pan',n['pan']]))
    events += [dict(seconds=SECONDS-.08,address='/n_free',args=[1000]),
        dict(seconds=SECONDS,address='/c_set',args=[0,0])]
    h.write_osc(run/'guide.osc',events);h.render(run,'guide',12)
    guide=h.audio(run/'guide.wav',12,SECONDS)
    assert np.max(abs(guide[:,:2]-guide[:,4:6]))<2e-7
    # V1 delivery level is the input level of the retained V2 tone/space processor.
    delivery=10**(json.loads((FUGUE/'verification.json').read_text())['delivery_gain_db']/20)
    wore=guide[:,4:6]*delivery
    prepared=run/'retained-guide-for-blend-six-channel.wav'
    sf.write(prepared,np.concatenate([wore,np.zeros_like(wore),wore],axis=1),RATE,subtype='FLOAT')
    h.compile_score(run,'blend',snap/'tracks/haunted-two-step/sketches/fugue-blend-v2.scd',
        dict(HTS_BLEND_OSC=run/'blend.osc',HTS_BLEND_SOURCE=prepared,HTS_BLEND_SECONDS=SECONDS))
    h.render(run,'blend',10)
    raw=h.audio(run/'blend.wav',10,SECONDS+.14)[4800:4800+len(wore)]
    music=raw[:,6:8]*10**(-8/20)+raw[:,8:10]*10**(-5/20)
    window=slice(round((LEAD+68*BAR)*RATE),round((LEAD+76*BAR)*RATE))
    active=slice(round(LEAD*RATE),round((LEAD+8*BAR)*RATE))
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    target=rms(read7('fugue')[active])*v8gain
    calibration=target/rms(music[window]);music*=calibration
    assert abs(rms(music[window])-target)<1e-12
    sf.write(sources/'music.wav',music[prefix:],RATE,subtype='FLOAT')
    cue_rows=controls()
    cues=run/'cues.scd'
    cues.write_text('[\n'+',\n'.join('['+str(c['seconds'])+','+
        ','.join('\\'+k+','+str(v) for k,v in c['controls'].items())+']' for c in cue_rows)+'\n]\n')
    (run/'arrangement.json').write_text(json.dumps(dict(bpm=132,bars=96,lead=LEAD,tail=TAIL,
        seconds=SECONDS,sections=[dict(start_bar=a+1,bars=b,name=c) for a,b,c in SECTIONS],
        blocks=BLOCKS,cues=cue_rows),indent=2)+'\n')
    credits=dict(source='Accepted V7/V8 processed rhythm stems; native32-bar fugue retained',
        rights='Derived Wave Alchemy/private credited drums. Local/ignored; no raw redistribution. Original native shaker and notes.',
        recorded_loops=True,whole_song_motion_resimulated=False,seam_reports=seam_reports,
        calibration_music_db=20*math.log10(calibration),source_reference=REFERENCE)
    (sources/'credits.json').write_text(json.dumps(credits,indent=2)+'\n')
    h.compile_score(run,'full',snap/'tracks/haunted-two-step/score.scd',
        dict(HTS_COMPACT_OSC=run/'full.osc',HTS_COMPACT_DIR=sources,HTS_COMPACT_CUES=cues,
             HTS_COMPACT_TRACE=run/'automation.tsv'))
    h.render(run,'full',14)
    full=h.audio(run/'full.wav',14,SECONDS+.14)[4800:4800+round(SECONDS*RATE)]
    assert np.max(abs(full[:,:2]-full[:,2:4]-full[:,4:6]-full[:,6:8]-full[:,8:10]))<3e-7
    target_mix=v8['active_rms']['candidate'];gain=target_mix/rms(full[window,:2])
    gain*=min(1,.84/(float(np.max(abs(full[:,:2])))*gain))
    outputs={}
    def deliver(name,data):
        dest=run/('haunted-two-step-compact-v9-'+name+'.wav');sf.write(dest,data,RATE,subtype='FLOAT')
        a=h.audio(dest,2);peak=float(np.max(abs(a)));ending=float(np.max(abs(a[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[dest.name]=dict(path=str(dest.relative_to(ROOT)),sha256=h.sha(dest),seconds=len(a)/RATE,
            rate=RATE,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('full',full[:,:2]*gain)
    for name,index in [('drums',2),('fugue',4),('shared-room',6),('rainbow',8),('shaker',10),('core',12)]:
        deliver(name,full[:,index:index+2]*gain)
    begin=round((LEAD+44*BAR)*RATE);end=round((LEAD+76*BAR)*RATE)
    clip=full[begin:end,:2]*gain
    first=round(.02*RATE);last=round(.15*RATE)
    clip[:first]*=np.linspace(0,1,first)[:,None];clip[-last:]*=np.linspace(1,0,last)[:,None]
    # Preview ends mid-song:150ms edited exit, not a natural effect release.
    dest=run/'haunted-two-step-compact-v9-warp-return.wav';sf.write(dest,clip,RATE,subtype='FLOAT')
    a=h.audio(dest,2);assert np.max(abs(a))<.85 and np.max(abs(a[-1]))<1e-10
    outputs[dest.name]=dict(path=str(dest.relative_to(ROOT)),sha256=h.sha(dest),seconds=len(a)/RATE,
        rate=RATE,channels=2,peak=float(np.max(abs(a))),edited_entry=.02,edited_exit=.15,
        source_start_frame=begin,source_end_frame=end,warp_seconds=4*BAR,return_seconds=20*BAR)
    # Encoding is optional convenience; the WAV remains the lossless source.
    mp3=run/'haunted-two-step-compact-v9-full.mp3'
    h.run_command(run,'mp3',[str(FFMPEG),'-nostdin','-hide_banner','-loglevel','error','-i',
        str(run/'haunted-two-step-compact-v9-full.wav'),'-codec:a','libmp3lame','-q:a','2',str(mp3)])
    manifest['generated_sources']={str(p.relative_to(run)):h.sha(p) for p in sources.iterdir() if p.is_file()}
    manifest['compiled_scores']={p.name:h.sha(p) for p in run.glob('*.osc')}
    manifest['packager_tool']=dict(path=str(FFMPEG),sha256=h.sha(FFMPEG))
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want and h.sha(snap/rel)==want,rel
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    metrics=[]
    for a,b,name in SECTIONS:
        sl=slice(round((LEAD+a*BAR)*RATE),round((LEAD+(a+b)*BAR)*RATE))
        metrics.append(dict(section=name,start_seconds=LEAD+a*BAR,seconds=b*BAR,
            mix_rms_dbfs=20*math.log10(rms(full[sl,:2]*gain)),
            drums_rms_dbfs=20*math.log10(rms(full[sl,2:4]*gain)),
            fugue_rms_dbfs=20*math.log10(rms(full[sl,4:6]*gain))))
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=REFERENCE,base_commit=manifest['base_commit'],bpm=132,bars=96,
        notes=len(notes),boundary_edits=sum(n['boundary_edit'] for n in notes),
        complete_final_source_notes=158,compiled_guide_definitions_identical=True,
        calibration_window_bars=[69,76],music_calibration_db=20*math.log10(calibration),
        master_gain_db=20*math.log10(gain),calibrated_return_mix_rms=rms(full[window,:2]*gain),
        accepted_v8_target_rms=target_mix,section_metrics=metrics,outputs=outputs,
        mp3=dict(path=str(mp3.relative_to(ROOT)),sha256=h.sha(mp3)),loop_preparation=credits,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='Full96-bar native offline arrangement/render plus actual-master excerpt; actual event/source/audio verification pending independent checker. No live/Emacs or unsupported studio-tier claim.',
        musical_status='Compact form approved; first rendered arrangement/per-section choices await listening.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/compact-song-v9.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],notes=len(notes),gain_db=evidence['master_gain_db'],
        full=outputs['haunted-two-step-compact-v9-full.wav'],sections=metrics),indent=2),flush=True)


if __name__=='__main__':main()
