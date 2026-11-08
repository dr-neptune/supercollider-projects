// Native Orca supplies cells; this form orchestrates them and makes reprises.
(
var directory=thisProcess.nowExecutingPath.dirname;
var trace=directory+/+"../docs/bloom-trace.tsv",native=List.new;
var scale=[0,2,4,6,7,9,11],events=List.new,fields;
var add={ |e| events.add(e) },sectionAt;
~lbBloomSections=[
    (name:"Seed",first:0,last:8,source:0,lead:1,pad:1,root:0,pollen:0,water:0,width:1.45,air:1),
    (name:"Roots",first:8,last:24,source:0,lead:0.94,pad:0.96,root:0.065,pollen:0,water:0.035,width:1.42,air:0.98),
    (name:"Branches",first:24,last:40,source:4,lead:0.91,pad:0.90,root:0.072,pollen:0.022,water:0.04,width:1.52,air:0.94),
    (name:"Pollination",first:40,last:56,source:8,lead:0.88,pad:0.84,root:0.060,pollen:0.030,water:0.045,width:1.58,air:0.91),
    (name:"Clearing",first:56,last:64,source:0,lead:0.79,pad:0.72,root:0,pollen:0,water:0.026,width:1.30,air:1.08),
    (name:"Canopy",first:64,last:80,source:0,lead:0.96,pad:0.96,root:0.070,pollen:0.026,water:0.035,width:1.54,air:1.02),
    (name:"Bloom",first:80,last:96,source:0,lead:1.03,pad:1.06,root:0.064,pollen:0.034,water:0.040,width:1.70,air:1.09),
    (name:"Dispersal",first:96,last:104,source:0,lead:0.85,pad:0.86,root:0,pollen:0,water:0.020,width:1.62,air:1.04)
];
sectionAt={ |bar| ~lbBloomSections.detect { |s| bar>=s[\first] and: {bar<s[\last]} } };
File.readAllString(trace).split(Char.nl).do { |line|
    var f=line.split(Char.tab);
    if(f.size>=5 and: {f[1]=="/p"}) {
        native.add((frame:f[0].asInteger,degree:f[2].asInteger,pair:f[3].asInteger,note:f[4].asInteger));
    };
};
if(native.size!=156) {Error("Regenerate the 104-bar native Orca trace").throw};
~lbBloomNative=native.asArray;
// The first four fields retain the accepted opening's individual upward moves.
fields=[
    [60,63,67,70,74],[65,63,67,70,74],[65,72,67,70,74],[65,72,79,70,74],
    // Roots: keep common tones; individual voices move rather than block chords.
    [65,70,72,74,79],[65,70,72,75,77],[63,70,72,74,77],[63,70,72,74,79],
    [60,70,72,74,79],[60,70,72,74,79],[60,70,72,74,77],[63,70,72,75,77],
    // Branches: D/F/G colour over the same Ab floor.
    [62,65,70,74,79],[62,65,70,74,79],[62,67,70,75,79],[63,67,70,75,82],
    [63,65,70,74,82],[63,65,70,74,82],[60,67,70,74,79],[60,65,70,74,79],
    // Pollination: sixths and ninths exchange their inner voices.
    [60,65,68,72,79],[60,65,68,72,79],[63,67,70,74,79],[63,67,70,74,82],
    [60,65,70,74,82],[60,65,70,74,82],[60,63,70,74,79],[60,63,70,74,79],
    // Clearing: Dbmaj9/Ab, a brief modal shadow; no descent in the bass floor.
    [61,65,68,72,75],[61,65,68,72,75],[61,65,70,72,75],[61,65,70,72,75],
    // Canopy: D natural returns while the original call becomes recognisable.
    [60,63,67,70,74],[60,63,67,70,74],[60,65,67,70,74],[60,65,70,74,79],
    [63,67,70,74,79],[63,67,70,74,82],[60,65,70,74,82],[60,65,70,74,79],
    // Bloom: wider registers, not every instrument playing more notes.
    [60,67,70,74,82],[60,67,70,74,82],[60,65,70,77,82],[60,65,70,77,84],
    [63,67,70,74,84],[63,67,70,74,82],[60,65,70,74,82],[60,65,70,74,79],
    // Dispersal: the open ninth survives the last foreground gesture.
    [60,63,67,70,74],[60,63,67,70,74],[60,63,67,70,74],[60,63,67,70,74]
];
~lbBloomFields=fields;
add.((kind:\floor,beat:0,pitch:44,until:416,attack:2.8,release:5.5,amp:0.065,pan:0,voice:9));
fields.flat.asSet.asArray.sort.do { |pitch|
    fields.size.do { |index|
        if(fields[index].includes(pitch) and: {index==0 or: {fields[index-1].includes(pitch).not}}) {
            var last=index+1,initial=[60,63,67,70,74].indexOf(pitch),pan;
            while {last<fields.size and: {fields[last].includes(pitch)}} {last=last+1};
            pan=if(index==0,{[-0.34,-0.18,0.17,0.31,0.05][initial]},{((pitch%7)-3)*0.105});
            add.((kind:\pad,beat:index*8,pitch:pitch,until:last*8,
                attack:if(index==0,2.5,3.8),release:if(last==fields.size,5.5,3.5),
                amp:if(pitch>=74,0.027,0.036),pan:pan,voice:pitch%11));
        };
    };
};
26.do { |phrase|
    var bar=phrase*4,s=sectionAt.(bar),local=phrase-(s[\first].div(4));
    var sourcePhrase=s[\source]+local;
    var entries=native.select { |e| e[\frame].div(64)==sourcePhrase };
    entries.do { |n|
        var note=n[\note],degree=n[\degree],at=(phrase*16)+((n[\frame]%64)/4);
        var pitch=68+scale.wrapAt(degree)+(12*degree.div(7));
        var pan=if(degree.even,-0.16,0.16),chosen=true;
        var amp=0.16*s[\lead],echoes;
        // Reorchestrated reprises are explicit: sourceFrame retains provenance.
        if(s[\name]=="Clearing") {
            chosen=[0,2,5].includes(note);
            if(pitch%12==2) {pitch=pitch-1}; // D -> Db in the temporary shade.
        };
        if(s[\name]=="Dispersal") {chosen=if(local==0,note<4,note<3);amp=amp*(1-(local*0.20))};
        if(chosen) {
            add.((kind:\lead,beat:at,pitch:pitch,amp:amp,pan:pan,cutoff:2600,
                sourceFrame:n[\frame],pair:n[\pair],note:note,section:s[\name]));
            echoes=[[1.17,0,0.055,pan.neg*3.6,2050]];
            // When pollinators take the high space, the high echo withdraws.
            if(s[\pollen]==0) {echoes=echoes++[[2.83,12,0.028,if(degree.even,0.76,-0.76),1700]]};
            echoes.do { |echo|
                add.((kind:\reflection,beat:at+(echo[0]/(60/72)),pitch:pitch+echo[1],
                    amp:echo[2]*s[\lead],pan:echo[3],cutoff:echo[4],sourceFrame:n[\frame],originBeat:at));
            };
        };
        if(s[\root]>0 and: {[0,2,4].includes(note)}) {
            add.((kind:\rootlet,beat:at+0.80,pitch:pitch-24,amp:s[\root]*if(note==0,1,0.78),
                pan:if(note.even,-0.31,0.31),hold:if(s[\name]=="Bloom",0.72,0.45),
                cutoff:if(s[\name]=="Bloom",1950,1550),sourceFrame:n[\frame]));
        };
        if(s[\pollen]>0 and: {[1,3].includes(note)}) {
            var other=native.wrapAt(((sourcePhrase+1)*6)+((note+3)%6));
            var d=other[\degree],m=68+scale.wrapAt(d)+(12*d.div(7));
            // Relay rather than double the lead; little sixth/ninth windows.
            if(m<79) {m=m+12};
            add.((kind:\pollen,beat:at+1.15,pitch:m,amp:s[\pollen],
                pan:if(note==1,0.66,-0.66),cutoff:2000,sourceFrame:other[\frame]));
        };
        if(s[\water]>0 and: {note==4 and: {local.even}}) {
            add.((kind:\water,beat:at+1.9,amp:s[\water],pan:if(phrase.even,0.58,-0.58),rate:0.86));
        };
    };
};
~lbBloomEvents=events.asArray.sort { |a,b| a[\beat]<b[\beat] };
~lbBloomMakeScore={ |startBar=0,barCount=104,bus=16,group=1000,createGroup=true,nextID,bufferIDs|
    var rows=List.new,serial=2000,allocate,append,buffers,master,begin,end,body,finish,score;
    var beat=60/72,leadIn=0.35,section;
    if(startBar.isInteger.not or: {barCount.isInteger.not or: {
        startBar<0 or: {startBar>=104 or: {barCount<=0}}
    }}) {Error("Choose bars within 1..104 using integer indices and counts").throw};
    barCount=barCount.min(104-startBar);begin=startBar*4;end=(startBar+barCount)*4;
    body=(end-begin)*beat;finish=leadIn+body+17.2;
    buffers=bufferIDs ? Array.series(~lbBloomFiles.size,0,1);
    if(buffers.size!=~lbBloomFiles.size) {Error("Source buffer count mismatch").throw};
    allocate=nextID ?? {{serial=serial+1;serial}};master=allocate.();
    append={ |time,msg| rows.add([time,msg]) };
    ~lbBloomDefinitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    if(bufferIDs.isNil) {~lbBloomFiles.do { |path,i| append.(0.01,[\b_allocRead,buffers[i],path]) }};
    if(createGroup) {append.(0.02,[\g_new,group,0,0])};
    section=sectionAt.(startBar);
    append.(0.04,[\s_new,\lbBloomSpace,master,1,group,\out,0,
        \pad,bus,\floor,bus+2,\lead,bus+4,\support,bus+6,\texture,bus+8,
        \dryOut,bus+10,\wetOut,bus+12,\body,body,\width,section[\width],
        \air,section[\air],\padLevel,section[\pad],\phaseAt,begin*beat]);
    ~lbBloomSections.do { |s|
        var at=s[\first]*4;
        if(at>=begin and: {at<end}) {append.(leadIn+((at-begin)*beat),
            [\n_set,master,\width,s[\width],\air,s[\air],\padLevel,s[\pad]])};
    };
    ~lbBloomEvents.do { |e|
        var at=e[\beat],time=leadIn+((at-begin)*beat),msg,phaseAt=0;
        var sustained=[\pad,\floor].includes(e[\kind]),selected=at>=begin and: {at<end};
        if(e[\kind]==\reflection) {selected=e[\originBeat]>=begin and: {e[\originBeat]<end}};
        if(sustained and: {at<begin}) {
            selected=(e[\until]+(e[\release]/beat))>begin;
            phaseAt=(begin-at)*beat;time=leadIn;
        };
        if(selected) {
            switch(e[\kind],
                \floor, {},\pad, {},
                \lead, {},\reflection, {},\pollen, {},
                \rootlet, {msg=[\s_new,\lbBloomRootlet,allocate.(),0,group,
                    \out,bus+6,\buf,buffers[3],\midi,e[\pitch],\amp,e[\amp],\pan,e[\pan],
                    \hold,e[\hold],\cutoff,e[\cutoff]]},
                \water, {msg=[\s_new,\lbBloomWater,allocate.(),0,group,
                    \out,bus+8,\buf,buffers[4],\amp,e[\amp],\pan,e[\pan],\rate,e[\rate]]}
            );
            if(sustained) {
                var floor=e[\kind]==\floor;
                msg=[\s_new,\lbBloomVowel,allocate.(),0,group,\out,if(floor,bus+2,bus),
                    \cycleA,buffers[1],\cycleB,buffers[2],\midi,e[\pitch],\amp,e[\amp],
                    \pan,e[\pan],\voice,e[\voice],\attack,e[\attack],
                    \hold,((e[\until].min(end)-at)*beat-e[\attack]).max(0.02),
                    \release,e[\release],\phaseAt,phaseAt,\hp,if(floor,45,110),
                    \cutoff,if(floor,620,2250),\detune,if(floor,0,0.0012)];
            };
            if([\lead,\reflection,\pollen].includes(e[\kind])) {
                time=time-(1024/48000);
                msg=[\s_new,\lbCorridorGlass,allocate.(),0,group,\out,bus+4,
                    \buf,buffers[0],\cycleA,buffers[1],\cycleB,buffers[2],
                    \midi,e[\pitch],\amp,e[\amp],\pan,e[\pan],\cutoff,e[\cutoff]];
            };
            if(msg.isNil) {Error("Unknown Bloom event: "++e).throw};append.(time,msg);
        };
    };
    append.(finish-5,[\n_set,master,\gate,0]);append.(finish-0.5,[\n_free,group]);
    if(bufferIDs.isNil) {buffers.do { |b| append.(finish-0.3,[\b_free,b]) }};
    append.(finish,[0]);score=Score.new;score.score=rows.asArray;score.sort;score
};
)
