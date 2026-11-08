# Project layout

Each track has an entry point at `tracks/<name>/score.scd`. Keep that track's arrangement helpers in `parts/`, listening alternatives in `sketches/`, required audio in `samples/`, generated audio in `renders/`, and production notes in `docs/`. Native sessions stay in folders named for their application, such as `openutau/` and `reaper/`. Small tracks need only a score.

Reusable SuperCollider voices belong in `instruments/`. Existing SynthDef and environment-variable names are preserved. A track may load shared instruments with a path relative to its saved score; do not depend on the shell's working directory. Nix packaging stays in `nix/`, command-line helpers in `bin/`, and editor integration in `emacs/`.

The Bessel kit is shared; its SuperCollider auditions live in `studies/bessel-drums/` and its standalone browser laboratory in `tools/bessel-lab/`.

Required source audio has explicit exceptions in `.gitignore`. Add a matching exception when adding a new required sample. Generated recordings and renders are ignored.

## Historical paths

The old `pieces/`, `samples/`, `renders/`, `recordings/`, and application folders were grouped by track. [path-migrations.json](path-migrations.json) maps each moved file's original repository-relative location to its new one.

Historical sample JSON, event traces, plans, and capture evidence retain their original bytes, source hashes, and paths. Resolve those paths through the migration map when inspecting an old experiment. Do not interpret an old source hash as verification of the refactored source. New captures record the new paths and hashes.

The long former root README is preserved as [production notes](../tracks/same-way-home/docs/production-notes.md), with links adjusted to the new locations. It includes earlier arrangement states as well as credits and setup details; use the current score and track README for the active version.

## Concurrent Open Windows work

Open Windows was composed in another chat during this refactor. Its latest source and tests now use `tracks/open-windows/score.scd` and the shared `instruments/` paths; its renders also live with the track. Temporary compatibility links were removed after that transition. The old `pieces/` folder retains only pre-existing editor lock files.
