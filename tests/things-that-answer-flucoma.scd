// Class installation and score timing/parity contract, without a live server.
(
var root="TTA_PROJECT_ROOT".getenv,a,b,notes,original,latency=1024/48000,failures=0;
if(\FluidAudioTransport.asClass.isNil) {Error("FluCoMa class missing").throw};
~ttaMorphSetupOnly=true;
(root+/+"tracks/things-that-answer/sketches/flucoma-glass-to-street.scd").load;
a=~ttaMorphMakeScore.("baseline");b=~ttaMorphMakeScore.("morph");
notes={ |score| score.score.select { |row| row[1][0]==\s_new and: {
    [\swhElectronicNote,\ttaGlass,\ttaGlassStreet].includes(row[1][1])
} } };
original=notes.(a);
if(notes.(b).size!=28) {Error("Expected four seven-note statements").throw};
notes.(b).do { |row,i|
    var msg=row[1],prior=original[i][1];
    if(msg[msg.indexOf(\freq)+1]!=prior[prior.indexOf(\freq)+1]) {Error("Pitch changed").throw};
    if((row[0]+if(i>=14,latency,0)-original[i][0]).abs>0.000001) {Error("Latency compensation changed the attack time").throw};
    if(i>=14 and: {msg[1]!=\ttaGlassStreet}) {Error("Missing spectral morph").throw};
    if(i<14 and: {msg.asCompileString!=prior.asCompileString}) {Error("Changed lead-in").throw};
};
if(a.endTime!=b.endTime) {Error("Comparison durations differ").throw};
[44100,48000,96000].do { |rate|
    var score=~ttaMorphMakeScore.("morph",16,1000,true,nil,nil,rate);
    var transformed=score.score.select { |row| row[1][0]==\s_new and: {row[1][1]==\ttaGlassStreet} };
    if((transformed[0][0]+(1024/rate)-original[14][0]).abs>0.000001) {
        ["TTA_RATE_TEST_FAILED",rate].postln;failures=failures+1;
    };
};
if(FluidFilesPath("Nicol-LoopE-M.wav").isString.not) {Error("FluCoMa resources missing").throw};
if(failures>0) {1.exit} {"TTA_FLUCOMA_CONTRACT_PASSED".postln;0.exit};
)
