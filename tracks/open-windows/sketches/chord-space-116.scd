// Preserved 116 BPM chord/space draft before the liquid-jungle revision.
// Open Windows — song 2 | D major | 168 bars | 116 BPM | about 6:00 with release.
// Play through this checkout's bin/sclang in Emacs: C-c r. Stop: C-c C-s.
// Evaluate the complete saved file to restart this song.
// Carries forward Same Way Home's accepted AM attack, mono bass and circuit drums.
// Listening revision: foreground synth chords, longer chorus/delay/reverb, fewer melody attacks.
// New music: major ninths / thirteenths, Lydian colour, secondary dominants,
// borrowed iv6, voice-led inner parts, quintuplets and a 7/8–9/8 middle.
// Harmony, form and instrumental choices are the assistant's first listening draft.
// No new samples/plugins. The three existing instrument sources load unchanged.
//
// Offline export from the repository root:
// OW_SCORE_OSC=/tmp/open-windows.osc QT_QPA_PLATFORM=offscreen \
//   ./bin/sclang -D tracks/open-windows/score.scd
// nix develop path:. -c scsynth -N /tmp/open-windows.osc _ \
//   "$PWD/tracks/open-windows/renders/open-windows-full.wav" 48000 WAV float -i 0 -o 2 -D 0
// OW_START_BAR=17 OW_BAR_COUNT=8 selects eight bars of the first theme instead.
// Selection variables use 1-based bars and also work during live playback.
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory = if(file.isNil) { "tracks/open-windows/sketches".absolutePath } { file.absolutePath.dirname };
var setupOnly = ~owSetupOnly ? false, oscPath = "OW_SCORE_OSC".getenv;
var bpm = 116, beatSeconds = 60 / bpm, tail = 12.5;
var chords, sections, bars = List.new, events = List.new, cursor = 0;
var definitions, add, makeChord, makeScore;
var startBar = ("OW_START_BAR".getenv ? "1").asInteger - 1;
var barCount = ("OW_BAR_COUNT".getenv ? "168").asInteger;

(directory +/+ "../../../instruments/electronic-voice-am.scd").load;
(directory +/+ "../../../instruments/round-bass.scd").load;
(directory +/+ "../../../instruments/synthetic-drums.scd").load;

// Bass MIDI note, explicit upper voicing, foreground cell and permitted pitch classes.
makeChord = { |name, root, upper, melody, allowed|
    (name: name, root: root, upper: upper, melody: melody, allowed: allowed)
};
chords = (
    d: makeChord.("Dmaj9",38,[54,57,61,64,69],[69,76,78,76,74],[1,2,4,6,9,11]),
    aCs: makeChord.("A13/C#",37,[55,59,61,66,69],[73,71,69,66,64],[1,4,6,7,9,11]),
    bm: makeChord.("Bm11",35,[54,57,61,64,69],[66,73,76,74,73],[1,2,4,6,9,11]),
    g: makeChord.("Gmaj9(#11)",31,[54,57,61,66,71],[71,73,78,76,74],[1,2,4,6,7,9,11]),
    fsm: makeChord.("F#m11",30,[52,57,59,64,69],[69,71,73,76,73],[1,4,6,9,11]),
    b7: makeChord.("B7(b9)",35,[51,57,60,63,66],[75,78,72,71,69],[0,3,6,9,11]),
    em: makeChord.("Em9",40,[54,55,59,62,66],[71,78,79,78,76],[2,4,6,7,9,11]),
    a: makeChord.("A13",33,[55,59,61,66,71],[73,71,69,66,64],[1,4,6,7,9,11]),
    d6: makeChord.("D6/9",38,[54,57,59,64,69],[78,76,74,71,69],[2,4,6,9,11]),
    fs7: makeChord.("F#7(b9)",30,[52,55,58,61,66],[73,70,67,66,64],[1,4,6,7,10]),
    gm: makeChord.("Gm6(add9)",31,[52,57,58,62,67],[74,70,69,67,64],[2,4,7,9,10]),
    dFs: makeChord.("Dmaj9/F#",30,[57,61,64,66,69],[78,76,74,73,69],[1,2,4,6,9,11])
);

// 168 bars / 672 quarter notes. Alternating odd meters have the same pair length as 4/4.
sections = [
    (name:"Air through the curtains",bars:16,style:\intro,
        cycle:[\d,\g,\dFs,\em,\d,\g,\em,\a],energy:0.42),
    (name:"Windows open / theme",bars:24,style:\theme,
        cycle:[\d,\aCs,\bm,\g,\fsm,\b7,\em,\a],energy:0.80),
    (name:"The room gets wider",bars:16,style:\lift,
        cycle:[\d6,\g,\a,\d,\fs7,\bm,\gm,\d6],energy:0.90),
    (name:"Across the courtyard / reply",bars:24,style:\reply,
        cycle:[\g,\dFs,\em,\a,\d6,\bm,\em,\a],energy:0.70),
    (name:"Everything suspended",bars:16,style:\quiet,
        cycle:[\g,\dFs,\em,\a,\g,\gm,\d6,\d6],energy:0.38),
    (name:"Seven steps / nine steps",bars:16,style:\odd,
        cycle:[\g,\dFs,\em,\a,\g,\bm,\em,\a],energy:0.78),
    (name:"Gathering light",bars:8,style:\build,
        cycle:[\bm,\g,\em,\a,\fsm,\b7,\em,\a],energy:0.80),
    (name:"Windows open / full return",bars:32,style:\final,
        cycle:[\d,\aCs,\bm,\g,\d6,\g,\em,\a],energy:1.0),
    (name:"Daylight stays",bars:16,style:\coda,
        cycle:[\d6,\g,\em,\a,\gm,\d6,\d6,\d6],energy:0.42)
];
sections.do { |section|
    section.bars.do { |index|
        var beats = if(section.style == \odd) { if(index.even,3.5,4.5) } { 4 };
        bars.add((start:cursor,beats:beats,chord:chords[if(section.style == \coda and: { index >= 8 }) { [\g,\gm,\em,\d6,\d6,\d6,\d6,\d6][index-8] } { section.cycle.wrapAt(index) }],
            style:section.style,energy:section.energy,local:index,section:section.name));
        cursor = cursor + beats;
    };
};
add = { |barIndex, offset, kind, pitch = 60, hold = 0.5, amp = 0.1, pan = 0|
    var bar = bars[barIndex];
    if(offset >= 0 and: { offset < bar.beats }) {
        events.add((beat:bar.start+offset,kind:kind,pitch:pitch,
            hold:hold,amp:amp,pan:pan,bar:barIndex));
    };
};

bars.do { |bar, barIndex|
    var chord=bar.chord, index=bar.local, style=bar.style, energy=bar.energy;
    var sparse=[\intro,\quiet,\coda].includes(style), cycle=index.div(8);
    var upper=chord.upper, melody=chord.melody;
    var leadTimes=if(index.even) { [0.25,2.5] } { [1.0] };
    var leadHolds=[1.8,2.3], kicks, counterPosition, leadOn, counterOn;
    // Sections change their density over time; the added minutes have a dramatic purpose.
    if(style == \intro) { energy = energy * index.linlin(0,15,0.5,1.2) };
    if(style == \quiet) { energy = energy * if(index < 8,0.85,1.1) };
    if(style == \coda) { energy = energy * index.linlin(0,15,1.2,0.3) };
    leadOn = (style != \build or: { index >= 4 });
    if(style == \theme and: { cycle == 2 }) { leadOn = index % 4 < 2 };
    if(style == \reply and: { cycle == 1 }) { leadOn = index.even };
    if(style == \final and: { cycle == 1 }) { leadOn = index % 4 != 3 };
    counterOn = (style != \theme or: { cycle > 0 });
    if(style == \build and: { index < 4 }) { counterOn = false };
    if(style == \final and: { cycle == 2 }) { counterOn = index.odd };
    // Listening revision: let chords lead; reserve the quick answer for one bar in four.
    counterOn=counterOn and: { index%4 == 2 };
    if(barIndex < 164) {
        // Slow string-like voicings and a struck-key layer leave the attack in focus.
        upper.do { |pitch, voice|
            add.(barIndex,voice*0.012,\pad,pitch,
                if(barIndex == 163,14,bar.beats-0.25),
                0.125*energy,voice.linlin(0,4,-0.58,0.58));
        };
        if(sparse) {
            [0].do { |offset, note|
                // The late coda drops the busy arpeggio and lets a single key ring.
                if(style != \coda or: { index < 8 or: { note == 0 } }) {
                    add.(barIndex,offset,\key,upper.wrapAt(note*2)+12,
                        if(barIndex == 163,10,1.8),0.13*energy,[-0.28,0.22,-0.1][note]);
                };
            };
            if(style == \intro and: { index < 4 }) { kicks=[] } {
                kicks=if(index.even) { [0] } { [0,2.5] };
            };
            if(style == \quiet and: { index < 4 }) { kicks=[] };
            if(style == \coda and: { index >= 8 }) { kicks=if(index.even,[0],[]) };
            // High windows into the coming melody, then a long unhurried withdrawal.
            if(style == \intro and: { index >= 8 and: { index.even } }) {
                add.(barIndex,1,\lead,melody[0],1.8,0.22,-0.13);
                add.(barIndex,2.75,\lead,melody[2],1.7,0.18,0.13);
            };
            if(style == \quiet and: { index >= 8 and: { index % 4 == 0 } }) {
                add.(barIndex,0.5,\lead,melody[0]-12,3,0.24,-0.13);
            };
        } {
            // 3+3+2 accents get a different second-bar answer. Bass and kick share every onset.
            kicks=if(index.even) { [0,1.5,3] } { [0,0.75,2,2.75] };
            if(style == \odd) {
                kicks=if(index.even) { [0,1.5,2.5] } { [0,1.5,3,4] };
            };
            if(style == \build and: { index < 4 }) { kicks=[0,2.5] };
            if(leadOn) {
                leadTimes.do { |offset, note|
                    var pitch=melody[if(index.even) { [0,2][note] } { 4 }], hold=leadHolds[note];
                    if(style == \reply) { pitch=pitch-12 };
                    if(style == \final and: { cycle == 2 }) { hold=hold*1.7 };
                    if(style != \reply or: { note != 3 }) {
                        add.(barIndex,offset,\lead,pitch,hold,
                            [0.60,0.54][note]*energy,-0.13);
                    };
                };
            };
            // Five notes across four beats, continuous phase across bar lines.
            // The 0.8-quarter-note pulse is genuinely off the sixteenth-note grid.
            if(counterOn) {
                counterPosition=(((bar.start/0.8).ceil*0.8)-bar.start).round(0.00001);
                while { counterPosition < bar.beats } {
                    var count=((bar.start+counterPosition)/0.8).round.asInteger;
                    if((count%5 != 0) or: { style == \odd }) {
                        add.(barIndex,counterPosition,\counter,upper.wrapAt(count*2)+12,
                            0.55,0.19*energy,0.36);
                    };
                    counterPosition=counterPosition+0.8;
                };
            };
            if(index.even) {
                add.(barIndex,0.025,\key,upper[2],2.5,0.065*energy,-0.35);
            };
            if([\lift,\final].includes(style) and: { index%8 == 7 }) {
                3.do { |note|
                    add.(barIndex,3+(note/3),\key,upper.wrapAt(4-note)+12,
                        0.4,(0.035+(note*0.008))*energy,0.25);
                };
            };
            // The final four bars of the return spread out before the coda.
            if(style == \final and: { index >= 28 }) { kicks=[0,2.5] };
        };
        kicks.do { |offset, note|
            var pitch=chord.root+if((note == 2) and: { index.odd },12,0);
            add.(barIndex,offset,\bass,pitch,0.8,[0.95,0.77,0.85,0.73].wrapAt(note)*energy);
            add.(barIndex,offset,\kick,60,0.3,[0.52,0.38,0.43,0.34].wrapAt(note)*energy);
        };
        if(sparse) {
            if((index >= 5 or: { style != \intro }) and: { style != \coda or: { index < 8 } }) {
                add.(barIndex,2,\rim,60,0.09,0.09*energy,-0.16);
                [0.75,2.75].do { |offset| add.(barIndex,offset,\hat,60,0.07,0.09*energy,0.32) };
            };
        } {
            if(style == \odd) {
                [1.5,3.5].do { |offset| add.(barIndex,offset,\snare,60,0.36,0.40*energy,-0.08) };
            } {
                [1,3].do { |offset| add.(barIndex,offset+0.008,\snare,60,0.36,0.43*energy,-0.08) };
            };
            // Euclidean 7-in-16 hats, rotated each bar; quiet eighths hold the frame.
            (bar.beats*4).asInteger.do { |step|
                var active=(((step+index)*7)%16)<7;
                if(active or: { step%4 == 2 }) {
                    add.(barIndex,step/4+if(step.odd,0.018,0),\hat,60,
                        if(step%8 == 6,0.18,0.07),if(active,0.14,0.07)*energy,0.32);
                };
            };
            [0.875,2.375].do { |offset| add.(barIndex,offset,\rim,60,0.06,0.037*energy,-0.26) };
            if(index%4 == 0) { add.(barIndex,0,\crash,60,1.4,0.15*energy,-0.42) };
            if(index%8 == 7) {
                // A quintuplet fill leaves the last 0.2 beats clear for the next downbeat.
                5.do { |note|
                    add.(barIndex,bar.beats-1.0+(note*0.2),\snare,60,0.06,
                        (0.045+(note*0.021))*energy,note.linlin(0,4,-0.2,0.2));
                };
            };
        };
        if(style == \coda and: { index == 11 }) {
            // D6/9 closes the song. F-sharp makes the major quality unmistakable.
            add.(barIndex,0,\lead,78,9,0.24,-0.08);
            add.(barIndex,1.5,\lead,74,10,0.20,0.10);
        };
    };
};
events=events.asArray.sort { |a,b| a.beat < b.beat };

definitions=[\swhElectronicNote,\swhRoundBass,\swhCircuitKick,\swhCircuitSnare,
    \swhCircuitGhost,\swhCircuitHat,\swhCircuitSpray].collect { |name|
    SynthDescLib.global.at(name).def
};
definitions=definitions++[
    SynthDef(\owKey, { |out=16, freq=440, hold=1, amp=0.1, pan=0|
        var env=EnvGen.kr(Env([0,1,0.35,0],[0.004,0.18,hold.max(0.1)+1.4],[-3,-4,-5]),doneAction:2);
        var strike=EnvGen.kr(Env.perc(0.001,0.11));
        var body=SinOsc.ar(freq,SinOsc.ar(freq*2)*(strike*1.3+0.15));
        var tine=SinOsc.ar(freq*3.002)*0.12*strike;
        var signal=Pan2.ar((body+tine)*env*amp,pan);
        Out.ar(out,signal);
        Out.ar(out+2,signal*0.28);
    }),
    SynthDef(\owPad, { |out=16, freq=220, hold=2, amp=0.03, pan=0|
        var env=EnvGen.kr(Env.linen(0.32,(hold-0.32).max(0.1),1.1,1,-3),doneAction:2);
        var width=SinOsc.kr(0.11,pan*pi).range(0.32,0.62);
        var body=VarSaw.ar(freq*[0.996,1,1.004],[0,0.25,0.6],width).sum*0.20;
        var warmth=SinOsc.ar(freq)*0.26;
        var cutoff=SinOsc.kr(0.065,pan).range(1300,2900);
        var signal=Pan2.ar(RLPF.ar(body+warmth,cutoff,0.65)*env*amp,pan);
        Out.ar(out,signal);
        Out.ar(out+2,signal*0.95);
    }),
    SynthDef(\owLead, { |in=20, out=16, amp=0.43, pan=0, send=0.3|
        var raw=In.ar(in,2);
        var tone=LPF.ar(HPF.ar(raw,85),6800);
        var signal=Balance2.ar(tone[0],tone[1],pan)*amp;
        Out.ar(out,signal);
        Out.ar(out+2,signal*send);
    }),
    SynthDef(\owSpace, { |in=16, out=0, gate=1, amp=0.78|
        var dry=In.ar(in,2), send=LPF.ar(HPF.ar(In.ar(in+2,2),180),6500);
        var chorus=DelayC.ar(send.reverse,0.06,
            SinOsc.kr([0.09,0.13],[0,pi]).range(0.018,0.029));
        var echo=LPF.ar(CombC.ar((send+(chorus*0.65)).reverse,2,
            beatSeconds*[0.75,1.5],[6,7]),3800)*0.30;
        var room=JPverb.ar(send+(chorus*0.3)+(echo*0.5),7.4,0.45,1.65,
            modDepth:0.2,modFreq:0.23,low:0.28,high:0.65);
        var fade=EnvGen.kr(Env.asr(0.01,1,tail-0.2,-4),gate);
        var signal=LeakDC.ar(dry+(chorus*0.25)+echo+(room*0.50));
        Out.ar(out,Limiter.ar(signal*amp,0.90,0.01)*fade);
    })
];

// One schedule drives offline renders and live playback, in seconds against SystemClock.
makeScore={ |first=0, count=168, bus=16, group=1000, createGroup=true, nextID|
    var rows=List.new, serial=1001, ids, start, finish, duration, score;
    var allocate=nextID ?? { { serial=serial+1; serial } };
    var append={ |time, message| rows.add([time,message]) };
    if(first < 0 or: { first >= bars.size or: { count <= 0 } }) {
        Error("OW_START_BAR must be 1..168 and OW_BAR_COUNT must be positive").throw;
    };
    count=count.min(bars.size-first);
    start=bars[first].start;
    finish=bars[first+count-1].start+bars[first+count-1].beats;
    duration=(finish-start)*beatSeconds;
    ids=(bass:allocate.(),lead:allocate.(),counter:allocate.(),space:allocate.());
    definitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    if(createGroup) { append.(0.02,[\g_new,group,0,0]) };
    append.(0.04,[\s_new,\swhRoundBass,ids.bass,1,group,\out,bus,\amp,0.28]);
    append.(0.04,[\s_new,\owLead,ids.lead,1,group,\in,bus+4,\out,bus,\pan,-0.13,\amp,0.64]);
    append.(0.04,[\s_new,\owLead,ids.counter,1,group,\in,bus+6,\out,bus,\pan,0.36,\amp,0.32,\send,0.5]);
    append.(0.04,[\s_new,\owSpace,ids.space,1,group,\in,bus]);
    events.select { |e| e.beat >= start and: { e.beat < finish } }.do { |e|
        var time=0.08+((e.beat-start)*beatSeconds), hold=e.hold*beatSeconds, instrument;
        switch(e.kind,
            \bass, { append.(time,[\n_set,ids.bass,\freq,e.pitch.midicps,\velocity,e.amp,\t_hit,1]) },
            \lead, {
                append.(time,[\s_new,\swhElectronicNote,allocate.(),0,group,
                    \out,bus+4,\freq,e.pitch.midicps,\hold,hold,\velocity,e.amp,\color,0]);
            },
            \counter, {
                append.(time,[\s_new,\swhElectronicNote,allocate.(),0,group,
                    \out,bus+6,\freq,e.pitch.midicps,\hold,hold,\velocity,e.amp,\color,1]);
            },
            \key, {
                append.(time,[\s_new,\owKey,allocate.(),0,group,
                    \out,bus,\freq,e.pitch.midicps,\hold,hold,\amp,e.amp,\pan,e.pan]);
            },
            \pad, {
                append.(time,[\s_new,\owPad,allocate.(),0,group,
                    \out,bus,\freq,e.pitch.midicps,\hold,hold,\amp,e.amp,\pan,e.pan]);
            },
            {
                instrument=(kick:\swhCircuitKick,snare:\swhCircuitSnare,
                    rim:\swhCircuitGhost,hat:\swhCircuitHat,crash:\swhCircuitSpray)[e.kind];
                append.(time,[\s_new,instrument,allocate.(),0,group,\out,bus,
                    \roomBus,bus+2,\amp,e.amp,\hold,hold,\pan,e.pan,\send,0.17]);
            }
        );
    };
    append.(0.08+duration,[\n_set,ids.bass,\amp,0]);
    append.(0.08+duration,[\n_set,ids.space,\gate,0]);
    append.(0.08+duration+tail,[\n_free,group]);
    append.(0.10+duration+tail,[0]);
    score=Score.new;
    score.score=rows.asArray;
    score.sort;
    score
};

~owBars=bars.asArray;
~owEvents=events;
~owMusicBeats=cursor;
~owMakeScore=makeScore;

if(setupOnly.not) {
    if(oscPath.notNil) {
        var score=makeScore.(startBar,barCount);
        score.write(oscPath,TempoClock.new(1));
        ["OPEN_WINDOWS_EXPORTED",oscPath,"bars",startBar+1,barCount,"seconds",score.endTime].postln;
        0.exit;
    } {
        ~openWindowsLoading.stop;
        ~openWindowsStop.value;
        ~openWindowsLoading=Routine({
            var bus, group, score, stop, emergency, started, stopped=false;
            s.bootSync;
            definitions.do(_.add);
            s.sync;
            bus=Bus.audio(s,8);
            group=Group.head(s.defaultGroup);
            score=makeScore.(startBar,barCount,bus.index,group.nodeID,false,{ s.nextNodeID });
            started=Main.elapsedTime;
            stop={ |natural=false|
                if(stopped.not) {
                    stopped=true;
                    if((Main.elapsedTime-started) < score.endTime) { score.stop };
                    if(natural.not) {
                        // Free after the last in-flight note bundle, so pending attacks stay valid.
                        s.sendBundle(s.latency+0.03,[\n_free,group.nodeID]);
                    };
                    SystemClock.sched(s.latency+0.08,{ bus.free; nil });
                    CmdPeriod.remove(emergency);
                    if(~openWindowsStop === stop) { ~openWindowsStop=nil };
                };
            };
            ~openWindowsStop=stop;
            ~openWindowsScore=score;
            emergency={ stop.value(true) };
            CmdPeriod.add(emergency);
            group.onFree { stop.value(true) };
            score.play(s,SystemClock);
            ["OPEN_WINDOWS_PLAYING",startBar+1,barCount,score.endTime].postln;
        }).play(AppClock);
    };
};
)
