# SuperCollider studio

SuperCollider scores, listening mixes, and reusable instruments for *Around the Usual Time*, with a pinned Nix environment.

## Album notes

### Dark EP · 7 tracks · 25:13

*Same Way Home* opens with **Short Return**. A close string call widens into its answer before the footwork arrives. *Fault Garden* and *Haunted Two-Step* push the rhythm into chopped breaks and shuffle, with the tape-worn *To the Future* between them. After *A Joyful Noise*, *Between Two Steps* moves from granular percussion into close piano before the 12-minute *Silvering* finale.

The playlist closes with *Silvering*’s accented Dexed **Vivace**. The five-note theme appears in the first bar, the tines answer at **0:14**, the flute takes the theme at **0:34**, and the glass call sounds at **7:17** before the piece eventually lands in D major. In the latest auditions, the darker synth-and-tape sound of **Afterimage** worked for both the slow overture and the fast toccata. The closing-chord reverse reverb is the latest effect audition and is awaiting feedback. The local track notes are in `tracks/silvering/README.md`.

### Light EP · 11 tracks · 21:09

*Common Air* opens the set with Sun Ra’s voice and struck metal. Its low D carries into *Open Windows*, whose approved **5:02** edit brings the octave-up voice in at **4:00 into track 2**. *Unknown Regions* enters at **5:19.2 on the continuous mix** and softens its last low G so the preceding D can lead into *The Day Doubles Back*. [Open Windows edit notes](tracks/open-windows/README.md)

The interludes pass sounds between songs. *His Story* overlaps the approach to *Things That Answer*, and the EP uses **Garden Replies** for *Anatomy of a Rainbow*. The reed in *Mister Mystery* plays an A into the opening D of *Folded Light*. The rubbed glass at the end of *The Other Side of Nowhere* rings through the first struck note of *Lattice Bloom*, the closer. The eleven individual FLACs preserve those joins when played gaplessly.

The [listening guide](docs/album-listening.md) has both running orders and the paths to the local playlists and continuous Light EP mix. The playlists and most recordings live in the studio checkout. Some scores and the listening tools described here are also still local to that checkout. Sampling and redistribution rights for the Sun Ra film excerpts remain unverified.

`./bin/listen-album` opens the earlier 17-piece November 27 queue in Strawberry. Use `--list` to check its recordings and see the order, or `--playlist-only` to generate an M3U for another player.

## Play

From this folder:

```sh
./bin/sclang tracks/same-way-home/score.scd
```

The first launch downloads and builds the engines and instrument libraries. The launcher supplies SuperCollider, SC3, VSTPlugin, sfizz, Surge XT, Dexed and RipplerX. On x86_64 Linux it also supplies SpectMorph and its instrument models. See `docs/sound-source-directions.md` in the studio checkout for engine paths.

The music launchers use `nix/runtime.nix` to copy only the small build inputs
into Nix. Scores, samples, and renders are read from this checkout while
playing. Generating new audio therefore does not create another copy of the
project in the Nix store. Changes to build recipes, including uncommitted
recipes, still take effect.

For the development shell, use the same filtered entry point from this folder:

```sh
nix --extra-experimental-features 'nix-command flakes' develop --impure \
  --file nix/runtime.nix --argstr projectRoot "$PWD" devShell
```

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

Inside the development shell above, run `orca`.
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

## AFTER audio transfer

Use `./bin/after-render` to turn a structure recording and a timbre reference into a reusable WAV with IRCAM ACIDS’ drum or instrument model. The local stem rendering guide is `docs/after-render.md`.

## Tracks

| Track | Description |
| --- | --- |
| [Same Way Home](tracks/same-way-home/README.md) | **Short Return**, the approved 2:49 instrumental opener. Cascading strings and footwork open onto a quiet bridge and a downtempo coda. |
| [Open Windows](tracks/open-windows/README.md) | Approved 5:02 Light EP edit, or 5:12.601 with the standalone release. The 232-bar source score plays the original six-minute vocal-synth arrangement. |
| [Lattice Bloom](tracks/lattice-bloom/README.md) | Finished 4:18 track. A glass phrase passes from bowed strings to three rolled harp chords over a warm, fixed A-flat. |
| Between Two Steps | Accepted 4:00 V4 granular groove with connected sampled piano and a changed return. |
| [The Day Doubles Back](tracks/the-day-doubles-back/README.md) | Accepted three-minute experimental folk song with plucked harmony, deep bass and evolving tape echoes. |
| [Things That Answer](tracks/things-that-answer/README.md) | Accepted 3:30 main version built from Solresol phrasing, household objects and street sounds. |
| Haunted Two-Step | Approved final V18: 3:05 of dirty shuffle, ghostly fugue and phantom-train space. |
| [Fault Garden](tracks/fault-garden/README.md) | Approved 2:09 final production mix with pressure-shaped synth, chopped breaks and stairwell reflections. |
| To the Future | Approved 0:44 Through the Wall interlude. |
| Folded Light | Saved 1:31 synth duet with reciprocal AFTER timbre exchange and a dynamic stereo room. |
| Anatomy of a Rainbow | **Garden Replies** plays on the Light EP at 2:18. The 3:19 Garden Dub draft is in the November 27 queue. |
| Silvering | 12:00 accented *Vivace* finale on the Dark EP. **Afterimage** is the current synth-and-tape direction. |
| Paper Planetarium | Approved 0:23 First Light miniature from the earlier selection. |

The six film-sourced miniatures are *A Joyful Noise*, *Common Air*, *Unknown Regions*, *His Story*, *Mister Mystery*, and *The Other Side of Nowhere*.

## Folder map

```text
tracks/<track>/    score.scd, parts, sketches, samples, sessions, renders, notes
instruments/      Reusable SuperCollider voices and drum kits
studies/          Standalone sound experiments and their renders
tools/            Studio workflow, Bessel drum laboratory, and Orca helpers
bin/              Project launcher and rendering tools
emacs/            Restart-and-play helper
nix/              Pinned engines, libraries, presets, and plugins
tests/            Arrangement, render, and file-layout checks
docs/             Listening selections, studio guides, and path migrations
listening/        Local playlists, EP assemblies, and verification receipts
```

Track folders grow as needed. Source samples belong beside their track; generated audio goes in that track's `renders/`. See [the layout guide](docs/project-layout.md) for conventions and historical paths.

## Render

```sh
nix --extra-experimental-features 'nix-command flakes' build --impure \
  --file nix/runtime.nix --argstr projectRoot "$PWD" default
```

The build-verification target renders Copper Current to `result/copper-current.mp3`. The [Same Way Home guide](tracks/same-way-home/README.md) has the offline export for **Short Return** and the four-stage capture for the earlier 120-bar score.

## Listening workflow

```sh
./bin/studio doctor
./bin/studio status open-windows
./bin/studio preview open-windows --start-bar 17 --bars 8 --label audition
```

The example renders eight bars from the Open Windows source score. Use chat for listening comparisons and feedback. See the [preview and verification guide](docs/studio-workflow.md). The studio checkout also has `docs/studio-tools.md` and `docs/sound-source-directions.md` for installed tools, engine paths, sample credits, and source auditions.
