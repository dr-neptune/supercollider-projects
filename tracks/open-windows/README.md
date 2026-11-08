# Open Windows

Track 2: liquid jungle / DnB at **160 BPM**, with a D-major home, an A-major bridge and a six-minute arc. The approved version brings the recurring Reese bass answers forward while keeping the melody spacious. It combines restless sampled breaks, extended synth chords, a moving inner voice, motif development and written ensemble cuts.

## Play

From the repository root:

```sh
./bin/sclang tracks/open-windows/score.scd
```

In Emacs, open the saved `score.scd` and use the project helper's **C-c r** to restart/play and **C-c C-s** to stop. Reevaluation restarts the piece.

## Render

The score exports an offline performance with `OW_SCORE_OSC`. `OW_START_BAR` is 1-based; `OW_BAR_COUNT` chooses the passage. Defaults cover all 232 bars. For an eight-bar theme preview, set them to 25 and 8.

```sh
mkdir -p tracks/open-windows/renders
OW_SCORE_OSC=/tmp/open-windows.osc QT_QPA_PLATFORM=offscreen \
  ./bin/sclang -D tracks/open-windows/score.scd
nix --extra-experimental-features 'nix-command flakes' develop path:. -c \
  scsynth -N /tmp/open-windows.osc _ \
  "$PWD/tracks/open-windows/renders/open-windows-full.wav" \
  48000 WAV float -i 0 -o 2 -D 0
```

The approved full render is `renders/open-windows-developed-forward-full.wav` (360.601 seconds including release), with an MP3 alongside it. Rendered audio is kept locally rather than in Git. The A-major passage starts at 3:36; the final return starts at 4:00.

## Sources and evidence

Two breaks by deadrobotmusic (Freesound 629051/629052) and the user-linked Reese by magnesium1 (236932) are included as prepared WAVs. [Sample credits](samples/freesound/credits.json) record the CC0 licenses, exact preview quality, processing and hashes. The supplied Strudel example by mestela informed the slice approach.

[Experiment notes](docs/experiment.json) preserve the listening feedback, source and audio hashes, musical checks, and playback evidence. The full audio is finite stereo at 48 kHz, peaks at 0.35743 and ends cleanly. Lifecycle checks recovered from loading interruption, reevaluation, natural completion and emergency stop without leaks; forced reevaluation produced one approximately 64 ms late-bundle notice. Earlier sound directions remain in `sketches/`.

Run the arrangement checks with:

```sh
QT_QPA_PLATFORM=offscreen ./bin/sclang -D tests/open-windows.scd
```
