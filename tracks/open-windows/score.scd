// Open Windows — liquid jungle / DnB | D-major home | 232 bars at 160 BPM | 6:01.
// Emacs through project bin/sclang: C-c r plays; C-c C-s stops. Reevaluation restarts.
// Freesound breaks: deadrobotmusic 629051 / 629052. Reese: magnesium1 236932.
// All three pages specify CC0; exact preview URLs, hashes and processing are in samples/freesound/credits.json.
// The user-linked Reese preview is used. The Strudel example by mestela informs the slice approach.
// Theory revision: six-beat tonic, held E over D/G/Bb, deceptive Bm, Gm6 and delayed D resolution.
// Developed F#–E–A / F#–E–D motif, bass answers, F#–F–E–F# inner line and A-major bridge.
// G#–G–F# leads Amaj9–A13 back to D. Sixteen-bar drum phrasing retains the restless slice vocabulary.
// Native synth chords, AM attack and supporting circuit kick reuse the current project engines.
//
// Offline: OW_SCORE_OSC=/tmp/open-windows.osc QT_QPA_PLATFORM=offscreen ./bin/sclang -D tracks/open-windows/score.scd
// Then: nix develop path:. -c scsynth -N /tmp/open-windows.osc _ "$PWD/tracks/open-windows/renders/open-windows-liquid-full.wav" 48000 WAV float -i 0 -o 2 -D 0
// OW_START_BAR=25 OW_BAR_COUNT=8 selects eight bars of the rolling theme. Bar numbers are 1-based.
(
var file=thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory=if(file.isNil) { "tracks/open-windows".absolutePath } { file.absolutePath.dirname };
var setupOnly=~owSetupOnly ? false, oscPath="OW_SCORE_OSC".getenv;
var bpm=160, beatSeconds=60/bpm, tail=12.5;
var definitions, bars, events, cuts, cursor, sampleFiles, makeScore;
var startBar=("OW_START_BAR".getenv ? "1").asInteger-1;
var barCount=("OW_BAR_COUNT".getenv ? "232").asInteger;
(directory+/+"../../instruments/electronic-voice-am.scd").load;
(directory+/+"../../instruments/round-bass.scd").load;
(directory+/+"../../instruments/synthetic-drums.scd").load;
(directory+/+"parts/form.scd").load;
bars=~owBars; events=~owEvents; cuts=~owCuts; cursor=~owMusicBeats;
sampleFiles=["break-164-fitted-160.wav","break-128-fitted-160.wav","mag-reese-c.wav"].collect {
    |name| directory+/+"samples/freesound"+/+name
};
sampleFiles.do { |path| if(File.exists(path).not) { Error("Missing required Freesound sample: "++path).throw } };
~owSampleFiles=sampleFiles;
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
    SynthDef(\owSpace, { |in=16, out=0, gate=1, amp=0.78, mute=1|
        var dry=In.ar(in,2), send=LPF.ar(HPF.ar(In.ar(in+2,2),180),6500);
        var chorus=DelayC.ar(send.reverse,0.06,
            SinOsc.kr([0.09,0.13],[0,pi]).range(0.018,0.029));
        var echo=LPF.ar(CombC.ar((send+(chorus*0.65)).reverse,2,
            beatSeconds*[1.5,3],[6,7]),3800)*0.30;
        var room=JPverb.ar(send+(chorus*0.3)+(echo*0.5),7.4,0.45,1.65,
            modDepth:0.2,modFreq:0.23,low:0.28,high:0.65);
        var fade=EnvGen.kr(Env.asr(0.01,1,tail-0.2,-4),gate);
        var signal=LeakDC.ar(dry+(chorus*0.25)+echo+(room*0.50));
        Out.ar(out,Limiter.ar(signal*amp,0.90,0.01)*fade*Lag.kr(mute,0.004));
    })
];


definitions=definitions++[
    SynthDef(\owBreak, { |out=16,buf=0,position=0,rate=1,hold=0.18,amp=0.35,pan=0|
        var raw=PlayBuf.ar(2,buf,BufRateScale.kr(buf)*rate,1,position*BufSampleRate.kr(buf));
        var envelope=EnvGen.kr(Env.linen(0.001,(hold-0.002).max(0.003),0.003),doneAction:2);
        var tone=LPF.ar(HPF.ar(LeakDC.ar(raw),55),11200);
        var signal=Balance2.ar(tone[0],tone[1],pan)*envelope*amp;
        Out.ar(out,signal);
        Out.ar(out+2,HPF.ar(signal,700)*0.045);
    }),
    SynthDef(\owReese, { |out=16,buf=2,freq=36.71,hold=1,velocity=0.7,t_hit=0,amp=0.36,glide=0.035,cutoff=300|
        var ratio=Lag.kr(freq,glide)/65.406391;
        var phase=Phasor.ar(t_hit,BufRateScale.kr(buf)*ratio,
            BufSampleRate.kr(buf)*0.20,BufFrames.kr(buf)-(BufSampleRate.kr(buf)*0.25),BufSampleRate.kr(buf)*0.20);
        var raw=BufRd.ar(2,buf,phase,1,4);
        var envelope=EnvGen.kr(Env([0,1,0.82,0],[0.005,(hold-0.005).max(0.03),0.16],[-3,-2,-4]),t_hit);
        var motion=SinOsc.kr([0.11,0.13]).range(0.001,0.006);
        var phaseBody=raw+(AllpassC.ar(raw.reverse,0.02,motion,0.07)*0.18);
        var low=LPF.ar((phaseBody*1.9).tanh,Lag.kr(cutoff,0.03));
        var sub=SinOsc.ar(Lag.kr(freq,glide))*0.18;
        var mono=LPF.ar((low[0]+low[1])*0.5,105)+sub;
        var sides=HPF.ar(low,105)*0.48;
        var signal=LeakDC.ar((mono+sides)*envelope*velocity*amp,0.9996);
        Out.ar(out,signal);
    }),
    SynthDef(\owReed, { |out=16,freq=880,hold=0.08,amp=0.07,pan=0|
        var env=EnvGen.kr(Env.linen(0.003,hold.max(0.02),0.025),doneAction:2);
        var index=EnvGen.kr(Env.perc(0.002,0.08,3.2));
        var body=SinOsc.ar(freq,SinOsc.ar(freq*1.414)*index)*0.38;
        var breath=BPF.ar(PinkNoise.ar,freq*2,0.6)*0.12;
        var pulse=Pulse.ar(freq,0.37)*0.12;
        var signal=Pan2.ar(LPF.ar(HPF.ar((body+breath+pulse)*env,230),6200)*amp,pan);
        Out.ar(out,signal); Out.ar(out+2,signal*0.12);
    })
];

// The same schedule renders offline and plays live. A reset clears old notes AND effects.
makeScore={ |first=0,count=232,bus=16,group=1000,createGroup=true,nextID,bufferIDs|
    var rows=List.new,serial=1001,ids,start,finish,duration,score,selectedCuts;
    var allocate=nextID ?? { { serial=serial+1; serial } };
    var buffers=bufferIDs ? [0,1,2];
    var append={ |time,message| rows.add([time,message]) };
    var persistent;
    if(first<0 or: { first>=bars.size or: { count<=0 } }) { Error("Choose a valid OW_START_BAR (1..232) and positive OW_BAR_COUNT").throw };
    count=count.min(bars.size-first); start=bars[first].start;
    finish=bars[first+count-1].start+bars[first+count-1].beats; duration=(finish-start)*beatSeconds;
    ids=(bass:allocate.(),lead:allocate.(),counter:allocate.(),space:allocate.());
    definitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    if(bufferIDs.isNil) { sampleFiles.do { |path,index| append.(0,[\b_allocRead,buffers[index],path]) } };
    if(createGroup) { append.(0.02,[\g_new,group,0,0]) };
    persistent={ [
        [\s_new,\owReese,ids.bass,1,group,\out,bus,\buf,buffers[2]],
        [\s_new,\owLead,ids.lead,1,group,\in,bus+4,\out,bus,\pan,-0.14,\amp,0.56],
        [\s_new,\owLead,ids.counter,1,group,\in,bus+6,\out,bus,\pan,0.36,\amp,0.30,\send,0.5],
        [\s_new,\owSpace,ids.space,1,group,\in,bus]
    ] };
    rows.add([0.04]++persistent.());
    selectedCuts=cuts.select { |cut| cut.start>=start and: { cut.start<finish } };
    selectedCuts.do { |cut|
        [cut.start,cut.finish].do { |at|
            if(at<finish) {
                var time=0.08+((at-start)*beatSeconds);
                append.((time-0.008).max(0.045),[\n_set,ids.space,\mute,0]);
                rows.add([time,[\g_freeAll,group]]++persistent.());
            };
        };
    };
    events.select { |e| e.beat>=start and: { e.beat<finish } }.do { |e|
        var time=0.08+((e.beat-start)*beatSeconds),hold=e.hold*beatSeconds;
        switch(e.kind,
            \bass, { append.(time,[\n_set,ids.bass,\freq,e.pitch.midicps,\velocity,e.amp,\hold,hold,\t_hit,1,
                \glide,if([\bassAnswer,\approach].includes(e.role),0.014,0.035),
                \cutoff,if(e.role==\approach,460,if(e.role==\bassAnswer,400,300))]) },
            \lead, { append.(time,[\s_new,\swhElectronicNote,allocate.(),0,group,
                \out,bus+4,\freq,e.pitch.midicps,\hold,hold,\velocity,e.amp,\color,0]) },
            \counter, { append.(time,[\s_new,\swhElectronicNote,allocate.(),0,group,
                \out,bus+6,\freq,e.pitch.midicps,\hold,hold,\velocity,e.amp,\color,1]) },
            \break, { append.(time,[\s_new,\owBreak,allocate.(),0,group,
                \out,bus,\buf,buffers[e[\source]],\position,e[\position],\rate,e[\rate],\hold,hold,\amp,e.amp,\pan,e.pan]) },
            \key, { append.(time,[\s_new,\owKey,allocate.(),0,group,
                \out,bus,\freq,e.pitch.midicps,\hold,hold,\amp,e.amp,\pan,e.pan]) },
            \pad, { append.(time,[\s_new,\owPad,allocate.(),0,group,
                \out,bus,\freq,e.pitch.midicps,\hold,hold,\amp,e.amp,\pan,e.pan]) },
            \reed, { append.(time,[\s_new,\owReed,allocate.(),0,group,
                \out,bus,\freq,e.pitch.midicps,\hold,hold,\amp,e.amp,\pan,e.pan]) },
            \kick, { append.(time,[\s_new,\swhCircuitKick,allocate.(),0,group,
                \out,bus,\roomBus,bus+2,\amp,e.amp,\hold,hold,\send,0.02]) }
        );
    };
    append.(0.08+duration,[\n_set,ids.bass,\velocity,0]);
    append.(0.08+duration,[\n_set,ids.space,\gate,0]);
    append.(0.08+duration+tail,[\n_free,group]);
    if(bufferIDs.isNil) { buffers.do { |buf| append.(0.09+duration+tail,[\b_free,buf]) } };
    append.(0.10+duration+tail,[0]);
    score=Score.new; score.score=rows.asArray; score.sort; score
};
~owMakeScore=makeScore;
if(setupOnly.not) {
    if(oscPath.notNil) {
        var score=makeScore.(startBar,barCount);
        score.write(oscPath,TempoClock.new(1));
        ["OPEN_WINDOWS_EXPORTED",oscPath,"bars",startBar+1,barCount,"seconds",score.endTime].postln;
        0.exit;
    } {
        ~openWindowsLoading.stop; ~openWindowsStop.value;
        ~openWindowsReady=false;
        ~openWindowsLoading=Routine({
            var bus,group,score,stop,emergency,started=0,stopped=false,buffers;
            s.bootSync; definitions.do(_.add); s.sync;
            bus=Bus.audio(s,8); group=Group.head(s.defaultGroup);
            buffers=sampleFiles.collect { |path| Buffer.read(s,path) };
            stop={ |natural=false|
                if(stopped.not) {
                    stopped=true;
                    if(score.notNil and: { (Main.elapsedTime-started)<score.endTime }) { score.stop };
                    if(natural.not) { s.sendBundle(s.latency+0.03,[\n_free,group.nodeID]) };
                    SystemClock.sched(s.latency+0.08,{ buffers.do(_.free); bus.free; nil });
                    CmdPeriod.remove(emergency);
                    if(~openWindowsStop===stop) { ~openWindowsStop=nil; ~openWindowsReady=false };
                };
            };
            emergency={ stop.value(true) }; CmdPeriod.add(emergency);
            ~openWindowsStop=stop; group.onFree { stop.value(true) };
            s.sync;
            if(stopped.not) {
                score=makeScore.(startBar,barCount,bus.index,group.nodeID,false,{ s.nextNodeID },buffers.collect(_.bufnum));
                started=Main.elapsedTime; ~openWindowsScore=score;
                score.play(s,SystemClock); ~openWindowsReady=true;
                ["OPEN_WINDOWS_PLAYING",startBar+1,barCount,score.endTime].postln;
            };
        }).play(AppClock);
    };
};
)
