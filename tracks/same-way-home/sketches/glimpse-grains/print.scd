// Print the original swung-open pickup, before the arrangement's shared delay.
// From the project shell run:
// GRAIN_PRINT_WORK=$(mktemp -d) QT_QPA_PLATFORM=offscreen bin/sclang -D tracks/same-way-home/sketches/glimpse-grains/print.scd
(
var directory = thisProcess.nowExecutingPath.dirname, work = "GRAIN_PRINT_WORK".getenv;
var output = "GRAIN_PRINT_WAV".getenv ? (directory.dirname.dirname +/+ "samples/grains/opening-c6.wav");
var print, options = ServerOptions.new, rate = 48000, offset = 0.12, frames = 268800;
if(work.isNil) { Error("Set GRAIN_PRINT_WORK to a fresh temporary directory").throw };
Score.program = "GRAIN_PRINT_SERVER".getenv ? Score.program;
(directory.dirname +/+ "suspended-strings/voices.scd").load;
options.numOutputBusChannels = 2; options.numInputBusChannels = 0; options.loadDefs = false;
// These are the note controls from the accepted early-light score at edit beat 20.
// Capture only the stereo pickup. Its separate granular-delay send has no reader here.
print = Score([
    [0, [\d_recv, ~swhReflectionVoice.asBytes]],
    [offset, [\s_new, \swhReflectionVoice, 1200, 0, 1,
        \out, 0, \grainBus, 30, \freq, 84.midicps, \amp, 0.0465,
        \pan, 0.015, \color, 0.63, \decay, 3.15, \send, 0.78]],
    [offset + (frames / rate) + 0.1, [0]]
]);
print.recordNRT(work +/+ "pickup.osc", work +/+ "pickup.wav", sampleRate: rate,
    headerFormat: "WAV", sampleFormat: "float", options: options, action: { |code|
        try {
            var source, stereo, mono, peak, destination, first;
            if(code != 0) { Error("Pickup render failed").throw };
            source = SoundFile.openRead(work +/+ "pickup.wav");
            stereo = FloatArray.newClear(source.numFrames * 2);
            source.readData(stereo); source.close;
            first = stereo.detectIndex { |sample| sample.abs > 1e-12 };
            if(first.isNil) { Error("Silent pickup").throw };
            // Retain a single leading frame and all five seconds of the pedal release.
            first = (first.div(2) - 1).max(0) * 2;
            mono = FloatArray.fill(frames, { |i| (stereo[first + (2*i)] + stereo[first + (2*i) + 1]) * 0.5 });
            peak = mono.abs.maxItem;
            destination = SoundFile.openWrite(output, "WAV", "int24", 1, rate);
            if(destination.isNil) { Error("Cannot write sampler source").throw };
            { destination.writeData((mono * ((-3).dbamp / peak)).as(FloatArray)) }.protect { destination.close };
            ["GRAIN_PICKUP_PRINTED", output, frames, peak, first.div(2)].postln;
            0.exit
        } { |error| error.reportError; 1.exit }
    });
)
