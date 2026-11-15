# The Day Doubles Back

The accepted three-minute song combines bright plucked harmony, fragmented
vowels, deep bass and evolving tape echoes. Its 108 BPM pulse passes through
6/4, paired 7/8 and 5/8, and an expanded 9/4 theme. The principal harmony is
D6/9, Gmaj9, Dmaj9/F-sharp, then A13sus4 resolving to A13.

The complete V14 arrangement and mix were accepted on November 14, 2026.
The title was proposed from the song's recurring tape fragments and accepted
by the user. Earlier working titles were Throat Current and Sunlit Splices.

[Listen to the accepted master](renders/2026-11-14-sunlit-form-v14-0o7k92yo/the-day-doubles-back.wav).
Generated renders stay local. The master is 180 seconds, stereo 48 kHz float,
with SHA-256 `73b7ca6a57a64ad61fc848538bc18d0c3d2cbdcccd18d60598dc9f2072964897`.

## Play

From the repository root, prepare the locally licensed drum samples once.
Their package is already pinned in the project runtime.

```sh
python3 tracks/the-day-doubles-back/parts/prepare-samples.py
./bin/sclang tracks/the-day-doubles-back/score.scd
```

In Emacs, open `score.scd` and use the project helper's **C-c r** to play and
**C-c C-s** to stop. The main entry loads `parts/the-day-doubles-back.scd`.
It owns its buffers, group and buses and supports reevaluation and emergency stop.

## Render

From the repository root, export the score and render it with the pinned server.
Set `THROAT_PREVIEW=1` on the language command for the accepted four-bar check.
The established environment variable names are retained by the renamed score.

```sh
(
  set -eu
  render_work=$(mktemp -d)
  mkdir -p tracks/the-day-doubles-back/renders
  THROAT_SCORE_OSC="$render_work/song.osc" QT_QPA_PLATFORM=offscreen \
    ./bin/sclang -D "$PWD/tracks/the-day-doubles-back/score.scd" \
    > "$render_work/language.log" 2>&1
  nix --extra-experimental-features 'nix-command flakes' develop --impure \
    --file nix/runtime.nix --argstr projectRoot "$PWD" devShell -c \
    scsynth -N "$render_work/song.osc" _ \
    "$PWD/tracks/the-day-doubles-back/renders/the-day-doubles-back-raw.wav" \
    48000 WAV float -i 0 -o 2 -D 0 \
    > "$render_work/render.log" 2>&1
)
```

The accepted listening master trims the server's final 64 silent frames to
exactly 180 seconds and applies +1.962980619 dB. Its measured 4× true peak is
-1.50 dBFS. The exported score retains the original master dynamics.

## Sources and history

- Six VSCO 2 Community Edition harp recordings are CC0. Credits, upstream
  license, hashes and measured tuning live in `samples/harp-v1/`.
- The REVERBERA vocal source is CC0. The original download, preparation and
  hashes are documented in `first-pass.json`.
- Four Wave Alchemy Tanzbar recordings supply percussion. The raw recordings
  and license PDF remain local and are restored by the preparation command.
  `samples/tanzbar/credits.json` records the pinned archive and sample hashes.
- Glass and VCSL soft-mallet samples supported the V12 alternative. Their CC0
  credits and recordings are retained beside that sketch's sources. VCSL has
  a pinned `the-day-doubles-back-vibraphone` Nix package.

Historical sketches, plans and frozen render evidence retain their original
source bytes and hashes. `docs/path-migrations.json` at the repository root
maps their old paths to current locations. Current direction and sourced user
decisions are in this track's `docs/studio-state.json` and decision journal.
Musical history is also recorded in [KOL-48](https://linear.app/kolmogorov/issue/KOL-48/track-the-day-doubles-back).
