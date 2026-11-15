// Lattice Bloom, 72 bars at 72 BPM. LB_EDITION=ecology recalls the 104-bar form.
// LB_SCORE_OSC exports; LB_START_BAR / LB_BAR_COUNT select a 1-based passage.
// Historical ./bin/orca-track sessions retain their original receiver.
(
var directory=thisProcess.nowExecutingPath.dirname;
var output="LB_SCORE_OSC".getenv,setupOnly=(~lbBloomSetupOnly ? false);
var first=("LB_START_BAR".getenv ? "1").asInteger-1;
var count,total,edition=(~lbBloomEdition ? ("LB_EDITION".getenv ? "rework")).asSymbol;
if("LB_OSC_PORT".getenv.notNil or: {"LB_LEGACY".getenv=="1" or: {
    "LB_TRACE".getenv.notNil or: {"LB_ENGINE_PATH".getenv.notNil or: {"LB_SETUP_ONLY".getenv=="1"}}
}}) {
    (directory+/+"sketches/native-fm-legacy.scd").load;
} {
    ["LB_START_BAR","LB_BAR_COUNT"].do { |key|
        var text=key.getenv;
        if(text.notNil and: {"^[0-9]+$".matchRegexp(text).not}) {
            Error("Choose bars using integer values for "++key).throw
        };
    };
    if([\rework,\ecology].includes(edition).not) {Error("Choose rework or ecology for LB_EDITION").throw};
    (directory+/+"parts/bloom-voices.scd").load;
    ~lbBloomFiles=["samples/corridor-glass/glass.wav",
        "samples/warm-corridor/vowel-uw.wav","samples/warm-corridor/vowel-aa.wav",
        "samples/ecology-v1/ironface-c3-body-loop.wav","samples/ecology-v1/water-step-soft.wav"
    ].collect { |name| directory+/+name };
    (directory+/+"parts/bloom-form.scd").load;
    ~lbBloomBodyWaypoints=nil;
    ~lbBloomMasterGain=nil;
    ~lbBloomStemCapture=(edition==\rework) and: {"LB_MIX_DIAGNOSTICS".getenv=="1"};
    if(edition==\rework) {
        (directory+/+"parts/rework-harp.scd").load;
        ~lbBloomDefinitions=~lbBloomDefinitions++~lbReworkHarpDefs;
        (directory+/+"parts/rework-form.scd").load;
    };
    ~lbBloomFiles.do { |path| if(File.exists(path).not) {Error("Missing source: "++path).throw} };
    total=~lbBloomSections.last[\last];
    count=("LB_BAR_COUNT".getenv ? total.asString).asInteger;
    (directory+/+"parts/bloom-score.scd").load;
    (directory+/+"parts/gentle-bloom.scd").load;
    (directory+/+"parts/bloom-player.scd").load;
    if(setupOnly.not) {
        if(output.notNil) {
            var score=~lbBloomMakeScore.(first,count);
            score.write(output,TempoClock.new(1));
            ~lbBloomEvents.do { |e|
                (["LB_BLOOM_PLAN_EVENT",e[\beat],e[\kind],e[\pitch] ? -1,
                    e[\amp],e[\sourceFrame] ? -1]).postln;
            };
            ["LB_BLOOM_EXPORTED",first+1,count.min(total-first),score.endTime,"edition",edition].postln;
            0.exit;
        } {~lbBloomPlay.(first,count)};
    };
};
)
