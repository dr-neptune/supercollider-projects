# Stairwell snare print

The final hook plays slices of one wet-only stereo WAV. The excitation is the hard snare at 1.859–1.987 seconds in the project's 160 BPM fit of deadrobotmusic's *Crunchy Drum Break 1 [164bpm]*. The artist released the source under CC0 1.0, permitting reuse, modification and redistribution. The room response is synthesized in the generator. [Original sound](https://freesound.org/people/deadrobotmusic/sounds/629051/) · [CC0 dedication](https://creativecommons.org/publicdomain/zero/1.0/) · [Fitted WAV provenance](../../../lattice-bloom/samples/breaks/credits.json)

The print uses a 190 Hz high-pass on the snare, reflected paths in a 3.2 × 7.8 × 15 m shaft, and a 20 cm stereo microphone pair. Additional landing echoes arrive 68 and 141 ms after the early reflections. A seeded diffuse field (65080) has low, middle and high decay times of 1.62, 1.30 and 0.69 seconds. The direct path is omitted. The 1.65-second, stereo 48 kHz float print peaks at 0.70. Its mono fold-down retains the attacks, measuring 1.26 dB below stereo RMS.

Rebuild from the repository root with the project's listening-pass Python environment (NumPy 2.5.4 and SciPy 1.18.1 for the checked print).

```sh
./result-lb-python/bin/python tracks/fault-garden/samples/stairwell/print-snare.py
```

| Asset | SHA-256 |
| --- | --- |
| Fitted source WAV | `07e0975609782e7b1063a3391ed9c714549df3fe74f3433ae9d81cef4b960783` |
| snare-stairwell.wav | `56e9f8541b11d40144327b131f2db7049b585a71431b3f1df1ac571dea888699` |

The [final-hook edits](../../parts/full-song-stairwell.scd) start on bar 65 beat 2. Opening throws use the first reflections. Later slices enter farther into the print, with alternating forward and reverse cuts. The room closes 117 ms before bar 80 beat 3 at 170 BPM.
