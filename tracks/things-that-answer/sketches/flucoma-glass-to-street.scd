// Eight-bar comparison; TTA_MORPH_MODE=baseline or morph, default morph.
// TTA_MORPH_SCORE_OSC exports with the pinned native FluCoMa server plugin.
(
var directory=thisProcess.nowExecutingPath.dirname.dirname,priorSetup=~ttaSetupOnly;
var baseMake,makeScore,definitionMessages,files,transport;
var output="TTA_MORPH_SCORE_OSC".getenv,mode="TTA_MORPH_MODE".getenv ? "morph";
var setupOnly=~ttaMorphSetupOnly ? false;
if(["baseline","morph"].includesEqual(mode).not) {Error("Choose baseline or morph").throw};
~ttaSetupOnly=true;
(directory+/+"parts/handover-score-v1.scd").load;
~ttaSetupOnly=priorSetup;
baseMake=~ttaMakeScore;files=~ttaFiles;
(directory+/+"parts/glass-street-voice.scd").load;
transport=~ttaTransportDefinition;
definitionMessages=baseMake.("mix").score.select { |row| row[1][0]==\d_recv }.collect(_[1]);
definitionMessages=definitionMessages++[[\d_recv,transport.asBytes]];
~ttaTransportLatency=1024/48000;
makeScore={ |version="morph",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    var score=baseMake.("mix",bus,group,createGroup,nextID,bufferIDs);
    var buffers=bufferIDs ? Array.series(files.size,0,1),beat=60/116;
    var first=0.35+(16*beat),last=0.35+(31*beat);
    if(["baseline","morph"].includesEqual(version).not) {Error("Choose baseline or morph").throw};
    if(version=="morph") {
        score.score=score.score.collect { |row|
            var msg=row[1],progress;
            if(msg[0]==\s_new and: {msg[1]==\ttaGlass and: {row[0]>=first}}) {
                progress=((row[0]-first)/(last-first)).clip(0,1);
                msg=msg.copy;msg[1]=\ttaGlassStreet;
                msg=msg++[\streetBuf,buffers[5],\interpolation,progress.linlin(0,1,0.05,0.88),
                    \streetPosition,progress*3.6,\streetGain,3,\anchor,0.30];
                // Start processing early; dry and transported attacks then land
                // on the original syllable times, despite the FFT latency.
                [row[0]-(1024/sampleRate),msg]
            } {row};
        };
        score.add([0,[\d_recv,transport.asBytes]]);
    };
    score.sort;
};
~ttaMorphMakeScore=makeScore;

// Same resource ownership as the accepted baseline; the shared stop hook lets
// either audition replace the other without touching another track's group.
~ttaMorphPlay={ |version="morph"|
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
            if(~ttaStop===stop) {~ttaStop=nil;~ttaReady=false};
            loading.tryPerform(\stop);
        };
    };
    emergency={stop.value(true)};CmdPeriod.add(emergency);~ttaStop=stop;
    loading=Routine({
        owned.bootSync;
        if(stopped.not) {
            definitionMessages.do { |msg| owned.sendMsg(*msg) };owned.sync;
            if(stopped.not) {
                bus=Bus.audio(owned,2);group=Group.head(owned.defaultGroup);
                buffers=files.collect { |path| Buffer.read(owned,path) };
                resource=(server:owned,bus:bus,group:group,buffers:buffers);
                ~ttaResources=resource;group.onFree {stop.value(true)};owned.sync;
                if(stopped.not) {
                    performance=makeScore.(version,bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum),owned.sampleRate);
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;["TTA_FLUCOMA_PLAYING",version,performance.endTime].postln;
                };
            };
        };
    });
    ~ttaLoading=loading;loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score=makeScore.(mode);
        score.write(output,TempoClock.new(1));
        ["TTA_FLUCOMA_EXPORTED",mode,score.endTime].postln;0.exit;
    } {~ttaMorphPlay.(mode)};
};
)
