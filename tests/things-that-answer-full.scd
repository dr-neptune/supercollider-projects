// The full song must preserve the accepted hinge, complete phrases and ending.
(
var root="TTA_PROJECT_ROOT".getenv,sketch,rows,hinge,beat=60/116,lead=0.35;
var failures=0,check,value,near,notes,finalReply,cellRows;
check={ |condition,label| if(condition.not) {failures=failures+1;["FULL_CONTRACT_FAILED",label].postln} };
value={ |msg,key| var index=msg.indexOf(key);if(index.notNil) {msg[index+1]} {nil} };
near={ |a,b| (a-b).abs<0.00001 };
sketch=root+/+"tracks/things-that-answer/sketches/full-song-three-thirty-v1.scd";
if(File.exists(sketch).not) {
    "FULL_CONTRACT_FAILED: full song is not implemented".postln;1.exit;
} {
    ~ttaFullSetupOnly=true;sketch.load;
    rows=~ttaFullMakeScore.().score;
    check.(near.(rows.last[0],210),"Exactly 3:30 including natural release");
    check.(~ttaFullBars==100,"100 bars at the accepted 116 BPM");
    check.(rows.every { |row| row[0]>=0 and: {row[0]<=210} },"All events bounded");
    notes=rows.select { |row| row[1][0]==\s_new and: {
        [\ttaGlass,\ttaGlassStreet].includes(row[1][1])
    } };
    // Two full call statements teach the phrase before the hinge.
    [32,64,376].do { |at|
        [0,1,2.5,3.5,4.5,6,7].do { |offset,i|
            var found=notes.any { |row|
                near.(row[0],lead+((at+offset)*beat)) and: {
                    near.(value.(row[1],\freq).cpsmidi,[60,62,64,69,71,60,64][i])
                }
            };
            check.(found,"Clear sentence pitches and word spacing");
        };
    };
    // Compare every accepted hinge musical event, ignoring node IDs alone.
    hinge=~ttaHingeMakeScore.().score.select { |row|
        row[1][0]==\s_new and: {row[1][1]!=\ttaHingeRoom}
    };
    hinge.do { |row|
        var expected=row[1].copy.put(2,0),at=row[0]+(192*beat);
        check.(rows.any { |candidate|
            near.(candidate[0],at) and: {candidate[1][0]==\s_new and: {
                candidate[1].copy.put(2,0)==expected
            }}
        },"Accepted hinge musical event unchanged");
    };
    cellRows=rows.select { |row| row[1][0]==\s_new and: {row[1][1]==\ttaHingeBed} };
    check.(cellRows.any { |row| near.(row[0],lead) },"Original recording planted at opening");
    check.(cellRows.every { |row| value.(row[1],\buf)==6 and: {
        value.(row[1],\amp)==0.45
    } },"Same frozen street cell and gain throughout");
    check.(notes.any { |row| row[0]>=(lead+(240*beat)) and: {
        row[0]<(lead+(256*beat))
    } }.not,"Street reveal has no newly inserted lead");
    finalReply=lead+(384*beat);
    check.(notes.any { |row| row[0]>=finalReply }.not,"Final learned reply space stays open");
    check.(cellRows.any { |row| row[0]>=finalReply }.not,"No frozen sentence fills final reply");
    check.(rows.any { |row| near.(row[0],lead+(224*beat)) and: {
        row[1][0]==\n_set and: {value.(row[1],\audible)==0}
    } },"Hinge gap retained");
    // A live server allocates arbitrary IDs and may use another sample rate.
    [44100,96000].do { |rate|
        var alternate=~ttaFullMakeScore.("mix",32,3000,true,nil,[11,12,13,14,15,16,17],rate).score;
        var sounds=alternate.select { |row| row[1][0]==\s_new and: {row[1][1]!=\ttaHingeRoom} };
        var firstMorph=sounds.detect { |row| row[1][1]==\ttaGlassStreet };
        check.(near.(firstMorph[0]+(1024/rate),lead+(48*beat)),"Actual-rate FFT compensation");
        check.(sounds.every { |row| [11,12,13,14,15,16,17].includes(value.(row[1],\buf)) },
            "Every musical buffer uses its runtime allocation");
        check.(sounds.every { |row| [32,34,36].includes(value.(row[1],\out)) },
            "All voices route into the allocated six-channel block");
        check.(sounds.every { |row| row[1][4]==3000 },"All voices belong to the owned group");
    };
    if(failures>0) {1.exit} {"TTA_FULL_CONTRACT_PASSED".postln;0.exit};
};
)
