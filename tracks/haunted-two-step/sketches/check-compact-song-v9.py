"""Independent checks of actual compact-song score, source identities and audio."""
from pathlib import Path
from datetime import datetime,timezone
import hashlib
import importlib.util
import json
import math
import re
import subprocess
import sys
import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/'tracks/haunted-two-step'
BEAT=60/132;BAR=4*BEAT;RATE=48000


def main(run):
    s=importlib.util.spec_from_file_location('hts_tools',TRACK/'sketches/render-cohesion-v2.py')
    h=importlib.util.module_from_spec(s);s.loader.exec_module(h)
    e=json.loads((run/'verification.json').read_text());m=json.loads((run/'input-manifest.json').read_text())
    sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
    for rel,want in m['source_hashes'].items():
        assert sha(run/'snapshot'/rel)==want,rel
        assert sha(ROOT/rel)==want,rel
    for rel,want in m['generated_sources'].items():assert sha(run/rel)==want,rel
    for rel,want in m['compiled_scores'].items():assert sha(run/rel)==want,rel
    for rel,want in e['logs'].items():
        p=run/rel;assert sha(p)==want
        assert not re.search(r'ERROR:|FAILURE IN SERVER|alloc failed|exception|nan detected|inf detected',p.read_text(),re.I),rel
    spec=json.loads((run/'arrangement.json').read_text())
    assert [(x['start_bar'],x['bars'],x['name']) for x in spec['sections']]==[
        (1,8,'arrival'),(9,16,'groove'),(25,8,'dub'),(33,16,'development'),
        (49,16,'warp'),(65,24,'return'),(89,8,'dissolve')]
    assert spec['bars']==96 and spec['bpm']==132
    expected_seconds=.35+384*BEAT+10.24
    assert abs(spec['seconds']-expected_seconds)<1e-9
    notes=json.loads((run/'arranged-notes.json').read_text())
    original=json.loads((run/'snapshot/tracks/haunted-two-step/parts/fugue-v1.json').read_text())
    assert len(notes)==e['notes'] and sum(n['boundary_edit'] for n in notes)==2
    original_tuples=sorted((n['beat'],i,n['midi'],n['duration'])
        for i,line in enumerate(original['voices'].values()) for n in line)
    final=sorted((n['beat']-256,n['voice'],n['midi'],n['duration']) for n in notes if n['block']==5)
    assert final==original_tuples and len(final)==158
    for n in notes:
        source=original['voices'][n['source_voice']][n['source_index']]
        assert n['midi']==source['midi'] and n['source_beat']==source['beat']
        assert n['duration']<=source['duration'] and 0<=n['beat']<384
        assert n['beat']+n['duration']<=384
    actual=h.read_osc(run/'guide.osc')
    old=h.read_osc(run/'snapshot/tracks/haunted-two-step/renders/fugue-v1-gglwnia3/fugue.osc')
    assert [x['args'][0] for x in actual if x['address']=='/d_recv']==[x['args'][0] for x in old if x['address']=='/d_recv']
    events=sorted([x for x in actual if x['address']=='/s_new' and x['args'][0]=='htsFugueGuideV1'],
        key=lambda x:(x['seconds'],h.controls(x)['out']))
    assert len(events)==len(notes)
    for a,n in zip(events,notes):
        c=h.controls(a)
        assert abs(a['seconds']-(.35+n['beat']*BEAT))<1e-7
        assert c['out']==16+n['voice']*2 and round(69+12*math.log2(c['freq']/440))==n['midi']
        assert abs(c['seconds']-n['duration']*BEAT)<2e-6
        assert abs(c['amp']-n['amp'])<1e-7 and abs(c['pan']-n['pan'])<1e-7
    assert any(x['address']=='/n_free' and x['args']==[1000] for x in actual)
    score=h.read_osc(run/'full.osc')
    nodes=[x for x in score if x['address']=='/s_new']
    assert len(nodes)==1 and nodes[0]['args'][0]=='htsCompactSongV9'
    assert abs(nodes[0]['seconds']-(.1+.35-.08))<1e-7
    loads=[x['args'] for x in score if x['address']=='/b_allocRead']
    assert loads==[[i,str(run/'sources'/(name+'.wav'))] for i,name in enumerate(['core','shaker','music'])]
    assert [x['args'] for x in score if x['address']=='/b_free']==[[0],[1],[2]]
    assert any(x['address']=='/n_free' and x['args']==[1000] for x in score)
    changes=[]
    for x in score:
        if x['address']=='/n_set':
            values=dict(zip(x['args'][1::2],x['args'][2::2]))
            changes.append((x['seconds'],values))
    rates=[(t,c['coreRate']) for t,c in changes if 'coreRate' in c]
    assert len(rates)==3 and [r for _,r in rates]==[1,.5,1]
    assert abs(rates[1][0]-(.1+.35+48*BAR))<1e-7, 'warp rate must change on the musical downbeat'
    assert abs(rates[2][0]-(.1+.35+64*BAR))<1e-7, 'return rate must change on the musical downbeat'
    assert abs(rates[2][0]-rates[1][0]-16*BAR)<1e-7
    for cue,(time,values) in zip(spec['cues'],changes):
        assert abs(time-(.1+cue['seconds']))<1e-7
        assert set(values)==set(cue['controls'])
        assert all(abs(values[k]-v)<1e-5 for k,v in cue['controls'].items())
    assert len(changes)==len(spec['cues'])
    loopframes=sf.info(run/'sources/core.wav').frames
    assert loopframes==round(8*BAR*RATE)
    halfspeed_loop_error_frames=abs((rates[2][0]-rates[1][0])*.5*RATE-loopframes)
    assert halfspeed_loop_error_frames<1
    # Observe the actual core audio, not only matching duration/OSC controls.
    # The previously stretched source prefix placed these peaks~85ms late.
    kick_offsets={}
    core_path=run/'haunted-two-step-compact-v9-core.wav'
    for bar in [8,48,56,64]:
        downbeat=.35+bar*BAR;start=round((downbeat-.12)*RATE)
        chunk,_=sf.read(core_path,start=start,frames=round(.32*RATE),always_2d=True)
        found=np.flatnonzero(np.max(abs(chunk),axis=1)>.08)
        assert len(found),(bar,'no core attack')
        offset=(start+int(found[0]))/RATE-downbeat
        assert -.045<offset<.035,(bar,'core attack is displaced from the musical grid',offset)
        kick_offsets[str(bar+1)]=offset
    for name,o in e['outputs'].items():
        p=run/name;assert sha(p)==o['sha256'],name
        info=sf.info(p);assert info.channels==2 and info.samplerate==RATE
        assert abs(info.frames/RATE-o['seconds'])<1e-10
        peak=0
        for block in sf.blocks(p,blocksize=65536,always_2d=True):
            assert np.isfinite(block).all(),name
            peak=max(peak,float(np.max(abs(block))))
        assert .001<peak<.85 and abs(peak-o['peak'])<1e-8,name
        if 'edited_exit' not in o:
            assert info.frames==round(expected_seconds*RATE)
            tail,_=sf.read(p,start=info.frames-24000,always_2d=True)
            assert np.max(abs(tail))<.0001,name
        else:
            edge,_=sf.read(p,start=info.frames-1,always_2d=True)
            assert np.max(abs(edge))<1e-10
    # Stream additive stems to avoid loading all full-song multichannel files.
    names=['full','drums','fugue','shared-room','rainbow']
    streams=[sf.SoundFile(run/f'haunted-two-step-compact-v9-{n}.wav') for n in names]
    error=0
    try:
        while True:
            chunks=[s.read(65536,always_2d=True) for s in streams]
            if not len(chunks[0]):break
            error=max(error,float(np.max(abs(chunks[0]-sum(chunks[1:])))))
    finally:
        for s in streams:s.close()
    assert error<2e-7,error
    o=e['outputs']['haunted-two-step-compact-v9-warp-return.wav']
    excerpt,_=sf.read(run/'haunted-two-step-compact-v9-warp-return.wav',always_2d=True)
    master,_=sf.read(run/'haunted-two-step-compact-v9-full.wav',start=o['source_start_frame'],stop=o['source_end_frame'],always_2d=True)
    a=round(o['edited_entry']*RATE);b=round(o['edited_exit']*RATE)
    assert np.array_equal(excerpt[a:-b],master[a:-b])
    assert abs(o['warp_seconds']-4*BAR)<1e-9 and abs(o['return_seconds']-20*BAR)<1e-9
    assert sha(Path(m['packager_tool']['path']))==m['packager_tool']['sha256']
    assert sha(ROOT/e['mp3']['path'])==e['mp3']['sha256']
    checks=run/'checks';checks.mkdir(exist_ok=True)
    decoded=checks/'mp3-decoded.wav'
    subprocess.run([m['packager_tool']['path'],'-nostdin','-hide_banner','-loglevel','error','-y',
        '-i',str(ROOT/e['mp3']['path']),'-c:a','pcm_f32le',str(decoded)],check=True)
    info=sf.info(decoded);assert info.channels==2 and info.samplerate==RATE
    assert abs(info.duration-expected_seconds)<.05
    mp3peak=0
    for chunk in sf.blocks(decoded,blocksize=65536,always_2d=True):
        assert np.isfinite(chunk).all();mp3peak=max(mp3peak,float(np.max(abs(chunk))))
    assert mp3peak<1
    report=dict(checked_utc=datetime.now(timezone.utc).isoformat(),run=e['run'],
        checker_sha256=sha(Path(__file__)),source_hashes_rechecked=len(m['source_hashes']),
        actual_notes_checked=len(events),final_source_notes_preserved=158,boundary_edits=2,
        identical_compiled_source_definitions=16,exact96bar_sections=True,
        halfspeed_warp_bars=16,halfspeed_loop_error_frames=halfspeed_loop_error_frames,
        observed_core_attack_offsets_seconds=kick_offsets,
        controls_checked=len(changes),buffers_loaded_and_freed=3,stems_sum_max_error=error,
        output_files_checked=len(e['outputs']),excerpt_interior_sample_identical=True,
        mp3_decode_peak=mp3peak,master_peak=e['outputs']['haunted-two-step-compact-v9-full.wav']['peak'],
        scope='Full native arrangement/integration and listening-file checks. No live-runtime/Emacs or physical simulation tests; musical realization awaits listening.')
    (checks/'integration.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2))


if __name__=='__main__':main(Path(sys.argv[1]).resolve())
