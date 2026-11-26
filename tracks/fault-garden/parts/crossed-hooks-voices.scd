// Assemble the shared chord bed, the octave-spanning lead and the cross-meter notes.
(
var parts = thisProcess.nowExecutingPath.dirname;
var backing = (parts +/+ "held-chorus-backing.scd").load.value(true);
var lead = (parts +/+ "crossed-hooks-lead.scd").load;
var harmony = (parts +/+ "crossed-hooks-harmony.scd").load;

(backing ++ lead ++ harmony).sort { |a, b| a[0] < b[0] }
)
