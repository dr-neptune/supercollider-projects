"""Keep the accepted source and helpful effects, correct foreground faders."""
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
OLD=TRACK/'renders/fugue-blend-v2-o5rpskjz'
BEAT=60/132


def main():
    spec=importlib.util.spec_from_file_location('cohesion_tools',TRACK/'sketches/render-cohesion-v2.py')
    helper=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(helper)
    run=Path(tempfile.mkdtemp(prefix='fugue-balance-v3-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snapshot=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-08-async-clarification-melody-too-loud-upfront',
        accepted_notes_reference='chat:2026-11-08-fugue-notes-great-needs-blending',source_hashes={})
    def freeze(path):
        path=path.resolve()
        rel=path.relative_to(ROOT)
        dest=snapshot/rel
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(path,dest)
        manifest['source_hashes'][str(rel)]=helper.sha(path)
        return dest
    for path in [Path(__file__),TRACK/'sketches/fugue-balance-v3.scd',TRACK/'sketches/render-cohesion-v2.py',
                 TRACK/'docs/fugue-balance-v3-plan.md',TRACK/'parts/fugue-v1.json',TRACK/'parts/fugue-v1-data.scd',
                 TRACK/'parts/fugue-v1.mid',TRACK/'parts/fugue-v1.musicxml',TRACK/'samples/credits-v1.json',
                 OLD/'blend.wav',OLD/'blend.osc',OLD/'verification.json',OLD/'input-manifest.json',
                 OLD/'haunted-two-step-fugue-blend-v2-mix.wav',ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']:
        freeze(path)
    for path in (ROOT/'nix').rglob('*'):
        if path.is_file():freeze(path)
    old=json.loads((OLD/'verification.json').read_text())
    note_manifest=json.loads((TRACK/'renders/fugue-v1-gglwnia3/input-manifest.json').read_text())
    for name in ['fugue-v1.json','fugue-v1-data.scd','fugue-v1.mid','fugue-v1.musicxml']:
        rel='tracks/haunted-two-step/parts/'+name
        assert helper.sha(ROOT/rel)==note_manifest['source_hashes'][rel]
    raw=helper.audio(OLD/'blend.wav',10)
    previous=helper.audio(OLD/'haunted-two-step-fugue-blend-v2-mix.wav',2)
    assert helper.sha(OLD/'haunted-two-step-fugue-blend-v2-mix.wav')==old['outputs']['haunted-two-step-fugue-blend-v2-mix.wav']['sha256']
    first=4800+round(16*BEAT*48000)
    raw=raw[first:first+len(previous)]
    selected=raw[:,[0,1,4,5,6,7,8,9]]
    oldgain=10**(old['gains_db']['candidate']/20)
    assert np.max(abs(selected[:,:2]*oldgain-previous))<1e-7
    source=run/'exact-v2-reference-drum-direct-wet-eight-channel.wav'
    sf.write(source,selected,48000,subtype='FLOAT')
    selected=helper.audio(source,8,len(previous)/48000)
    manifest['generated_source']=dict(path=source.name,sha256=helper.sha(source),seconds=len(selected)/48000,
        selected_source_frames=[first,first+len(previous)],exact_v2_reference_reconstructed=True)
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    seconds=len(selected)/48000
    helper.compile_score(run,'balance',snapshot/'tracks/haunted-two-step/sketches/fugue-balance-v3.scd',
        dict(HTS_BALANCE_OSC=run/'balance.osc',HTS_BALANCE_SOURCE=source,HTS_BALANCE_SECONDS=seconds))
    helper.render(run,'balance',10)
    audio=helper.audio(run/'balance.wav',10,seconds+.14)[4800:4800+len(selected)]
    actual=helper.read_osc(run/'balance.osc')
    nodes=[e for e in actual if e['address']=='/s_new']
    assert len(nodes)==1 and nodes[0]['args'][0]=='htsFugueBalanceV3'
    ctl=helper.controls(nodes[0])
    assert ctl['directDb']==-8 and ctl['wetDb']==-5
    assert [e['args'] for e in actual if e['address']=='/b_allocRead']==[[0,str(source)]]
    assert [e['args'] for e in actual if e['address']=='/b_free']==[[0]]
    assert np.array_equal(audio[:,2:4],selected[:,:2])
    assert np.array_equal(audio[:,4:6],selected[:,2:4])
    directgain,wetgain=10**(-8/20),10**(-5/20)
    expected_music=selected[:,4:6]*directgain+selected[:,6:8]*wetgain
    music_error=float(np.max(abs(audio[:,6:8]-expected_music)))
    wet_error=float(np.max(abs(audio[:,8:10]-selected[:,6:8]*wetgain)))
    assert music_error<2e-7 and wet_error<2e-7
    assert np.max(abs(audio[:,:2]-audio[:,4:6]-audio[:,6:8]))<2e-7
    active=slice(round(.35*48000),round((.35+32*BEAT)*48000))
    rms=lambda a:float(np.sqrt(np.mean(a*a)))
    oldmusic=selected[:,4:6]+selected[:,6:8]
    old_ratio=20*math.log10(rms(oldmusic[active])/rms(selected[active,2:4]))
    new_ratio=20*math.log10(rms(audio[active,6:8])/rms(audio[active,4:6]))
    assert old_ratio-new_ratio>7
    target=rms(previous[active])
    refgain=target/rms(audio[active,2:4])
    newgain=target/rms(audio[active,:2])
    ceiling=min(1,.84/max(np.max(abs(audio[:,2:4]))*refgain,np.max(abs(audio[:,:2]))*newgain))
    refgain*=ceiling
    newgain*=ceiling
    outputs={}
    def deliver(name,data):
        p=run/name
        sf.write(p,data,48000,subtype='FLOAT')
        check=helper.audio(p,2)
        peak=float(np.max(abs(check)))
        ending=float(np.max(abs(check[-24000:])))
        assert peak<.85 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(p.relative_to(ROOT)),sha256=helper.sha(p),seconds=len(check)/48000,
                           rate=48000,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-fugue-balance-v3-mix.wav',audio[:,:2]*newgain)
    deliver('haunted-two-step-fugue-balance-v3-reference.wav',audio[:,2:4]*refgain)
    deliver('haunted-two-step-fugue-balance-v3-drums.wav',audio[:,4:6]*newgain)
    deliver('haunted-two-step-fugue-balance-v3-music.wav',audio[:,6:8]*newgain)
    deliver('haunted-two-step-fugue-balance-v3-wet.wav',audio[:,8:10]*newgain)
    gap=np.zeros((38400,2))
    deliver('haunted-two-step-fugue-balance-v3-before-after.wav',np.concatenate([audio[:,2:4]*refgain,gap,audio[:,:2]*newgain]))
    for rel,want in manifest['source_hashes'].items():
        assert helper.sha(ROOT/rel)==want,('current input changed',rel)
        assert helper.sha(snapshot/rel)==want,('frozen input changed',rel)
    assert helper.sha(source)==manifest['generated_source']['sha256']
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=manifest['source_reference'],base_commit=manifest['base_commit'],bpm=132,bars=8,
        accepted_composition_notes=158,written_notes_unchanged=True,
        source_passage='Exact V2 bars5–12 with350ms lead-in and existing7.2s release; recorded body/effects frozen.',
        controls_db=dict(direct_melody=-8,wet_return=-5,drum_fader=0,relative_wet_to_direct=3),
        source_drums_and_reference_identical=True,music_gain_max_error=music_error,wet_gain_max_error=wet_error,
        measured_music_to_drums_db=dict(previous=old_ratio,candidate=new_ratio,change=new_ratio-old_ratio),
        raw_stem_rms=dict(drums=rms(selected[active,2:4]),old_direct=rms(selected[active,4:6]),
                          old_wet=rms(selected[active,6:8]),old_music=rms(oldmusic[active]),new_music=rms(audio[active,6:8])),
        gain_compensation_db=dict(candidate_from_raw=20*math.log10(newgain),reference_from_raw=20*math.log10(refgain),
            candidate_whole_mix_relative_to_v2_delivery=20*math.log10(newgain/oldgain),common_ceiling=20*math.log10(ceiling)),
        active_rms=dict(reference=rms(audio[active,2:4]*refgain),candidate=rms(audio[active,:2]*newgain)),
        matching_note='Whole-mix compensation applies equally to all candidate stems; fader changes are relative to the same drums, not claims about absolute melody loudness in the matched files.',
        comparison_new_pass_seconds=seconds+.8,comparison_new_music_seconds=seconds+1.15,
        music_start=.35,lower_entry=.35+16*BEAT,music_end=.35+32*BEAT,outputs=outputs,
        source_inputs_unchanged_at_verification=True,generated_source=manifest['generated_source'],
        logs={p.name:helper.sha(p) for p in run.glob('*.log')},
        scope='Pinned native offline static-balance audition. Source/effects/notes unchanged; no new source/engine/guitar, full-song integration or live/runtime/Emacs/lifecycle claim.',
        musical_status='Fugue notes accepted; effects helpful directionally. V2 mix rejected as melody too upfront. New balance/depth awaits listening.',
        rights='Same original composition and existing credited local sample derivatives. No acquisition; raw/private drums remain local/ignored.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/fugue-balance-v3.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],ratio=evidence['measured_music_to_drums_db'],
                         gains=evidence['gain_compensation_db'],outputs=outputs),indent=2),flush=True)


if __name__=='__main__':main()
