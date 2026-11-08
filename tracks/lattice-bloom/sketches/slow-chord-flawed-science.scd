// KOL-34: 96 BPM, 32 four-note hook chords plus the next downbeat's return.
(
var directory=thisProcess.nowExecutingPath.dirname;
"LB_SURGE_MODE".setenv("mix");
"LB_SURGE_BPM".setenv("96");
"LB_SURGE_LEAD_PRESET".setenv("flawed-science-poly");
"LB_SURGE_LEAD_GAIN".setenv("0.18");
"LB_SURGE_HARMONY".setenv(directory +/+ "slow-chord-harmony.scd");
(directory +/+ "surge-tanzbar-eight-bars.scd").load;
)
