// Local peak refinement of the Git-backed accepted 3:30 arrangement.
// TTA_PEAK_SCORE_OSC exports; TTA_PEAK_VERSION=baseline or focus (default).
(
var directory=thisProcess.nowExecutingPath.dirname.dirname,prior=~ttaFullSetupOnly;
var setupOnly=~ttaPeakSetupOnly ? false,output="TTA_PEAK_SCORE_OSC".getenv;
var version="TTA_PEAK_VERSION".getenv ? "focus",baseMake,makeScore,files,messages;
~ttaFullSetupOnly=true;
(directory+/+"sketches/full-song-three-thirty-v1.scd").load;
~ttaFullSetupOnly=prior;
(directory+/+"parts/peak-focus-space.scd").load;
baseMake=~ttaFullMakeScore;files=~ttaFullFiles;
messages=baseMake.().score.select { |row| row[1][0]==\d_recv }.collect(_[1]);
messages=messages++[[\d_recv,~ttaPeakBloomDef.asBytes]];
~ttaPeakDuration=210;~ttaPeakFiles=files;

makeScore={ |mode="focus",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    var score,rows,buffers=bufferIDs ? Array.series(7,0,1),effect,value,add;
    var beat=60/116,lead=0.35,start=lead+(288*beat),end=lead+(304*beat);
    if(["baseline","focus"].includesEqual(mode).not) {Error("Choose baseline or focus").throw};
    score=baseMake.("mix",bus,group,createGroup,nextID,bufferIDs,sampleRate);
    value={ |msg,key| var i=msg.indexOf(key);if(i.notNil) {msg[i+1]} {nil} };
    rows=score.score.collect { |row|
        var msg=row[1],target;
        target=mode=="focus" and: {row[0]>=start and: {row[0]<end and: {
            msg[0]==\s_new and: {msg[1]==\ttaObject and: {
                [buffers[1],buffers[3]].includes(value.(msg,\buf))
            }}
        }}};
        if(target) {msg=msg.copy;msg[msg.indexOf(\amp)+1]=value.(msg,\amp)*0.70};
        [row[0],msg]
    };
    effect=if(nextID.notNil) {nextID.value} {
        rows.select { |row| row[1][0]==\s_new }.collect { |row| row[1][2] }.maxItem+1
    };
    rows=List.new.addAll(rows);
    add={ |position,msg| rows.add([lead+(position*beat),msg]) };
    rows.add([0,[\d_recv,~ttaPeakBloomDef.asBytes]]);
    add.(287.5,[\s_new,\ttaPeakBloom,effect,1,group,\in,bus,\out,0,\amount,0,\width,1.25]);
    [288,296].do { |position|
        [[0,0.025],[1.70,0.10],[2.40,0.025],[5.25,0.095],[5.90,0.025],[7.5,0.08]].do { |point|
            add.(position+point[0],[\n_set,effect,\amount,if(mode=="focus",point[1],0)]);
        };
    };
    add.(304.5,[\n_set,effect,\amount,0.0]);
    add.(306,[\n_set,effect,\gate,0]);
    Score.new.score_(rows.asArray).sort;
};
~ttaPeakMakeScore=makeScore;

// Owned playback lifecycle, using the accepted six-channel routing/buffers.
~ttaPeakPlay={ |mode="focus"|
    var owned=s ? Server.default,bus,group,buffers=[],performance,loading,stop,emergency;
    var stopped=false,started=0,resource;
    if(["baseline","focus"].includesEqual(mode).not) {Error("Choose baseline or focus").throw};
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
            messages.do { |msg| owned.sendMsg(*msg) };owned.sync;
            if(stopped.not) {
                bus=Bus.audio(owned,6);group=Group.head(owned.defaultGroup);
                buffers=files.collect { |path| Buffer.read(owned,path) };
                resource=(server:owned,bus:bus,group:group,buffers:buffers);
                ~ttaResources=resource;group.onFree {stop.value(true)};owned.sync;
                if(stopped.not) {
                    performance=makeScore.(mode,bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum),owned.sampleRate);
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;["TTA_PEAK_PLAYING",mode,performance.endTime].postln;
                };
            };
        };
    });
    ~ttaLoading=loading;loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score=makeScore.(version);
        score.write(output,TempoClock.new(1));
        ["TTA_PEAK_EXPORTED",version,score.endTime].postln;0.exit;
    } {~ttaPeakPlay.(version)};
};
)
