// KOL-32. User-selected Flawed Science in the unchanged eight-bar groove.
// Use the same capture environment as surge-tanzbar-eight-bars.scd.
(
var directory=thisProcess.nowExecutingPath.dirname;
"LB_SURGE_MODE".setenv("mix");
"LB_SURGE_LEAD_PRESET".setenv("flawed-science");
// Match the lead's starting balance using KOL-31's measured palette RMS:
// 0.55 * (1.8347132339094339 / 3.4355357933400494).
"LB_SURGE_LEAD_GAIN".setenv("0.29372195178590843");
(directory +/+ "surge-tanzbar-eight-bars.scd").load;
)
