// Same Way Home | album version | Short Return | 102 bars at 156 BPM
(
var file = thisProcess.nowExecutingPath ?? { \Document.asClass.tryPerform(\current).tryPerform(\path) };
var directory = if(file.isNil) { "tracks/same-way-home".absolutePath } { file.absolutePath.dirname };
(directory +/+ "sketches/short-return/score.scd").load;
)
