// Things That Answer: complete 100-bar / 3:30 listening draft at 116 BPM.
// TTA_FULL_SCORE_OSC exports the score. This leaves the accepted hinge untouched.
(
var directory=thisProcess.nowExecutingPath.dirname.dirname;
var priorSetup=~ttaHingeSetupOnly,setupOnly=~ttaFullSetupOnly ? false;
var output="TTA_FULL_SCORE_OSC".getenv,files,definitions,baseMessages,makeScore;
~ttaHingeSetupOnly=true;
(directory+/+"sketches/hinge-sixteen-bars.scd").load;
~ttaHingeSetupOnly=priorSetup;
files=~ttaHingeFiles;
baseMessages=~ttaMakeScore.("mix").score.select { |row| row[1][0]==\d_recv }.collect(_[1]);
definitions=[~ttaTransportDefinition,~ttaHingeResonanceDef,~ttaHingeBedDef,~ttaHingeRoomDef];
~ttaFullBars=100;~ttaFullDuration=210;
~ttaFullSections=[0,32,96,192,256,336,400];
~ttaFullFiles=files;

makeScore={ |mode="mix",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    var rows=List.new,serial=10000,allocate,add,at,room,buffers;
    var beat=60/116,lead=0.35,object,note,phrase,fragment,resonance,chord,walk,groove,cell;
    var onsets=[0,1,2.5,3.5,4.5,6,7],call=[60,62,64,69,71,60,64];
    var answer=[60,64,64,69,71,60,62],hinge,hingeRoom;
    if(mode!="mix") {Error("Full draft supports mix only").throw};
    buffers=bufferIDs ? Array.series(7,0,1);
    allocate=nextID ?? {{serial=serial+1;serial}};
    add={ |time,msg| rows.add([time,msg]) };
    at={ |position,msg| add.(lead+(position*beat),msg) };
    baseMessages.do { |msg| add.(0,msg) };
    definitions.do { |definition| add.(0,[\d_recv,definition.asBytes]) };
    if(bufferIDs.isNil) {files.do { |path,i| add.(0,[\b_allocRead,buffers[i],path]) }};
    if(createGroup) {add.(0.02,[\g_new,group,0,0])};
    room=allocate.();
    add.(0.04,[\s_new,\ttaHingeRoom,room,1,group,\in,bus,\harmIn,bus+2,\bedIn,bus+4]);

    object={ |position,source,cut=0,hold=0.32,amp=0.10,pan=0,rate=1,attack=0.003,release=0.08,hp=80,lp=8000|
        at.(position,[\s_new,\ttaObject,allocate.(),0,group,\out,bus,
            \buf,buffers[source],\position,cut,\hold,hold,\amp,amp,\pan,pan,
            \rate,rate,\attack,attack,\release,release,\hp,hp,\lp,lp]);
    };
    note={ |position,midi,morph=0,amp=0.25,pan= -0.12,street=0|
        var msg=[\s_new,\ttaGlass,allocate.(),0,group,\out,bus,\buf,buffers[0],
            \freq,midi.midicps,\rootHz,~ttaGlassRoot,\hold,0.16,\amp,amp,\pan,pan];
        var latency=0;
        if(morph>0) {
            msg[1]=\ttaGlassStreet;
            msg=msg++[\streetBuf,buffers[5],\interpolation,morph,\streetPosition,street,
                \streetGain,3,\anchor,0.30];
            latency=1024/sampleRate;
        };
        add.(lead+(position*beat)-latency,msg);
    };
    phrase={ |position,reply=false,morph=0,amp=0.25,pan= -0.12|
        var pitches=if(reply,answer,call);
        onsets.do { |offset,i| note.(position+offset,pitches[i],morph,amp,pan,i*0.28) };
    };
    fragment={ |position,indices,morph=0,amp=0.14,pan=0|
        indices.do { |index|
            note.(position+onsets[index]-onsets[indices[0]],call[index],morph,amp,pan,index*0.28);
        };
    };
    resonance={ |position,midi,hold=3.5,amp=0.055,pan=0,attack=0.18,release=0.8,cutoff=1900|
        at.(position,[\s_new,\ttaHingeResonance,allocate.(),0,group,
            \out,bus+2,\buf,buffers[0],\freq,midi.midicps,\rootHz,~ttaGlassRoot,
            \hold,hold,\amp,amp,\pan,pan,\attack,attack,\release,release,\cutoff,cutoff]);
    };
    chord={ |position,root,voicing,level=1,length=8|
        var span=length*beat;
        resonance.(position,root,span-0.4,0.18*level,0,0.075,0.80,700);
        voicing.do { |midi,i|
            resonance.(position+(i*0.065),midi,span-0.8,0.055*level,
                [-0.52,-0.18,0.20,0.50].wrapAt(i),0.22,0.90,2000);
        };
    };
    cell={ |position| at.(position,[\s_new,\ttaHingeBed,allocate.(),0,group,
        \out,bus+4,\buf,buffers[6],\amp,0.45]) };
    walk={ |position,count,level=1,pattern=0|
        count.do { |i|
            var offset=i+if(i.odd,0.055,0);
            var amp=[0.17,0.085,0.13,0.09].wrapAt(i)*level;
            // Leave a breath on the last beat of selected eight-bar waves.
            if((pattern==0) or: {(i%32)!=31}) {
                object.(position+offset,4,~ttaStepPositions.wrapAt(i+pattern),0.30,
                    amp,[-0.16,0.14].wrapAt(i),[1,0.99,1.012,0.985].wrapAt(i),0.002,0.09,65,6500);
            };
        };
    };
    groove={ |position,bars,level=1,density=1|
        bars.do { |i|
            var bar=position+(i*4);
            object.(bar+0.75,1,0.688,0.22,0.075*level,-0.50,1.05,0.002,0.055,550,7200);
            object.(bar+2.75,3,0.05,0.26,0.07*level,0.48,1,0.003,0.08,500,6500);
            if(density>1 and: {i.odd}) {
                object.(bar+3.5,1,0.76,0.14,0.045*level,0.28,0.91,0.002,0.05,650,6500);
            };
            if(density>2 and: {(i%4)==3}) {
                object.(bar+3.25,2,0,0.18,0.055*level,-0.3,1.23,0.002,0.06,190,5500);
            };
        };
    };

    // I. The room: plant the exact street recording before teaching its phrase.
    cell.(0);cell.(16);
    chord.(0,36,[52,55,59,62],0.30,16);
    chord.(16,33,[52,55,59,60],0.42,16);
    object.(0.2,3,0,0.9,0.065,-0.55,1,0.04,0.18,250,6500);
    object.(7.8,2,0,0.45,0.10,-0.35,1,0.003,0.08,65,8000);
    object.(3.0,5,0,5.2,0.047,0.42,1,0.7,1.2,130,3900);
    object.(14.75,1,0.688,0.25,0.065,0.35,0.96,0.004,0.08,500,6500);
    fragment.(8,[0,1],0,0.11,-0.2);
    fragment.(24,[5,6],0,0.13,0.12);
    walk.(16,16,0.55);groove.(24,2,0.50);

    // II. Teach the contour and response spacing over warm, changing harmony.
    phrase.(32);phrase.(48,true,0.22,0.30,0.20);
    phrase.(64);phrase.(80,true,0.34,0.31,0.20);
    [[32,36,[52,55,59,62]],[48,33,[52,55,59,60]],
        [64,41,[52,57,59,64]],[80,40,[48,55,59,62]]].do { |c|
        chord.(c[0],c[1],c[2],0.78,16);
    };
    walk.(32,64,0.85,1);groove.(32,16,0.82,1);
    cell.(40);cell.(72);
    object.(61.75,3,0.2,0.55,0.07,0.42,0.8,0.025,0.16,400,6000);
    object.(94.5,2,0,0.4,0.09,-0.25,0.9,0.003,0.10,140,6000);

    // III. Three waves: the same voice gradually acquires the street's body.
    phrase.(96,false,0.12,0.26,-0.12);
    fragment.(108,[2,3,4],0.22,0.19,0.23);
    phrase.(120,true,0.40,0.31,0.20);
    phrase.(136,false,0.48,0.31,-0.08);
    fragment.(148,[5,6],0.56,0.20,0.20);
    phrase.(160,false,0.63,0.32,-0.08);
    phrase.(176,true,0.63,0.32,0.20);
    [[96,38,[53,57,60,64],0.85],[112,43,[53,57,60,64],0.78],
        [128,36,[52,55,59,62],0.90],[144,33,[52,55,59,60],0.90],
        [160,41,[52,57,59,64],0.95],[176,40,[48,55,59,62],0.85]].do { |c|
        chord.(c[0],c[1],c[2],c[3],16);
    };
    walk.(96,96,1,2);groove.(96,8,0.90,1);
    groove.(128,8,1.05,2);groove.(160,8,1.10,3);
    [104,128,152,184].do(cell);
    [102.25,134.25,166.25].do { |position,i|
        object.(position,5,[0,1.8,0.7][i],5.0,0.065+i*0.008,
            [0.42,-0.4,0.35][i],1,0.65,1.0,130,4300);
    };
    [111.5,143.5,175.5].do { |position|
        resonance.(position,43,0.45,0.10,0.15,0.03,0.45,950);
    };
    object.(190.75,1,0.688,0.38,0.10,0.32,0.86,0.003,0.10,400,7000);

    // IV. Embed every accepted hinge event intact at bar49. Its own room is
    // replaced by this score's identical room; all musical messages are retained.
    hinge=~ttaHingeMakeScore.("mix",bus,group,false,allocate,buffers,sampleRate).score;
    hingeRoom=hinge.detect { |row| row[1][0]==\s_new and: {row[1][1]==\ttaHingeRoom} }[1][2];
    hinge.do { |row|
        var msg=row[1],keep=false;
        if(msg[0]==\s_new and: {msg[1]!=\ttaHingeRoom}) {keep=true};
        if(msg[0]==\n_set and: {msg[2]!=\gate}) {
            keep=true;msg=msg.copy;msg[1]=room;
        };
        if(keep) {add.(row[0]+(192*beat),msg)};
    };

    // V. The street gets a real refrain, then a single broad, converging peak.
    at.(256,[\n_set,room,\harmony,0.64]);
    [256,272,304,320].do(cell);
    chord.(256,38,[53,57,60,64],0.80,16);
    chord.(272,43,[53,57,60,64],0.78,16);
    // The peak uses the glass sentence, answered by the street, in distinct slots.
    at.(288,[\n_set,room,\harmony,0.92]);
    phrase.(288,false,0.25,0.28,-0.10);
    phrase.(296,true,0.60,0.34,0.20);
    chord.(288,36,[52,55,59,62],1.0,8);
    chord.(296,33,[52,55,59,60],0.96,8);
    chord.(304,41,[52,57,59,64],0.80,16);
    chord.(320,40,[48,55,59,62],0.65,16);
    walk.(264,56,0.95,1);groove.(264,14,1.05,2);
    groove.(288,4,0.50,3);
    object.(258.25,5,0.3,5.5,0.07,0.4,0.94,0.8,1.3,130,4000);
    object.(290.25,5,1.0,4.5,0.08,-0.4,1.02,0.5,1.0,160,4600);
    // After convergence, each source resumes its own timescale.
    object.(321.2,3,0.3,1.2,0.06,-0.42,0.82,0.10,0.30,350,5200);
    object.(327.35,1,0.688,0.4,0.055,0.35,0.90,0.012,0.12,500,6000);
    object.(330.1,2,0,0.35,0.06,-0.18,0.95,0.005,0.10,150,5000);

    // VI. Close glass, a diminishing walk, and one last sentence without reply.
    at.(336,[\n_set,room,\harmony,0.78]);
    phrase.(336,false,0,0.23,-0.12);
    phrase.(352,false,0.12,0.23,-0.06);
    phrase.(376,false,0,0.23,-0.10);
    chord.(336,33,[52,55,59,60],0.65,16);
    chord.(352,41,[52,57,59,64],0.62,16);
    chord.(368,36,[52,55,59,62],0.48,16);
    chord.(384,40,[48,55,59,62],0.42,16);
    walk.(336,16,0.58,1);groove.(336,4,0.48,1);
    [352,354.055,357,360.055,364,369.055].do { |position,i|
        object.(position,4,~ttaStepPositions.wrapAt(i+2),0.30,
            0.072-(i*0.006),[-0.22,0.18].wrapAt(i),0.98,0.003,0.10,80,5300);
    };
    object.(346.8,3,0.2,0.9,0.045,0.45,0.8,0.06,0.22,400,5000);
    object.(365.75,1,0.688,0.30,0.045,-0.35,0.9,0.012,0.12,500,5500);
    object.(386.4,3,0.1,1.3,0.040,0.40,0.78,0.08,0.35,350,4800);
    object.(390.25,5,0.8,6.0,0.055,-0.35,0.95,0.8,1.5,150,3300);
    object.(397.1,2,0,0.3,0.036,0.20,0.82,0.015,0.12,200,4200);

    at.(400,[\n_set,room,\gate,0]);
    add.(~ttaFullDuration-0.03,[\n_free,group]);
    if(bufferIDs.isNil) {buffers.do { |buffer| add.(~ttaFullDuration-0.02,[\b_free,buffer]) }};
    add.(~ttaFullDuration,[0]);
    Score.new.score_(rows.asArray).sort;
};
~ttaFullMakeScore=makeScore;

// Same owned resource lifecycle as the accepted sketch, with a separate entry.
~ttaFullPlay={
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
                    performance=makeScore.("mix",bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum),owned.sampleRate);
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;["TTA_FULL_PLAYING",performance.endTime].postln;
                };
            };
        };
    });
    ~ttaLoading=loading;loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score=makeScore.();
        score.write(output,TempoClock.new(1));
        ["TTA_FULL_EXPORTED",score.endTime].postln;0.exit;
    } {~ttaFullPlay.()};
};
)
