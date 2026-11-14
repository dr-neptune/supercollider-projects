"""Ghostly fugue blend: native shared room/pitch feedback and a -1dB bus target."""
from datetime import datetime, timezone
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
PREV=TRACK/'renders/drum-body-v7-w0h995fa'
REFERENCE='chat:2026-11-09-v7-fugue-separate-reverb-minus1db-rainbow'


def main():
    spec=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='fugue-ghost-v8-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snap=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference=REFERENCE,source_hashes={})
    def freeze(path):
        rel=path.resolve().relative_to(ROOT);dest=snap/rel
        if not dest.exists():
            dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(path,dest)
            manifest['source_hashes'][str(rel)]=h.sha(path)
        return dest
    audio_files=[PREV/f'haunted-two-step-drum-body-v7-{name}.wav' for name in ['mix','drums','fugue']]
    files=audio_files+[Path(__file__),TRACK/'sketches/fugue-ghost-v8.scd',TRACK/'docs/fugue-ghost-v8-plan.md',
        TRACK/'sketches/render-cohesion-v2.py',TRACK/'sketches/dub-character-eight-bars-v4.scd',
        ROOT/'tracks/between-two-steps/parts/rainbow-space.scd',PREV/'verification.json',
        PREV/'input-manifest.json',TRACK/'sketches/slosh-shaker-model-v5.py',TRACK/'sketches/slosh-shaker-v5.scd',
        TRACK/'samples/credits-v1.json',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock',
        TRACK/'renders/fugue-v1-gglwnia3/input-manifest.json',
        TRACK/'renders/slosh-shaker-v5-z56r3rd4/input-manifest.json']
    files += [TRACK/'parts'/name for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]
    files += [p for p in (ROOT/'nix').rglob('*') if p.is_file()]
    for p in files:freeze(p)
    prior=json.loads((PREV/'verification.json').read_text())
    for p in audio_files:assert h.sha(p)==prior['outputs'][p.name]['sha256']
    for path,names in [(TRACK/'renders/fugue-v1-gglwnia3/input-manifest.json',
        [TRACK/'parts'/n for n in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]),
        (TRACK/'renders/slosh-shaker-v5-z56r3rd4/input-manifest.json',
        [TRACK/'sketches'/n for n in ['slosh-shaker-model-v5.py','slosh-shaker-v5.scd']])]:
        expected=json.loads(path.read_text())['source_hashes']
        for p in names:assert h.sha(p)==expected[str(p.relative_to(ROOT))]
    reference,drums,music=[h.audio(snap/p.relative_to(ROOT),2) for p in audio_files]
    assert reference.shape==drums.shape==music.shape
    assert np.max(abs(reference-drums-music))<2e-7
    reference,drums,music=[np.pad(x,((0,144000),(0,0))) for x in [reference,drums,music]]
    seconds=len(reference)/48000
    source=run/'reference-drums-fugue-six-channel.wav'
    sf.write(source,np.concatenate([reference,drums,music],axis=1),48000,subtype='FLOAT')
    h.compile_score(run,'ghost',snap/'tracks/haunted-two-step/sketches/fugue-ghost-v8.scd',
        dict(HTS_GHOST_OSC=run/'ghost.osc',HTS_GHOST_SOURCE=source,HTS_GHOST_SECONDS=seconds))
    h.render(run,'ghost',10)
    raw=h.audio(run/'ghost.wav',10,seconds+.14)[4800:4800+len(reference)]
    for i,x in enumerate([reference,drums,music]):assert np.array_equal(raw[:,2*i:2*i+2],x)
    events=h.read_osc(run/'ghost.osc');nodes=[e for e in events if e['address']=='/s_new']
    assert len(nodes)==1 and nodes[0]['args'][0]=='htsFugueGhostV8'
    assert abs(h.controls(nodes[0])['drumRoomSend']-.04)<1e-7
    assert [e['args'] for e in events if e['address']=='/b_allocRead']==[[0,str(source)]]
    assert [e['args'] for e in events if e['address']=='/b_free']==[[0]]
    active=slice(round(.35*48000),round((.35+32*60/132)*48000))
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    db=lambda x:20*math.log10(x)
    room,rainbow=raw[:,6:8].copy(),raw[:,8:10].copy()
    room_gain=rms(music[active])*10**(-17/20)/rms(room[active])
    rainbow_gain=rms(music[active])*10**(-19/20)/rms(rainbow[active])
    room*=room_gain;rainbow*=rainbow_gain
    combined=music+room+rainbow
    bus_gain=rms(music[active])*10**(-1/20)/rms(combined[active])
    direct=music*bus_gain;room*=bus_gain;rainbow*=bus_gain
    combined=direct+room+rainbow
    target=rms(music[active])*10**(-1/20)
    assert abs(db(rms(combined[active])/rms(music[active]))+1)<1e-10
    assert abs(rms(combined[active])-target)<1e-12
    mixes=[reference,drums+combined,drums+music*10**(-1/20)]
    gains=[rms(reference[active])/rms(x[active]) for x in mixes]
    ceiling=min(1,.84/max(float(np.max(abs(x)))*g for x,g in zip(mixes,gains)))
    gains=[g*ceiling for g in gains]
    outputs={}
    def deliver(name,data):
        dest=run/('haunted-two-step-fugue-ghost-v8-'+name+'.wav');sf.write(dest,data,48000,subtype='FLOAT')
        a=h.audio(dest,2);peak=float(np.max(abs(a)));ending=float(np.max(abs(a[-24000:])))
        assert peak<.85 and ending<.0001,(dest.name,peak,ending)
        outputs[dest.name]=dict(path=str(dest.relative_to(ROOT)),sha256=h.sha(dest),seconds=len(a)/48000,
            channels=2,rate=48000,peak=peak,peak_dbfs=db(peak),ending_peak=ending)
    deliver('mix',mixes[1]*gains[1]);deliver('reference',reference*gains[0])
    for name,x in [('drums',drums),('direct-fugue',direct),('shared-room',room),
        ('rainbow',rainbow),('fugue-with-effects',combined),('new-effects',room+rainbow)]:
        deliver(name,x*gains[1])
    deliver('minus1db-control',mixes[2]*gains[2])
    gap=np.zeros((38400,2))
    deliver('before-after',np.concatenate([reference*gains[0],gap,mixes[1]*gains[1]]))
    deliver('minus1db-vs-ghost',np.concatenate([mixes[2]*gains[2],gap,mixes[1]*gains[1]]))
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want and h.sha(snap/rel)==want,rel
    manifest['generated_source']=dict(path=source.name,sha256=h.sha(source))
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    late=slice(round((seconds-1.8)*48000),round((seconds-.8)*48000))
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        base_commit=manifest['base_commit'],source_reference=REFERENCE,bpm=132,bars=8,
        source_passage='Fugue bars5–12, V7 processed stems; new effects start from rest;3s extra release',
        dry_reference_drums_music_sample_identical_before_faders=True,
        accepted_note_and_motion_source_hashes_unchanged=True,
        actual_combined_fugue_and_effects_change_db=db(rms(combined[active])/rms(music[active])),
        gains_db=dict(direct_fugue_and_combined_bus=db(bus_gain),room_calibration=db(room_gain),
            rainbow_calibration=db(rainbow_gain)),
        return_rms_db_relative_to_direct=dict(shared_room=db(rms(room[active])/rms(direct[active])),
            rainbow=db(rms(rainbow[active])/rms(direct[active]))),
        native_settings=dict(seed=64192,room_t60=3.1,room_predelay=.024,drum_room_send=.04,
            feedback_base=.55,feedback_magic_scale=.32,magic_base=.14,magic_peaks=[.34,.40],
            primary_tracking_tempo_scale=120/132,secondary_taps_seconds=[60/132*.75,60/132*1.25],
            primary_pitch_cents='4+magic*14+sinusoidal+-2.5',secondary_pitch='octave up',
            pitch_windows_seconds=[.085,.12],new_return_final_fade=.6,new_return_zero_hold=.2),
        comparison_gain_db=dict(reference=db(gains[0]),candidate=db(gains[1]),
            minus1db_control=db(gains[2]),common_ceiling=db(ceiling)),
        active_rms={n:rms(x[active]*g) for n,x,g in zip(['reference','candidate','minus1db_control'],mixes,gains)},
        late_new_return_peak_before_final_fade=float(np.max(abs((room+rainbow)[late]))),
        music_start=.35,lower_voice_entry=.35+16*60/132,
        comparison_second_pass_seconds=seconds+.8,comparison_second_music_seconds=seconds+1.15,
        outputs=outputs,source_inputs_unchanged_at_verification=True,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='One native10-channel offline effects render/export, exact source identities, event/gain/stem/audio/hash checks. No new trigger/engine/sample, full-song or live-runtime integration.',
        musical_status='V7 still spatially disconnected per user; V8 effects/level choices pending listening. Notes/groove/slosh preserved.',
        rights='Existing original native Rainbow-inspired network and privately credited drums; no hardware emulation claim, new sample, artist sampling or redistribution.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/fugue-ghost-v8.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],fugue_bus_change=evidence['actual_combined_fugue_and_effects_change_db'],
        faders=evidence['gains_db'],returns=evidence['return_rms_db_relative_to_direct'],
        comparison_gain=evidence['comparison_gain_db'],late_return_peak=evidence['late_new_return_peak_before_final_fade'],
        mix=outputs['haunted-two-step-fugue-ghost-v8-mix.wav']),indent=2),flush=True)


if __name__=='__main__':main()
