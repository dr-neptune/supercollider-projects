// Reverb motion must preserve the accepted B performance and return envelope.
(
var root="TTA_PROJECT_ROOT".getenv,path,base,still,moving,check,failures=0;
var withoutDefinitions,voices,effectRows,value;
check={ |condition,label| if(condition.not) {failures=failures+1;["ALIVE_CONTRACT_FAILED",label].postln} };
value={ |msg,key| var i=msg.indexOf(key);if(i.notNil) {msg[i+1]} {nil} };
path=root+/+"tracks/things-that-answer/sketches/living-reverb-v3.scd";
if(File.exists(path).not) {"ALIVE_CONTRACT_FAILED: living reverb missing".postln;1.exit} {
    ~ttaAliveSetupOnly=true;path.load;
    base=~ttaPeakMakeScore.("focus").score;
    still=~ttaAliveMakeScore.("still").score;
    moving=~ttaAliveMakeScore.("moving").score;
    withoutDefinitions={ |rows| rows.reject { |row| row[1][0]==\d_recv } };
    check.(withoutDefinitions.(base)==withoutDefinitions.(still),"Still retains all accepted score events exactly");
    check.(withoutDefinitions.(base)==withoutDefinitions.(moving),"Moving retains all accepted score events exactly");
    check.(still.last[0]==210 and: {moving.last[0]==210},"Full form and release preserved");
    voices=withoutDefinitions.(moving).select { |row| row[1][0]==\s_new };
    check.(voices.collect { |row| row[1][2] }.asSet.size==voices.size,"Unique node IDs");
    effectRows=voices.select { |row| row[1][1]==\ttaPeakBloom };
    check.(effectRows.size==1,"No new effect node or routing");
    check.(value.(effectRows[0][1],\width)==1.25,"Accepted base width preserved");
    check.(~ttaAliveToneEnvelope.levels.minItem==3900 and: {
        ~ttaAliveToneEnvelope.levels.maxItem==5800
    },"Wet-tone contour bounded");
    check.(~ttaAliveWidthEnvelope.levels.minItem== -0.08 and: {
        ~ttaAliveWidthEnvelope.levels.maxItem==0.13
    },"Width contour stays close to accepted base");
    [44100,96000].do { |rate|
        var a=~ttaPeakMakeScore.("focus",32,3000,true,nil,[11,12,13,14,15,16,17],rate).score;
        var b=~ttaAliveMakeScore.("moving",32,3000,true,nil,[11,12,13,14,15,16,17],rate).score;
        check.(withoutDefinitions.(a)==withoutDefinitions.(b),"Actual IDs/rate passed through unchanged");
    };
    if(failures>0) {1.exit} {"TTA_LIVING_REVERB_CONTRACT_PASSED".postln;0.exit};
};
)
