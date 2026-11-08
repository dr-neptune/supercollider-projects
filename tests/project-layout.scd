// Compile every score and shared voice without starting an audio server.
(
var root = thisProcess.nowExecutingPath.dirname.dirname;
var count = 0, failures = 0, visit;
visit = { |directory|
    var path = PathName(directory);
    path.files.do { |file|
        if(file.extension == "scd") {
            count = count + 1;
            if(thisProcess.interpreter.compile(File.readAllString(file.fullPath)).isNil) {
                failures = failures + 1;
                ("COMPILE FAILED: " ++ file.fullPath).postln;
            };
        };
    };
    path.folders.do { |folder| visit.(folder.fullPath) };
};
["tracks", "instruments", "studies"].do { |directory| visit.(root +/+ directory) };
("Score compilation: " ++ count ++ ", failures: " ++ failures).postln;
if(failures == 0, { 0.exit }, { 1.exit });
)
