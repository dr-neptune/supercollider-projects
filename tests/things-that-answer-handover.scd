// Score contract, without booting a server. Run via the checkout launcher.
(
var root="TTA_PROJECT_ROOT".getenv,score,notes,objects,expected,mixNotes,soloNotes;
~ttaSetupOnly=true;
(root+/+"tracks/things-that-answer/parts/handover-score-v1.scd").load;
score=~ttaMakeScore.("mix");
notes=score.score.select { |e| e[1][0]==\s_new and: {
    [\swhElectronicNote,\ttaGlass].includes(e[1][1])
} };
expected=[60,62,64,69,71,60,64];
if(notes.size!=28) {Error("Expected four intact seven-note sentences").throw};
notes.do { |e,i|
    var msg=e[1],freq=msg[msg.indexOf(\freq)+1];
    var at=0.35+(((i.div(7)*8)+[0,1,2.5,3.5,4.5,6,7].wrapAt(i))*(60/116));
    if((freq.cpsmidi-expected.wrapAt(i)).abs>0.001) {Error("Phrase pitch changed").throw};
    if((e[0]-at).abs>0.00001) {Error("Word/phrase timing changed").throw};
    if(e[1][1]!=if(i<7,\swhElectronicNote,\ttaGlass)) {Error("Handover placement changed").throw};
};
mixNotes=notes.collect { |e| [e[0],e[1].copyRange(0,1),e[1].copyRange(5,e[1].size-1)] };
score=~ttaMakeScore.("solo");
soloNotes=score.score.select { |e| e[1][0]==\s_new and: {
    [\swhElectronicNote,\ttaGlass].includes(e[1][1])
} }.collect { |e| [e[0],e[1].copyRange(0,1),e[1].copyRange(5,e[1].size-1)] };
if(mixNotes.asCompileString!=soloNotes.asCompileString) {Error("Solo changed the foreground").throw};
objects=score.score.select { |e| e[1][0]==\s_new and: {e[1][1]==\ttaObject} };
if(objects.notEmpty) {Error("Solo contains scene sounds").throw};
if((score.endTime-(0.35+(32*(60/116))+4)).abs>0.00001) {Error("Incorrect render length").throw};
"TTA_SCORE_CONTRACT_PASSED".postln;
0.exit;
)
