"""Write the original three-voice composition, its score and editable MIDI."""
from pathlib import Path
import json
import struct
import xml.etree.ElementTree as ET

TRACK=Path(__file__).resolve().parents[1]
BPM=132

# A four-bar, seven-note subject. Time is in quarter-note beats.
SUBJECT=[(0,66,3),(3,73,1),(4,71,2),(6,69,4),(10,73,1),(11,64,1),(12,66,4)]
# Thirds/sixths against the subject: invertible at the octave in the exposition.
COUNTER=[(0,57,2),(2,62,1),(3,64,1),(4,62,2),(6,61,2),(8,66,1),
         (9,61,1),(10,57,1),(11,61,1),(12,62,2),(14,57,2)]
INVERSION=[(0,78,3),(3,71,1),(4,73,2),(6,74,4),(10,71,1),(11,80,1),(12,78,4)]
VOICES={name:[] for name in ['upper','middle','lower']}
ENTRIES=[]


def put(voice,start,notes,transpose=0,scale=1,role='free'):
    for offset,pitch,length in notes:
        VOICES[voice].append(dict(beat=start+offset*scale,midi=pitch+transpose,
                                  duration=length*scale,role=role))
    if role in ['subject','real-answer','tonal-inversion','stretto-subject','augmented-subject']:
        ENTRIES.append(dict(voice=voice,beat=start,bar=start/4+1,role=role,
                            transpose=transpose,duration_scale=scale))


def line(voice,start,pitches_durations,role='free'):
    offset=0
    notes=[]
    for pitch,duration in pitches_durations:
        notes.append((offset,pitch,duration))
        offset+=duration
    put(voice,start,notes,role=role)


def build():
    put('middle',0,SUBJECT,role='subject')
    put('upper',16,SUBJECT,transpose=7,role='real-answer')
    put('middle',16,COUNTER,transpose=7,role='countersubject')
    put('lower',32,SUBJECT,transpose=-12,role='subject')
    put('upper',32,COUNTER,transpose=12,role='countersubject-inverted-position')
    line('middle',32,[(61,2),(66,1),(64,1),(66,4),(64,1),(68,1),
                     (66,1),(64,1),(62,2),(61,2)],'exposition-free-counterpoint')

    # A descending episode moves through D/F#-minor, E/B-minor and C# major.
    line('upper',48,[(78,2),(76,1),(74,1),(73,2),(71,1),(69,1),
                    (76,2),(74,1),(73,1),(71,2),(69,1),(68,1)],'sequential-episode')
    line('middle',48,[(69,2),(68,1),(66,1),(64,2),(62,1),(61,1),
                     (68,2),(66,1),(64,1),(62,2),(61,1),(65,1)],'sequential-episode')
    line('lower',48,[(50,4),(54,2),(56,1),(57,1),
                    (52,4),(47,2),(49,2)],'episode-bass')

    # Tonal inversion mirrors the scale contour, retaining D natural.
    put('upper',64,INVERSION,role='tonal-inversion')
    line('middle',64,[(69,2),(66,1),(62,1),(64,2),(66,2),(69,1),
                     (66,1),(62,1),(71,1),(69,4)],'inversion-counterpoint')
    line('lower',64,[(54,2),(50,1),(52,1),(49,2),(47,2),(54,2),
                    (47,1),(52,1),(54,4)],'inversion-bass')

    # Exact subject entries eight beats apart; the bass stretches the same
    # subject to twice its duration. All three roles remain melodic parts.
    put('upper',80,SUBJECT,transpose=12,role='stretto-subject')
    put('middle',88,SUBJECT,role='stretto-subject')
    put('lower',80,SUBJECT,transpose=-24,scale=2,role='augmented-subject')
    line('upper',96,[(73,2),(76,1),(73,1),(69,2),(68,2),(69,2),
                    (68,2),(66,2),(68,1),(64,1)],'stretto-release')
    line('middle',104,[(61,4),(57,2),(61,2)],'stretto-release')

    # Dmaj7 colour -> C#7sus4 resolving to E# -> quiet F# minor.
    line('upper',112,[(66,5),(65,3),(66,3),(68,1),(69,4)],'cadence')
    line('middle',112,[(57,2),(61,2),(59,2),(56,2),(57,4),(61,4)],'cadence')
    line('lower',112,[(50,4),(49,4),(42,8)],'cadence')
    for voice in VOICES.values():voice.sort(key=lambda n:n['beat'])


def active(voice,beat):
    return next((n for n in VOICES[voice] if n['beat']<=beat<n['beat']+n['duration']),None)


def audit():
    for name,voice in VOICES.items():
        for i,note in enumerate(voice):
            assert note['duration']>=1 and 0<=note['beat']<128
            assert note['beat']+note['duration']<=128
            if i:assert voice[i-1]['beat']+voice[i-1]['duration']<=note['beat'],(name,note)
        assert voice[-1]['beat']+voice[-1]['duration']==128
    for entry in ENTRIES:
        if entry['role']=='tonal-inversion':continue
        got=[n for n in VOICES[entry['voice']] if n['beat']>=entry['beat'] and
             n['beat']<entry['beat']+16*entry['duration_scale']]
        assert [(n['beat']-entry['beat'],n['midi'],n['duration']) for n in got]==[
            (o*entry['duration_scale'],p+entry['transpose'],d*entry['duration_scale']) for o,p,d in SUBJECT]
    for name,start,shift in [('middle',16,7),('upper',32,12)]:
        got=[n for n in VOICES[name] if start<=n['beat']<start+16]
        assert [(n['beat']-start,n['midi'],n['duration']) for n in got]==[(o,p+shift,d) for o,p,d in COUNTER]
    degree={pitch:i for i,pitch in enumerate([p for p in range(30,100) if p%12 in [1,2,4,6,8,9,11]])}
    for (o,p,d),(io,ip,iduration) in zip(SUBJECT,INVERSION):
        assert (o,d)==(io,iduration)
        assert degree[ip]-degree[78]==-(degree[p]-degree[66])
    # Invertible exposition pairs and the two compressed later entries.
    for start,stop,first,second in [(16,32,'middle','upper'),(32,48,'lower','upper'),(88,96,'middle','upper')]:
        for t in range(start,stop):
            assert (active(second,t)['midi']-active(first,t)['midi'])%12 in [0,3,4,7,8,9]
    points=sorted({n['beat'] for v in VOICES.values() for n in v})
    parallels=[]
    crossings=[]
    seconds=[]
    for first,second in [('lower','middle'),('lower','upper'),('middle','upper')]:
        prior=None
        for t in points:
            a,b=active(first,t),active(second,t)
            if a is None or b is None:prior=None;continue
            interval=b['midi']-a['midi']
            if interval<0:crossings.append(dict(beat=t,voices=[first,second]))
            if interval%12 in [1,2,10,11]:
                seconds.append(dict(beat=t,voices=[first,second],pitches=[a['midi'],b['midi']],interval=interval))
            if prior:
                olda,oldb,oldinterval,oldtime=prior
                da,db=a['midi']-olda,b['midi']-oldb
                if da*db>0 and interval%12==oldinterval%12 and interval%12 in [0,7]:
                    parallels.append(dict(beat=t,previous_beat=oldtime,voices=[first,second],interval=interval))
            prior=a['midi'],b['midi'],interval,t
    assert not crossings,crossings
    assert not parallels,parallels
    # F# is prepared above D, held across the C# bass arrival, and resolves to
    # E# one beat later: a written4–3 suspension, rather than just a sus chord.
    assert active('upper',115)['midi']==active('upper',116)['midi']==66
    assert active('upper',117)['midi']==65
    assert active('lower',115)['midi']==50 and active('lower',116)['midi']==49
    return dict(note_counts={v:len(n) for v,n in VOICES.items()},entries=ENTRIES,
                one_note_per_voice=True,subject_transformations_verified=True,
                vertical_seconds_sevenths=seconds,parallel_perfect_intervals=parallels,
                scope='Onset/sounding-note and exact transformation audit, not automatic certification of musical fit or strict species counterpoint.')


def vlq(n):
    out=[n&127]
    while n>>7:
        n>>=7
        out.insert(0,(n&127)|128)
    return bytes(out)


def midi(path):
    tracks=[]
    conductor=[(0,b'\xff\x51\x03'+round(60_000_000/BPM).to_bytes(3,'big')),
               (0,b'\xff\x58\x04\x04\x02\x18\x08'),(0,b'\xff\x59\x02\x03\x01')]
    for entry in ENTRIES:
        label=(entry['voice']+' '+entry['role']).encode()
        conductor.append((round(entry['beat']*480),b'\xff\x06'+vlq(len(label))+label))
    all_events=[conductor]
    for channel,(name,voice) in enumerate(VOICES.items()):
        text=name.encode()
        events=[(0,b'\xff\x03'+vlq(len(text))+text),(0,bytes([0xc0+channel,19]))]
        for n in voice:
            start=round(n['beat']*480)
            end=round((n['beat']+n['duration'])*480)
            events += [(start,bytes([0x90+channel,n['midi'],72])),(end,bytes([0x80+channel,n['midi'],0]))]
        all_events.append(events)
    for events in all_events:
        events.sort(key=lambda e:(e[0],0 if e[1][0]&0xf0==0x80 else 1))
        body=b''
        last=0
        for tick,data in events:
            body+=vlq(tick-last)+data
            last=tick
        body+=vlq(128*480-last)+b'\xff\x2f\x00'
        tracks.append(b'MTrk'+struct.pack('>I',len(body))+body)
    path.write_bytes(b'MThd'+struct.pack('>IHHH',6,1,len(tracks),480)+b''.join(tracks))


def musicxml(path):
    score=ET.Element('score-partwise',version='4.0')
    work=ET.SubElement(score,'work')
    ET.SubElement(work,'work-title').text='Haunted Two-Step — Three-Voice Fugue, V1'
    parts=ET.SubElement(score,'part-list')
    for i,name in enumerate(VOICES,1):
        p=ET.SubElement(parts,'score-part',id=f'P{i}')
        ET.SubElement(p,'part-name').text=name.title()+' — sustained guide'
    spelling={0:('C',0),1:('C',1),2:('D',0),3:('D',1),4:('E',0),
              5:('E',1),6:('F',1),7:('G',0),8:('G',1),9:('A',0),10:('A',1),11:('B',0)}
    names={4:'whole',3:'half',2:'half',1:'quarter'}
    for i,(name,voice) in enumerate(VOICES.items(),1):
        part=ET.SubElement(score,'part',id=f'P{i}')
        for bar in range(32):
            measure=ET.SubElement(part,'measure',number=str(bar+1))
            if bar==0:
                attr=ET.SubElement(measure,'attributes')
                ET.SubElement(attr,'divisions').text='4'
                key=ET.SubElement(attr,'key')
                ET.SubElement(key,'fifths').text='3'
                ET.SubElement(key,'mode').text='minor'
                time=ET.SubElement(attr,'time')
                ET.SubElement(time,'beats').text='4'
                ET.SubElement(time,'beat-type').text='4'
                clef=ET.SubElement(attr,'clef')
                ET.SubElement(clef,'sign').text='F' if name=='lower' else 'G'
                ET.SubElement(clef,'line').text='4' if name=='lower' else '2'
                direction=ET.SubElement(measure,'direction')
                dtype=ET.SubElement(direction,'direction-type')
                ET.SubElement(dtype,'words').text='Quarter =132; long connected lines. Guide timbre; EBow sound to follow.'
                ET.SubElement(direction,'sound',tempo=str(BPM))
            for entry in ENTRIES:
                if entry['voice']==name and entry['beat']==bar*4:
                    direction=ET.SubElement(measure,'direction')
                    dtype=ET.SubElement(direction,'direction-type')
                    ET.SubElement(dtype,'words').text=entry['role']
            cursor=bar*4
            stop=cursor+4
            while cursor<stop:
                n=active(name,cursor)
                next_onset=min([v['beat'] for v in voice if v['beat']>cursor]+[stop])
                length=min(stop-cursor,n['beat']+n['duration']-cursor if n else next_onset-cursor)
                node=ET.SubElement(measure,'note')
                if n:
                    pitch=ET.SubElement(node,'pitch')
                    step,alter=spelling[n['midi']%12]
                    ET.SubElement(pitch,'step').text=step
                    if alter:ET.SubElement(pitch,'alter').text=str(alter)
                    ET.SubElement(pitch,'octave').text=str(n['midi']//12-1)
                else:ET.SubElement(node,'rest')
                ET.SubElement(node,'duration').text=str(int(length*4))
                if n and cursor>n['beat']:ET.SubElement(node,'tie',type='stop')
                if n and cursor+length<n['beat']+n['duration']:ET.SubElement(node,'tie',type='start')
                ET.SubElement(node,'type').text=names[length]
                if length==3:ET.SubElement(node,'dot')
                if n and alter:ET.SubElement(node,'accidental').text='sharp'
                if n and (cursor>n['beat'] or cursor+length<n['beat']+n['duration']):
                    notations=ET.SubElement(node,'notations')
                    if cursor>n['beat']:ET.SubElement(notations,'tied',type='stop')
                    if cursor+length<n['beat']+n['duration']:ET.SubElement(notations,'tied',type='start')
                cursor+=length
            if bar==31:
                barline=ET.SubElement(measure,'barline',location='right')
                ET.SubElement(barline,'bar-style').text='light-heavy'
    ET.indent(score)
    ET.ElementTree(score).write(path,encoding='utf-8',xml_declaration=True)


def main():
    build()
    checks=audit()
    data=dict(title='Haunted Two-Step — Three-Voice Fugue V1',bpm=BPM,bars=32,key='F# minor',
        source_reference='chat:2026-11-08-ebow-direction-compose-fugue-first',
        subject=SUBJECT,countersubject=COUNTER,tonal_inversion=INVERSION,voices=VOICES,entries=ENTRIES,
        form=[dict(start_bar=1,bars=12,name='three-voice exposition'),dict(start_bar=13,bars=4,name='descending episode'),
              dict(start_bar=17,bars=4,name='tonal inversion'),dict(start_bar=21,bars=8,name='stretto and augmentation'),
              dict(start_bar=29,bars=4,name='suspended dominant and quiet tonic')],
        compositional_choice='Harmony follows the counterpoint rather than repeating the earlier fixed four-chord loop. F# minor/D/A/E regions remain landmarks; real answer briefly uses C# minor, E# makes the final dominant explicit.',
        intended_dissonance='Extended pedal colours in bars21–26, including B over A in bar24 resolving to A; E(add9) colour in bar26. Contemporary tonal fugue, not a strict-species exercise.',
        musical_status='New original composition for listening; EBow source/design deliberately deferred.',audit=checks)
    (TRACK/'parts/fugue-v1.json').write_text(json.dumps(data,indent=2)+'\n')
    lines=['// Generated composition data; see compose-fugue-v1.py and fugue-v1.json.','(','~htsFugueNotes=[']
    for voice,name in enumerate(VOICES):
        for n in VOICES[name]:lines.append(f"    [{n['beat']},{voice},{n['midi']},{n['duration']}],")
    lines[-1]=lines[-1].rstrip(',')
    lines+= ['];',')']
    (TRACK/'parts/fugue-v1-data.scd').write_text('\n'.join(lines)+'\n')
    midi(TRACK/'parts/fugue-v1.mid')
    musicxml(TRACK/'parts/fugue-v1.musicxml')
    print(json.dumps(checks,indent=2))


if __name__=='__main__':main()
