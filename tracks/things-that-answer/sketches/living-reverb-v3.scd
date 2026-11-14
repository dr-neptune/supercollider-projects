// Living reverb audition: accepted B performance with optional wet-only motion.
// TTA_ALIVE_SCORE_OSC exports; TTA_ALIVE_VERSION=still or moving (default).
(
var directory=thisProcess.nowExecutingPath.dirname.dirname,prior=~ttaPeakSetupOnly;
var setupOnly=~ttaAliveSetupOnly ? false,output="TTA_ALIVE_SCORE_OSC".getenv;
var version="TTA_ALIVE_VERSION".getenv ? "moving",baseMake,definitions,choose,messages,files;
~ttaPeakSetupOnly=true;
(directory+/+"sketches/peak-focus-v2.scd").load;
~ttaPeakSetupOnly=prior;
(directory+/+"parts/living-reverb-space.scd").load;
baseMake=~ttaPeakMakeScore;definitions=~ttaAliveDefinitions;files=~ttaPeakFiles;
messages=baseMake.("focus").score.select { |row| row[1][0]==\d_recv }.collect(_[1]);
choose={ |mode|
    var definition=definitions.at(mode.asSymbol);
    if(definition.isNil) {Error("Choose still or moving").throw};definition
};
~ttaAliveDuration=~ttaPeakDuration;~ttaAliveFiles=~ttaPeakFiles;
~ttaAliveMakeScore={ |mode="moving",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    var old=~ttaPeakBloomDef,definition=choose.(mode),score;
    ~ttaPeakBloomDef=definition;
    {score=baseMake.("focus",bus,group,createGroup,nextID,bufferIDs,sampleRate)}.protect {
        ~ttaPeakBloomDef=old;
    };
    score
};
// Same ownership pattern as V2, with an explicit score/definition selection.
// Accepted B remains the active interpreter control throughout loading/playback.
~ttaAlivePlay={ |mode="moving"|
    var owned=s ? Server.default,bus,group,buffers=[],performance,loading,stop,emergency;
    var stopped=false,started=0,resource,definition=choose.(mode);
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
            messages.do { |msg| owned.sendMsg(*msg) };
            owned.sendMsg(\d_recv,definition.asBytes);owned.sync;
            if(stopped.not) {
                bus=Bus.audio(owned,6);group=Group.head(owned.defaultGroup);
                buffers=files.collect { |path| Buffer.read(owned,path) };
                resource=(server:owned,bus:bus,group:group,buffers:buffers);
                ~ttaResources=resource;group.onFree {stop.value(true)};owned.sync;
                if(stopped.not) {
                    performance=~ttaAliveMakeScore.(mode,bus.index,group.nodeID,false,
                        {owned.nextNodeID},buffers.collect(_.bufnum),owned.sampleRate);
                    started=Main.elapsedTime;performance.play(owned,SystemClock);
                    ~ttaReady=true;["TTA_ALIVE_PLAYING",mode,performance.endTime].postln;
                };
            };
        };
    });
    ~ttaLoading=loading;loading.play(AppClock);
};
if(setupOnly.not) {
    if(output.notNil) {
        var score=~ttaAliveMakeScore.(version);
        score.write(output,TempoClock.new(1));
        ["TTA_LIVING_REVERB_EXPORTED",version,score.endTime].postln;0.exit;
    } {~ttaAlivePlay.(version)};
};
)
