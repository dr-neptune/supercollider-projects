// Full musical form. All positions/durations here are quarter-note beats.
(
~htsFullSections=[
    [0,8,\intro],[8,24,\refrain],[32,16,\open],
    [48,24,\developed],[72,16,\warp],[88,24,\final],[112,16,\coda]
];
~htsFullMainMelody=[
    [0.5,73,0.75],[1.75,68,0.42],[2.5,69,0.65],[3.5,66,1.10],
    [5.0,64,0.45],[5.75,66,0.55],[6.75,73,1.0],
    [8.5,69,0.75],[9.75,73,0.65],[11,76,1.25],[12.75,73,0.45],
    [13.5,71,0.55],[14.5,69,1.15],
    [16.5,68,0.60],[17.5,69,0.55],[18.5,73,1.10],
    [20.5,71,0.65],[22,68,1.05],
    [24.5,69,0.65],[25.5,68,0.55],[26.5,66,1.15],
    [28.5,64,0.55],[29.5,68,0.55],[30.5,66,1.10]
];
~htsFullOpenMelody=[
    [0.5,76,2.3],[3.5,73,1.8],[6.0,71,1.0],[8.5,68,2.7],
    [12.0,71,1.2],[14.0,73,1.7],[16.5,78,2.8],[20.0,76,2.0],
    [23.0,73,1.1],[25.0,71,1.4],[28.0,69,2.8]
];
~htsFullHarmony=List.new;
~htsFullAddHarmony={ |position,root,voicing,length=8,level=1|
    ~htsFullHarmony.add([position,root,voicing,length,level]);
};
// The refrain's last two bars gain a destination, instead of a flat loop ending.
~htsFullRefrainHarmony={ |start,variant=0|
    ~htsFullAddHarmony.(start,30,[57,61,64,68],8,1);
    ~htsFullAddHarmony.(start+8,if(variant==1,30,26),[57,61,64,66],8,0.93);
    ~htsFullAddHarmony.(start+16,if(variant==1,35,25),
        if(variant==1,[57,61,64,66],[56,59,61,64]),8,0.95);
    ~htsFullAddHarmony.(start+24,if(variant==2,25,28),
        if(variant==2,[56,59,61,66],[56,61,66,68]),4,0.92);
    ~htsFullAddHarmony.(start+28,30,[57,61,64,68],4,1);
};
~htsFullAddHarmony.(0,30,[57,61,64,68],16,0.45);
~htsFullAddHarmony.(16,26,[57,61,64,66],16,0.65);
[32,64,96].do { |start,index| ~htsFullRefrainHarmony.(start,if(index==2,2,0)) };
// A relative-major window with its own long-note line and moving bass.
[[128,33,[56,59,61,64]],[136,32,[56,59,63,66]],
 [144,26,[57,61,64,66]],[152,33,[54,59,61,64]],
 [160,26,[57,61,64,66]],[168,25,[56,59,63,64]],
 [176,35,[57,61,64,66]],[184,28,[56,59,62,66]]].do { |h|
    ~htsFullAddHarmony.(h[0],h[1],h[2],8,0.90);
};
[192,224,256].do { |start,index| ~htsFullRefrainHarmony.(start,if(index==2,2,1)) };
// E and A survive the chromatic F# -> F shifts; the bass changes the perspective.
[[288,30,[57,61,64,68]],[296,29,[57,60,64,67]],
 [304,30,[57,61,64,68]],[312,29,[57,60,64,67]],
 [320,34,[57,60,64,65]],[328,29,[57,60,64,67]],
 [336,25,[56,59,61,66]],[344,30,[57,61,64,68]]].do { |h|
    ~htsFullAddHarmony.(h[0],h[1],h[2],8,0.72);
};
[352,384,416].do { |start,index| ~htsFullRefrainHarmony.(start,if(index==2,2,0)) };
~htsFullAddHarmony.(448,26,[57,61,64,66],16,0.80);
~htsFullAddHarmony.(464,30,[57,61,64,68],16,0.78);
~htsFullAddHarmony.(480,30,[57,61,64,68],16,0.52);
~htsFullAddHarmony.(496,30,[57,61,64,68],16,0.35);
~htsFullHarmony=~htsFullHarmony.asArray.sort { |a,b| a[0]<b[0] };
)
