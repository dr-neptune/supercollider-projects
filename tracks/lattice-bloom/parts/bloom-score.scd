// The live player and offline renderer schedule the same arrangement and instruments.
(
var sections=~lbBloomSections,events=~lbBloomEvents,files=~lbBloomFiles,definitions=~lbBloomDefinitions;
var total=sections.last[\last],diagnostics=~lbBloomStemCapture;
var gainControl=if(~lbBloomMasterGain.notNil,{[\gain,~lbBloomMasterGain]},{[]});
~lbBloomMakeScore={ |startBar=0,barCount,bus=16,group=1000,createGroup=true,nextID,bufferIDs|
    var rows=List.new,serial=2000,allocate,append,buffers,master,begin,end,body,finish,score;
    var beat=60/72,leadIn=0.35,section,stems=bufferIDs.isNil and: {diagnostics};
    barCount=barCount ? total;
    if(startBar.isInteger.not or: {barCount.isInteger.not or: {
        startBar<0 or: {startBar>=total or: {barCount<=0}}
    }}) {Error("Choose bars within 1.."++total++" using integer indices and counts").throw};
    barCount=barCount.min(total-startBar);begin=startBar*4;end=(startBar+barCount)*4;
    body=(end-begin)*beat;finish=leadIn+body+17.2;
    buffers=bufferIDs ? Array.series(files.size,0,1);
    if(buffers.size!=files.size) {Error("Source buffer count mismatch").throw};
    allocate=nextID ?? {{serial=serial+1;serial}};master=allocate.();
    append={ |time,msg| rows.add([time,msg]) };
    definitions.do { |def| append.(0,[\d_recv,def.asBytes]) };
    if(bufferIDs.isNil) {files.do { |path,i| append.(0.01,[\b_allocRead,buffers[i],path]) }};
    if(createGroup) {append.(0.02,[\g_new,group,0,0])};
    section=sections.detect { |s| startBar>=s[\first] and: {startBar<s[\last]} };
    append.(0.04,[\s_new,\lbBloomSpace,master,1,group,\out,0,
        \pad,bus,\floor,bus+2,\lead,bus+4,\support,bus+6,\texture,bus+8,
        \dryOut,if(stems,2,bus+10),\wetOut,if(stems,4,bus+12),\body,body,\width,section[\width],
        \air,section[\air],\padLevel,section[\pad],\phaseAt,begin*beat]++gainControl);
    sections.do { |s|
        var at=s[\first]*4;
        if(at>=begin and: {at<end}) {append.(leadIn+((at-begin)*beat),
            [\n_set,master,\width,s[\width],\air,s[\air],\padLevel,s[\pad]])};
    };
    events.do { |e|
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
                    \hold,e[\hold],\cutoff,e[\cutoff]]++(e[\articulation] ? [])},
                \harp, {msg=[\s_new,\lbPetalHarp,allocate.(),0,group,\out,bus+4,
                    \buf,buffers[e[\sampleIndex]],\rootHz,e[\rootHz],\midi,e[\pitch],
                    \bowBuf,buffers[3],\cycleA,buffers[1],\cycleB,buffers[2],
                    \amp,e[\amp],\pan,e[\pan],\bloom,e[\bloom],\hold,e[\hold]]},
                \halo, {msg=[\s_new,\lbPetalHalo,allocate.(),0,group,\out,bus+4,
                    \buf,buffers[e[\sampleIndex]],\rootHz,e[\rootHz],\midi,e[\pitch],
                    \amp,e[\amp],\pan,e[\pan]]},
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
