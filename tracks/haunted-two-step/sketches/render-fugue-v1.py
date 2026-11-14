"""Render the composition guide, preserving source-bound score and audio evidence."""
from pathlib import Path
from datetime import datetime,timezone
import importlib.util
import json
import math
import shutil
import struct
import subprocess
import tempfile
import xml.etree.ElementTree as ET

import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
BEAT=60/132
LENGTH=.35+128*BEAT+7.2


def module(path,name):
    spec=importlib.util.spec_from_file_location(name,path)
    result=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


helper=module(TRACK/'sketches/render-cohesion-v2.py','cohesion_tools')


def midi_notes(path):
    data=path.read_bytes()
    assert data[:4]==b'MThd'
    size,fmt,count,ppq=struct.unpack_from('>IHHH',data,4)
    assert size==6 and fmt==1 and count==4 and ppq==480
    at=14
    found=[]
    for track in range(count):
        assert data[at:at+4]==b'MTrk'
        size,=struct.unpack_from('>I',data,at+4)
        at+=8
        end=at+size
        tick=0
        opened={}
        notes=[]
        def number():
            nonlocal at
            value=0
            while True:
                byte=data[at]
                at+=1
                value=(value<<7)|(byte&127)
                if not byte&128:return value
        while at<end:
            tick+=number()
            kind=data[at]
            at+=1
            if kind==255:
                meta=data[at]
                at+=1
                length=number()
                if meta==81:assert int.from_bytes(data[at:at+length],'big')==round(60_000_000/132)
                at+=length
            elif kind&240==192:
                at+=1
            elif kind&240 in [128,144]:
                pitch,velocity=data[at:at+2]
                at+=2
                if kind&240==144 and velocity:
                    assert pitch not in opened
                    opened[pitch]=tick
                else:
                    start=opened.pop(pitch)
                    notes.append((start/ppq,pitch,(tick-start)/ppq))
            else:raise ValueError(kind)
        assert at==end and tick==128*480 and not opened
        if track:found.append(sorted(notes))
    assert at==len(data)
    return found


def xml_notes(path):
    root=ET.parse(path).getroot()
    found=[]
    step_pcs=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
    for part in root.findall('part'):
        notes=[]
        for bar,measure in enumerate(part.findall('measure')):
            tick=bar*4
            for node in measure.findall('note'):
                length=int(node.findtext('duration'))/4
                pitch=node.find('pitch')
                if pitch is not None:
                    midi=(int(pitch.findtext('octave'))+1)*12+step_pcs[pitch.findtext('step')]+int(pitch.findtext('alter','0'))
                    if any(t.get('type')=='stop' for t in node.findall('tie')):
                        assert notes[-1][1]==midi and notes[-1][0]+notes[-1][2]==tick
                        start,_,old=notes[-1]
                        notes[-1]=(start,midi,old+length)
                    else:notes.append((tick,midi,length))
                tick+=length
            assert tick==(bar+1)*4
        assert len(part.findall('measure'))==32
        found.append(sorted(notes))
    return found


def main():
    # Build the source artifacts before freezing them. This does not choose a
    # guitar sound: all three lines use the same plain sustained native guide.
    subprocess.run(['python3',str(TRACK/'sketches/compose-fugue-v1.py')],cwd=ROOT,check=True,stdout=subprocess.DEVNULL)
    run=Path(tempfile.mkdtemp(prefix='fugue-v1-',dir=TRACK/'renders'))
    print('RUN '+str(run),flush=True)
    snapshot=run/'snapshot'
    manifest=dict(created_utc=datetime.now(timezone.utc).isoformat(),
        base_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        source_reference='chat:2026-11-08-ebow-direction-compose-fugue-first',source_hashes={})
    def freeze(path):
        path=path.resolve()
        relative=path.relative_to(ROOT)
        dest=snapshot/relative
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(path,dest)
        manifest['source_hashes'][str(relative)]=helper.sha(path)
        return dest
    inputs=[Path(__file__),TRACK/'sketches/compose-fugue-v1.py',TRACK/'sketches/fugue-guide-v1.scd',
        TRACK/'sketches/render-cohesion-v2.py',TRACK/'parts/full-draft-voices-v1.scd',
        TRACK/'parts/fugue-v1.json',TRACK/'parts/fugue-v1-data.scd',TRACK/'parts/fugue-v1.mid',TRACK/'parts/fugue-v1.musicxml',
        TRACK/'docs/fugue-v1-plan.md',TRACK/'samples/credits-v1.json',
        TRACK/'renders/cohesion-v2-9jb9q948/verification.json',
        ROOT/'bin/sclang',ROOT/'flake.nix',ROOT/'flake.lock']
    for path in inputs:freeze(path)
    for path in (ROOT/'nix').rglob('*'):
        if path.is_file():freeze(path)
    drums=freeze(TRACK/'renders/cohesion-v2-9jb9q948/cohesion-sparse-drums-v2.wav')
    data=json.loads((snapshot/'tracks/haunted-two-step/parts/fugue-v1.json').read_text())
    (run/'input-manifest.json').write_text(json.dumps(manifest,indent=2)+'\n')
    helper.compile_score(run,'fugue',snapshot/'tracks/haunted-two-step/sketches/fugue-guide-v1.scd',
        dict(HTS_FUGUE_OSC=run/'fugue.osc',HTS_FUGUE_DRUMS=drums,HTS_FUGUE_TRACE=run/'events.tsv'))
    helper.render(run,'fugue',12)
    raw=helper.audio(run/'fugue.wav',12,LENGTH)
    actual=helper.read_osc(run/'fugue.osc')
    nodes=[e for e in actual if e['address']=='/s_new' and e['args'][0]=='htsFugueGuideV1']
    expected=sorted((n['beat'],i,n['midi'],n['duration']) for i,v in enumerate(data['voices'].values()) for n in v)
    got=[]
    for e in nodes:
        args=helper.controls(e)
        midi=round(69+12*math.log2(args['freq']/440))
        voice=(args['out']-16)//2
        got.append((round((e['seconds']-.35)/BEAT,5),voice,midi,round(args['seconds']/BEAT,5)))
    assert sorted(got)==expected and len(nodes)==158
    loaded=[e for e in actual if e['address']=='/b_allocRead']
    assert len(loaded)==1 and loaded[0]['args']==[12,str(drums)]
    assert [e['args'][0] for e in actual if e['address']=='/b_free']==[12]
    groove=[e for e in actual if e['address']=='/s_new' and e['args'][0]=='htsFullGrooveV1']
    assert len(groove)==4
    for i,e in enumerate(groove):
        assert abs(e['seconds']-(.35+i*32*BEAT))<1e-6
        assert helper.controls(e)['buf']==12 and abs(helper.controls(e)['amp']-.52)<1e-6
    source_notes=[sorted((n['beat'],n['midi'],n['duration']) for n in v) for v in data['voices'].values()]
    assert midi_notes(TRACK/'parts/fugue-v1.mid')==source_notes
    assert xml_notes(TRACK/'parts/fugue-v1.musicxml')==source_notes
    # Independently observe the actual onset/offset of each rendered guide line.
    stem_checks={}
    for i,name in enumerate(data['voices']):
        stem=raw[:,6+i*2:8+i*2]
        for n in data['voices'][name]:
            start=round((.35+n['beat']*BEAT)*48000)
            end=round((.35+(n['beat']+n['duration'])*BEAT)*48000)
            assert np.sqrt(np.mean(stem[start+2400:end-2400]**2))>.005,(name,n)
        first=.35+data['voices'][name][0]['beat']*BEAT
        assert np.max(abs(stem[:max(1,round(first*48000)-128)]))<1e-8
        stem_checks[name]=dict(notes=len(data['voices'][name]),first_note_seconds=first,
                              minimum_duration_beats=min(n['duration'] for n in data['voices'][name]))
    assert np.max(abs(raw[:,:2]-(raw[:,2:4]+raw[:,4:6])))<2e-6
    direct=raw[:,6:8]+raw[:,8:10]+raw[:,10:12]
    active=slice(round(.35*48000),round((.35+128*BEAT)*48000))
    gain=min(.11/np.sqrt(np.mean(raw[active,:2]**2)),.82/max(np.max(abs(raw[:,:2])),np.max(abs(direct))))
    outputs={}
    def deliver(name,sound):
        path=run/name
        sf.write(path,sound,48000,subtype='FLOAT')
        check=helper.audio(path,2)
        peak=float(np.max(abs(check)))
        ending=float(np.max(abs(check[-24000:])))
        assert peak<.83 and ending<.0001,(name,peak,ending)
        outputs[name]=dict(path=str(path.relative_to(ROOT)),sha256=helper.sha(path),seconds=len(check)/48000,
                           rate=48000,channels=2,peak=peak,peak_dbfs=20*math.log10(peak),ending_peak=ending)
    deliver('haunted-two-step-fugue-v1-sustained-guide.wav',direct*gain)
    deliver('haunted-two-step-fugue-v1-in-context.wav',raw[:,:2]*gain)
    deliver('haunted-two-step-fugue-v1-drums.wav',raw[:,2:4]*gain)
    for i,name in enumerate(data['voices']):deliver('haunted-two-step-fugue-v1-'+name+'.wav',raw[:,6+i*2:8+i*2]*gain)
    # Actual-master bars5–12, with a documented short edited exit.
    start=.35+16*BEAT
    stop=.35+48*BEAT
    excerpt=raw[round(start*48000):round(stop*48000),:2].copy()*gain
    fade=round(.70*48000)
    excerpt[-fade:]*=np.linspace(1,0,fade)[:,None]
    excerpt=np.concatenate([excerpt,np.zeros((24000,2))])
    deliver('haunted-two-step-fugue-v1-exposition-bars05-12.wav',excerpt)
    for rel,want in manifest['source_hashes'].items():
        assert helper.sha(ROOT/rel)==want,('source changed during render',rel)
        assert helper.sha(snapshot/rel)==want,('frozen source changed',rel)
    evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        base_commit=manifest['base_commit'],source_reference=manifest['source_reference'],bpm=132,bars=32,
        notes=len(nodes),form=data['form'],entries=data['entries'],subject=data['subject'],
        composition_audit=data['audit'],midi_roundtrip_equal=True,musicxml_roundtrip_equal=True,
        actual_osc_notes_equal_to_source=True,voice_render_onsets_checked=stem_checks,
        drum_source_sha256=helper.sha(drums),drum_source_unchanged=True,
        drum_gain_relative_to_cohesion_v2_db=20*math.log10(.52/.94),
        delivery_gain_db=20*math.log10(gain),same_gain_on_all_outputs=True,
        guide='Sustained sine/second-harmonic core from existing native round voice; no EBow or guitar-source claim. Direct guide dry; context uses retained worn music processor and sparse drums, no pad or separate bass pattern.',
        intentional_colour=data['intended_dissonance'],outputs=outputs,
        excerpt=dict(source='actual rendered in-context bars5–12',start_seconds=start,end_seconds=stop,
                     exit_fade_seconds=.7,added_silence_seconds=.5,third_voice_entry_seconds=16*BEAT),
        source_inputs_unchanged_at_verification=True,osc_sha256=helper.sha(run/'fugue.osc'),
        logs={p.name:helper.sha(p) for p in run.glob('*.log')},
        scope='Pinned native offline composition audition; score transforms and sound/event/export integrity checked. No guitar-source audition, full-song integration, live/Emacs/runtime/lifecycle claim. Musical fit awaits listening.',
        theory_references=['https://musictheory.pugetsound.edu/mt21c/FugueAnalysis.html','https://viva.pressbooks.pub/openmusictheorycopy/chapter/high-baroque-fugal-exposition/'],
        rights='Original composition/guide synthesis. Only retained credited sparse drum derivative is sampled; private Wave Alchemy material stays local/ignored. No artist recording, new library or guitar sample acquired.')
    (run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
    (TRACK/'docs/fugue-v1.json').write_text(json.dumps(evidence,indent=2)+'\n')
    print(json.dumps(dict(run=evidence['run'],notes=len(nodes),gain_db=evidence['delivery_gain_db'],
                         output_files=outputs,entries=evidence['entries'],parallels=data['audit']['parallel_perfect_intervals']),indent=2),flush=True)


if __name__=='__main__':main()
