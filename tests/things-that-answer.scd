// Canonical score must be the accepted 210-second moving-reverb song.
(
var root="TTA_PROJECT_ROOT".getenv ? thisProcess.nowExecutingPath.dirname.dirname;
var actual,expected,failures=0,check;
check={ |condition,label| if(condition.not) {failures=failures+1;["MAIN_CONTRACT_FAILED",label].postln} };
~ttaSetupOnly=true;
(root+/+"tracks/things-that-answer/score.scd").load;
actual=~ttaMakeScore.("mix");
check.((actual.endTime-210).abs<0.000001,"Main is full3:30, not historical handover");
if(~ttaAliveMakeScore.isNil) {check.(false,"Accepted moving-reverb builder loaded")} {
    expected=~ttaAliveMakeScore.("moving");
    check.(actual.score==expected.score,"Canonical score exactly equals accepted moving version");
    [44100,96000].do { |rate|
        var a=~ttaMakeScore.("mix",32,3000,true,nil,[11,12,13,14,15,16,17],rate);
        var b=~ttaAliveMakeScore.("moving",32,3000,true,nil,[11,12,13,14,15,16,17],rate);
        check.(a.score==b.score,"Runtime IDs/rate forwarded without musical edits");
    };
};
check.(~ttaDuration==210,"Canonical duration correct");
check.(~ttaFiles.size==7,"Canonical sample set includes frozen street cell");
if(failures>0) {1.exit} {"TTA_MAIN_CONTRACT_PASSED".postln;0.exit};
)
