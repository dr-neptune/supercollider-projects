# Things That Answer

The **accepted main song** is the complete **3:30 / 100-bar arrangement at116BPM**,
including the quieter peak accents and expansive reverb with slow tone/width
movement. The user approved this version and asked to make it the main song.

- Main entry: `score.scd`.
- Main listening copy: `renders/things-that-answer-main.mp3`.
- Main48kHz stereo floating-point WAV: `renders/things-that-answer-main.wav`.
- Acceptance/promotion evidence: [main-version.md](docs/main-version.md) and
  `docs/main-version.json`.

The main render is sample-for-sample identical to the accepted moving-reverb
version. Promotion changes the entry point and current references, not the music.
The call/early reply, stopped footsteps, gap, street reveal and open final reply
remain intact. The reverb movement stays confined to the existing peak return.

## Play and render

Open the saved `score.scd` and use the project's existing Emacs helper:
`C-c r` reloads/restarts/plays; `C-c C-s` stops. In a prepared interpreter,
`~ttaPlay.("mix")` plays the accepted complete song and `~ttaStop.value` stops it.
The main entry always selects the accepted moving version.

Offline export uses `TTA_SCORE_OSC` with checkout `bin/sclang`. Render the exported
score through the filtered `nix/runtime.nix` server,48kHz/stereo/float and32-frame
blocks. A render includes32 extra silent server frames; the published master
removes these for exactly210seconds. The full main export is bars1–100.

`bin/studio preview things-that-answer --label main` now selects the complete
100-bar main by default. Its fixed full-song profile supports audition and
integration checks; short historical experiments remain explicit sketches.
Other tracks retain their previous eight-bar defaults. New takes bind their
adapter contracts, and retained historical handover takes keep their original
8-bar duration/block-size profile during integration checks.

## Accepted musical material

**Dore milasi domi** (I love you) remains **C4 D4 | E4 A4 B4 | C4 E4**, with the
original seven-note word spacing. The affirmative reply **Domi milasi dore**
means *You love me*. Broken cells have no additional assigned translation.

The six source families are glass, keys, latch, paper, sidewalk footsteps and
passing bus. Slowed glass supplies bass/chords; FluCoMa turns its body toward
the street. One frozen street recording carries the phrase from the opening
and becomes exposed at the reveal. [Credits and licenses](samples/credits.md)
identify the CC0 sources and their HQ-preview quality.

## Preserved checkpoints and listening studies

- Initial accepted full form: `sketches/full-song-three-thirty-v1.scd`.
- Accepted peak focus: `sketches/peak-focus-v2.scd`, Git`5eb9b95`.
- Accepted moving-reverb study: `sketches/living-reverb-v3.scd`, Git`76ee762`;
  [motion guide](docs/living-reverb-v3.md).
- Sixteen-bar hinge: `sketches/hinge-sixteen-bars.scd`;
  [cue times](docs/hinge-sixteen-bars-v1.md).
- Glass/street comparison: `sketches/flucoma-glass-to-street.scd`;
  [settings](docs/flucoma-glass-street-v1.md).
- Original eight-bar handover: `sketches/handover-eight-bars.scd`, backed by
  `parts/handover-score-v1.scd`. Load that explicit source for its historical
  `~ttaPlay.("solo")` option. Its first four statements and20.9027-second duration
  remain separate from the main song.

Git`006d44b` preserves the earlier accepted work. Previous render files and
source/audio evidence remain available; historical hashes and original test
claims have not been reassigned to this promotion. The source plan is retained
in `../solresol-demo/docs/composition-plan.md`.

[KOL-36](https://linear.app/kolmogorov/issue/KOL-36/track-things-that-answer-solresol-and-musique-concrete)
records current direction and listening chronology; KOL-33 retains the initial
language studies.
