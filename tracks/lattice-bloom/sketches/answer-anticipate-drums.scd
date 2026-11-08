// KOL-41: actual native Orca phrase-memory output drives the drum dialogue.
(
var directory=thisProcess.nowExecutingPath.dirname;
var temporary="LB_VST_TMP_DIR".getenv;
if(temporary.notNil) {PathName.tmp=temporary};
"LB_TRACE".setenv(directory +/+ "../docs/answer-anticipate-eight-bars-trace.tsv");
"LB_SURGE_DRUM_PLAN".setenv(directory +/+ "answer-anticipate-drum-plan.scd");
(directory +/+ "slow-chord-flawed-science.scd").load;
)
