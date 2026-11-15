// The glass phrase passes from mineral to string to air. All pitch-bearing calls
// retain their Orca frame, including the upper note of each rolled chord.
(
var directory=thisProcess.nowExecutingPath.dirname,harpDirectory=directory+/+"../samples/harp-v1";
var opening=~lbBloomEvents,native=~lbBloomNative,scale=[0,2,4,6,7,9,11];
var events=List.new,map=List.new,add={ |e| events.add(e) },fields;
var cell,pitchOf,utter,roll,water,seed,fall,crown;
File.readAllString(harpDirectory+/+"map.tsv").split(Char.nl).do { |line|
    var v=line.split(Char.tab);
    if(v.size==3) {
        map.add((pitch:v[1].asInteger,hz:v[2].asFloat,path:harpDirectory+/+v[0],
            index:~lbBloomFiles.size+map.size));
    };
};
if(map.size!=6 or: {map.any { |m| m[\hz]<=0 }}) {Error("Expected six measured harp roots").throw};
~lbBloomFiles=~lbBloomFiles++map.collect(_[\path]).asArray;
// Give the quieter arrangement 2 dB of album playback gain, equally in all sections.
~lbBloomMasterGain=1.72*2.dbamp;
~lbBloomSections=[
    (name:"Seed",first:0,last:8,pad:1,bowed:0,width:1.45,air:1),
    (name:"Roots",first:8,last:16,pad:0.94,bowed:0.32,width:1.42,air:0.94),
    (name:"Branches",first:16,last:24,pad:0.87,bowed:0.54,width:1.48,air:0.91),
    (name:"Pollination",first:24,last:32,pad:0.84,bowed:0.60,width:1.61,air:0.95),
    (name:"Clearing",first:32,last:40,pad:0.58,bowed:0.13,width:1.26,air:0.82),
    (name:"Intake",first:40,last:48,pad:0.72,bowed:0.36,width:1.45,air:0.88),
    (name:"Bloom",first:48,last:64,pad:0.93,bowed:0.79,width:1.70,air:1.05),
    (name:"Dispersal",first:64,last:72,pad:0.81,bowed:0.30,width:1.58,air:0.99)
];
~lbBloomBodyWaypoints=[[29,0.7],[38,0.04],[47,0.08],[51,0.91],[56,1],[62,0.54],[67,0.12],[69,0]];
// Two bars per field. A common pitch is one continuous note across a change.
// The D-flat light in the clearing passes through C to the brighter D natural.
fields=[
    [60,63,67,70,74],[65,63,67,70,74],[65,72,67,70,74],[65,72,79,70,74],
    [65,70,72,74,79],[63,70,72,75,79],[63,65,70,75,77],[60,65,70,74,77],
    [60,65,70,74,79],[62,65,70,74,79],[62,67,70,75,79],[63,67,70,75,82],
    [63,67,70,75,82],[60,67,70,74,82],[60,65,70,74,79],[63,65,70,75],
    [61,65,72],[61,68,72],[65,72],[68],
    [60,67,70],[60,67,70,74],[63,67,70,74],[63,70],
    [60,67,70],[60,67,70,75],[60,65,70,77,82],[63,65,70,77,82],
    [63,67,70,77,84],[63,67,70,75,84],[60,67,70,75,82],[60,65,70,74,79],
    [60,63,70,74],[60,63,70],[63,70],[70]
];
~lbBloomFields=fields;
add.((kind:\floor,beat:0,pitch:44,until:280,attack:2.8,release:5.5,amp:0.065,pan:0,voice:9));
fields.flat.asSet.asArray.sort.do { |pitch|
    fields.do { |f,i|
        if(f.includes(pitch) and: {i==0 or: {fields[i-1].includes(pitch).not}}) {
            var end=i+1,initial=[60,63,67,70,74].indexOf(pitch);
            var pan=if(i==0,{[-0.34,-0.18,0.17,0.31,0.05][initial]},{((pitch%7)-3)*0.105});
            while {end<fields.size and: {fields[end].includes(pitch)}} {end=end+1};
            add.((kind:\pad,beat:i*8,pitch:pitch,until:end*8,attack:if(i==0,2.5,3.8),
                release:if(end==fields.size,5.5,3.5),amp:if(pitch>=74,0.027,0.036),pan:pan,voice:pitch%11));
        };
    };
};
// Each native AB / AC pair has two three-note cells. Seed, falling answer,
// and high answer are read from separate positions in the original grid.
cell={ |pair,half| native.copyRange((pair*6)+(half*3),(pair*6)+(half*3)+2) };
pitchOf={ |n| var d=n[\degree]; 68+scale.wrapAt(d)+(12*d.div(7)) };
seed=cell.(0,0);fall=cell.(0,1);crown=cell.(1,1);
opening.do { |e|
    if([\lead,\reflection].includes(e[\kind]) and: {(e[\originBeat] ? e[\beat])<32}) {add.(e)};
};
// Start is in quarter-note beats. Supplying fewer offsets breaks off the call.
// A reflection is a single room answer to a phrase's last note.
utter={ |notes,start,offsets,kind,octave,amp,pan,hold=0.72,echo=0|
    offsets.do { |offset,i|
        var n=notes[i],at=start+offset,midi=pitchOf.(n)+octave;
        var level=amp*[1,0.86,1.04][i],place=pan+([0,0.09,0.025][i]*if(pan>0,-1,1));
        if(kind==\rootlet) {
            add.((kind:kind,beat:at,pitch:midi,sourceFrame:n[\frame],amp:level,pan:place,
                hold:hold*if(i==2,1.6,1),cutoff:1720,articulation:[\attack,0.105,\release,2.05]));
        } {
            add.((kind:kind,beat:at,pitch:midi,sourceFrame:n[\frame],amp:level,pan:place,
                cutoff:if(kind==\pollen,2140,2600)));
        };
        if(i==(offsets.size-1) and: {echo>0}) {
            add.((kind:\reflection,beat:at+2.2,originBeat:at,pitch:midi,sourceFrame:n[\frame],
                amp:echo,pan:place.neg*1.8,cutoff:1970));
        };
    };
};
water={ |at,amp,pan,rate| add.((kind:\water,beat:at,amp:amp,pan:pan,rate:rate)) };
// Spread is measured back from the melodic landing. Interior strings remain
// mostly wood; the upper note can carry the phrase after the last string speaks.
roll={ |n,landing,inside,spread,amp,openingAmount,hold,pan,octave=0|
    var top=pitchOf.(n)+octave,pitches=inside++[top],count=pitches.size;
    if(inside.any { |p| p>=top }) {Error("Harp roll must open towards its melodic note").throw};
    pitches.do { |p,i|
        var pos=i/(count-1),sample=map.minItem { |m| (m[\pitch]-p).abs };
        var isTop=i==(count-1),at=landing-(spread*(1-pos.squared));
        if((sample[\pitch]-p).abs>3) {Error("Harp pitch outside the recorded register").throw};
        add.((kind:\harp,beat:at,pitch:p,sourceFrame:n[\frame],sampleIndex:sample[\index],rootHz:sample[\hz],
            amp:if(isTop,amp,amp*(0.53+(0.17*pos))),pan:pan+((pos-0.5)*0.39),
            bloom:if(isTop,openingAmount,openingAmount*0.12),hold:if(isTop,hold,0.7),landing:isTop));
    };
};

// Roots. The bowed answer gets the glass rhythm and an octave of its own.
utter.(seed,33,[0,1.5,4],\rootlet,-12,0.116,-0.29,0.81);
utter.(fall,40.5,[0,3,6.5],\lead,0,0.141,0.18,0.7,0.029);
utter.(seed,49,[0,1.5,4],\lead,0,0.151,-0.12,0.7,0.032);
utter.(crown,55.5,[0,4,7],\rootlet,-24,0.123,0.27,1.05);
water.(47.1,0.039,0.53,0.9);
// Branches. The same outline sounds at two speeds and on opposite sides.
utter.(cell.(2,0),65,[0,2.5,5.5],\rootlet,-12,0.121,-0.20,0.71);
utter.(cell.(2,1),68,[0,1.5,4],\lead,0,0.148,0.20,0.7,0.031);
utter.(seed,80.5,[0,3,8],\rootlet,-12,0.114,-0.33,1.05);
utter.(cell.(3,1),83,[0,1.5,4],\lead,0,0.145,0.17);
utter.(fall,91,[0,1.25,3.25],\pollen,0,0.052,0.59);
water.(78.75,0.05,-0.55,0.86);
// Pollination. Just two rolled fragments foreshadow a whole harp phrase.
utter.(cell.(4,0),96.5,[0,2,5.5],\lead,0,0.15,-0.15,0.7,0.029);
utter.(seed,99,[0,1.5,4],\rootlet,-12,0.115,0.23);
roll.(seed[0],106,[67,70],0.34,0.108,0.12,0.75,-0.22);
utter.(cell.(5,1),110.5,[0,3,7],\lead,0,0.146,0.17);
roll.(seed[1],116.5,[68,70,72],0.56,0.115,0.25,1.05,0.09);
utter.(fall,119,[0,2.5,5],\rootlet,-12,0.1,-0.21,1);
water.(123.5,0.048,0.57,0.79);
// Clearing. The glass calls once across the room. Two bars of one pad pitch
// and the fixed floor follow the last bowed answer.
utter.(seed,131,[0,4.5],\lead,0,0.108,-0.18,0.7,0.020);
utter.(crown.copyRange(1,2),146,[0,2.5],\rootlet,-24,0.088,0.19,1.3);
// Intake. Fragments converge on A's rhythm, then leave room for the roll-in.
utter.(seed,161,[0,3,8],\rootlet,-12,0.101,-0.29,1.02);
utter.(fall,170.5,[0,2.5],\lead,0,0.116,0.19);
utter.(seed,177,[0,1.5],\lead,0,0.139,-0.10,0.7,0.021);
utter.(seed,181,[0,1.5,4],\rootlet,-12,0.115,0.23,0.7);
water.(182.75,0.037,-0.57,0.82);

// Bloom. The first three landings quote the glass exactly. There is no glass
// over them. A single breath of grains opens out of the long B-flat string.
roll.(seed[0],192,[67,68,70],0.75,0.185,0.94,2.0,-0.22);
roll.(seed[1],193.5,[67,70,72],0.68,0.179,0.98,2.35,0.04);
roll.(seed[2],196,[68,72,75,79],1.02,0.198,1,3.8,0.19);
[72,75,82].do { |p,i|
    var sample=map.minItem { |m| (m[\pitch]-p).abs };
    add.((kind:\halo,beat:197.15+(i*0.19),pitch:p,sampleIndex:sample[\index],rootHz:sample[\hz],
        amp:[0.085,0.075,0.10][i],pan:[-0.52,0.12,0.53][i],sourceFrame:seed[i][\frame]));
};
utter.(fall,202,[0,2.5,6],\rootlet,-12,0.13,-0.24,1.15);
roll.(crown[0],211,[70,75,79,82],1.26,0.164,0.84,3.25,0.11);
roll.(crown[1],216.5,[70,75,79,82],0.81,0.151,0.65,2.6,-0.15);
utter.(crown.copyRange(2,2),220.5,[0],\lead,0,0.142,0.17,0.7,0.024);
// The second arch lifts the seed's first two notes by an octave. The B-flat
// stays put, becoming the shared pitch on the way back to the opening.
roll.(seed[0],225,[68,72,75,79,82],1.25,0.166,0.90,3.15,-0.2,12);
roll.(seed[1],228,[70,75,79,82,84],1.10,0.178,0.92,3.0,0.08,12);
roll.(seed[2],232,[68,72,75,79],0.94,0.17,0.87,3.15,0.17);
utter.(seed,235.5,[0,1.5,4],\rootlet,-12,0.119,-0.28,1.05);
utter.(cell.(5,0),242,[0,3,6],\lead,0,0.145,0.16,0.7,0.026);
roll.(seed[1],249.5,[67,70,72],0.77,0.131,0.57,2.55,-0.12);
water.(246,0.035,0.48,0.74);
// Dispersal. The first intact phrase comes home to glass. The last statement
// keeps its intervals while its rests lengthen, ending on the bare ninth.
utter.(seed,257,[0,1.5,4],\lead,0,0.143,-0.16,0.7,0.028);
utter.(fall,263.5,[0,3,6],\rootlet,-12,0.092,0.23,1);
utter.(seed,275,[0,3.75,9.75],\lead,0,0.115,-0.10);
~lbBloomEvents=events.asArray.sort { |a,b| a[\beat]<b[\beat] };
)
