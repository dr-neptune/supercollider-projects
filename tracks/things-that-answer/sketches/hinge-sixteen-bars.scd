// Sixteen-bar musical hinge: call/reply -> early answer -> gap -> street reveal.
// TTA_HINGE_SCORE_OSC exports; TTA_HINGE_VARIANT=bed isolates the event bed.
(
var directory=thisProcess.nowExecutingPath.dirname.dirname,priorSetup=~ttaMorphSetupOnly;
var baseMessages,definitions,files,makeScore;
var output="TTA_HINGE_SCORE_OSC".getenv,variant="TTA_HINGE_VARIANT".getenv ? "mix";
var setupOnly=~ttaHingeSetupOnly ? false;
~ttaMorphSetupOnly=true;
(directory+/+"sketches/flucoma-glass-to-street.scd").load;
~ttaMorphSetupOnly=priorSetup;
(directory+/+"parts/hinge-voices.scd").load;
baseMessages=~ttaMakeScore.("mix").score.select { |e| e[1][0]==\d_recv }.collect(_[1]);
definitions=[~ttaTransportDefinition,~ttaHingeResonanceDef,~ttaHingeBedDef,~ttaHingeRoomDef];
files=~ttaFiles++[directory+/+"samples/hinge-v1/street-cell.wav"];
files.do { |path| if(File.exists(path).not) {Error("Missing hinge source: "++path).throw} };
~ttaHingeDuration=0.35+(64*(60/116))+4;
~ttaHingeGap=[32,36];
~ttaHingeStepBeats=Array.fill(24,{ |i| i+if(i.odd,0.055,0) });
~ttaHingeFiles=files;

makeScore={ |mode="mix",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    var rows=List.new,serial=10000,allocate,add,object,resonance,chord,room;
    var buffers=bufferIDs ? Array.series(7,0,1),beat=60/116,lead=0.35;
    var main=[60,62,64,69,71,60,64],reply=[60,64,64,69,71,60,62];
    var onsets=[0,1,2.5,3.5,4.5,6,7],finish=~ttaHingeDuration;
    if(["mix","bed"].includesEqual(mode).not) {Error("Choose mix or bed").throw};
    allocate=nextID ?? {{serial=serial+1;serial}};
    add={ |time,msg| rows.add([time,msg]) };
    baseMessages.do { |msg| add.(0,msg) };
    definitions.do { |definition| add.(0,[\d_recv,definition.asBytes]) };
    if(bufferIDs.isNil) {files.do { |path,i| add.(0,[\b_allocRead,buffers[i],path]) }};
    if(createGroup) {add.(0.02,[\g_new,group,0,0])};
    room=allocate.();
    add.(0.04,[\s_new,\ttaHingeRoom,room,1,group,\in,bus,\harmIn,bus+2,\bedIn,bus+4,
        \foreground,if(mode=="mix",1,0),\harmony,if(mode=="mix",1,0)]);

    // One immutable recording in all six positions, at an identical level.
    [0,8,16,24,48,56].do { |at|
        add.(lead+(at*beat),[\s_new,\ttaHingeBed,allocate.(),0,group,
            \out,bus+4,\buf,buffers[6],\amp,0.45]);
    };
    [0,8,16,23.25].do { |at,phrase|
        var answering=phrase.odd,pitches=if(answering,reply,main);
        onsets.do { |offset,index|
            var time=lead+((at+offset)*beat),midi=pitches[index],msg;
            if(answering) {
                msg=[\s_new,\ttaGlassStreet,allocate.(),0,group,\out,bus,\buf,buffers[0],
                    \streetBuf,buffers[5],\freq,midi.midicps,\rootHz,~ttaGlassRoot,
                    \hold,0.16,\amp,0.35,\pan,0.20,\interpolation,if(phrase==1,0.34,0.58),
                    \streetPosition,index*0.28,\streetGain,3,\anchor,0.30];
                time=time-(1024/sampleRate);
            } {
                msg=[\s_new,\ttaGlass,allocate.(),0,group,\out,bus,\buf,buffers[0],
                    \freq,midi.midicps,\rootHz,~ttaGlassRoot,\hold,0.16,\amp,0.25,\pan,-0.12];
            };
            add.(time,msg);
        };
    };
    object={ |at,source,position=0,hold=0.32,amp=0.10,pan=0,rate=1,attack=0.003,release=0.08,hp=80,lp=8000|
        add.(lead+(at*beat),[\s_new,\ttaObject,allocate.(),0,group,\out,bus,
            \buf,buffers[source],\position,position,\hold,hold,\amp,amp,\pan,pan,
            \rate,rate,\attack,attack,\release,release,\hp,hp,\lp,lp]);
    };
    ~ttaHingeStepBeats.do { |at,i|
        object.(at,4,~ttaStepPositions.wrapAt(i),0.30,
            [0.17,0.085,0.13,0.09].wrapAt(i),[-0.16,0.14].wrapAt(i),
            [1,0.99,1.012,0.985].wrapAt(i),0.002,0.09,65,6500);
    };
    6.do { |bar|
        object.((bar*4)+0.75,1,0.688,0.22,0.075,-0.50,1.05,0.002,0.055,550,7200);
        object.((bar*4)+2.75,3,0.05,0.26,0.07,0.48,1,0.003,0.08,500,6500);
    };
    object.(22.75,1,0.688,0.30,0.09,0.3,0.9,0.003,0.09,400,7000);

    resonance={ |at,midi,hold=3.5,amp=0.055,pan=0,attack=0.18,release=0.8,cutoff=1900|
        add.(lead+(at*beat),[\s_new,\ttaHingeResonance,allocate.(),0,group,
            \out,bus+2,\buf,buffers[0],\freq,midi.midicps,\rootHz,~ttaGlassRoot,
            \hold,hold,\amp,amp,\pan,pan,\attack,attack,\release,release,\cutoff,cutoff]);
    };
    chord={ |at,root,voicing,level=1|
        resonance.(at,root,3.75,0.18*level,0,0.075,0.80,700);
        voicing.do { |midi,i|
            resonance.(at+(i*0.065),midi,3.35,0.055*level,
                [-0.52,-0.18,0.20,0.50].wrapAt(i),0.22,0.90,2000);
        };
    };
    chord.(0,36,[52,55,59,62],0.85);    // Cmaj9
    chord.(8,33,[52,55,59,60],0.85);    // Am9
    chord.(16,41,[52,57,59,64],0.95);   // Fmaj7(#11)
    chord.(24,33,[52,55,59,60],0.70);   // Am9, after the anticipated reply

    // A complete bar of actual space, then close, sparse material.
    add.(lead+(32*beat),[\n_set,room,\audible,0]);
    add.(lead+(36*beat),[\n_set,room,\audible,1]);
    object.(36.25,3,0,0.65,0.045,-0.38,0.8,0.025,0.18,350,5000);
    resonance.(37,60,0.24,0.065,-0.10,0.018,0.65,2600);
    resonance.(38.5,62,0.30,0.045,0.12,0.022,0.7,2600);
    object.(40.75,2,0,0.40,0.065,0.35,0.82,0.004,0.10,150,5500);
    resonance.(40,45,1.8,0.065,-0.12,0.25,1.0,1100);
    object.(42,5,1.8,2.0,0.055,0.35,0.9,0.3,0.7,160,3500);

    // No fresh lead melody is inserted here: the same cell now has the space.
    chord.(48,41,[52,57,59,64],0.70);
    chord.(56,40,[48,55,59,62],0.65);   // Cmaj9/E
    if(mode=="mix") {
        add.(lead+(48*beat),[\n_set,room,\harmony,0.38]);
        add.(lead+(56*beat),[\n_set,room,\harmony,0.62]);
    };
    add.(lead+(64*beat),[\n_set,room,\gate,0]);
    add.(finish-0.03,[\n_free,group]);
    if(bufferIDs.isNil) {buffers.do { |buffer| add.(finish-0.02,[\b_free,buffer]) }};
    add.(finish,[0]);
    Score.new.score_(rows.asArray).sort;
};
~ttaHingeMakeScore=makeScore;
~ttaHingePlay={ |mode="mix"|
    var owned=s ? Server.default,bus,group,buffers=[],performance,loading,stop,emergency;
    var stopped=false,started=0,resource;
    ~ttaStop.tryPerform(\value);~ttaLoading.tryPerform(\stop);~ttaReady=false;
    stop={ |natural=false|
        if(stopped.not) {
            stopped=true;
            if(performance.notNil and: {(Main.elapsedTime-started)<performance.endTime}) {performance.stop};
            if(group.notNil and: {natural.not}) {owned.sendBundle(owned.latency+0.03,[\n_free,group.nodeID])};
            SystemClock.sched(owned.latency+0.08,{
                buffers.do(_.free);if(bus.notNil) {bus.free};
                if(~ttaResources===resource) {~ttaResources=nil};nil
            });
            CmdPeriod.remove(emergency);
            if(~ttaStop===stop) {~ttaStop=nil;~ttaReady=false};loading.tryPerform(\stop);
        };
    };
    emergency={stop.value(true)};CmdPeriod.add(emergency);~ttaStop=stop;
    loading=Routine({
        owned.bootSync;
        if(stopped.not) {
            baseMessages.do { |msg| owned.sendMsg(*msg) };
            definitions.do { |definition| owned.sendMsg(\d_recv,definition.asBytes) };owned.sync;
            if(stopped.not) {
                bus=Bus.audio(owned,6);group=Group.head(owned.defaultGroup);
                buffers=files.collect { |path| Buffer.read(owned,path) };
                resource=(server:owned,bus:bus,group:group,buffers:buffers);
                ~ttaResources=resource;group.onFree {stop.value(true)};owned.sync;
                if(stopped.not) {
                    performance=makeScore.(mode,bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum),owned.sampleRate);
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;["TTA_HINGE_PLAYING",mode,performance.endTime].postln;
                };
            };
        };
    });
    ~ttaLoading=loading;loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score=makeScore.(variant);
        score.write(output,TempoClock.new(1));
        ["TTA_HINGE_EXPORTED",variant,score.endTime].postln;0.exit;
    } {~ttaHingePlay.(variant)};
};
)
