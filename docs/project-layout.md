# Project layout

Each track has an entry point at `tracks/<name>/score.scd`. Keep that track's arrangement helpers in `parts/`, listening alternatives in `sketches/`, required audio in `samples/`, generated audio in `renders/`, and production notes in `docs/`. Native sessions stay in folders named for their application, such as `openutau/` and `reaper/`. Small tracks need only a score.

Reusable SuperCollider voices belong in `instruments/`. Existing SynthDef and environment-variable names are preserved. A track may load shared instruments with a path relative to its saved score; do not depend on the shell's working directory. Nix packaging stays in `nix/`, command-line helpers in `bin/`, and editor integration in `emacs/`.

The Bessel kit is shared; its SuperCollider auditions live in `studies/bessel-drums/` and its standalone browser laboratory in `tools/bessel-lab/`.

Required source audio has explicit exceptions in `.gitignore`. Add an exception for a required sample when its license permits redistribution, and keep its credits with the sample. Generated recordings and renders are ignored by default. The approved *Same Way Home* Short Return WAV and MP3 are explicit tracked exceptions.

`listening/` holds local playlists, assembled EPs, and playback receipts. The [listening guide](album-listening.md) names the current editions. The local 17-piece queue uses `docs/album-listening.json` to identify its exact source takes.

`bin/studio` runs the shared listening workflow implemented in `tools/studio/`. Preview runs store frozen sources, manifests and checks beside their audio under `tracks/<name>/renders/studio/`. Track direction and chat-sourced decisions live in `tracks/<name>/docs/studio-state.json` and `studio-decisions.jsonl` where present. [Listening workflow](studio-workflow.md)

## Historical paths

The old `pieces/`, `samples/`, `renders/`, `recordings/`, and application folders were grouped by track. [path-migrations.json](path-migrations.json) maps each moved file's original repository-relative location to its new one.

Historical sample JSON, event traces, plans, and capture evidence retain their original bytes, source hashes, and paths. Resolve those paths through the migration map when inspecting an old experiment. Do not interpret an old source hash as verification of the refactored source. New captures record the new paths and hashes.

The long former root README is preserved as [production notes](../tracks/same-way-home/docs/production-notes.md), with links adjusted to the new locations. It includes earlier arrangement states as well as credits and setup details. Use the current score and track README for the active version.
