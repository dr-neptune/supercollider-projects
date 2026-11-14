"""Forward kit and parallel body on fixed V6 audio, with a gain-only control."""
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
from scipy.signal import butter, sosfilt

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
PREV=TRACK/'renders/shaker-level-v6-_4420r_o'
MOTION=TRACK/'renders/slosh-shaker-v5-z56r3rd4'
REFERENCE='chat:2026-11-09-v6-better-drums-still-7-fugue-10-thicker'


def main():
    spec=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(spec);spec.loader.exec_module(h)
    run=Path(tempfile.mkdtemp(prefix='drum-body-v7-',dir=TRACK/'renders'))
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
    names=['mix','fixed-fugue','shaker']
    files=[PREV/f'haunted-two-step-shaker-level-v6-{name}.wav' for name in names]
    files += [Path(__file__),TRACK/'sketches/drum-body-v7.scd',TRACK/'docs/drum-body-v7-plan.md',
        TRACK/'sketches/render-cohesion-v2.py',PREV/'verification.json',PREV/'input-manifest.json',
        MOTION/'input-manifest.json',TRACK/'sketches/slosh-shaker-model-v5.py',
        TRACK/'sketches/slosh-shaker-v5.scd',TRACK/'samples/credits-v1.json',
        ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock',
        TRACK/'renders/fugue-v1-gglwnia3/input-manifest.json']
    files += [TRACK/'parts'/name for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']]
    files += [p for p in (ROOT/'nix').rglob('*') if p.is_file()]
    for p in files:freeze(p)
    prior=json.loads((PREV/'verification.json').read_text())
    motion=json.loads((MOTION/'input-manifest.json').read_text())
    notes=json.loads((TRACK/'renders/fugue-v1-gglwnia3/input-manifest.json').read_text())
    for p in files[:3]:assert h.sha(p)==prior['outputs'][p.name]['sha256']
    for rel,want in motion['source_hashes'].items():
        if rel in [str((TRACK/'sketches'/n).relative_to(ROOT)) for n in ['slosh-shaker-model-v5.py','slosh-shaker-v5.scd']]:
            assert h.sha(ROOT/rel)==want
    for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']:
        rel=str((TRACK/'parts'/name).relative_to(ROOT));assert h.sha(ROOT/rel)==notes['source_hashes'][rel]
    reference,music,shaker=[h.audio(snap/p.relative_to(ROOT),2) for p in files[:3]]
    assert reference.shape==music.shape==shaker.shape
    old_drums=reference-music;core=old_drums-shaker
    prepared=np.concatenate([reference,music,core,shaker],axis=1)
    source=run/'reference-fugue-core-shaker-eight-channel.wav'
    sf.write(source,prepared,48000,subtype='FLOAT')
    seconds=len(reference)/48000
    h.compile_score(run,'body',snap/'tracks/haunted-two-step/sketches/drum-body-v7.scd',
        dict(HTS_BODY_OSC=run/'body.osc',HTS_BODY_SOURCE=source,HTS_BODY_SECONDS=seconds))
    h.render(run,'body',16)
    raw=h.audio(run/'body.wav',16,seconds+.14)[4800:4800+len(reference)]
    prepared=h.audio(source,8,seconds)
    assert np.array_equal(raw[:,2:4],reference)
    assert np.array_equal(raw[:,4:6],music)
    assert np.max(abs(raw[:,6:8]-prepared[:,4:6]*10**(4/20)))<2e-7
    assert np.max(abs(raw[:,8:10]-prepared[:,6:8]*10**(10/20)))<2e-7
    assert np.max(abs(raw[:,12:14]-raw[:,6:8]-raw[:,8:10]-raw[:,10:12]))<2e-7
    assert np.max(abs(raw[:,:2]-music-raw[:,12:14]))<2e-7
    assert np.max(abs(raw[:,14:16]-music-raw[:,6:8]-raw[:,8:10]))<2e-7
    events=h.read_osc(run/'body.osc')
    nodes=[e for e in events if e['address']=='/s_new']
    assert len(nodes)==1 and nodes[0]['args'][0]=='htsDrumBodyV7'
    controls=h.controls(nodes[0])
    assert controls['kitDb']==4 and controls['shakerDb']==6 and abs(controls['bodyMix']-.65)<1e-6
    assert [e['args'] for e in events if e['address']=='/b_allocRead']==[[0,str(source)]]
    assert [e['args'] for e in events if e['address']=='/b_free']==[[0]]
    active=slice(round(.35*48000),round((.35+32*60/132)*48000))
    rms=lambda x:float(np.sqrt(np.mean(x*x)))
    db=lambda x:20*math.log10(x)
    mixes=[reference,raw[:,:2],raw[:,14:16]]
    gains=[rms(reference[active])/rms(x[active]) for x in mixes]
    ceiling=min(1,.84/max(float(np.max(abs(x)))*g for x,g in zip(mixes,gains)))
    gains=[g*ceiling for g in gains]
    outputs={}
    def deliver(name,data):
        dest=run/('haunted-two-step-drum-body-v7-'+name+'.wav');sf.write(dest,data,48000,subtype='FLOAT')
        a=h.audio(dest,2);peak=float(np.max(abs(a)));ending=float(np.max(abs(a[-24000:])))
        assert peak<.85 and ending<.0001,(dest.name,peak,ending)
        outputs[dest.name]=dict(path=str(dest.relative_to(ROOT)),sha256=h.sha(dest),seconds=len(a)/48000,
            channels=2,rate=48000,peak=peak,peak_dbfs=db(peak),ending_peak=ending)
    deliver('mix',mixes[1]*gains[1]);deliver('reference',reference*gains[0])
    for name,idx in [('fugue',4),('dry-core',6),('shaker',8),('parallel-body',10),('drums',12)]:
        deliver(name,raw[:,idx:idx+2]*gains[1])
    deliver('gain-only-control',mixes[2]*gains[2])
    gap=np.zeros((38400,2))
    deliver('before-after',np.concatenate([reference*gains[0],gap,mixes[1]*gains[1]]))
    deliver('gain-only-vs-body',np.concatenate([mixes[2]*gains[2],gap,mixes[1]*gains[1]]))
    bandpass=butter(2,[85,2400],btype='bandpass',fs=48000,output='sos')
    def metrics(drums):
        a=drums[active]
        return dict(rms_dbfs=db(rms(a)),peak_dbfs=db(float(np.max(abs(a)))),
            crest_db=db(float(np.max(abs(a)))/rms(a)),
            body_band_rms_dbfs=db(rms(sosfilt(bandpass,drums,axis=0)[active])),
            drums_to_fugue_rms_db=db(rms(a)/rms(music[active])))
    for rel,want in manifest['source_hashes'].items():
        assert h.sha(ROOT/rel)==want and h.sha(snap/rel)==want,rel
    manifest['generated_source']=dict(path=source.name,sha256=h.sha(source))
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        base_commit=manifest['base_commit'],source_reference=REFERENCE,bpm=132,bars=8,
        source_passage='Fugue bars5–12; original performance, V6 rendered stems',
        settings=dict(kit_db=4,extra_shaker_db=6,shaker_total_change_from_v6_db=10,
            body_band_hz=[85,2400],threshold=.035,slope_above=.28,clamp_seconds=.012,
            release_seconds=.16,saturation_drive=5,makeup=2.8,body_mix=.65,
            body_only_entry_fade_seconds=.02,body_only_exit_fade_seconds=.08),
        original_fugue_and_reference_audio_identical_before_comparison_gain=True,
        original_dry_kit_and_shaker_preserved_apart_from_static_gains=True,
        accepted_notes_and_motion_model_hashes_unchanged=True,
        comparison_gain_db=dict(reference=db(gains[0]),candidate=db(gains[1]),
            gain_only_control=db(gains[2]),common_ceiling=db(ceiling)),
        active_rms={n:rms(x[active]*g) for n,x,g in zip(['reference','candidate','gain_only_control'],mixes,gains)},
        drum_metrics_before_comparison_gain=dict(previous=metrics(old_drums),
            gain_only=metrics(raw[:,6:8]+raw[:,8:10]),candidate=metrics(raw[:,12:14])),
        parallel_body_to_dry_core_rms_db=db(rms(raw[active,10:12])/rms(raw[active,6:8])),
        music_start=.35,lower_voice_entry=.35+16*60/132,
        comparison_second_pass_seconds=seconds+.8,comparison_second_music_seconds=seconds+1.15,
        outputs=outputs,source_inputs_unchanged_at_verification=True,
        logs={p.name:h.sha(p) for p in run.glob('*.log')},
        scope='One native score export and16-channel offline render; actual controls, source/stem/audio/hash checks. No new trigger/engine/sample or full-song/live lifecycle change.',
        musical_status='V6 improvement acknowledged; balance/thickness V7 pending listening. Slosh motion remains accepted.',
        rights='Original shaker model and existing privately credited drum recordings; no new source acquisition, raw redistribution or artist sampling.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/drum-body-v7.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],gains=evidence['comparison_gain_db'],
        drum_metrics=evidence['drum_metrics_before_comparison_gain'],
        body_to_dry=evidence['parallel_body_to_dry_core_rms_db'],
        mix=outputs['haunted-two-step-drum-body-v7-mix.wav']),indent=2),flush=True)


if __name__=='__main__':main()
