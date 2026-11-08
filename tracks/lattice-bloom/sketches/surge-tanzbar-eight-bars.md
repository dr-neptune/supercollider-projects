# Surge XT and Tanzbar audition — KOL-31

The user subsequently selected **Flawed Science**. Its in-context audition is
documented in `surge-flawed-science-eight-bars.md` (KOL-32). The recordings and
checks below retain their original capture-time attribution.

The user approved researching stronger established engines/sample sources,
then asked for an implemented audio preview. This is a separate eight-bar
listening sketch at 116 BPM; the main song remains at its published revision.

The question is whether these source sounds have the character to develop.
The previous grainy chord voice was rejected and is absent here. This pass
also omits the older quiet chord touches so the new synths and kit are exposed.

## Listening

- Mix: `../renders/lattice-bloom-surge-tanzbar-bars09-16.wav`
- Three leads: `../renders/lattice-bloom-surge-three-leads.wav`

The mix is source bars 9–16, with D5–A4–C5–F5–E5–D5–A4–C5 repeated four
times. Music starts at 0.1 seconds. It lasts 22.772 seconds including release
and matches the preceding wavetable preview's active-passage RMS. Final gain
is -4.017dB, peak -8.08dBFS, and final half-second peak below 3e-6.

The 24.614-second lead comparison plays the same two-bar hook three times:

1. **0.10s:** Inigo Kennedy — Digital Lead.
2. **6.24s:** Claes — Radon.
3. **12.38s:** Claes — Flawed Science.

Each active phrase has RMS 0.04; gain transitions happen in the quiet gaps.
The full final release is retained. Both files are stereo 48kHz float WAV.
Level matching supports comparison; listening decides musical fit.

## Actual instruments and assistant choices

The mix uses **Surge XT 1.3.4 VST3**, hosted by VSTPlugin 0.6.2 through the
project's `bin/sclang`. Digital Lead and Dark Bass are established Inigo
Kennedy patches. Oscillator/filter/modulation configuration and attacks are
retained. Amplitude releases are capped at 180ms for leads and 100ms for bass
to fit the groove; shorter original releases stay shorter. The source FXP,
prepared VST3 state hashes and exact edits are in the generated manifest.

Host gains are 0.55 for the mix lead, 0.24 for bass and 0.22 for the initial
comparison capture. MIDI note lengths/velocities derive from the preceding
Orca mapping; bass gates are 260/180ms. The native Orca trace provides every
musical onset. There is no running second musical clock or new chord layer.

The kit uses individual **Wave Alchemy MFB Tanzbar** hits: kick_10, snare_02,
snare_16, hihat_02, hihat_05 and rimshot_04. Eight files are prepared; clap_02
and tom_04 are available but not triggered. The original kick/bass anchors
and snare/hat/ghost trigger gates remain; the previous break fragments and
extra 142-slice pressure treatment are replaced. This preserves the audible
question of instrument quality rather than composing a busier arrangement.

## Reproducible sounds

Build the new package without changing the existing interpreter/plugins:

```sh
nix --extra-experimental-features 'nix-command flakes' \
  build 'path:.#lattice-bloom-sounds' --out-link result-lb-surge-sounds
```

`nix/lattice-bloom-sounds.nix` and `nix/make-lattice-bloom-sounds.py` wrap the
pinned factory/community patches into VST3 states and prepare the selected
WAVs from a hash-checked official archive. Copy the output's `samples/*.wav`
to `tracks/lattice-bloom/samples/tanzbar/` for the sketch. The credits file
there records source URLs and hashes. Retain the publisher's included license.
The bundled agreement was read: musical use is permitted; raw-pack
redistribution is prohibited. Required WAVs and publisher PDFs stay local and
ignored by Git. The fetch recipe and credits are reproducible source assets.

`surge-tanzbar-eight-bars.scd` is a bounded real-time capture entry point.
It requires `LB_SOUNDS` (absolute built package), `LB_TRACE` (native Orca TSV),
`LB_RAW_PATH` (new seven-channel WAV), and `LB_SERVER_PORT` (dedicated port).
Choose `LB_SURGE_MODE=mix` or `palette`. Start with `bin/sclang -u` on a
separate language port and a private PipeWire runtime. Do not reuse another
session's ports/runtime. The exact executed arguments/environment for each
capture are retained in the evidence directory's `mix/command.json` and
`palette/command.json`; its `capture-harness.py` owns the processes/runtime.

The raw capture channels are mix L/R, lead L/R, bass L/R and timing markers.
Recording starts after asynchronous plugin/program readiness. A sample pulse
marks playback start; the mix has additional quarter-amplitude bar markers.
The marker shares the output limiter's 20ms delay. Delivered files trim setup
silence from the actual recorded marker and retain 100ms musical lead-in.
Capture offsets, actual commands, raw hashes and trim/gain code are recorded
with the experiment evidence.

## Verification and limitations

Both captures compiled and completed with every plugin/program loaded. The
scores have 32 mix lead notes, 24 bass notes and 24 kick anchors, with the
fixed hook pitches checked. All OSC events were queued ahead of time using
absolute server timestamps. The eight actual mix bar markers differ from the
116 BPM reference by at most 5.25ms across the passage, below the private JACK
driver's 1024-frame period. This is a measured real-time result, not a claim
of sample-perfect timing against wall clock.

Natural completion, interruption during plugin loading, emergency stop, and
same-process reevaluation were exercised on owned private servers. Reload
started playback twice and cleaned up twice. Owned server ports were then
rebound successfully; private audio processes were stopped and runtime
directories removed. No other session was stopped. Final logs were inspected
without synthesis errors, late-packet reports or xruns. Outputs were checked
for duration, channels, finite/non-silent samples, headroom and clean endings.

The first internal capture accumulated drift from repeated AppClock waits.
It is preserved under `initial-relative-clock-capture/`; it is not delivered.
Absolute timestamp scheduling fixes that issue. A subsequent low-lead mix is
preserved under `clock-fixed-low-lead/`; the final source was recorded again
with the stronger lead gain. These trials retain their own source snapshots.

All exact controls, hashes, measurements, lifecycle evidence and temporary
evidence paths are in `../docs/surge-tanzbar-eight-bars.json`, with the trace
beside it. Base revision is `f6e52e3`; this is uncommitted listening work.
The main score/live receiver/Emacs launcher are unchanged. No full-song
integration or new interactive Emacs result is claimed. User listening
feedback establishes whether to retain these sounds.
