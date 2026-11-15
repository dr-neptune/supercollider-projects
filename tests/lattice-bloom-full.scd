// Behavioral composition/export checks for the original 104-bar ecology edition.
(
var root=thisProcess.nowExecutingPath.dirname.dirname;
var check={ |condition,message| if(condition.not) {Error(message).throw} };
~lbBloomSetupOnly=true;~lbBloomEdition=\ecology;
(root+/+"tracks/lattice-bloom/score.scd").load;
check.(~lbBloomEvents.notNil,"New full-song event form is missing");
check.(~lbBloomSections.size==8,"Eight distinct form regions required");
check.(~lbBloomSections.last[\last]==104,"Full song must reach bar 104");
check.(~lbBloomEvents.select { |e| e[\kind]==\lead and: {e[\beat]<32} }.collect(_[\pitch])
    ==[72,75,82,79,77,75,72,75,82,86,84,82],"Accepted opening melody changed");
check.(~lbBloomEvents.select { |e| e[\kind]==\floor }.collect(_[\pitch])==[44],"Fixed Ab2 floor changed");
check.(~lbBloomEvents.every { |e| e[\pitch].isNil or: {e[\pitch]>=44} },"Pitch fell below the corridor floor");
check.(~lbBloomEvents.select { |e| e[\kind]==\lead and: {e[\beat]>=256 and: {e[\beat]<272}} }.collect(_[\pitch])
    ==[72,75,82,79,77,75],"Canopy must restore the accepted call and answer");
check.(~lbBloomEvents.any { |e| e[\kind]==\pad and: {e[\beat]>=224 and: {e[\beat]<256 and: {e[\pitch]==61}}} },
    "Clearing has no Db harmonic shade");
check.(~lbBloomEvents.any { |e| e[\kind]==\rootlet },"No second instrumental identity");
check.((~lbBloomMakeScore.(0,104).endTime-364.21666666667).abs<0.002,"Wrong full-song duration");
check.((~lbBloomMakeScore.(56,8).endTime-44.21666666667).abs<0.002,"Wrong preview duration");
check.(~lbBloomMakeScore.(0,8).score.count { |row|
    row[1][0]==\s_new and: {row[1][1]==\lbCorridorGlass}
}==36,"An opening-note reflection was dropped after the excerpt boundary");
try {~lbBloomMakeScore.(-1,8);Error("Invalid passage accepted").throw} { |error|
    check.(error.errorString.contains("Choose bars"),"Unexpected validation error");
};
"LATTICE_BLOOM_FULL_CHECKS_PASSED".postln;
0.exit;
)
