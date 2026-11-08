# Flawed Science in context — KOL-32

The user selected **Flawed Science** from KOL-31's three-lead comparison.
This audition places that Surge XT preset in the same eight source bars,
9–16 at 116 BPM, with the existing Dark Bass and Tanzbar kit.

Listen from the first downbeat for how the selected lead carries the fixed
hook against the drums. The question is whether this is the right foreground
voice for the groove. This is a short listening alternative, not full-song
integration or acceptance of the final mix.

Preview: `../renders/lattice-bloom-surge-flawed-science-bars09-16.wav`.
The file is stereo 48kHz float WAV, 22.772 seconds including release, with
100ms lead-in. Peak is -8.41dBFS and final half-second peak is below 3e-8.
Playback RMS matches the preceding Digital Lead mix over the same eight bars.

`surge-flawed-science-eight-bars.scd` selects the already Nix-prepared
Flawed Science program and loads the shared capture entry point. No preset
oscillator/filter/envelope/FX settings change in this pass. The shared entry
now accepts `LB_SURGE_LEAD_PRESET` and `LB_SURGE_LEAD_GAIN`; its default remains
Digital Lead, preserving the earlier option. Re-evaluation retains the chosen
environment settings.

The assistant compensated for the preset's higher source level using the
measured KOL-31 palette ratio: `0.55 * 1.8347132339094339 / 3.4355357933400494`,
giving host gain **0.29372195178590843**. Final whole-mix gain is **-4.035dB**.
This controls the level comparison without changing the chosen patch's tone.

Actual event audit matches KOL-31 exactly: every musical command timestamp,
kind and argument is identical, including 32 hook notes, 24 bass notes,
24 kick anchors and 122 total individual drum hits. The native Orca trace is
reused byte for byte. Bass and sample programs, gates and controls are fixed.

The actual pinned Surge XT 1.3.4 / VSTPlugin 0.6.2 performance was recorded
through `bin/sclang`, on a dedicated server and private audio runtime. Both
programs were ready before recording. The seven-channel capture contains the
mix, stems and timing markers; setup silence is trimmed from the actual
recorded marker. Eight bar-marker offsets are within 4.88ms of the 116 BPM
reference across the passage, below the 1024-frame JACK period.

Verified natural completion, fresh compiler/server logs, unchanged event
audit, preset/sample hashes, duration, stereo format, finite/non-silent audio,
headroom and release. The owned server port was rebound and the private audio
runtime removed after recording. The earlier loading/emergency/reload checks
remain attributed to KOL-31's source snapshot; no new routing or lifecycle
change is made here.

An initial preset-name validation used identity comparison on an environment
string and rejected the choice before boot. It was corrected to value-based
`includesEqual`; failed source/logs are preserved separately. The delivered
capture was rerun successfully after this correction.

Use the same environment/capture procedure documented beside
`surge-tanzbar-eight-bars.scd`, pointing the launcher at this wrapper. Exact
commands, raw capture, source snapshots and trim/verification code are retained
under the evidence directory listed in `../docs/surge-flawed-science-eight-bars.json`.
That metadata records all source/audio/preset hashes and capture offsets; the
trace is beside it. Work is uncommitted and preserves previous previews.
