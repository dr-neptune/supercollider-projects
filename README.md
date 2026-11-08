# SuperCollider studio

Tracks, listening sketches, and reusable instruments with a pinned Nix environment.

## Play

From this folder:

```sh
./bin/sclang tracks/same-way-home/score.scd
```

The first launch downloads and builds the engines and instrument libraries. The launcher supplies SuperCollider, SC3, VSTPlugin, sfizz, and Surge XT.

For Emacs, load the project helper once:

```elisp
(load "/home/neptune/Documents/supercollider/emacs/supercollider-project.el")
```

Open a track's `score.scd`, press **C-c r** to restart and play, and **C-c C-s** to stop. Adjust the helper path for another checkout.

## Tracks

| Track | Description |
| --- | --- |
| [Same Way Home](tracks/same-way-home/README.md) | 120-bar EP opener: AM lead, synth bass, synthetic drums, and DiffSinger vocals. |
| [Open Windows](tracks/open-windows/score.scd) | Second-track draft in D major, using the shared AM, bass, and drum voices. |
| [Afterglow](tracks/afterglow/score.scd) | Bell-like keys over a C-minor groove. |
| [Neon Stairwell](tracks/neon-stairwell/score.scd) | A plucked riff through five effects treatments. |
| [Copper Current](tracks/copper-current/score.scd) | Interlocking metallic mallets and bass rhythms. |
| [Contact Bounce](tracks/contact-bounce/score.scd) | Prepared piano, baritone strings, bass, and drums. |
| [Vowel Chord](tracks/vowel-chord/score.scd) | A sampled vocal changing from “oooh” to “ahhh.” |

## Folder map

```text
tracks/<track>/    score.scd, parts, sketches, samples, sessions, renders, notes
instruments/      Reusable SuperCollider voices and drum kits
studies/          Standalone sound experiments and their renders
tools/            Browser-based Bessel drum laboratory
bin/              Project launcher and rendering tools
emacs/            Restart-and-play helper
nix/              Pinned engines, libraries, presets, and plugins
tests/            Arrangement, render, and file-layout checks
docs/             Project layout and path migration reference
```

Track folders grow as needed. Source samples belong beside their track; generated audio goes in that track's `renders/`. See [the layout guide](docs/project-layout.md) for conventions and historical paths.

## Render

```sh
nix build path:.
```

This renders Copper Current to `result/copper-current.mp3`. Same Way Home's full capture workflow is documented [with the track](tracks/same-way-home/README.md).
