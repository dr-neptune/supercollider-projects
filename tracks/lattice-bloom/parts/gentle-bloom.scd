// Carry the calm bowed body through the selected arrangement using Orca's growth stream.
(
var directory=thisProcess.nowExecutingPath.dirname,original=~lbBloomMakeScore;
var enabled=~lbBloomBowedEnabled ? true,growth=List.new,weights,field,activity,levels;
var presence=[0,0.25,0.45,0.50,0.12,0.70,1,0.40],levelAt;
var fields=~lbBloomFields,sections=~lbBloomSections,total=sections.last[\last],fileCount=~lbBloomFiles.size;
var waypoints=~lbBloomBodyWaypoints ? [[76,1],[100,0.16],[102,0]];
sections.do { |section,i| section[\bowed]=section[\bowed] ? presence[i] };
levels=(sections.collect { |s| [s[\first],s[\bowed]] }++waypoints).sort {
    |a,b| a[0]<b[0]
};
levelAt={ |bar| if(enabled,{levels.select { |p| p[0]<=bar }.last[1]},{0}) };
File.readAllString(directory+/+"../docs/bowed-pad-growth-trace.tsv").split(Char.nl).do { |line|
    var f=line.split(Char.tab);
    if(f.size==7 and: {f[1]=="/g"}) {
        var value=f.copyRange(2,6).collect(_.asInteger);
        if(value.sum!=35) {Error("Native bowed activity budget changed").throw};
        growth.add((frame:f[0].asInteger,weights:value));
    };
};
if(growth.size!=60) {Error("Expected the full 1664-frame bowed growth trace").throw};
weights={ |frame| growth.select { |g| g[\frame]<=frame }.last[\weights] };
field={ |frame| fields[frame.div(32)].copy.sort };
activity={ |frame,pitch|
    var index=field.(frame).indexOf(pitch);
    if(index.isNil,{0},{weights.(frame)[index]})
};
~lbBloomBowedWeight={ |pitch|
    var weight=switch(pitch%12,0,{1.0},3,{0.8},5,{0.75},8,{1.0},10,{0.15},7,{0.10},2,{0.0},{0.10});
    if(pitch>=72) {weight=weight*0.25};weight
};
~lbBloomMakeScore={ |startBar=0,barCount,bus=16,group=1000,createGroup=true,nextID,bufferIDs|
    var score=original.(startBar,barCount,bus,group,createGroup,nextID,bufferIDs),rows=List.new;
    var beat=60/72,leadIn=0.35,begin=startBar*16,end,serial,allocate,master,bodies=List.new;
    var buffers=bufferIDs ? Array.series(fileCount,0,1),value,controls;
    barCount=(barCount ? total).min(total-startBar);end=(startBar+barCount)*16;
    value={ |message,key| message[message.indexOf(key)+1] };
    serial=score.score.select { |row| row[1][0]==\s_new }.collect { |row| row[1][2] }.maxItem;
    allocate=nextID ?? {{serial=serial+1;serial}};
    master=score.score.detect { |row| row[1][0]==\s_new and: {row[1][1]==\lbBloomSpace} }[1][2];
    score.score.do { |row|
        var message=row[1].copy;
        if(message[0]==\s_new and: {message[1]==\lbBloomSpace}) {
            message=message++[\bowed,bus+14,\bowLevel,levelAt.(startBar)];
        };
        if(message[0]==\n_set and: {message[1]==master and: {message.includes(\padLevel)}}) {
            var bar=startBar+((row[0]-leadIn)/(4*beat));
            message=message++[\bowLevel,levelAt.(bar.round.asInteger)];
        };
        rows.add([row[0],message]);
    };
    if(enabled) {
        // Allocate after every original node, preserving all original source IDs.
        score.score.do { |row|
            var message=row[1];
            if(message[0]==\s_new and: {message[1]==\lbBloomVowel and: {value.(message,\out)==bus}}) {
                var at=row[0],pitch=value.(message,\midi),phase=value.(message,\phaseAt);
                var attack=value.(message,\attack),hold=value.(message,\hold),release=value.(message,\release);
                var frame=begin+(((at-leadIn)*4/beat).round.asInteger);
                var sourceFrame=begin+(((at-leadIn-phase)*4/beat).round.asInteger);
                var id=allocate.();
                bodies.add((id:id,pitch:pitch,start:at,end:at+attack+hold+release-phase));
                rows.add([at,[\s_new,\lbCalmBowedPad,id,0,group,\out,bus+14,\buf,buffers[3],
                    \midi,pitch,\amp,value.(message,\amp)*3*~lbBloomBowedWeight.(pitch),
                    \pan,value.(message,\pan),\attack,attack,\hold,hold,\release,release,\phaseAt,phase,
                    \activity,activity.(frame,pitch),\amount,1,\seed,131107+(sourceFrame*31)+(pitch*17),\voice,pitch%5]]);
            };
        };
        controls=(growth.collect(_[\frame])++Array.series(fields.size,0,32)).asSet.asArray.sort;
        controls.do { |frame|
            if(frame>begin and: {frame<end}) {
                var at=leadIn+((frame-begin)*beat/4);
                bodies.do { |b|
                    if(at>b[\start] and: {at<(b[\end]-0.02)}) {
                        rows.add([at,[\n_set,b[\id],\activity,activity.(frame,b[\pitch])]]);
                    };
                };
            };
        };
    };
    waypoints.do { |p|
        if(p[0]>=startBar and: {p[0]<(startBar+barCount)}) {
            rows.add([leadIn+((p[0]-startBar)*4*beat),[\n_set,master,\bowLevel,if(enabled,p[1],0)]]);
        };
    };
    score.score=rows.asArray;score.sort;
    ["LB_GENTLE_BLOOM_SCORE",enabled,startBar+1,barCount,bodies.size,score.endTime].postln;
    score
};
)
