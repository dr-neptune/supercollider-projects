// Load the shared Bass Replies arrangement with the chosen bass performance.
(
var parts = thisProcess.nowExecutingPath.dirname;
{ |bassFile|
    var bass = (parts +/+ bassFile).load;
    var backing = (parts +/+ "held-chorus-backing.scd").load.value(true, bass);
    var lead = (parts +/+ "crossed-hooks-mid-lead.scd").load;
    var harmony = (parts +/+ "crossed-hooks-harmony.scd").load;

    (backing ++ lead ++ harmony).sort { |a, b| a[0] < b[0] }
}
)
