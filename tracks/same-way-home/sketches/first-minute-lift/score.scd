// Same Way Home — an opening call and its answer, over the Glimpse Grains cut.
// Evaluate the saved file to play all 110 bars. SWE_START_BAR and SWE_BARS
// select a passage. SWE_SCORE_OSC writes the same performance for offline rendering.
(
var directory = thisProcess.nowExecutingPath.dirname;
var melody = (directory +/+ "melody.scd").load;
var drums = (directory +/+ "drums.scd").load;
var previousFinish = ~swhEditFinishScore;
if(melody.isNil or: { drums.isNil }) { Error("Opening arrangement could not be loaded").throw };
{
    ~swhEditFinishScore = { |score, start, bars, bus, group, allocate|
        previousFinish.tryPerform(\value, score, start, bars, bus, group, allocate);
        melody.(score, start, bars, bus, group, allocate);
        drums.(score, start, bars, bus, group, allocate)
    };
    (directory.dirname +/+ "glimpse-grains/score.scd").load
}.protect { ~swhEditFinishScore = previousFinish };
)
