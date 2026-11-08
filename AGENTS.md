# Working on this music project

Use the latest user feedback, project chat history, and the SuperCollider project in Linear to choose the next experiment. KOL-13 tracks Same Way Home. Musical decisions can evolve across chats, so reconcile newer feedback with earlier plans before editing.

## Iterate through short listening passes

1. Identify one audible question, such as vocal phrasing, chord movement, instrument body, or reverb balance.
2. Start with 4–8 bars of relevant material. At 116 BPM this is roughly 8–17 seconds before the effect tail. Use a longer passage when a transition or phrase needs it. Include enough lead-in and release to hear the intended result.
3. Reuse the current engines, samples, and musical material. Change a small number of related parameters so the result is easy to judge. Preserve useful alternatives in clearly named sketch files when another chat is editing the main score.
4. Compile and render an actual audio preview. For comparisons, use the same passage and comparable playback levels. Include an in-context mix when the question concerns how a part fits the song. Add a solo version when it helps diagnose the sound.
5. Present the audio inline using an absolute path, for example `![Vocal preview](/absolute/path/to/renders/vocal-preview.wav)`. State the change, the entry point to listen for, and one focused listening question. Describe technical verification accurately, and identify any musical choice made without explicit guidance.
6. Use the user's listening response to guide the next revision. Continue independent research, sample preparation, or technical checks while feedback is pending. Integrate the chosen direction and run full-song checks when the change is ready for integration or affects the whole arrangement.

Preserve attacks the user likes while adjusting decay, release, note overlap, and effects. Evaluate instrument quality in the rendered passage. A successful build and peak measurement establish technical behavior, while the user's listening feedback establishes musical fit.

## Runtime and Emacs

- Use `bin/sclang` from this checkout. It supplies the pinned SuperCollider, SC3 extensions, VSTPlugin, sfizz, Surge XT, and instrument paths through the Nix flake.
- Define reproducible engine, library, and preset changes in `flake.nix` and `nix/`. Keep sample credits and license details with the project documentation.
- In Emacs, load the project helper once and use `C-c r` in a saved `.scd` buffer to reload, restart, and play. `C-c C-s` stops playback. The helper handles unsaved edits interactively.

```elisp
(load "/home/neptune/Documents/supercollider/emacs/supercollider-project.el")
```

For another checkout location, adjust that absolute path. Confirm Emacs playback after changes to the interpreter, plugins, or launcher, using the user's desktop environment.

## Compile audio previews

Put listening outputs in `tracks/<track>/renders/` with descriptive names identifying the passage and variant. Keep required source samples in `tracks/<track>/samples/`. Follow `.gitignore` and its explicit sample exceptions when preparing a commit.

The current `tracks/same-way-home/parts/vocal-melody.scd` implements offline score export through `SWH_VOCAL_SCORE_OSC`. From the repository root, this recipe compiles the score and renders a stereo, 48 kHz floating-point WAV with the pinned server.

```bash
(
  set -eu
  preview_dir=$(mktemp -d)
  mkdir -p tracks/same-way-home/renders
  printf 'Preview logs saved in %s\n' "$preview_dir"
  SWH_VOCAL_SCORE_OSC="$preview_dir/vocal.osc" \
    QT_QPA_PLATFORM=offscreen ./bin/sclang -D \
    "$PWD/tracks/same-way-home/parts/vocal-melody.scd" \
    > "$preview_dir/language.log" 2>&1
  nix --extra-experimental-features 'nix-command flakes' develop -c \
    scsynth -N "$preview_dir/vocal.osc" _ \
    "$PWD/tracks/same-way-home/renders/same-way-home-vocal-check.wav" \
    48000 WAV float -i 0 -o 2 -D 0 \
    > "$preview_dir/render.log" 2>&1
)
```

Choose a distinct output filename when another render is active. Inspect both logs and the output file. This export variable belongs to the vocal sketch. Check each score's implemented entry points before choosing its rendering method.

For VST-backed pieces such as the lamplit intro, use a bounded real-time recording through the project launcher. Use a dedicated test server and PipeWire runtime. Prepare the recording, load the short sketch, wait for asynchronous plugin and preset initialization, and capture the performance plus its full release. Record the actual playback start offset so setup silence can be trimmed accurately. Stop recording, synchronize writes, and release the test resources.

Check that each delivered preview has the expected duration, channel count, finite non-silent samples, headroom, and a clean ending. Check note placement and effect tails in the selected passage. After lifecycle or routing changes, exercise reevaluation, interruption during loading, natural completion, and emergency stop. Attribute historical test results to the source revision that produced them.

## Concurrent work

Parallel work is welcome when the current session permits it. Useful independent tasks include instrument research, vocal or sample preparation, arrangement variants, rendering, and read-only review.

- Give each task a distinct set of files to edit and a concrete result to deliver. Assign a single integrator for overlapping score, preset, or flake changes.
- Read current files and Git status before editing. Preserve concurrent edits and editor buffers. Use separate sketch filenames for competing musical ideas.
- Give every render its own temporary directory, output paths, server ports, and audio runtime. Scope shutdown and cleanup to the resources owned by that render.
- Record the source revision or content hash used for a render. Re-read shared files before integrating results, because another chat may have advanced them during rendering.
- Use available chat-reading tools to recover context. If they are unavailable, inspect the relevant saved chat history and shared artifacts. Observe the current session's permissions for messaging other chats and using agents.

## Experiment memory in Linear

Update the relevant SuperCollider issue at meaningful experiment milestones and after listening feedback. Keep the current description aligned with the latest direction and preserve the chronology in comments.

Record the musical question, source passage, engine or sample version, exact changes, preview paths, checks actually run, user feedback, and the resulting next step. Capture unsuccessful approaches and their audible shortcomings so future sessions can build on them. Link the matching Git commit when one exists and describe work-in-progress state accurately.

Keep API credentials in the existing private configuration. Use `.env.local` through the established setup and preserve its Git exclusion. Record reproducible prompts, voice choices, seeds, and processing settings with generated-sample notes, keeping credentials private.

## Folder layout

Use `tracks/<name>/score.scd` for track entry points, `parts/` for track-specific supporting material, and `sketches/` for listening alternatives. Shared voices live in `instruments/`, launchers in `bin/`, and engine packaging in `nix/`. See `docs/project-layout.md`. Historical experiment paths resolve through `docs/path-migrations.json`; retain original source hashes and evidence.
