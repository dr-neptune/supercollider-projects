"""A quiet common subdivision and an independently comparable fugue performance."""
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
COH=TRACK/'renders/cohesion-v2-9jb9q948'
FUGUE=TRACK/'renders/fugue-v1-gglwnia3'
BALANCE=TRACK/'renders/fugue-balance-v3-jac47z1p'
BEAT=60/132
END=.35+48*BEAT
GUARD=.04


def main():
    spec=importlib.util.spec_from_file_location('cohesion_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='shared-pulse-v4-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snap=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-09-fugue-sound-liked-looser-phrasing-shaker',source_hashes={})
    def freeze(path):
        path=path.resolve()
        rel=path.relative_to(ROOT)
        dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(path,dest)
            manifest['source_hashes'][str(rel)]=h.sha(path)
        return dest
    inputs=[Path(__file__),TRACK/'sketches/shaker-pulse-v4.scd',TRACK/'sketches/render-cohesion-v2.py',
        TRACK/'sketches/worn-shuffle-eight-bars-v2.scd',TRACK/'sketches/fugue-blend-v2.scd',
        TRACK/'docs/shared-pulse-v4-plan.md',TRACK/'parts/fugue-v1.json',TRACK/'parts/fugue-v1-data.scd',
        TRACK/'parts/fugue-v1.mid',TRACK/'parts/fugue-v1.musicxml',TRACK/'samples/credits-v1.json',
        COH/'sparse-dry.osc',COH/'sparse-kick.osc',COH/'sparse-kick.wav',COH/'verification.json',
        FUGUE/'fugue.osc',FUGUE/'fugue.wav',FUGUE/'input-manifest.json',
        BALANCE/'verification.json',BALANCE/'haunted-two-step-fugue-balance-v3-mix.wav',
        BALANCE/'haunted-two-step-fugue-balance-v3-music.wav',BALANCE/'haunted-two-step-fugue-balance-v3-drums.wav',
        ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    for p in inputs:freeze(p)
    for p in (ROOT/'nix').rglob('*'):
        if p.is_file():freeze(p)
    oldnote=json.loads((FUGUE/'input-manifest.json').read_text())
    for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']:
        rel='tracks/haunted-two-step/parts/'+name
        assert h.sha(ROOT/rel)==oldnote['source_hashes'][rel]
    h.compile_score(run,'shaker',snap/'tracks/haunted-two-step/sketches/shaker-pulse-v4.scd',
        dict(HTS_SHAKER_OSC=run/'shaker.osc',HTS_SHAKER_TRACE=run/'shaker-events.tsv'))
    shakes=h.read_osc(run/'shaker.osc')
    shaker_notes=[e for e in shakes if e['address']=='/s_new']
    assert len(shaker_notes)==128
    for i,e in enumerate(shaker_notes):
        if i%4==0:assert abs(e['seconds']-(.35+i*.25*BEAT))<1e-6
        assert h.controls(e)['seed']==15000+i
    base=h.read_osc(COH/'sparse-dry.osc')
    original_hits=[e for e in base if e['address']=='/s_new' and e['args'][0]=='htsHitV1']
    selected=[]
    for e in original_hits:
        ctl=h.controls(e)
        if ctl['buf'] not in [0,1,6]:continue
        changed=dict(e,args=e['args'].copy())
        if ctl['buf'] in [1,6]:
            index=changed['args'].index('amp')+1
            changed['args'][index]*=10**((-2 if ctl['buf']==1 else -8)/20)
        selected.append(changed)
    assert len(selected)==40
    ids={e['args'][1] for e in selected}
    replacements={e['args'][1]:e for e in selected}
    merged=[]
    for e in base:
        if e['address']=='/s_new' and e['args'][1]>=3000:
            if e['args'][1] not in ids:continue
            e=replacements[e['args'][1]]
        if e['address']=='/b_allocRead':
            e=dict(e,args=e['args'].copy())
            e['args'][1]=str(freeze(Path(e['args'][1])))
        merged.append(e)
    merged+=shakes
    h.write_osc(run/'pulse-drums.osc',merged)
    actual=h.read_osc(run/'pulse-drums.osc')
    got=[e for e in actual if e['address']=='/s_new' and e['args'][0]=='htsHitV1']
    for e in got:
        before=next(n for n in original_hits if n['args'][1]==e['args'][1])
        assert e['seconds']==before['seconds']
        a,b=h.controls(e),h.controls(before)
        expected=b.copy()
        if b['buf'] in [1,6]:expected['amp']*=10**((-2 if b['buf']==1 else -8)/20)
        assert abs(a['amp']-expected['amp'])<1e-7
        assert {k:v for k,v in a.items() if k!='amp'}=={k:v for k,v in b.items() if k!='amp'}
    h.render(run,'pulse-drums',6)
    h.compile_score(run,'pulse-worn',snap/'tracks/haunted-two-step/sketches/worn-shuffle-eight-bars-v2.scd',
        dict(HTS_MUD_OSC=run/'pulse-worn.osc',HTS_SOURCE_RAW=run/'pulse-drums.wav'))
    h.render(run,'pulse-worn',8)
    coh=json.loads((COH/'verification.json').read_text())
    worn=h.audio(run/'pulse-worn.wav',8)
    added=h.audio(COH/'sparse-kick.wav',6)
    kick_events=[e for e in h.read_osc(COH/'sparse-kick.osc') if e['address']=='/s_new' and e['args'][0]=='htsKickFilthV5']
    kick_ids={e['args'][1] for e in selected if h.controls(e)['buf']==0}
    assert {h.controls(e)['seed']-71000 for e in kick_events}==kick_ids
    assert len(kick_ids)==16
    frames=round(22.096*48000)
    loop=worn[4800:4800+frames,4:6]*10**(coh['drum_source_gains']['worn_v3_v4_v5_db']/20)
    loop+=added[4800:4800+frames,4:6]*10**(coh['drum_source_gains']['added_v5_db']/20)
    sf.write(run/'new-skeleton-shaker-source.wav',loop,48000,subtype='FLOAT')

    # Alter only native guide note onsets/amps, retaining its exact definitions.
    score=h.read_osc(FUGUE/'fugue.osc')
    original_voice=[e for e in score if e['address']=='/s_new' and e['args'][0]=='htsFugueGuideV1']
    curves_ms=[[12,-6,16,30,12],[0,8,18,6,0],[4,7,12,6,4]]
    curves_amp=[[.96,1.04,.90,1.02,.96],[1,.91,.96,1.03,1],[.97,1,.94,1,.97]]
    finish=END+7.2+GUARD
    oldfinish=.35+128*BEAT+7.2
    performed=[]
    changes=[]
    for e in score:
        if e['address'] in ['/b_allocRead','/b_free']:continue
        if e['address']=='/s_new' and e['args'][0]=='htsFullGrooveV1':continue
        if e['address']=='/s_new' and e['args'][0]=='htsFugueGuideV1':
            beat=(e['seconds']-.35)/BEAT
            if beat>=48-1e-6:continue
            voice=(h.controls(e)['out']-16)//2
            phase=round(beat,6)%16
            delta=float(np.interp(phase,[0,4,8,12,16],curves_ms[voice]))/1000
            accent=float(np.interp(phase,[0,4,8,12,16],curves_amp[voice]))
            n=dict(e,args=e['args'].copy(),seconds=e['seconds']+delta)
            ai=n['args'].index('amp')+1
            n['args'][ai]*=accent
            performed.append(n)
            changes.append(dict(node=e['args'][1],beat=beat,voice=voice,delta_ms=delta*1000,amp_ratio=accent))
            continue
        n=dict(e,args=e['args'].copy())
        if n['address']=='/s_new' and n['args'][0]=='htsFuguePrintV1':
            n['args'][n['args'].index('duration')+1]=finish-.04
        if n['seconds']>oldfinish-.1:n['seconds']=n['seconds']-oldfinish+finish
        performed.append(n)
    h.write_osc(run/'performed-guide.osc',performed)
    actual=h.read_osc(run/'performed-guide.osc')
    perf=[e for e in actual if e['address']=='/s_new' and e['args'][0]=='htsFugueGuideV1']
    assert len(perf)==53
    for n in perf:
        before=next(e for e in original_voice if e['args'][1]==n['args'][1])
        a,b=h.controls(n),h.controls(before)
        assert {k:v for k,v in a.items() if k!='amp'}=={k:v for k,v in b.items() if k!='amp'}
        assert -.006001<=n['seconds']-before['seconds']<=.030001
        assert .89999<=a['amp']/b['amp']<=1.04001
    for voice in range(3):
        oldids=[e['args'][1] for e in sorted(original_voice,key=lambda e:e['seconds'])
                if (h.controls(e)['out']-16)//2==voice and e['seconds']<END-1e-6]
        newids=[e['args'][1] for e in sorted(perf,key=lambda e:e['seconds']) if (h.controls(e)['out']-16)//2==voice]
        assert oldids==newids
    h.render(run,'performed-guide',12)
    performance=h.audio(run/'performed-guide.wav',12,finish)
    count=round(finish*48000)
    prepared=np.zeros((count,6))
    prepared[:,4:6]=performance[:count,4:6]
    prepared[:,:2]=prepared[:,4:6]
    end_input=round((END+GUARD)*48000)
    prepared[end_input:]=0
    prepared[end_input-96:end_input]*=np.linspace(1,0,96)[:,None]
    source=run/'performed-music-source-six-channel.wav'
    sf.write(source,prepared,48000,subtype='FLOAT')
    h.compile_score(run,'performed-effects',snap/'tracks/haunted-two-step/sketches/fugue-blend-v2.scd',
        dict(HTS_BLEND_OSC=run/'performed-effects.osc',HTS_BLEND_SOURCE=source,HTS_BLEND_SECONDS=count/48000))
    h.render(run,'performed-effects',10)
    fx=h.audio(run/'performed-effects.wav',10)
    previous=h.audio(BALANCE/'haunted-two-step-fugue-balance-v3-mix.wav',2)
    oldmusic=h.audio(BALANCE/'haunted-two-step-fugue-balance-v3-music.wav',2)
    olddrums=h.audio(BALANCE/'haunted-two-step-fugue-balance-v3-drums.wav',2)
    balance=json.loads((BALANCE/'verification.json').read_text())
    assert h.sha(BALANCE/'haunted-two-step-fugue-balance-v3-mix.wav')==balance['outputs']['haunted-two-step-fugue-balance-v3-mix.wav']['sha256']
    length=len(previous)+round(GUARD*48000)
    pad=lambda x:np.pad(x,((0,length-len(x)),(0,0)))
    reference=pad(previous)
    music_a=pad(oldmusic)
    olddrums=pad(olddrums)
    at=4800+round(16*BEAT*48000)
    fx=fx[at:at+length]
    assert len(fx)==length
    old_delivery_gain=10**(balance['gain_compensation_db']['candidate_from_raw']/20)
    music_b=(fx[:,6:8]*10**(-8/20)+fx[:,8:10]*10**(-5/20))*old_delivery_gain
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    rms=lambda a:float(np.sqrt(np.mean(a*a)))
    music_comp=rms(music_a[active])/rms(music_b[active])
    music_b*=music_comp
    # Rotate the same eight-bar drum cycle to match fugue bars5–12. Keep a
    # short preceding slice, end the percussion input with an80ms exit fade.
    period=round(32*BEAT*48000)
    lead=round(.35*48000)
    music_end=round((.35+32*BEAT)*48000)
    drums=np.zeros((length,2))
    ix=(round(16*BEAT*48000)+np.arange(music_end)-lead)%period+lead
    drums[:music_end]=loop[ix]
    fade=round(.08*48000)
    drums[music_end-fade:music_end]*=np.linspace(1,0,fade)[:,None]
    drums=lfilter([1,-1],[1,-.995],drums*.52,axis=0)*old_delivery_gain
    drum_comp=rms(olddrums[active])/rms(drums[active])
    drums*=drum_comp
    a=drums+music_a
    b=drums+music_b
    target=rms(reference[active])
    gains=[target/rms(x[active]) for x in [reference,a,b]]
    ceiling=min(1,.84/max(float(np.max(abs(x)))*g for x,g in zip([reference,a,b],gains)))
    gains=[g*ceiling for g in gains]
    outputs={}
    def deliver(name,data):
        p=run/name
        sf.write(p,data,48000,subtype='FLOAT')
        v=h.audio(p,2)
        peak=float(np.max(abs(v)))
        ending=float(np.max(abs(v[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(p.relative_to(ROOT)),sha256=h.sha(p),seconds=len(v)/48000,
                           rate=48000,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-shaker-v4-original-phrasing.wav',a*gains[1])
    deliver('haunted-two-step-shaker-v4-relaxed-phrasing.wav',b*gains[2])
    deliver('haunted-two-step-shaker-v4-previous-mix.wav',reference*gains[0])
    deliver('haunted-two-step-shaker-v4-drums.wav',drums*gains[2])
    deliver('haunted-two-step-shaker-v4-relaxed-music.wav',music_b*gains[2])
    gap=np.zeros((38400,2))
    deliver('haunted-two-step-shaker-v4-phrasing-comparison.wav',np.concatenate([a*gains[1],gap,b*gains[2]]))
    deliver('haunted-two-step-shaker-v4-drums-comparison.wav',np.concatenate([reference*gains[0],gap,a*gains[1]]))
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want,('current input changed',rel)
        assert h.sha(snap/rel)==want,('frozen input changed',rel)
    manifest['generated_sources']={p.name:h.sha(p) for p in [source,run/'new-skeleton-shaker-source.wav']}
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        base_commit=manifest['base_commit'],source_reference=manifest['source_reference'],bpm=132,bars=8,
        source_passage='Fugue bars5–12 with four earlier bars filling music effects,350ms lead-in and7.24s release.',
        source_note_files_unchanged=True,accepted_note_count=158,performed_prefix_note_count=53,
        performed_selected_note_count=46,performance_changes=changes,
        onset_curves_ms=curves_ms,amp_curves=curves_amp,note_order_pitches_durations_other_controls_unchanged=True,
        drum_counts=dict(retained_kicks=16,retained_snare=16,clap=8,shaker=128),
        drum_amp_changes_db=dict(snare=-2,clap=-8,kick=0),
        drum_onsets_and_other_controls_unchanged=True,original_v5_kick_return_identity_verified=True,
        shaker=dict(source='Original seeded native noise/rattle synthesis',swing=.57,step_beats=.25,
                    accent=[1,.30,.66,.38],quarter_note_anchors=True),
        rhythm_source_rotation_bars=4,percussion_exit_fade_seconds=.08,
        music_level_compensation_db=20*math.log10(music_comp),drum_level_compensation_db=20*math.log10(drum_comp),
        comparison_gains_db=dict(previous=20*math.log10(gains[0]),original_phrasing=20*math.log10(gains[1]),
                                 relaxed_phrasing=20*math.log10(gains[2]),common_ceiling=20*math.log10(ceiling)),
        active_rms=dict(previous=rms(reference[active]*gains[0]),original_phrasing=rms(a[active]*gains[1]),
                        relaxed_phrasing=rms(b[active]*gains[2])),
        comparison_second_pass_seconds=length/48000+.8,comparison_second_music_seconds=length/48000+1.15,
        lower_voice_entry_seconds=dict(original=.35+16*BEAT,relaxed=.35+16*BEAT+.004),
        output_files=outputs,source_inputs_unchanged_at_verification=True,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='Pinned native offline short rhythm/performance audition. Existing guide/wear/effects retained; no new guitar engine, artist recording, full-song integration or live/Emacs/runtime lifecycle claim.',
        reference='https://aphextwin.bandcamp.com/track/minipops-67-1202-source-field-mix',
        rights='Only existing credited private/CC0 sources plus original procedural shaker. No artist recording sampled/transcribed or new acquisition; restricted derivatives remain local/ignored.',
        musical_status='Fugue notes and sound liked; new drum arrangement/shaker/performance are assistant proposals awaiting listening.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/shared-pulse-v4.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],drums=evidence['drum_counts'],
        gains=evidence['comparison_gains_db'],outputs=outputs),indent=2),flush=True)


if __name__=='__main__':main()
