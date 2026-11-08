# Lattice Bloom

An original generative IDM draft: 64 bars at 116 BPM, about 2:19 including the
release. Orca supplies the clock, note pattern, interlocking percussion and FM
controls; SuperCollider supplies the instruments, harmony, form and space.

From the repository root:

```sh
./bin/orca-track
```

This opens a dedicated Orca window and SC server. **Space** pauses or resumes
attacks; **Ctrl+G** shows Orca's guide. Close this window, or press Ctrl+C in the
launching terminal, to stop the session. Other music sessions are preserved.
Use `./bin/orca-track --once` to play the written form once. A focused loop is
`./bin/orca-track --start-bar 9 --bars 8`.

## What to edit in Orca

The actual program is [lattice-bloom.orca](lattice-bloom.orca), a 90 × 55 grid.
Save edits there to keep them; changes in the running grid alone are temporary.

- The hook begins D5–A4–C5–F5–E5–D5–A4–C5. Its opening and closing notes stay
  fixed. Bang-driven `I` counters, `X` writes and a `P` ring rewrite the six
  interior notes. `Q`/`G` copy that evolving phrase into the `T` reader.
- `V`/`K` share the melody degree, accent, hook gate and FM settings. Bass reads
  the current degree. `F` advances the phrase only on the eight hook attacks.
- `U` interlocks 5-in-16 kicks, 3-in-13 bass, 7-in-12 hats and 2-in-9 details;
  the snare stays on beats 2 and 4.
- The algorithm table `00110022` selects a routing every two bars. The index
  table `cekkcgqq` changes FM depth; the accent table changes note velocity.
  These controls change synthesis as well as the notes.

Each fresh nonzero start silently runs the real Orca grid from frame zero to
reconstruct its memory. Pausing preserves that memory. Orca's native frame reset
or seek retains its current edited grid; restart the launcher for a fresh replay.
The OSC clock includes absolute frame and BPM, so the SC arrangement follows
Orca's transport and tempo without running a competing sequencer clock.

## FM voice

[fm-six-operators.scd](parts/fm-six-operators.scd) implements six audio-rate
frequency-modulated sine operators:

| Value | Routing | Role |
| --- | --- | --- |
| 0 | `6 → 5 → 4` alongside `3 → 2 → 1` | Rounded, open hook. |
| 1 | `6 → 5 → 4 → 3 → 2 → 1` | Denser cascading answer, with quiet feedback. |
| 2 | Cross-coupled stacks with bounded feedback | Brighter, more irregular turnaround. |

The outer 8 ms attack and 720 ms release follow the previous AM articulation.
FM depth falls during each note, keeping a bright attack and a softer body.
Feedback uses `LocalIn`/`LocalOut`, hence has one control-block delay; it is a
texture mechanism, not sample-accurate zero-delay feedback. See the official
[SinOsc](https://docs.supercollider.online/Classes/SinOsc.html) and
[LocalIn](https://docs.supercollider.online/Classes/LocalIn.html) documentation.

The bass and circuit drums reuse the shared project instruments. The track's
native chord voice and tempo-related echo/reverb supply the background. No new
samples or external plugins are required.

## Form

| Bars | Phrase groups | Material |
| --- | --- | --- |
| 1–8 | 5 + 3 | Chords, filtered detail, hook entry and bass arrival. |
| 9–16 | 5 + 3 | Main hook over the full interlocking groove. |
| 17–24 | 3 + 5 | Recombined inner notes and percussion phases. |
| 25–32 | 3 + 5 | Bass fragments, high hook and contrasting Ebmaj7(#11). |
| 33–48 | 5 + 3 + 3 + 5 | Broken drums, feedback glints and short replies. |
| 49–56 | 5 + 3 | Return with a changed final answer. |
| 57–64 | 3 + 5 | Layers dissolve, followed by a full release. |

The title, harmony, tempo, form and synthesis settings are assistant choices.
The user requested generative IDM, a stronger repeating hook, ornate structures,
native Orca techniques and more interesting FM configurations. Musical acceptance
is still a listening decision.

## Render and verify

The compiler executes the pinned upstream Orca operators and records their real
output. Live playback and offline rendering share the same SC event mapping.

```sh
preview_dir=$(mktemp -d)
orca_app=$(nix --extra-experimental-features 'nix-command flakes' eval --raw path:.#orca.outPath)/share/orca
nix develop path:. -c node tools/orca-session/compile.mjs "$orca_app" \
  tracks/lattice-bloom/lattice-bloom.orca 1024 "$preview_dir/trace.json"
LB_TRACE="$preview_dir/trace.tsv" LB_SCORE_OSC="$preview_dir/score.osc" \
  QT_QPA_PLATFORM=offscreen ./bin/sclang -D tracks/lattice-bloom/score.scd
nix develop path:. -c scsynth -N "$preview_dir/score.osc" _ \
  "$PWD/tracks/lattice-bloom/renders/lattice-bloom-native-fm-full.wav" \
  48000 WAV float -i 0 -o 2 -D 0
```

Set `LB_START_BAR=9 LB_BAR_COUNT=8` on the score-export command for the groove.
The AM comparison uses `LB_ENGINE_PATH` pointing to the absolute path of
`sketches/am-native-reference-engine.scd`, with exactly the same Orca trace.

For an isolated actual-window capture, use `./bin/orca-track --private-audio
--once --start-bar 9 --bars 8 --record /absolute/path/to/preview.wav`.
Session logs retain the effective frame, OSC path, arguments and receipt time.
Generated listening files belong in `renders/` and are ignored by Git.

See [native Orca source notes](sketches/orca-native-lab.md) for the example commit,
operator checks and credits, and [experiment evidence](docs/experiment.json) for
the actual render hashes, audio checks and lifecycle results. KOL-16 tracks the work.
