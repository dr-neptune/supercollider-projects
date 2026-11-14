// Peak polish must retain the accepted song's musical events and identities.
(
var root="TTA_PROJECT_ROOT".getenv,sketch,base,focus,baseline,failures=0,check,value,changed=0;
var beat=60/116,start=0.35+(288*beat),end=0.35+(304*beat),bloom,ids;
check={ |condition,label| if(condition.not) {failures=failures+1;["PEAK_CONTRACT_FAILED",label].postln} };
value={ |msg,key| var i=msg.indexOf(key);if(i.notNil) {msg[i+1]} {nil} };
sketch=root+/+"tracks/things-that-answer/sketches/peak-focus-v2.scd";
if(File.exists(sketch).not) {"PEAK_CONTRACT_FAILED: peak variant not implemented".postln;1.exit} {
    ~ttaPeakSetupOnly=true;sketch.load;
    base=~ttaFullMakeScore.().score;
    focus=~ttaPeakMakeScore.("focus").score;
    baseline=~ttaPeakMakeScore.("baseline").score;
    base.do { |row|
        var expected=row[1].copy,target=false;
        target=row[0]>=start and: {row[0]<end and: {
            expected[0]==\s_new and: {expected[1]==\ttaObject and: {
                [1,3].includes(value.(expected,\buf))
            }}
        }};
        if(target) {expected[expected.indexOf(\amp)+1]=value.(expected,\amp)*0.70;changed=changed+1};
        check.(focus.any { |candidate| (candidate[0]-row[0]).abs<0.000001 and: {
            candidate[1]==expected
        } },"Every accepted row retained, only selected percussion gains change");
        check.(baseline.any { |candidate| candidate==row },"Baseline preserves every accepted row");
    };
    check.(changed>=16,"Selected key/paper layers actually change");
    check.(focus.last[0]==210,"Full210-second form and release retained");
    bloom=focus.select { |row| row[1][0]==\s_new and: {row[1][1]==\ttaPeakBloom} };
    check.(bloom.size==1,"One bounded additional return");
    check.(value.(bloom[0][1],\in)==16 and: {bloom[0][1][4]==1000},"Return shares owned bus/group");
    ids=focus.select { |row| row[1][0]==\s_new }.collect { |row| row[1][2] };
    check.(ids.asSet.size==ids.size,"No node-ID collisions");
    [44100,96000].do { |rate|
        var alt=~ttaPeakMakeScore.("focus",32,3000,true,nil,[11,12,13,14,15,16,17],rate).score;
        var effect=alt.detect { |row| row[1][0]==\s_new and: {row[1][1]==\ttaPeakBloom} };
        check.(value.(effect[1],\in)==32 and: {effect[1][4]==3000},"Live routing/ownership forwarded");
    };
    if(failures>0) {1.exit} {"TTA_PEAK_FOCUS_CONTRACT_PASSED".postln;0.exit};
};
)
