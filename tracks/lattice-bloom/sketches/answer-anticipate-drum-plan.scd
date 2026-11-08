// KOL-41. Interpret Orca /r packets; all answer/anticipation timing and memory
// are computed by the native grid. No reply offsets are calculated here.
(
var directory=thisProcess.nowExecutingPath.dirname;
var trace="LB_TRACE".getenv,hits=List.new,replies=List.new;
(directory +/+ "open-room-drum-plan.scd").load;
File.readAllString(trace).split(Char.nl).do { |line|
    if(line.size>0) {
        var fields=line.split(Char.tab),frame=fields[0].asInteger;
        if(fields[1]=="/r" and: {frame>=128 and: {frame<256}}) {
            var role=fields[2].asInteger,step=frame-128;
            var add={ |sample,amp,hold,rate,pan,hp,send,drive,flam=0|
                hits.add([step+flam,sample,amp,hold,rate,pan,hp,send,drive]);
            };
            replies.add([frame]++fields.copyRange(2,5).collect(_.asInteger));
            switch(role,
                3,{add.(0,0.52,0.36,0.94,0,28,0.18,2.7)},
                6,{
                    add.(7,0.32,0.44,0.72,-0.25,110,1.0,3.8);
                    add.(5,0.12,0.15,0.90,0.20,850,0.85,4.1);
                },
                9,{
                    add.(0,0.38,0.30,0.94,0,28,0.14,2.7);
                    add.(5,0.17,0.15,0.68,0.32,850,1.15,5.0);
                },
                12,{
                    add.(1,0.42,0.68,0.79,0.14,145,1.12,4.8);
                    add.(6,0.14,0.46,0.91,-0.14,640,1.35,3.8,0.13);
                },
                {Error("Unknown Orca reply role").throw}
            );
        };
    };
};
if(replies.size!=16) {Error("Expected sixteen native Orca replies").throw};
~lbDrums=~lbDrums.copy.putAll((hits:hits,orcaReplies:replies));
replies.do { |reply| (["LB_ORCA_REPLY"]++reply).postln };
)
