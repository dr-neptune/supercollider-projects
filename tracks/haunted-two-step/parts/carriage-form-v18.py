"""Written changes to the three-voice fugue in the 96-bar carriage draft."""
from copy import deepcopy

# Beats are zero based from the start of bar one. Voices: upper, middle, lower.
def arrange(original):
    notes = []
    def add(voice, beat, pitch, duration, amp, pan, phrase):
        notes.append(dict(voice=voice, beat=beat, midi=pitch, duration=duration,
                          amp=amp, pan=pan, phrase=phrase))
    for original_note in original:
        n = deepcopy(original_note)
        beat, voice = n["beat"], n["voice"]
        # Clear the first two dub bars, then hand the two-note answer to the upper line.
        if 96 <= beat < 104 or (voice == 0 and 104 <= beat < 112):
            continue
        # Clear the two return bars for a genuine register exchange. Leave the middle
        # voice room for its answer and the upper voice a rest while the fifth speaks.
        if 320 <= beat < 328 or (voice in [0, 1] and 328 <= beat < 332):
            continue
        notes.append(n)
    motif = [(0,54,2),(2,50,1),(3,52,1),(4,49,4)]
    for at, midi, duration in motif:
        add(2,96+at,midi,duration,.155,0,"dub subject")
        add(0,320+at,midi+24,duration,.116,-.25,"upper subject")
    add(0,105.5,76,1.25,.053,.46,"distant dub reply")
    add(0,107.25,73,2.5,.049,.52,"distant dub reply")
    add(1,320,57,7.90,.100,.20,"held inner voice")
    add(2,320,42,4,.12,0,"pedal under high subject")
    add(2,324,45,4,.12,0,"pedal under high subject")
    add(1,328,66,3,.129,.20,"opening fifth answers")
    add(1,331,73,1,.129,.20,"opening fifth answers")
    notes.sort(key=lambda n:(n["beat"],n["voice"]))
    for voice in range(3):
        line=[n for n in notes if n["voice"]==voice]
        assert all(a["beat"]+a["duration"] <= b["beat"]+1e-8 for a,b in zip(line,line[1:]))
    return notes
