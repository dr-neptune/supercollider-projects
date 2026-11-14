# Glass to street with FluCoMa

The user approved adding FluCoMa and hearing a short comparison of the existing
glass phrase becoming street sound. This pass uses the same glass, bus, keys,
footsteps, latch and paper sources as the first draft; the original sketch and
its previews remain available.

## Listen

- `renders/things-that-answer-glass-street-before-v1.wav`
- `renders/things-that-answer-glass-street-after-v1.wav`

Both are **12.794 seconds**, covering bars 5–8 of the current eight-bar sketch,
with a half-beat lead-in and the full release. The first complete phrase enters
at about **0.52 seconds**; its repeat at about **4.66 seconds** carries a stronger
transformation. Both files use the same crop, stereo 48 kHz floating-point WAV
format and matched overall RMS levels. The after file receives 1.5571962 gain
for the comparison. Peaks are -12.86 dBFS before and -9.55 dBFS after; each has a
silent final half-second.

The listening question is whether the transformation retains enough of the
glass's identity as its body takes on the street texture. The ramp, protected
impact, dry anchor and street balance are assistant choices for this audition.

## What changed

`FluidAudioTransport` transports spectral energy between the pitched glass
signal and the existing bus recording. Interpolation rises from 0.05 to 0.88
over the last two statements. The first 25 ms of each impact stays dry, followed
by a 45 ms handover into the processed body. A 30% dry glass anchor remains in
that body. The street input follows each note's envelope so it cannot spill
into unrelated word spaces.

The processor uses a 1024-sample window, 64-sample hop and 2048-point FFT, with
a 2048-point allocation limit. Its reported 1024-sample latency is compensated
by scheduling transformed nodes early and delaying their dry branch. The
offline default is 48 kHz; live timing uses the actual server sample rate.
Score contracts cover 44.1, 48 and 96 kHz. The source note events retain their
pitch and word spacing; transformed spectral peaks intentionally move, so the
new texture is not claimed to preserve every original partial's tuning.

The intact sentence remains **Dore milasi domi — I love you**. No new translation
is assigned to the morph's noisy or shifted material.

## Runtime and playback

FluCoMa **1.0.10** is pinned by release URL and SHA-256 in `nix/flucoma.nix`.
The project flake adds its server plugins and language extensions. The official
Linux x64 release is used on this machine; other existing platform runtimes
continue evaluating without these x64 binaries. A separate ARM source build
would be needed for the FluCoMa sketch there.

The package also fixes bundled example-audio lookup for the Nix include path.
It installs upstream classes, help, resources, examples, source credits and
licenses. No global user-extension directory is modified.

Open `sketches/flucoma-glass-to-street.scd` and use the existing Emacs helper's
`C-c r` to start the new project interpreter and play. `C-c C-s` stops it.
The sketch shares the track's owned stop hook, buses and buffer lifecycle.
For offline export use `TTA_MORPH_SCORE_OSC`, with
`TTA_MORPH_MODE=baseline` or `morph`, through the checkout's `bin/sclang`.
The shared `nix/runtime.nix` filtered source supplies the pinned renderer.

## Evidence

`flucoma-glass-street-v1.json` records exact settings, crop frame, level matching,
source and audio hashes. The `flucoma-v1-*.log` files preserve successful class
compilation, bundled sample lookup, score contract, actual native offline
processing, owned-server lifecycle and Emacs desktop playback. The desktop
server reported version `1.0.10+sha.c1ca9ec.core.sha.f1551f70` and connected both
outputs to the system playback ports.

The lifecycle check exercises interrupted loading, replay, natural completion,
explicit stop and emergency stop with no remaining owned synths, buses or
buffers. Four existing filtered-runtime regression tests passed, and the ARM
base runtime still evaluates. A read-only review identified the live sample-rate
timing edge; its new regression check failed at 44.1/96 kHz before the fix and
passed after rate-aware scheduling. The verified 48 kHz audio samples remained
byte-identical after that fix; the WAV creation timestamps differ.

The user approved this transformation: “yes, that sounds great!” It is the sound
reference for the expanded [structural proposal](structure-proposal-v2.md).
The full song has not been arranged from it yet.

## References

- [FluCoMa 1.0.10 release](https://github.com/flucoma/flucoma-sc/releases/tag/1.0.10)
- [AudioTransport explanation](https://learn.flucoma.org/reference/audiotransport/)
- [SuperCollider class signature](https://github.com/flucoma/flucoma-sc/blob/1.0.10/release-packaging/Classes/FluidAudioTransport.sc)
- [AudioTransport channels and latency](https://github.com/flucoma/flucoma-core/blob/1.0.10/include/flucoma/clients/rt/AudioTransportClient.hpp)
- [Original recording credits](../samples/credits.md)
