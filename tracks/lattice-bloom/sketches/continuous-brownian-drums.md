# Continuous pulse with Brownian kick texture — KOL-38

The user liked KOL-37's expansive sound, requested a continuous driving
bass drum with [GAS's Pop](https://kompakt.fm/releases/pop) as reference,
then asked for Brownian motion to drive kick noise or pulse width.
This listening alternative keeps the 96 BPM chord/bass passage and the
existing distorted stereo room. It is an original composition using the
requested qualities, without reference-recording samples.

## Listen

- `../renders/lattice-bloom-continuous-brownian-96bpm-bars09-16.wav`
- `../renders/lattice-bloom-continuous-brownian-96bpm-drums-only.wav`

Both are 29.345-second, stereo 48 kHz float WAVs: eight bars plus a return
downbeat, with 100 ms lead-in and the full release. Kick starts at 0.1 s
and repeats every 625 ms. The return chord is at 20.1 s. Noise becomes
more prominent around 10.7–15.1 s; pulse width also drifts during the pass.
Both previews share one gain; the mix's active eight-bar RMS matches
KOL-37. Peaks: mix -10.13 dBFS, drums -13.13 dBFS.

Listening question: does the steady pulse provide continuity while the
changing kick texture keeps it alive?

## Musical choices

The assistant's implementation supplies **33 uninterrupted quarter-note
kicks**, including the return. Every sampled kick uses KOL-37's strong
downbeat body: same sample, attack, gain, rate, gate, pan, filter, drive
and room send. Timing, pitch and body level remain fixed. Quiet offbeat
open-hat shimmers and softer snare/clap room accents support the pulse;
the displaced tom/rim/snare fills are removed. There are 65 total sample
triggers. This balance is a proposal for the user's listening judgment.

The kick adds a restrained filtered pulse and noise layer. The pulse is
54 Hz, filtered between 125 and 1100 Hz, with a 170 ms decay. Its duty
cycle changes. White noise passes through an 1800 Hz bandpass, decaying
over 110 ms, with a changing gain. The existing sampled attack/body and
the room algorithm remain intact. Every chord/bass note, onset, velocity
and note-off matches the KOL-37/KOL-34 control; Surge presets, host gains
and musical tempo are unchanged.

## Stochastic process

This is a **discrete approximation to Brownian motion**: two independent
zero-mean Gaussian random walks, advanced once per beat. They reflect at
the boundaries instead of being clipped or accumulating without limit.

- Walk seed: **271828**, in its own SuperCollider Routine.
- Initial states: noise **-0.30**, width **0.0**.
- Step standard deviations: noise **0.26**, width **0.20**.
- State bounds: **[-1, 1]**, reflected with `fold`.
- Noise-gain mapping: **0.012–0.075**.
- Pulse-width mapping: **0.16–0.48**.
- Actual pass: noise **0.01448–0.07125**, width **0.31213–0.47467**.
- Per-hit white-noise seeds: **64001–64033**.

Independent re-evaluations produced the exact same 33 states. The pulse
layer changes colour, while regular kick spacing gives the continuous
motion the user requested. This does not randomize the rhythmic grid.

## Reproduction and evidence

From the repository root, choose a fresh evidence directory:

```bash
python3 tracks/lattice-bloom/sketches/open-room-capture.py \
  tracks/lattice-bloom/renders/brownian-check-new mix \
  tracks/lattice-bloom/sketches/continuous-brownian-drums.scd
```

The capture helper now accepts an optional sketch argument; its previous
default still reproduces KOL-37. The shared VST score accepts a plan's
optional kick SynthDef and three per-kick texture controls. Existing drum
plans keep their previous message path. No lifecycle or routing redesign.

Final evidence: `../renders/.kol38-continuous-brownian/`. Exact settings,
33 states, commands, event lists, source/program/sample/audio hashes,
measurements and checks: `../docs/continuous-brownian-drums.json`.

The actual bounded Surge performance was captured after both programs
initialized, using the project launcher, a dedicated server, private
PipeWire runtime, and separate VST/XDG temporary state. Checked all 33
kick onsets and their actual low-frequency bodies, exact chord/bass event
equality, bounded texture controls and eight recorded bar markers (maximum
16 ms offset, within one 1024-frame audio driver period). Marker-based
exports compensate for the drum stem's 20 ms master-limiter offset.
Both files are finite, non-silent, level-matched and have clean endings.

Fresh natural completion, loading interruption, emergency stop during
playback and same-process reload passed; owned ports/runtime released.
The walk reproduced in every check. KOL-37's earlier desktop Emacs result
belongs to that revision; no new Emacs/keybinding result is claimed here.

Another project session advanced shared runtime packaging during capture.
The pre-change flake, source snapshots and actual compile log are retained;
score and sound sources stayed unchanged. No launcher or packaging edits
belong to this experiment. Work is uncommitted, with earlier previews and
the main song/live receiver preserved. Musical fit awaits user feedback.
