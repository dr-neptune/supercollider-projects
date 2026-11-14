// Meaningful arrangement contract for the new 16-bar passage.
(
var root="TTA_PROJECT_ROOT".getenv,sketch,score,rows,notes,beds,steps,controls;
var beat=60/116,lead=0.35,failures=0,check;
check={ |condition,message| if(condition.not) {failures=failures+1;["HINGE_CONTRACT_FAILED",message].postln} };
sketch=root+/+"tracks/things-that-answer/sketches/hinge-sixteen-bars.scd";
if(File.exists(sketch).not) {
    "HINGE_CONTRACT_FAILED: sixteen-bar hinge is not implemented".postln;1.exit;
} {
    ~ttaHingeSetupOnly=true;sketch.load;
    score=~ttaHingeMakeScore.("mix");rows=score.score;
    notes=rows.select { |e| e[1][0]==\s_new and: {
        [\ttaGlass,\ttaGlassStreet].includes(e[1][1])
    } };
    check.(notes.size==28,"Four complete seven-note statements");
    [0,8,16,23.25].do { |at,phrase|
        var first=notes[phrase*7],latency=if(phrase.odd,1024/48000,0);
        check.((first[0]+latency-(lead+(at*beat))).abs<0.00001,"Call/reply onset");
        [0,1,2.5,3.5,4.5,6,7].do { |offset,index|
            var row=notes[(phrase*7)+index],msg=row[1];
            var pitch=if(phrase.odd,[60,64,64,69,71,60,62],[60,62,64,69,71,60,64])[index];
            check.((row[0]+latency-(lead+((at+offset)*beat))).abs<0.00001,"Word spacing");
            check.((msg[msg.indexOf(\freq)+1].cpsmidi-pitch).abs<0.001,"Sentence pitch");
        };
    };
    beds=rows.select { |e| e[1][0]==\s_new and: {e[1][1]==\ttaHingeBed} };
    check.(beds.size==6,"Same street cell appears in opening and reveal");
    beds.do { |e,i|
        var msg=e[1];
        check.((e[0]-(lead+([0,8,16,24,48,56][i]*beat))).abs<0.00001,"Street cell placement");
        check.(msg[msg.indexOf(\buf)+1]==6,"Single recorded buffer for all street statements");
        check.(msg[msg.indexOf(\amp)+1]==0.45,"Identical cell level before/after reveal");
    };
    steps=~ttaHingeStepBeats;
    check.(steps.size>=20 and: {steps.maxItem<24},"Walking pulse stops before beat24");
    check.(~ttaHingeGap==[32,36],"One-bar gap");
    check.((score.endTime-(lead+(64*beat)+4)).abs<0.00001,"Sixteen bars and full release");
    if(failures>0) {1.exit} {"TTA_HINGE_CONTRACT_PASSED".postln;0.exit};
};
)
