// KOL-46 calmer revision. Same bars 77–88 and four-bar common pre-roll.
// LB_BOWED_SCORE_OSC; LB_BOWED_VARIANT=control|candidate; LB_BOWED_SOLO=0|1.
(
var directory=thisProcess.nowExecutingPath.dirname,track=directory.dirname;
var output="LB_BOWED_SCORE_OSC".getenv,variant="LB_BOWED_VARIANT".getenv ? "candidate";
var solo="LB_BOWED_SOLO".getenv=="1",amount,base,rows,bodies=List.new,growth=List.new;
var controls,beginFrame=76*16,endFrame=88*16,beat=60/72,leadIn=0.35;
var value,weightsAt,fieldAt,activityAt,serial=9000,originalRows,definition;
var previousBowedRequest=~lbBloomBowedEnabled;
var previousEdition=~lbBloomEdition,previousSetup=~lbBloomSetupOnly;
if(output.isNil) {Error("LB_BOWED_SCORE_OSC is required for this offline listening sketch").throw};
if((variant=="control" or: {variant=="candidate"}).not) {Error("Choose control or candidate").throw};
amount=if(variant=="candidate",1,0);
~lbBloomSetupOnly=true;~lbBloomEdition=\ecology;~lbBloomBowedEnabled=false;
{(track+/+"score.scd").load}.protect {
    ~lbBloomSetupOnly=previousSetup;~lbBloomEdition=previousEdition;~lbBloomBowedEnabled=previousBowedRequest;
};
(directory+/+"calm-bowed-pad-voice.scd").load;
definition=~lbBowedPadDefinition;
File.readAllString(track+/+"docs/bowed-pad-growth-trace.tsv").split(Char.nl).do { |line|
    var f=line.split(Char.tab);
    if(f.size==7 and: {f[1]=="/g"}) {
        var weights=f.copyRange(2,6).collect(_.asInteger);
        if(weights.sum!=35) {Error("Native growth budget changed").throw};
        growth.add((frame:f[0].asInteger,weights:weights));
    };
};
if(growth.size!=60) {Error("Regenerate the 1664-frame native growth trace").throw};
value={ |message,key| message[message.indexOf(key)+1] };
weightsAt={ |frame| growth.select { |g| g[\frame]<=frame }.last[\weights] };
fieldAt={ |frame| ~lbBloomFields[frame.div(32)].copy.sort };
activityAt={ |frame,pitch|
    var index=fieldAt.(frame).indexOf(pitch);
    if(index.isNil,{0},{weightsAt.(frame)[index]})
};
base=~lbBloomMakeScore.(76,12);originalRows=base.score;
rows=List.new;rows.add([0,[\d_recv,definition.asBytes]]);
originalRows.do { |row|
    var message=row[1].copy,isPad=false,keep=true;
    if(message[0]==\s_new) {
        if(message[1]==\lbBloomSpace) {
            message[message.indexOf(\dryOut)+1]=2;message[message.indexOf(\wetOut)+1]=4;
        };
        isPad=message[1]==\lbBloomVowel and: {value.(message,\out)==16};
        if(solo) {
            keep=isPad or: {message[1]==\lbBloomSpace};
        };
        if(isPad) {
            var at=row[0],pitch=value.(message,\midi),amp=value.(message,\amp);
            var phase=value.(message,\phaseAt),attack=value.(message,\attack);
            var hold=value.(message,\hold),release=value.(message,\release);
            var absoluteFrame=beginFrame+(((at-leadIn)/beat*4).round.asInteger);
            var pan=value.(message,\pan),id;
            var weight=switch(pitch%12,0,{1.0},3,{0.8},5,{0.75},8,{1.0},10,{0.15},7,{0.10},2,{0.0},{0.10});
            // Added sound supports consonant middle tones. Original pads stay complete.
            if(pitch>=72) {weight=weight*0.25};
            serial=serial+1;id=serial;
            bodies.add((id:id,pitch:pitch,start:at,end:at+attack+hold+release-phase));
            rows.add([at,[\s_new,\lbCalmBowedPad,id,0,1000,\out,16,\buf,3,\midi,pitch,
                \amp,amp*3*weight,\pan,pan,\attack,attack,\hold,hold,\release,release,\phaseAt,phase,
                \activity,activityAt.(absoluteFrame,pitch),\amount,amount,
                \seed,131107+(id*31)+(pitch*17),\voice,pitch%5]]);
            ["LB_BOWED_BODY",id,pitch,at,attack+hold+release-phase,amp*3*weight,weight].postln;
        };
    };
    if(keep) {rows.add([row[0],message])};
};
controls=(growth.collect(_[\frame])++Array.series(7,beginFrame,32)).asSet.asArray.sort;
controls.do { |frame|
    if(frame>beginFrame and: {frame<endFrame}) {
        var at=leadIn+((frame-beginFrame)*beat/4);
        bodies.do { |b|
            if(at>b[\start] and: {at<(b[\end]-0.02)}) {
                rows.add([at,[\n_set,b[\id],\activity,activityAt.(frame,b[\pitch])]]);
            };
        };
        ["LB_BOWED_GROWTH",frame,weightsAt.(frame)].postln;
    };
};
// Original instances retain exactly their IDs, parameters, timing and effects.
// Solos omit only non-pad instances; full-mix controls differ only by amount.
base.score=rows.asArray;base.sort;base.write(output,TempoClock.new(1));
["LB_BOWED_EXPORTED",variant,solo,base.endTime,bodies.size,rows.size].postln;
0.exit;
)
