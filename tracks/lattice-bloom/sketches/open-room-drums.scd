// KOL-37 listening experiment. The chord/bass score is the KOL-34 control.
(
var directory=thisProcess.nowExecutingPath.dirname;
var temporary="LB_VST_TMP_DIR".getenv;
// VSTPlugin uses per-interpreter IDs in temporary filenames. Give concurrent
// listening processes separate directories instead of sharing /tmp/vst_1009.
if(temporary.notNil) {PathName.tmp=temporary};
"LB_SURGE_DRUM_PLAN".setenv(directory +/+ "open-room-drum-plan.scd");
(directory +/+ "slow-chord-flawed-science.scd").load;
)
