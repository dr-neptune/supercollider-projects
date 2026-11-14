// Things That Answer — accepted 100-bar / 3:30 main song, moving-reverb version.
// TTA_SCORE_OSC exports the complete song. Historical studies remain in sketches/.
(
var directory=thisProcess.nowExecutingPath.dirname,prior=~ttaAliveSetupOnly;
var setupOnly=~ttaSetupOnly ? false,output="TTA_SCORE_OSC".getenv;
var variant="TTA_VARIANT".getenv ? "mix",start,count;
~ttaAliveSetupOnly=true;
(directory+/+"sketches/living-reverb-v3.scd").load;
~ttaAliveSetupOnly=prior;
~ttaMainMakeScore={ |mode="mix",bus=16,group=1000,createGroup=true,nextID,bufferIDs,sampleRate=48000|
    if(mode!="mix") {Error("Main song supports mix; historical solo is in parts/handover-score-v1.scd").throw};
    ~ttaAliveMakeScore.("moving",bus,group,createGroup,nextID,bufferIDs,sampleRate)
};
~ttaMainPlay={ |mode="mix"|
    if(mode!="mix") {Error("Main song supports mix").throw};
    ~ttaAlivePlay.("moving")
};
~ttaMakeScore=~ttaMainMakeScore;~ttaPlay=~ttaMainPlay;
~ttaDuration=~ttaAliveDuration;~ttaFiles=~ttaAliveFiles;
if(setupOnly.not) {
    if(output.notNil) {
        var score;
        start=("TTA_START_BAR".getenv ? "1").asInteger;
        count=("TTA_BAR_COUNT".getenv ? "100").asInteger;
        if(start!=1 or: {count!=100}) {Error("Main export is complete bars1–100; use historical sketches for short auditions").throw};
        score=~ttaMainMakeScore.(variant);
        score.write(output,TempoClock.new(1));
        ["TTA_MAIN_EXPORTED",score.endTime,"moving"].postln;0.exit;
    } {~ttaMainPlay.(variant)};
};
)
