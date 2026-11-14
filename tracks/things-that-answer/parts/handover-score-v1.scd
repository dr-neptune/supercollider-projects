// Things That Answer — first eight-bar Solresol/sample listening draft, 116 BPM.
// TTA_SCORE_OSC exports a pinned offline score. TTA_VARIANT=solo removes the scene.
// The five-minute proposal is not implemented by this first listening pass.
(
var directory=thisProcess.nowExecutingPath.dirname.dirname,project,files,definitions,makeScore,duration;
var output="TTA_SCORE_OSC".getenv,variant="TTA_VARIANT".getenv ? "mix";
var setupOnly=~ttaSetupOnly ? false;
project=directory.dirname.dirname;
(project+/+"instruments/electronic-voice.scd").load;
(directory+/+"parts/prepared-data.scd").load;
(directory+/+"parts/voices.scd").load;
definitions=[SynthDescLib.global.at(\swhElectronicNote).def,
    ~ttaGlassDef,~ttaObjectDef,~ttaRoomDef];
files=["glass","keys","latch","paper","steps","bus"].collect { |name|
    directory+/+"samples/prepared-v1"+/+(name++".wav")
};
files.do { |path| if(File.exists(path).not) {Error("Missing source: "++path).throw} };
if(["mix","solo"].includesEqual(variant).not) {Error("TTA_VARIANT must be mix or solo").throw};
~ttaFiles=files;
~ttaDuration=0.35+(32*(60/116))+4;duration=~ttaDuration;

makeScore={ |mode="mix",bus=16,group=1000,createGroup=true,nextID,bufferIDs|
    var rows=List.new,serial=10000,allocate,append,buffers,roomID,finish;
    var beat=60/116,lead=0.35,phraseOnsets=[0,1,2.5,3.5,4.5,6,7];
    var pitches=[60,62,64,69,71,60,64],glassAmp=0.23;
    buffers=bufferIDs ? Array.series(files.size,0,1);
    allocate=nextID ?? {{serial=serial+1;serial}};
    append={ |time,msg| rows.add([time,msg]) };
    finish=duration;
    definitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    if(bufferIDs.isNil) {files.do { |path,i| append.(0,[\b_allocRead,buffers[i],path]) }};
    if(createGroup) {append.(0.02,[\g_new,group,0,0])};
    roomID=allocate.();
    append.(0.04,[\s_new,\ttaRoom,roomID,1,group,\in,bus]);
    4.do { |phrase|
        phraseOnsets.do { |onset,index|
            var time=lead+((phrase*8+onset)*beat),midi=pitches[index];
            if(phrase==0) {
                append.(time,[\s_new,\swhElectronicNote,allocate.(),0,group,
                    \out,bus,\freq,midi.midicps,\hold,0.16,\velocity,0.65,\color,0.9]);
            } {
                append.(time,[\s_new,\ttaGlass,allocate.(),0,group,\out,bus,
                    \buf,buffers[0],\freq,midi.midicps,\rootHz,~ttaGlassRoot,
                    \hold,0.16,\amp,glassAmp,\pan,0]);
            };
        };
    };
    if(mode=="mix") {
        var object;
        object={ |at,buffer,position=0,hold=0.32,amp=0.12,pan=0,rate=1,attack=0.003,release=0.06,hp=80,lp=9500|
            append.(lead+(at*beat),[\s_new,\ttaObject,allocate.(),0,group,
                \out,bus,\buf,buffers[buffer],\position,position,\hold,hold,
                \amp,amp,\pan,pan,\rate,rate,\attack,attack,\release,release,\hp,hp,\lp,lp]);
        };
        // The paper and latch first locate a room around the electronic reference.
        object.(0.2,3,0,0.7,0.045,-0.55,1,0.04,0.18,250,6500);
        object.(7.8,2,0,0.45,0.12,-0.35,1,0.003,0.08,65,8000);
        // A sparse bodily pulse joins only once the glass has stated the sentence.
        [16.15,17.82,20.08,21.86,24.18,25.83,28.12,29.9].do { |at,i|
            object.(at,4,~ttaStepPositions.wrapAt(i),0.33,
                [0.19,0.13,0.16,0.12].wrapAt(i),[-0.2,0.18].wrapAt(i),
                [0.98,1,1.015,0.99].wrapAt(i),0.002,0.09,65,7200);
        };
        [18.15,22.55,26.35,30.3].do { |at,i|
            object.(at,1,[0,0.22,0.08,0.4][i],0.45,0.095,
                [-0.6,0.55,-0.4,0.45][i],[1,0.89,1.07,0.95][i],0.003,0.12,400,8000);
        };
        object.(23.6,3,0,1,0.06,0.45,0.68,0.08,0.28,320,5700);
        // The bus enters after the first word of the last statement, leaving it audible.
        object.(26.2,5,0,4.0,0.10,0.38,1,0.45,1.15,100,5000);
    };
    append.(lead+(32*beat),[\n_set,roomID,\gate,0]);
    append.(finish-0.03,[\n_free,group]);
    if(bufferIDs.isNil) {buffers.do { |buf| append.(finish-0.02,[\b_free,buf]) }};
    append.(finish,[0]);
    rows=rows.asArray;
    ~ttaLastRows=rows;
    Score.new.score_(rows).sort;
};
~ttaMakeScore=makeScore;

// Each audition owns its asynchronous loading and all runtime resources.
~ttaPlay={ |mode="mix"|
    var owned=s ? Server.default,bus,group,buffers=[],performance,loading,stop,emergency;
    var stopped=false,started=0,resource;
    ~ttaStop.tryPerform(\value);
    ~ttaLoading.tryPerform(\stop);
    ~ttaReady=false;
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
            if(~ttaStop===stop) {~ttaStop=nil;~ttaReady=false};
            loading.tryPerform(\stop);
        };
    };
    emergency={stop.value(true)};CmdPeriod.add(emergency);~ttaStop=stop;
    loading=Routine({
        owned.bootSync;
        if(stopped.not) {
            definitions.do { |def| owned.sendMsg(\d_recv,def.asBytes) };owned.sync;
            if(stopped.not) {
                bus=Bus.audio(owned,2);group=Group.head(owned.defaultGroup);
                buffers=files.collect { |path| Buffer.read(owned,path) };
                resource=(server:owned,bus:bus,group:group,buffers:buffers);
                ~ttaResources=resource;group.onFree {stop.value(true)};
                owned.sync;
                if(stopped.not) {
                    performance=makeScore.(mode,bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum));
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;
                    ["THINGS_THAT_ANSWER_PLAYING",mode,performance.endTime].postln;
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
        ["THINGS_THAT_ANSWER_EXPORTED",variant,score.endTime].postln;
        0.exit;
    } {~ttaPlay.(variant)};
};
)
