# Lattice Bloom — ecology support sources, v1

Prepared November 8, 2026 for the accepted warm corridor / glass-to-vowel
foreground and the newly requested approximately six-minute, 72 BPM ecological
song. These are two supporting candidates. The foreground is preserved; source
preparation does not establish musical acceptance.

## Warm bowed body

The [official String Cyborgs page](https://shop.karoryfer.com/pages/free-string-cyborgs)
identifies Ironface as the quieter, warmer double-bass member. The
[upstream license](https://github.com/sfzinstruments/karoryfer.string-cyborgs/blob/f2238b3e36ae64c6383356221dc89c9c476c7b11/LICENSE)
is CC0. One original oscillator WAV was downloaded at commit
`f2238b3e36ae64c6383356221dc89c9c476c7b11`; no new engine is required.

Prepared file: `../samples/ecology-v1/ironface-c3-body-loop.wav` — mono 48 kHz
float, **4.285708 seconds**, whole-buffer loop **0–205714 frames exclusive**.
Measured fundamental **130.80823 Hz / C3 / MIDI 48**, RMS **0.12**, peak
**0.34985 / −9.12 dBFS**. Play at `targetHz / 130.80823`, including the normal
buffer sample-rate scale. The upstream SFZ maps this file to MIDI 60; use the
measured root for direct playback.

Periodic resampling, 38–2800 Hz filtering, mean removal and gain retain the
authored loop. Its endpoints are deliberately above zero; supply a note envelope.
Try support amp .025–.06, attack .3–.9 seconds and release 2–4 seconds. A short
envelope can suggest a pluck, but this is bowed oscillator material, not a recorded
plucked instrument. It is one sampled register; prefer roughly MIDI 43–67.

## Small water punctuation

The existing [Nox_Sound Footsteps_Walk source](https://freesound.org/people/Nox_Sound/sounds/490951/)
contains shallow-water steps among its five surface groups. Its actual source page
was rechecked and links [CC0](https://creativecommons.org/publicdomain/zero/1.0/).
The retained public HQ MP3 preview was copied from Things That Answer; it is not
the original uploaded WAV.

Prepared file: `../samples/ecology-v1/water-step-soft.wav` — mono 48 kHz float,
**1.08 seconds**, unpitched one-shot, peak **0.45 / −6.94 dBFS**, full-file RMS
**0.01573**. Crop **11.38–12.46 seconds** selects the first attack of the third
five-step group. Filtering removes lows/highs, and 8/80 ms edge fades leave exact
zero endpoints. Main attack begins about **.120 seconds** into the file. Try a
sparse support at amp .03–.08. This is splash punctuation, not a continuous creek
or leaf bed. Its material classification follows source ordering and measured
attack groups; a human source audition is still needed.

## Evidence and limits

Exact source URLs, license evidence, processing, measured pitch windows, source
and derivative SHA-256 values and playback suggestions are in
`../samples/ecology-v1/credits.json`. The retained legal code and original source
bytes make both derivatives redistributable under CC0. Credits are retained
voluntarily. No paid or account-gated download was used.

`../samples/ecology-v1/prepare.py` was run successfully with the project Python
environment and existing ffmpeg. It reconstructs both derivatives and checks
source identities, finite/non-silent samples, headroom and water endpoints.
The loop boundary step is .00212, below the interior 99th-percentile step .01166.
These checks concern source files; the integrator must render and evaluate the
in-context mix. No source-only human audition, plugin host, live lifecycle or
full-song verification is claimed here.

Leaves and a continuous-waterfall alternative were researched but not acquired:
their official pages verified CC0, while container download requests returned
403. They are listed as unintegrated in the credits. Successful network downloads
total approximately 409 KB; all retained preparation artifacts remain below
10 MB. No score, runtime, Git or Linear mutation was made by this sourcing task.
