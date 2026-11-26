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

## Orca

Launch [Hundred Rabbits' Orca](https://github.com/hundredrabbits/Orca) from this folder:

```sh
./bin/orca
```

Or use `nix run path:.#orca`. Inside `nix develop`, run `orca`.
The Nix package pins the desktop app and its dependencies, using the project's
Electron with a compatibility patch for Orca's menus. The first launch downloads
the runtime; no separate Node.js or npm setup is needed.

Press **Ctrl+G** for the operator guide, **Ctrl+O** to open an `.orca` file,
and **Space** to play or pause. Orca sends MIDI, OSC, or UDP to an instrument;
it does not generate sound itself. To target SuperCollider's language port,
press **Ctrl+K**, enter `osc:57120`, and press **Enter**. A SuperCollider
receiver must handle the OSC paths and trigger the desired instruments.

To play Orca and SuperCollider together, with a complete generative IDM draft:

```sh
./bin/orca-track
```

This loads the early FM sketch for [Lattice Bloom](tracks/lattice-bloom/README.md), including Orca's
evolving pattern and a six-operator FM synth. **Space** pauses/resumes the
dedicated Orca window; closing it stops this session.

## Tracks

| Track | Description |
| --- | --- |
| [Lattice Bloom](tracks/lattice-bloom/README.md) | Finished 4:18 track. A glass phrase passes from bowed strings to three rolled harp chords over a warm, fixed A-flat. |
| [Same Way Home](tracks/same-way-home/README.md) | **Short Return**, the 2:49 instrumental album opener. Cascading strings and footwork open onto a quiet bridge and a downtempo coda. |
| [Open Windows](tracks/open-windows/README.md) | Approved six-minute liquid jungle / DnB track: restless Freesound breaks, Reese answers, spacious synth chords and an A-major bridge. |
| [The Day Doubles Back](tracks/the-day-doubles-back/README.md) | Accepted three-minute experimental folk song with plucked harmony, deep bass and evolving tape echoes. |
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
tools/            Bessel drum laboratory and Orca session/score helpers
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
