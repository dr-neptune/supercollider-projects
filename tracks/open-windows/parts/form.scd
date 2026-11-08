// Open Windows: developed bass answer, inner voice, motif, sixteen-bar breaks and A-major bridge.
// Pure language data. No server or audio allocations are made here.
(
var chords, sections, bars=List.new, harmony=List.new, events=List.new, cuts=List.new;
var cursor=0, chord, span, barAt, harmonyAt, add, addCut, theme;
chord={ |name,root,upper,allowed| (name:name,root:root,upper:upper,allowed:allowed) };
chords=(
    d:chord.("Dadd9",26,[50,54,57,64,69],[2,4,6,9]),
    g:chord.("G6/9",31,[50,55,59,64,69],[2,4,6,7,9,11]),
    bb:chord.("Bbmaj7(#11)",34,[50,53,57,64,70],[2,4,5,9,10]),
    sus:chord.("A13sus",33,[50,55,59,64,69],[2,4,6,7,9,11]),
    dom:chord.("A7(b9)",33,[49,55,58,64,69],[1,4,7,9,10]),
    bm:chord.("Bm9",35,[50,54,57,61,66],[1,2,4,6,9,11]),
    gm:chord.("Gm6(add9)",31,[50,55,58,64,69],[2,4,7,9,10]),
    inv:chord.("Dmaj9/F#",30,[50,54,57,61,64],[1,2,4,6,9]),
    home:chord.("D6/9",26,[50,54,59,64,69],[2,4,6,9,11]),
    em:chord.("Em9",28,[50,54,55,59,64],[2,4,6,7,9,11]),
    cp:chord.("Cmaj7/D",26,[48,52,55,59,64],[0,2,4,7,11]),
    ep:chord.("Ebmaj7(#11)/D",26,[51,55,58,62,69],[2,3,7,9,10]),
    aMaj:chord.("Amaj9",33,[49,52,56,59,64],[1,2,4,6,8,9,11]),
    eInv:chord.("E6/G#",32,[49,52,56,59,66],[1,4,6,8,11]),
    fsMinor:chord.("F#m9",30,[52,56,57,61,66],[1,4,6,8,9]),
    dMaj:chord.("Dmaj9",26,[50,54,57,61,64],[1,2,4,6,9]),
    eDom:chord.("E13",28,[50,56,61,66,71],[1,2,4,6,8,9,11]),
    aDom:chord.("A13",33,[49,55,59,64,69],[1,2,4,6,7,9,11]),
    quart:chord.("D quartal",26,[50,55,60,65,69],[0,2,5,7,9])
);
sections=[
    (name:"Mist / the held E",bars:16,style:\intro,energy:0.48),
    (name:"First current / the question",bars:32,style:\theme,energy:0.84),
    (name:"Open water",bars:16,style:\lift,energy:0.86),
    (name:"Second current / a different answer",bars:32,style:\reply,energy:0.80),
    (name:"Under the surface",bars:24,style:\quiet,energy:0.44),
    (name:"Radio cuts / four ensembles",bars:16,style:\montage,energy:0.77),
    (name:"The intake of breath",bars:8,style:\build,energy:0.72),
    (name:"A window facing east",bars:16,style:\bridge,energy:0.78),
    (name:"Wide current / the earned return",bars:48,style:\final,energy:1.0),
    (name:"Daylight on the water",bars:24,style:\coda,energy:0.52)
];
sections.do { |section|
    section.start=cursor;
    section.bars.do { |index|
        var mode=if(section.style==\montage) { [\chase,\chamber,\rupture,\air][index.div(4)] } { section.style };
        bars.add((start:cursor,beats:4,style:section.style,mode:mode,energy:section.energy,
            local:index,drumRole:[\establish,\answer,\press,\breathe][index.div(4)%4],section:section.name));
        cursor=cursor+4;
    };
};
span={ |start,length,key| harmony.add((start:start,finish:start+length,chord:chords[key])) };
theme={ |start,variant=0|
    if(variant%3==1) {
        [[0,4,\d],[4,2,\g],[6,6,\bb],[12,3,\sus],[15,1,\dom],
            [16,4,\bm],[20,4,\gm],[24,4,\inv],[28,4,\home]]
    } {
        [[0,6,\d],[6,2,\g],[8,4,\bb],[12,3,\sus],[15,1,\dom],
            [16,4,\bm],[20,4,\gm],[24,4,\inv],[28,4,if(variant%3==2,\sus,\home)]]
    }.do { |row| span.(start+row[0],row[1],row[2]) };
};
sections.do { |section|
    var start=section.start, length=section.bars*4;
    switch(section.style,
        \intro, {
            [[0,12,\d],[12,4,\g],[16,8,\home],[24,8,\g],
                [32,8,\d],[40,8,\bb],[48,8,\gm],[56,8,\sus]].do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \theme, { 4.do { |cycle| theme.(start+(cycle*32),cycle) } },
        \lift, {
            [[0,8,\home],[8,6,\g],[14,2,\gm],[16,8,\inv],[24,8,\home],
                [32,8,\d],[40,4,\cp],[44,4,\g],[48,6,\em],[54,2,\dom],[56,8,\home]]
                .do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \reply, {
            4.do { |cycle|
                [[0,6,\g],[6,4,\inv],[10,2,\em],[12,3,\sus],[15,1,\dom],
                    [16,4,\bm],[20,4,\gm],[24,4,\inv],[28,4,if(cycle==3,\home,\sus)]]
                    .do { |r| span.(start+(cycle*32)+r[0],r[1],r[2]) };
            };
        },
        \quiet, {
            [[0,16,\d],[16,8,\cp],[24,8,\g],[32,12,\gm],[44,4,\inv],
                [48,16,\home],[64,8,\ep],[72,8,\quart],[80,8,\em],[88,8,\sus]]
                .do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \montage, {
            [[0,7,\g],[7,5,\quart],[12,4,\bb],[16,8,\home],[24,6,\cp],[30,2,\gm],
                [32,5,\ep],[37,3,\quart],[40,4,\dom],[44,4,\bm],
                [48,8,\em],[56,8,\sus]].do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \build, {
            [[0,8,\bm],[8,6,\gm],[14,2,\bb],[16,4,\em],[20,4,\sus],[24,4,\dom],[28,4,\sus]]
                .do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \bridge, {
            [[0,8,\aMaj],[8,8,\eInv],[16,8,\fsMinor],[24,8,\dMaj],
                [32,8,\bm],[40,8,\eDom],[48,8,\aMaj],[56,8,\aDom]]
                .do { |r| span.(start+r[0],r[1],r[2]) };
        },
        \final, { 6.do { |cycle| theme.(start+(cycle*32),if(cycle==5,0,cycle+1)) } },
        \coda, {
            [[0,12,\d],[12,4,\g],[16,8,\bb],[24,8,\gm],[32,8,\inv],[40,16,\home],
                [56,8,\g],[64,6,\gm],[70,6,\inv],[76,20,\home]]
                .do { |r| span.(start+r[0],r[1],r[2]) };
        }
    );
};
harmony=harmony.asArray.sort { |a,b| a.start<b.start };
barAt={ |time| (time/4).floor.asInteger.clip(0,bars.size-1) };
harmonyAt={ |time| harmony.detect { |h| time>=h.start and: { time<h.finish } }.chord };
bars.do { |bar| bar.chord=harmonyAt.(bar.start) };
add={ |time,kind,pitch=60,hold=0.5,amp=0.1,pan=0,role=\normal,source=0,position=0,rate=1|
    if(time>=0 and: { time<cursor and: { barAt.(time)<228 } }) {
        events.add((beat:time,bar:barAt.(time),kind:kind,pitch:pitch,hold:hold,
            amp:amp,pan:pan,role:role,source:source,position:position,rate:rate));
    };
};
addCut={ |start,length,mode| cuts.add((start:start,finish:start+length,mode:mode)) };
sections.do { |section|
    var start=section.start;
    if([\theme,\reply,\final].includes(section.style)) {
        section.bars.div(8).do { |cycle|
            // Keep most of the liquid roll intact; punctuation grows on later returns.
            if(cycle.odd or: { section.style==\final }) {
                addCut.(start+(cycle*32)+22.5,0.65,if(cycle%3==1,\needle,\silence));
            };
        };
    };
    if(section.style==\montage) {
        [[6.5,0.5,\needle],[12.75,0.75,\burst],[29.5,0.5,\silence],
            [33,1.5,\burst],[38.25,0.75,\needle],[43,1,\burst],[47.5,0.5,\silence]]
            .do { |r| addCut.(start+r[0],r[1],r[2]) };
    };
    if(section.style==\build) { addCut.(start+29,3,\silence) };
};
cuts=cuts.asArray.sort { |a,b| a.start<b.start };

// Chords follow real spans. E connects D/G/Bb, and one existing pad voice has its own arc.
harmony.do { |h|
    var bar=bars[barAt.(h.start)],energy=bar.energy,length=h.finish-h.start;
    var heldE=false,inner=nil,skip=nil;
    if([\theme,\final].includes(bar.style)) {
        var offset=(h.start-sections.detect { |section| section.name==bar.section }.start)%32;
        heldE=offset<12;
        if(offset==0) { add.(h.start,\pad,64,12,0.10*energy,0.18,\commonTone) };
        switch(h.chord.name,
            "Dadd9",{ inner=54; skip=54 },
            "Bbmaj7(#11)",{ inner=53; skip=53 },
            "Gm6(add9)",{ inner=52; skip=64 },
            "Dmaj9/F#",{ inner=54; skip=54 },
            "D6/9",{ inner=54; skip=54 }
        );
    };
    if(bar.style==\bridge and: { bar.local>=12 }) {
        inner=if(h.chord.name=="Amaj9",56,55); skip=inner;
    };
    if([\chase,\rupture].includes(bar.mode).not) {
        h.chord.upper.do { |pitch,voice|
            if((pitch!=64 or: { heldE.not }) and: { pitch!=skip and: {
                bar.mode!=\chamber or: { voice.even }
            } }) {
                add.(h.start+(voice*0.018),\pad,pitch,(length-0.05).max(0.2),
                    0.105*energy,voice.linlin(0,4,-0.62,0.62));
            };
        };
        if(inner.notNil) {
            add.(h.start,\pad,inner,(length-0.05).max(0.2),0.135*energy,-0.20,\innerLine);
        };
    };
    if(bar.style!=\intro or: { bar.local>=8 }) {
        add.(h.start,\bass,h.chord.root,(length*0.80).min(7.2),0.76*energy);
        if(length>=8 and: { [\quiet,\coda].includes(bar.style).not }) {
            add.(h.start+(length/2),\bass,h.chord.root,(length*0.36).min(6),0.64*energy);
        };
    };
};

// The bass answers in the lead's gaps. A short C# pickup points to selected D arrivals.
sections.do { |section|
    if([\theme,\lift,\reply,\bridge,\final].includes(section.style)) {
        section.bars.div(8).do { |cycle|
            var phase=section.start+(cycle*32);
            [[1.75,0.55,1],[3.75,0.85,0],[17.75,0.55,1],[25.5,0.65,1]].do { |row|
                var at=phase+row[0],ch=harmonyAt.(phase+row[0]);
                var pitch=if(row[2]==1,24+((ch.root+7)%12),ch.root);
                if(ch.allowed.includes(pitch%12).not) { pitch=ch.root };
                add.(at,\bass,pitch,row[1],0.84*section.energy,0,\bassAnswer);
            };
            if(harmonyAt.(phase+28).root==26) {
                add.(phase+27.5,\bass,33,0.23,0.72*section.energy,0,\bassAnswer);
                add.(phase+27.75,\bass,25,0.23,0.77*section.energy,0,\approach);
            };
        };
    };
};

sections.do { |section|
    var start=section.start;
    if([\theme,\lift,\reply,\bridge,\final].includes(section.style)) {
        section.bars.div(8).do { |cycle|
            var transpose=if(section.style==\reply,-12,0),phase=start+(cycle*32);
            var shift=if(section.style==\final,-0.25,if(cycle.odd,0.25,0));
            var notes=[[0.5,66,1.8],[2.75,64,2.25],[5.25,69,2.2],
                [16.75,66,2],[19.25,64,1.5],[24.25,66,1.3],[26.5,64,1.75],[29.25,62,2.5]];
            var role=if(shift<0,\anticipation,\motif);
            if(section.style==\final and: { cycle==4 }) { transpose=12; role=\registerLift };
            notes.do { |n,index|
                var at=phase+n[0]+shift,pitch=n[1]+transpose,hold=n[2];
                if(index==2 and: { cycle.odd and: { [\theme,\reply].includes(section.style) } }) {
                    pitch=71+transpose;
                };
                if(section.style==\lift or: { section.style==\final and: { cycle==5 } }) { hold=hold*1.4 };
                if(harmonyAt.(at).allowed.includes(pitch%12)) {
                    add.(at,\lead,pitch,hold,0.48*section.energy,-0.14,role);
                };
            };
            if(cycle.odd) {
                [7.2,8.8,10.4].do { |offset,index|
                    var at=phase+offset,upper=harmonyAt.(phase+offset).upper;
                    add.(at,\key,upper.wrapAt(index+2)+12,0.8,0.065*section.energy,0.34,\answer);
                };
            };
        };
    };
    if(section.style==\quiet) {
        [[0.5,66,6],[8.5,64,6],[24.5,69,5],[48.5,66,6],[56.5,64,6],[72.5,62,5]].do { |n|
            add.(start+n[0],\lead,n[1],n[2],0.24,-0.14,\augmentation);
        };
    };
};

bars.do { |bar,index|
    var energy=bar.energy, local=bar.local, style=bar.style, mode=bar.mode;
    var on=true, source=if((local%16)>=12,1,0), time=bar.start;
    var slices,lengths,offset=0,pattern=local%8;
    var phrased=[\theme,\lift,\reply,\bridge,\final].includes(style);
    if(style==\intro) { on=local>=8; energy=energy*local.linlin(0,15,0.25,0.85) };
    if(style==\quiet) { on=local>=16; energy=energy*0.42 };
    if(style==\build) { energy=energy*local.linlin(0,7,0.55,1.0) };
    if(style==\coda) { on=local<8; energy=energy*local.linlin(0,23,0.85,0.12) };
    if(mode==\chamber or: { mode==\air }) { on=false };
    if(on) {
        if(phrased) {
            pattern=[0,1,2,3,4,5,6,7,1,5,2,7,4,0,1,7][local%16];
            energy=energy*[0.94,1.0,1.06,0.88][local.div(4)%4];
        };
        // Scrub positions refer to eighths within one bar of the fitted source break.
        // The alternate lists echo the user's Strudel idea while retaining backbeat anchors.
        // Eight written answers: backbeat anchors, anticipations, 16ths/32nds and a quintuplet turn.
        slices=[
            [0,1,2,3,4,5,6,7,6],
            [0,1,2,2,3,4,5,6,6,7],
            [0,1,2,3,4,6,5,6,7,6,7],
            [0,1,2,3,4,5,6,6,7,6,7],
            [0,1,2,3,4,5,6,7],
            [0,3,2,3,4,5,6,6,7,6,7,7],
            [0,1,2,3,4,5,6,2,6,7],
            [0,0,2,2,3,4,5,6,6,7,6,7,6]
        ][pattern];
        lengths=[
            [0.5,0.5,0.5,0.5,0.5,0.5,0.5,0.25,0.25],
            [0.5,0.5,0.25,0.25,0.5,0.5,0.5,0.5,0.25,0.25],
            [0.5,0.5,0.5,0.5,0.5,0.25,0.25,0.25,0.25,0.25,0.25],
            [0.5,0.5,0.5,0.5,0.5,0.5,0.2,0.2,0.2,0.2,0.2],
            [0.75,0.25,0.5,0.5,0.75,0.25,0.5,0.5],
            [0.5,0.5,0.5,0.5,0.5,0.5,0.125,0.125,0.25,0.125,0.125,0.25],
            [0.5,0.5,0.5,0.5,0.5,0.5,0.25,0.25,0.25,0.25],
            [0.5,0.25,0.25,0.5,0.5,0.5,0.5,0.125,0.125,0.125,0.125,0.25,0.25]
        ][pattern];
        source=if(local%4>=2,1,0);
        slices.do { |slice,n|
            var reverse=(n==(slices.size-1)) and: { [1,5,7].includes(local%8) };
            var rate=if(reverse,-1,if(local%8==5 and: { n>=6 },[1,0.94,1.08].wrapAt(n),1));
            var pos=((local%8)*1.5)+(slice*0.1875)+if(reverse,0.1845,0);
            var hold=lengths[n],level=if(hold<0.3,if(phrased and: { local%16<4 },0.62,0.78),1);
            if(phrased and: { local%16==15 }) { hold=hold.min((3.5-offset).max(0)) };
            if(hold>0.001) {
                add.(time+offset,\break,60,hold,0.50*energy*level,0,\roll,source,pos,rate);
            };
            offset=offset+hold;
        };
        // Two quiet supporting kicks retain weight without replacing recorded ghost notes.
        if(local%2==0) { add.(time,\kick,60,0.3,0.18*energy) };
    };
    if(mode==\chamber) {
        [0.5,2,3.25].do { |offset,n|
            var at=time+offset;
            add.(at,\key,harmonyAt.(at).upper.wrapAt(n)+12,0.32,0.11,[-0.35,0.25,0][n]);
        };
    };
    if(style==\intro and: { local%4==0 }) {
        add.(time+1,\key,harmonyAt.(time+1).upper[3]+12,3,0.045,0.3);
    };
    if(style==\coda and: { local==19 }) {
        add.(time+0.25,\lead,66,12,0.22,-0.14);
        add.(time+2,\lead,62,16,0.18,0.14);
    };
};

// Remove the outgoing ensemble completely inside written cut windows.
events=events.reject { |e| cuts.any { |cut| e.beat>=cut.start and: { e.beat<cut.finish } } };
cuts.do { |cut|
    var length=cut.finish-cut.start, finish=cut.finish, chordNow=harmonyAt.(finish.min(cursor-0.01));
    if(cut.mode!=\silence) {
        [0.02,0.16,0.31,0.48].do { |offset,n|
            if(offset<(length-0.06)) {
                add.(cut.start+offset,\break,60,0.10,0.31,[-0.2,0.2].wrapAt(n),\intrusion,
                    n%2,0.375+(n*0.1875),[1,1,1.12,0.89].wrapAt(n));
            };
        };
        if(cut.mode==\burst) {
            [74,75,81].do { |pitch,n|
                add.(cut.start+0.04+(n*0.17),\reed,pitch,0.13,0.075,n.linlin(0,2,-0.35,0.35),\intrusion);
            };
        };
    };
    if(finish<(cursor-16) and: { harmony.any { |h| (h.start-finish).abs<0.001 }.not }) {
        chordNow.upper.do { |pitch,n| add.(finish+0.04+(n*0.012),\pad,pitch,2.4,0.065,n.linlin(0,4,-0.5,0.5),\resume) };
        add.(finish+0.03,\bass,chordNow.root,2.3,0.54,0,\resume);
    };
};
events=events.asArray.sort { |a,b| a.beat<b.beat };
~owBars=bars.asArray;
~owHarmony=harmony;
~owHarmonyAt=harmonyAt;
~owEvents=events;
~owCuts=cuts;
~owMusicBeats=cursor;
~owSections=sections;
)
