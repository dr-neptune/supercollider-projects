"""Source-bound effects audition; all accepted musical events stay unchanged."""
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

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
OLD=TRACK/'renders/fugue-v1-gglwnia3'
BEAT=60/132
FIRST=.35+16*BEAT
END=.35+48*BEAT
TAIL=7.2


def main():
    spec=importlib.util.spec_from_file_location('cohesion_tools',TRACK/'sketches/render-cohesion-v2.py')
    helper=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(helper)
    run=Path(tempfile.mkdtemp(prefix='fugue-blend-v2-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snapshot=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-08-fugue-notes-great-needs-blending',
        accepted_run=str(OLD.relative_to(ROOT)),source_hashes={})
    def freeze(path):
        path=path.resolve()
        rel=path.relative_to(ROOT)
        destination=snapshot/rel
        destination.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(path,destination)
        manifest['source_hashes'][str(rel)]=helper.sha(path)
        return destination
    inputs=[Path(__file__),TRACK/'sketches/fugue-blend-v2.scd',TRACK/'sketches/render-cohesion-v2.py',
            TRACK/'docs/fugue-blend-v2-plan.md',TRACK/'parts/fugue-v1.json',TRACK/'parts/fugue-v1-data.scd',
            TRACK/'parts/fugue-v1.mid',TRACK/'parts/fugue-v1.musicxml',TRACK/'samples/credits-v1.json',
            OLD/'fugue.osc',OLD/'verification.json',OLD/'input-manifest.json',OLD/'fugue.wav',
            OLD/'haunted-two-step-fugue-v1-in-context.wav',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    for path in inputs:freeze(path)
    for path in (ROOT/'nix').rglob('*'):
        if path.is_file():freeze(path)
    old=json.loads((OLD/'verification.json').read_text())
    oldmanifest=json.loads((OLD/'input-manifest.json').read_text())
    for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']:
        rel='tracks/haunted-two-step/parts/'+name
        assert helper.sha(ROOT/rel)==oldmanifest['source_hashes'][rel],name
    raw=helper.audio(OLD/'fugue.wav',12,.35+128*BEAT+TAIL)
    accepted=helper.audio(OLD/'haunted-two-step-fugue-v1-in-context.wav',2)
    assert helper.sha(OLD/'haunted-two-step-fugue-v1-in-context.wav')==old['outputs']['haunted-two-step-fugue-v1-in-context.wav']['sha256']
    oldgain=10**(old['delivery_gain_db']/20)
    assert np.max(abs(raw[:,:2]*oldgain-accepted))<1e-7
    oldevents=helper.read_osc(OLD/'fugue.osc')
    notes=[e for e in oldevents if e['address']=='/s_new' and e['args'][0]=='htsFugueGuideV1']
    assert len(notes)==158
    selected=[e for e in notes if FIRST-1e-7<=e['seconds']<END-1e-7]
    assert selected
    # The source contains actual bars1–12 to fill effects, then silence for a
    # genuine release. This prevents following episode notes entering the tail.
    stop=round(END*48000)
    count=round((END+TAIL)*48000)
    prepared=np.zeros((count,6))
    prepared[:stop]=raw[:stop,:6]
    exit_frames=96
    prepared[stop-exit_frames:stop]*=np.linspace(1,0,exit_frames)[:,None]
    source=run/'accepted-bars01-12-source-six-channel.wav'
    sf.write(source,prepared,48000,subtype='FLOAT')
    prepared=helper.audio(source,6,END+TAIL)
    assert np.array_equal(prepared[:stop-exit_frames],raw[:stop-exit_frames,:6])
    assert np.max(abs(prepared[stop:]))==0
    manifest['generated_source']=dict(path=source.name,sha256=helper.sha(source),seconds=len(prepared)/48000,
        source_end_seconds=END,source_exit_fade_seconds=.002,release_seconds=TAIL,
        identical_before_exit_fade=True,original_raw_reconstructs_accepted_master=True)
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    seconds=len(prepared)/48000
    helper.compile_score(run,'blend',snapshot/'tracks/haunted-two-step/sketches/fugue-blend-v2.scd',
        dict(HTS_BLEND_OSC=run/'blend.osc',HTS_BLEND_SOURCE=source,HTS_BLEND_SECONDS=seconds))
    helper.render(run,'blend',10)
    result=helper.audio(run/'blend.wav',10,seconds+.14)
    actual=helper.read_osc(run/'blend.osc')
    synths=[e for e in actual if e['address']=='/s_new']
    assert len(synths)==1 and synths[0]['args'][0]=='htsFugueBlendV2'
    assert [e['args'] for e in actual if e['address']=='/b_allocRead']==[[0,str(source)]]
    assert [e['args'] for e in actual if e['address']=='/b_free']==[[0]]
    assert abs(synths[0]['seconds']-.1)<1e-6
    # Remove the actual100ms setup. The same prepared sample is the control.
    result=result[4800:4800+len(prepared)]
    assert result.shape[0]==prepared.shape[0]
    ref_error=float(np.max(abs(result[:,2:4]-prepared[:,:2])))
    drum_error=float(np.max(abs(result[:,4:6]-prepared[:,2:4])))
    sum_error=float(np.max(abs(result[:,:2]-(result[:,4:6]+result[:,6:8]+result[:,8:10]))))
    assert ref_error==drum_error==0,(ref_error,drum_error)
    assert sum_error<2e-6,sum_error
    # Same350ms lead-in, selected eight bars and7.2s tail for both mixes.
    at=round((FIRST-.35)*48000)
    result=result[at:]
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    reference=result[:,2:4]
    candidate=result[:,:2]
    rms=lambda a:float(np.sqrt(np.mean(a*a)))
    target=rms(reference[active])*oldgain
    refgain=target/rms(reference[active])
    newgain=target/rms(candidate[active])
    ceiling=min(1,.84/max(np.max(abs(reference))*refgain,np.max(abs(candidate))*newgain))
    refgain*=ceiling
    newgain*=ceiling
    assert rms(result[round((.35+32*BEAT+.2)*48000):round((.35+32*BEAT+1.2)*48000),8:10])>.0001
    outputs={}
    def deliver(name,data):
        path=run/name
        sf.write(path,data,48000,subtype='FLOAT')
        saved=helper.audio(path,2)
        peak=float(np.max(abs(saved)))
        ending=float(np.max(abs(saved[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(path.relative_to(ROOT)),sha256=helper.sha(path),seconds=len(saved)/48000,
                           rate=48000,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-fugue-blend-v2-mix.wav',candidate*newgain)
    deliver('haunted-two-step-fugue-blend-v2-reference.wav',reference*refgain)
    deliver('haunted-two-step-fugue-blend-v2-drums.wav',result[:,4:6]*newgain)
    deliver('haunted-two-step-fugue-blend-v2-music.wav',(result[:,6:8]+result[:,8:10])*newgain)
    deliver('haunted-two-step-fugue-blend-v2-wet-return.wav',result[:,8:10]*newgain)
    gap=np.zeros((38400,2))
    deliver('haunted-two-step-fugue-blend-v2-before-after.wav',np.concatenate([reference*refgain,gap,candidate*newgain]))
    for rel,want in manifest['source_hashes'].items():
        assert helper.sha(ROOT/rel)==want,('current source changed',rel)
        assert helper.sha(snapshot/rel)==want,('frozen source changed',rel)
    assert helper.sha(source)==manifest['generated_source']['sha256']
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=manifest['source_reference'],base_commit=manifest['base_commit'],bpm=132,bars=8,
        source_passage='Accepted fugue V1 bars5–12, with bars1–4 filling effects and350ms delivered lead-in.',
        accepted_composition_notes=158,selected_musical_notes=len(selected),written_notes_unchanged=True,
        accepted_score_audio_identity_verified=True,source_raw_sha256=helper.sha(OLD/'fugue.wav'),
        processing=dict(soft_saturation_drive=1.65,body_lowpass_hz=3200,body_eq_hz=1050,body_eq_db=-1.8,
            chorus_ms=[13,19],chorus_modulation_ms=[1,1.3],chorus_hz=[.21,.17],chorus_level=.16,
            early_level=.09,delay_beats=[.75,1],delay_seconds=[BEAT*.75,BEAT],delay_decay_seconds=1.15,
            delay_level=.18,room_t60=3,predelay_ms=24,room_level=.42,wet_duck_range=[.48,1]),
        reference_playback_max_error=ref_error,dry_drum_max_error=drum_error,stem_sum_max_error=sum_error,
        preroll_seconds=FIRST,source_exit_fade_seconds=.002,source_input_zero_after_phrase=True,
        music_start=.35,third_voice_entry=.35+16*BEAT,music_end=.35+32*BEAT,tail_seconds=TAIL,
        gains_db=dict(candidate=20*math.log10(newgain),reference=20*math.log10(refgain),
                      relative_candidate=20*math.log10(newgain/refgain),common_ceiling=20*math.log10(ceiling)),
        active_rms=dict(candidate=rms(candidate[active]*newgain),reference=rms(reference[active]*refgain)),
        added_wet_first_release_second_rms=rms(result[round((.35+32*BEAT+.2)*48000):round((.35+32*BEAT+1.2)*48000),8:10]*newgain),
        comparison_new_pass_seconds=len(reference)/48000+.8,comparison_new_music_seconds=len(reference)/48000+1.15,
        outputs=outputs,source_inputs_unchanged_at_verification=True,
        generated_source=manifest['generated_source'],logs={p.name:helper.sha(p) for p in run.glob('*.log')},
        scope='Pinned native offline effects audition of an exact accepted recording. No musical-event rewrite, engine replacement, guitar-source audition, full-song integration or live/runtime/Emacs/lifecycle claim.',
        rights='Existing original fugue recording/guide synthesis and credited local sparse drums only. Private Wave Alchemy derivative remains local/ignored; no new sample or engine acquired.',
        musical_status='Fugue notes accepted; effects/body and blend await listening. EBow-style guitar remains the selected direction, not an achieved sound claim.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/fugue-blend-v2.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],notes=len(selected),gains=evidence['gains_db'],
                         wet_release_rms=evidence['added_wet_first_release_second_rms'],outputs=outputs),indent=2),flush=True)


if __name__=='__main__':main()
