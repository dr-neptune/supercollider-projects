// Behavioral integration checks for the accepted calm bowed body across 104 bars.
// No server is booted. Run with the project bin/sclang in a bounded interpreter.
(
var root=thisProcess.nowExecutingPath.dirname.dirname,scorePath,check,value,close;
var growth=List.new,beat=60/72,leadIn=0.35,enabledMaker,disabledMaker;
var bufferIDs=[101,203,307,409,503],bus=48,group=7000,serial,allocated,make;
var full,fullBodies,fullPads,sectionLevels=[0,0.25,0.45,0.50,0.12,0.70,1,0.40];
var inspect,bodiesOf,padsOf,weightsAt,activityAt,bodyWeight,levelAt;
scorePath=root+/+"tracks/lattice-bloom/score.scd";
check={ |condition,message| if(condition.not) {Error(message).throw} };
value={ |message,key|
    var index=message.indexOf(key);
    check.(index.notNil,"Missing score control: "++key);message[index+1]
};
close={ |a,b| (a-b).abs<0.00001 };
bodiesOf={ |score| score.score.select { |row| row[1][0]==\s_new and: {row[1][1]==\lbCalmBowedPad} } };
padsOf={ |score| score.score.select { |row| row[1][0]==\s_new and: {
    row[1][1]==\lbBloomVowel and: {value.(row[1],\out)==bus}} } };
try {
    ~lbBloomSetupOnly=true;~lbBloomEdition=\ecology;~lbBloomBowedEnabled=nil;scorePath.load;
    enabledMaker=~lbBloomMakeScore;
    check.(~lbBloomDefinitions.count { |definition| definition.name==\lbCalmBowedPad }==1,
        "The calm bowed source must be available exactly once");
    File.readAllString(root+/+"tracks/lattice-bloom/docs/bowed-pad-growth-trace.tsv").split(Char.nl).do { |line|
        var f=line.split(Char.tab);
        if(f.size==7 and: {f[1]=="/g"}) {
            var weights=f.copyRange(2,6).collect(_.asInteger);
            check.(weights.sum==35 and: {weights.every { |weight| weight>=0 and: {weight<=35} }},
                "Native field growth exceeded the shared budget");
            growth.add((frame:f[0].asInteger,weights:weights));
        };
    };
    check.(growth.size==60,"The full 1664-frame growth trace must contain 60 fields");
    check.(growth.first[\frame]==0 and: {growth.last[\frame]<1664},"Growth trace bounds changed");
    weightsAt={ |frame| growth.select { |entry| entry[\frame]<=frame }.last[\weights] };
    activityAt={ |frame,pitch|
        var field=~lbBloomFields[frame.div(32)].copy.sort,index=field.indexOf(pitch);
        if(index.isNil,0,{weightsAt.(frame)[index]})
    };
    // Accepted audition's independent pitch-class and register weighting.
    bodyWeight={ |pitch|
        var weight=switch(pitch%12,0,{1.0},3,{0.8},5,{0.75},8,{1.0},10,{0.15},7,{0.10},2,{0.0},{0.10});
        if(pitch>=72) {weight=weight*0.25};weight
    };
    levelAt={ |first|
        var level=sectionLevels[[0,8,24,40,56,64,80,96].select { |bar| bar<=first }.size-1];
        if(first>=76 and: {first<80}) {level=1};
        if(first>=100) {level=0.16};if(first>=102) {level=0};level
    };
    make={ |first=0,count=104|
        serial=100000;allocated=List.new;
        enabledMaker.(first,count,bus,group,false,{serial=serial+17;allocated.add(serial);serial},bufferIDs)
    };
    inspect={ |score,first,count|
        var bodies=bodiesOf.(score),pads=padsOf.(score),rows=score.score;
        var starts=IdentityDictionary.new,controls,master,finish,actualCount=count.min(104-first),ids;
        var startFrame=first*16,endFrame=(first+actualCount)*16,frames,expectedUpdates=0,actualUpdates=0;
        finish=0.35+(actualCount*4*beat)+17.2;
        check.(close.(score.endTime,finish),"Unexpected full/preview release duration");
        check.(rows.every { |row| row[0]>=0 and: {row[0]<=finish} },"A score row escaped the passage and release");
        check.(rows.count { |row| row[1][0]==\g_new }==0,"Supplied owned group was recreated");
        check.(rows.any { |row| row[1][0]==\n_free and: {row[1][1]==group and: {
            close.(row[0],finish-0.5)}} },"Natural completion did not free the supplied group after its release");
        check.(rows.count { |row| [\b_allocRead,\b_free].includes(row[1][0]) }==0,
            "Supplied source buffers were allocated or freed by the Score");
        ids=rows.select { |row| row[1][0]==\s_new }.collect { |row| row[1][2] };
        check.(ids.asSet.size==ids.size and: {ids.every { |id| allocated.includes(id) }},
            "A synth ignored the supplied node-ID allocator or reused a live ID");
        check.(rows.select { |row| row[1][0]==\s_new }.every { |row| row[1][4]==group },
            "A synth ignored the supplied owned group");
        master=rows.detect { |row| row[1][0]==\s_new and: {row[1][1]==\lbBloomSpace} };
        check.(master.notNil,"The owned space is missing");
        check.(value.(master[1],\bowed)==(bus+14),"The bowed bus escaped the owned 16-channel allocation");
        check.(value.(master[1],\bowLevel)==levelAt.(first),"Preview space started with the wrong bowed level");
        check.(value.(master[1],\phaseAt)==(first*4*beat),"Preview space lost absolute phrase phase");
        check.(bodies.size==pads.size,"Bowed layer must have exactly one voice per original pad");
        check.(rows.count { |row| row[1][0]==\s_new and: {row[1][1]==\lbBloomVowel and: {
            value.(row[1],\out)==(bus+2) and: {value.(row[1],\midi)==44}}} }==1,
            "The single original Ab2 floor changed");
        bodies.do { |body|
            var msg=body[1],pitch=value.(msg,\midi),source=pads.detect { |pad|
                close.(pad[0],body[0]) and: {value.(pad[1],\midi)==pitch}
            },frame=startFrame+(((body[0]-leadIn)/beat*4).round.asInteger),duration;
            check.(source.notNil,"Bowed source pitch/time did not match an original pad");
            check.(pitch!=44,"The fixed bass floor received an added bowed layer");
            [\midi,\pan,\attack,\hold,\release,\phaseAt].do { |key|
                check.(value.(msg,key)==value.(source[1],key),"Bowed source envelope or pitch changed: "++key)
            };
            check.(value.(msg,\out)==(bus+14),"Bowed voice was routed to an unowned bus");
            check.(value.(msg,\buf)==409,"Bowed voice ignored supplied bufferIDs[3]");
            check.(close.(value.(msg,\amp),value.(source[1],\amp)*3*bodyWeight.(pitch)),
                "The accepted D suppression or middle-register taper changed");
            if(pitch%12==2) {check.(value.(msg,\amp)==0,"D natural gained added bowed energy")};
            check.(value.(msg,\activity)==activityAt.(frame,pitch),"Bowed initial field growth did not match the trace");
            duration=value.(msg,\attack)+value.(msg,\hold)+value.(msg,\release)-value.(msg,\phaseAt);
            check.(duration>0,"A resumed bowed envelope had no remaining lifetime");
            starts[msg[2]]=(row:body,pitch:pitch,first:body[0],last:body[0]+duration);
        };
        controls=rows.select { |row| row[1][0]==\n_set };
        controls.do { |row|
            var msg=row[1],index=msg.indexOf(\activity),entry,frame;
            if(index.notNil) {
                actualUpdates=actualUpdates+1;entry=starts[msg[1]];
                check.(entry.notNil,"Growth control targeted a non-bowed or nonexistent node");
                check.(row[0]>entry[\first] and: {row[0]<(entry[\last]-0.019)},
                    "Growth control targeted a bowed node outside its live envelope");
                frame=startFrame+(((row[0]-leadIn)/beat*4).round.asInteger);
                check.(frame>startFrame and: {frame<endFrame},"Growth control escaped preview bounds");
                check.(msg[index+1].isInteger and: {msg[index+1]>=0 and: {msg[index+1]<=35}},
                    "Growth activity exceeded its bounded shared field");
                check.(msg[index+1]==activityAt.(frame,entry[\pitch]),"Live growth departed from the native field");
            };
            if(msg.includes(\bowLevel)) {
                check.(msg[1]==master[1][2],"Bowed level automation targeted a different node");
                check.(value.(msg,\bowLevel)>=0 and: {value.(msg,\bowLevel)<=1},"Bowed level exceeded its mix bounds");
            };
        };
        frames=(growth.collect(_[\frame])++Array.series(52,0,32)).asSet.asArray.sort;
        frames.do { |frame|
            if(frame>startFrame and: {frame<endFrame}) {
                var at=leadIn+((frame-startFrame)*beat/4);
                starts.values.do { |entry|
                    if(at>entry[\first] and: {at<(entry[\last]-0.02)}) {
                        expectedUpdates=expectedUpdates+1;
                        check.(controls.any { |row| close.(row[0],at) and: {row[1][1]==entry[\row][1][2] and: {
                            row[1].includes(\activity)}} },"A live bowed node missed a growth/field update");
                    };
                };
            };
        };
        check.(actualUpdates==expectedUpdates,"Growth updates were duplicated or omitted");
        [[0,0],[8,0.25],[24,0.45],[40,0.50],[56,0.12],[64,0.70],[76,1],[80,1],[96,0.40],[100,0.16],[102,0]].do { |expected|
            if(expected[0]>=first and: {expected[0]<(first+actualCount)}) {
                var at=leadIn+((expected[0]-first)*4*beat);
                check.(controls.any { |row| close.(row[0],at) and: {row[1][1]==master[1][2] and: {
                    row[1].includes(\bowLevel) and: {value.(row[1],\bowLevel)==expected[1]}}} },
                    "A section/late-bloom/release bowed level was missing");
            };
        };
        ["LB_BOWED_SCORE_CHECKED",first+1,actualCount,bodies.size,actualUpdates,finish].postln;
        score
    };
    full=make.(0,104);fullBodies=bodiesOf.(full);fullPads=padsOf.(full);
    check.(fullBodies.size==74 and: {fullPads.size==74},"Full song must retain 74 original pads and 74 bowed bodies");
    inspect.(full,0,104);
    [[0,8],[56,8],[76,12],[80,8],[100,4],[102,2],[103,8]].do { |passage|
        inspect.(make.(*passage),*passage)
    };
    [[-1,8],[104,1],[0,0],[0,1.5],[0.5,1]].do { |args|
        var rejected=false;
        try {enabledMaker.(*args)} {rejected=true};
        check.(rejected,"Invalid full/preview passage was accepted: "++args)
    };
    // The enable request is captured by form loading, never read during play.
    ~lbBloomBowedEnabled=false;
    check.(bodiesOf.(make.(0,104)).size==74,"Changing the request flag changed a captured enabled form");
    scorePath.load;disabledMaker=~lbBloomMakeScore;
    check.(bodiesOf.(disabledMaker.(0,104)).isEmpty,"Disabled comparison still added bowed voices");
    ~lbBloomBowedEnabled=true;
    check.(bodiesOf.(disabledMaker.(0,104)).isEmpty,"Changing the flag changed a captured disabled form");
    scorePath.load;
    check.(bodiesOf.(~lbBloomMakeScore.(0,104)).size==74,"Reloading enabled did not restore the bowed layer");
    "LATTICE_BLOOM_BOWED_FULL_CHECKS_PASSED".postln;0.exit;
} { |error|
    ["LATTICE_BLOOM_BOWED_FULL_CHECKS_FAILED",error.what].postln;error.reportError;1.exit;
};
)
