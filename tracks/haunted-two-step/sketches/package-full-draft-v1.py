"""Audit the complete musical score/audio and prepare an actual-master excerpt."""
from pathlib import Path
from datetime import datetime,timezone
import argparse
import hashlib
import json
import math
import re
import shutil
import struct
import subprocess

import numpy as np
import soundfile as sf

ROOT=Path(__file__).resolve().parents[3]
TRACK=ROOT/"tracks/haunted-two-step"
FFMPEG=Path('/nix/store/vjxi9938pbj85yzlq71hhas4wyvglp6d-ffmpeg-headless-9.0.2-bin/bin/ffmpeg')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rms(data):
    return float(np.sqrt(np.mean(data*data,dtype=np.float64)))


def string(data,at):
    end=data.index(b'\0',at)
    return data[at:end].decode(),(end+4)//4*4


def packet(data,time=0):
    if data.startswith(b'#bundle\0'):
        sec,frac=struct.unpack_from('>II',data,8);at,time=16,sec+frac/2**32
        while at<len(data):
            size,=struct.unpack_from('>I',data,at);at+=4
            yield from packet(data[at:at+size],time);at+=size
        return
    address,at=string(data,0);tags,at=string(data,at);args=[]
    for tag in tags[1:]:
        if tag=='s':value,at=string(data,at)
        elif tag in 'if':value,=struct.unpack_from('>'+tag,data,at);at+=4
        elif tag=='b':
            size,=struct.unpack_from('>I',data,at);at+=4
            value={'bytes':size,'sha256':hashlib.sha256(data[at:at+size]).hexdigest()};at+=(size+3)//4*4
        else:raise ValueError(tag)
        args.append(value)
    yield dict(seconds=time,address=address,args=args)


def read_osc(path):
    data,at,events=path.read_bytes(),0,[]
    while at<len(data):
        size,=struct.unpack_from('>I',data,at);at+=4
        events.extend(packet(data[at:at+size]));at+=size
    assert at==len(data)
    return events


def controls(event):
    return dict(zip(event['args'][4::2],event['args'][5::2]))


def write_checked(path,audio,rate=48000):
    if path.exists():
        old,sr=sf.read(path,always_2d=True,dtype='float32')
        assert sr==rate and np.array_equal(old,audio.astype(np.float32))
    else:sf.write(path,audio,rate,subtype='FLOAT')
    assert audio.shape[1]==2 and np.isfinite(audio).all()
    peak=float(np.max(np.abs(audio)))
    assert 1e-4<peak<.851
    ending=float(np.max(np.abs(audio[-rate//2:])))
    assert ending<1e-6
    return dict(path=str(path.relative_to(ROOT)),sha256=sha(path),sample_rate=rate,channels=2,
                frames=len(audio),seconds=len(audio)/rate,peak=peak,peak_dbfs=20*math.log10(peak),
                rms=rms(audio),ending_peak=ending)


parser=argparse.ArgumentParser();parser.add_argument('run',type=Path)
run=parser.parse_args().run.resolve()
manifest=json.loads((run/'input-manifest.json').read_text())
for rel,expected in manifest['source_hashes'].items():assert sha(run/'snapshot'/rel)==expected,rel
for label in ['full','transition']:
    for phase in ['language','render']:
        path=run/(label+'-'+phase+'.log');log=path.read_text()
        assert not re.search(r'ERROR:|FAILURE IN SERVER|alloc failed|exception|nan|inf detected',log,re.I),path
    assert 'HTS_FULL_V1_EXPORTED' in (run/(label+'-language.log')).read_text()
events=read_osc(run/'full.osc');short=read_osc(run/'transition.osc')
notes=[e for e in events if e['address']=='/s_new' and e['args'][1]>5000]
assert len(notes)>900
loaded=[e['args'][0] for e in events if e['address']=='/b_allocRead']
freed=[e['args'][0] for e in events if e['address']=='/b_free']
assert loaded==freed==list(range(13))
for e in notes:assert .35-1e-6<=e['seconds']<manifest['sections'][-1]['end_seconds']
for e in events:
    if e['address']=='/b_allocRead':
        p=Path(e['args'][1]);assert p.is_file()
        info=sf.info(p)
        assert info.channels==(2 if e['args'][0]==12 else 1)

def at_position(e):return (e['seconds']-.35)/(60/132)

grooves=[e for e in notes if e['args'][0]=='htsFullGrooveV1']
assert not any(288-1e-4<=at_position(e)<352-1e-4 for e in grooves)
assert not any(128-1e-4<=at_position(e)<176-1e-4 for e in grooves)
assert any(abs(at_position(e)-352)<1e-4 for e in grooves)
voice=[e for e in notes if e['args'][0]=='htsVoiceV1']
assert len(voice)>250
anchor=[e for e in voice if abs(at_position(e)-320.5)<1e-4 or abs(at_position(e)-328.5)<1e-4]
assert len(anchor)==2
for e in anchor:
    assert abs(controls(e)['freq']-659.2551138257)<.001
    assert controls(e)['hold']>2
settings=[e for e in events if e['address']=='/n_set']
for position,node,key,value in [(288,1003,'mainGate',0),(288,1004,'warp',1),
                               (352,1003,'mainGate',1),(352,1004,'warp',0)]:
    matches=[e for e in settings if abs(at_position(e)-position)<1e-4 and e['args'][0]==node]
    assert any(dict(zip(e['args'][1::2],e['args'][2::2])).get(key)==value for e in matches)

# The retained standalone passage has the same events but fresh initial FX state.
selected=[e for e in events if e['address'] in ['/s_new','/n_set']
          and e['seconds']>=.35+256*60/132-1e-6 and e['seconds']<.35+384*60/132-1e-6]
short_music=[e for e in short if e['address'] in ['/s_new','/n_set'] and e['seconds']>=.35-1e-6]
assert len(selected)==len(short_music)==427
for a,b in zip(sorted(selected,key=lambda e:(e['seconds'],str(e['args']))),
               sorted(short_music,key=lambda e:(e['seconds'],str(e['args'])))):
    assert a['args']==b['args'] and abs((a['seconds']-256*60/132)-b['seconds'])<1e-5

full,rate=sf.read(run/'full-raw-four-channel.wav',always_2d=True,dtype='float32')
preview,other_rate=sf.read(run/'transition-raw-four-channel.wav',always_2d=True,dtype='float32')
assert rate==other_rate==48000 and full.shape[1]==preview.shape[1]==4
assert np.isfinite(full).all() and np.isfinite(preview).all()
assert abs(len(full)/rate-manifest['expected_full_seconds'])<64/rate
assert abs(len(preview)/rate-manifest['preview']['expected_seconds'])<64/rate
sections=[]
for section in manifest['sections']:
    data=full[round(section['start_seconds']*rate):round(section['end_seconds']*rate)]
    sections.append(dict(**section,mix_rms=rms(data[:,:2]),drum_rms=rms(data[:,2:4]),
                         tonal_plus_fx_rms=rms(data[:,:2]-data[:,2:4])))
assert all(s['mix_rms']>.01 for s in sections)
assert sections[2]['drum_rms']<sections[1]['drum_rms']*.25
reference=json.loads((TRACK/'docs/filthy-kick-eight-bars-v5.json').read_text())['outputs']['mix']['active_rms']
main_rms=sections[1]['mix_rms']
gain=min(reference/main_rms,.85/max(float(np.max(np.abs(full[:,:2]))),float(np.max(np.abs(preview[:,:2])))))
gain_db=20*math.log10(gain)
master=full[:,:2]*gain
outputs={'master':write_checked(run/'haunted-two-step-full-song-v1.wav',master)}

# Deliver the actual master passage, preserving all inherited delay/reverb state.
start_seconds=.35+64*4*60/132
end_seconds=.35+96*4*60/132
excerpt=master[round(start_seconds*rate):round(end_seconds*rate)].copy()
fade_frames=round(1.5*rate)
excerpt[-fade_frames:]*=np.linspace(1,0,fade_frames,dtype=np.float32)[:,None]
excerpt=np.concatenate([excerpt,np.zeros((rate//2,2),dtype=np.float32)])
outputs['warp_excerpt']=write_checked(run/'haunted-two-step-refrain-warp-return-v1.wav',excerpt)
assert np.array_equal(excerpt[:-fade_frames-rate//2],master[round(start_seconds*rate):round(end_seconds*rate)-fade_frames])
assert FFMPEG.is_file()
mp3=run/'haunted-two-step-full-song-v1.mp3'
if not mp3.exists():
    subprocess.run([str(FFMPEG),'-v','error','-i',str(run/'haunted-two-step-full-song-v1.wav'),
                    '-c:a','libmp3lame','-q:a','2','-metadata','title=Haunted Two-Step — Full Draft V1',
                    str(mp3)],check=True)
decoded=run/'mp3-decode-check.wav'
if not decoded.exists():
    subprocess.run([str(FFMPEG),'-v','error','-i',str(mp3),'-c:a','pcm_f32le',str(decoded)],check=True)
decoded_audio,decoded_rate=sf.read(decoded,always_2d=True,dtype='float32')
assert decoded_rate==rate and decoded_audio.shape[1]==2 and np.isfinite(decoded_audio).all()
assert abs(len(decoded_audio)/rate-len(master)/rate)<.06
assert np.max(np.abs(decoded_audio))<.999 and np.max(np.abs(decoded_audio[-rate//2:]))<1e-5
outputs['listening_mp3']=dict(path=str(mp3.relative_to(ROOT)),sha256=sha(mp3),decoded_seconds=len(decoded_audio)/rate,
                              decoded_peak=float(np.max(np.abs(decoded_audio))),bytes=mp3.stat().st_size)
changes=[rel for rel,expected in manifest['source_hashes'].items()
         if not (ROOT/rel).is_file() or sha(ROOT/rel)!=expected]
evidence=dict(created_utc=datetime.now(timezone.utc).isoformat(),track='haunted-two-step',version='full-song-v1',
    source_reference=manifest['source_reference'],base_commit=manifest['base_commit'],bpm=132,bars=128,
    sections=sections,outputs=outputs,gain_compensation_db=gain_db,
    gain_method='One whole-song/excerpt gain targets accepted V5 first-refrain active RMS with a common0.85 peak ceiling.',
    musical_notes=len(notes),voice_notes=len(voice),buffer_ids_loaded=loaded,buffer_ids_freed=freed,
    original_palette='Accepted drum/kick-only stem reconstructed from V3/V5 with documented gains; no old pitched backing.',
    new_composition='Complete eight-bar main melody with phrase variants; long-note A-major-centred open section; F#minor/Fmajor chromatic warp with E anchors and high/low voices; gradual melodic escape; final return and coda. These exact notes/chords/balances are assistant choices.',
    excerpt=dict(source='actual full master',start_seconds=start_seconds,end_seconds=end_seconds,
                 exit_fade_seconds=1.5,added_quiet_seconds=.5,warp_seconds=131.2590909090909-start_seconds,
                 return_seconds=160.35-start_seconds,exact_before_exit_fade=True),
    retained_standalone_transition=dict(path='transition-raw-four-channel.wav',musical_events=427,
        limitation='Fresh initial delay/reverb state; retained as diagnostic, not delivered as an identical master excerpt.'),
    logs={name:sha(run/name) for name in ['full-language.log','full-render.log','transition-language.log','transition-render.log']},
    scores={name:sha(run/name) for name in ['full.osc','transition.osc']},source_changes_since_freeze=changes,
    raw_files={name:sha(run/name) for name in ['full-raw-four-channel.wav','transition-raw-four-channel.wav']},
    packager_sha256=sha(Path(__file__)),ffmpeg=str(FFMPEG),
    failed_export_attempt=manifest.get('failed_export_attempt'),export_correction=manifest.get('correction'),
    review='Fresh read-only reviewer checked source/export/routing/raw audio; flagged initial FX-state mismatch in standalone excerpt. Delivered excerpt is now cut from the actual master.',
    scope='Pinned native offline full-song rendering and exported-event/audio integration checks. No supported studio adapter, live player, Emacs/loading-interruption/reevaluation/emergency-stop or runtime-tier claim.',
    musical_acceptance='Existing palette/warp-transition direction accepted; full composition and melodic/harmonic fit await listening.',
    rights='Existing credited source recordings and procedural synthesis only; restricted drum derivative stays in ignored private-tanzbar directory. No new library/engine/plugin or artist recording.',
)
(run/'verification.json').write_text(json.dumps(evidence,indent=2)+'\n')
(run/'actual-full-score-events.json').write_text(json.dumps(events,indent=2)+'\n')
(TRACK/'docs/full-song-v1.json').write_text(json.dumps(evidence,indent=2)+'\n')
shutil.copy2(Path(__file__),run/'package-full-draft-v1.py')
print(json.dumps(dict(gain_compensation_db=gain_db,musical_notes=len(notes),voice_notes=len(voice),
                     outputs=outputs,sections=sections,excerpt=evidence['excerpt'],source_changes=changes),indent=2))
