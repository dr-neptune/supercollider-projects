// KOL-38: steady pulse, stochastic texture. Same KOL-34 chord/bass control.
(
var directory=thisProcess.nowExecutingPath.dirname;
var temporary="LB_VST_TMP_DIR".getenv;
if(temporary.notNil) {PathName.tmp=temporary};
"LB_SURGE_DRUM_PLAN".setenv(directory +/+ "continuous-brownian-drum-plan.scd");
(directory +/+ "slow-chord-flawed-science.scd").load;
)
