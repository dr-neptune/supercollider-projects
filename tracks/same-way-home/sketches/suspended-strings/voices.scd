(
~swhReflectionVoice = SynthDef(\swhReflectionVoice, {
    |out = 0, grainBus = 32, freq = 440, amp = 0.05, pan = 0, decay = 1.1, color = 0.45, send = 0.30|
    var pitch = freq.clip(110, 1800), shade = color.clip(0, 1), length = decay.clip(0.3, 5);
    var held = length.linlin(0.68, 2.5, 0, 1).clip(0, 1);
    var pedalHold = length.linlin(2.85, 4.4, 0, 1).clip(0, 1);
    var drift = EnvGen.kr(Env([0, 0, 1], [0.18, 0.6])) * SinOsc.kr(4.35) * held * 0.004;
    var tuning = pitch * (1 + drift);
    // Release the string under a closed pedal. The pickup hears its motion
    // when the pedal opens, with the pick already clear of the string.
    var touch = (1.15 / pitch).clip(0.001, 0.008);
    var excitation = EnvGen.ar(Env([0, 1, 0], [touch * 0.47, touch * 0.53], [1, -1]));
    var wire = DWGPluckedStiff.ar(tuning, 0.68, 1, 0.27, 0.42 / length, 32, excitation, 0.12, 1.5);
    var neck = (wire + DelayC.ar(wire, 0.006, 0.21 / pitch)) * 0.50;
    var pedal = EnvGen.ar(Env([0, 1, 0.60 + (pedalHold * 0.20), 0.24 + (pedalHold * 0.29), 0],
        [0.025 + (0.09 * held), length * 0.23, length * (0.53 + (0.18 * pedalHold)), length * 0.88],
        [1.4, -2.0, -1.3, -2.8]), doneAction: 2);
    // With the amp near feedback, the stopped string first sings at its
    // fundamental, then catches the octave. The long high note has time to open.
    var feedbackEnv = EnvGen.kr(Env([0, 0, 1, 0.67 + (pedalHold * 0.17), 0], [0.075, 0.35, length * (0.45 + (pedalHold * 0.50)), length * 0.91], [0, 1, -1, -2]));
    var catch = EnvGen.kr(Env([0, 0, 1], [0.32, 0.85], [0, 1.3]));
    var singing = (SinOsc.ar(tuning) * (0.36 - (0.12 * catch)))
        + (SinOsc.ar(tuning * 2.0005) * (0.04 + (0.18 * catch)));
    var driven = ((neck * 1.24) + (singing * feedbackEnv * held)).tanh;
    var cab = LPF.ar(HPF.ar(LeakDC.ar(driven), 115), 2300 + (shade * 1550));
    var pickup = cab * pedal * amp * 0.71;
    var swellingSend = EnvGen.kr(Env([0.30, 0.30, 1], [0.075, 0.34]));
    Out.ar(out, Pan2.ar(pickup, pan.clip(-1, 1)));
    Out.ar(grainBus, pickup * send.clip(0, 1) * (0.24 + (held * 1.0)) * swellingSend);
});

~swhReflectionDelay = SynthDef(\swhReflectionDelay, { |in = 32, out = 0, beatSec = 0.384615, level = 0.58|
    var beat = beatSec.clip(0.18, 0.85);
    var history = LocalBuf(SampleRate.ir * 3, 1).clear;
    var frames = BufFrames.kr(history), head = Phasor.ar(0, 1, 0, frames);
    var input = HPF.ar(In.ar(in, 1), 175);
    var layers, image, diffuse;
    BufWr.ar(input, history, head, loop: 1);
    // Read through the sustained middles of the notes. Two near-unison
    // tracks and a faint octave have independent tape travel and azimuth.
    layers = [
        [0.94, 0.22, 0.76, 0.997, -0.65, 0.83],
        [1.57, 0.27, 0.95, 1.004, 0.66, 0.75],
        [1.87, 0.34, 0.87, 1.997, 0.13, 0.34]
    ].collect { |row, i|
        var trigger = Impulse.ar((beat * row[1]).reciprocal, i * 0.29);
        var wow = SinOsc.kr([0.62, 0.79, 0.51][i], i * 1.37);
        var flutter = SinOsc.kr([5.1, 6.7, 4.9][i], i * 0.79);
        var delay = (beat * row[0]) + (wow * 0.013) + (flutter * 0.0006);
        var pos = ((head - (SampleRate.ir * delay)) / frames).wrap(0, 1);
        GrainBuf.ar(2, trigger, row[2] * beat, history,
            row[3] * (1 + (wow * 0.0018)), pos, 4, row[4], -1, 12) * row[5]
    };
    image = HPF.ar(LPF.ar(Mix(layers), 4000), 270);
    diffuse = AllpassC.ar(image.reverse, 0.08, [0.037, 0.055], 0.48);
    Out.ar(out, (image + (diffuse * 0.48)) * level * 1.13);
});
)
