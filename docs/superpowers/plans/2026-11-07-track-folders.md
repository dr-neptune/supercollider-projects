# Track folders implementation plan

**Goal:** Give each track its own scores, samples, sessions, renders and notes; keep reusable instruments and tools shared; shorten the root README.

**Architecture:** `tracks/<name>/score.scd` is the entry point. Same Way Home has `parts/`, `sketches/`, `samples/`, `renders/`, `openutau/`, `reaper/`, `sooperlooper/`, `visuals/` and `docs/`. Reusable synthesis lives in `instruments/`; launchers, Emacs integration, Nix packaging and tests remain shared. Bessel auditions and the browser lab belong in `studies/bessel-drums/` and `tools/bessel-lab/`.

**Constraints:** Preserve existing uncommitted work, musical parameters, sample bytes, license notes and historical source hashes. Update executable references and session links. Historical evidence retains its original paths and hashes; document their relocation separately. Work in this checkout because the request includes its untracked experiments; do not commit or publish other work.

## Tasks

- [x] Inventory and snapshot existing files; add a regression check for relocated render dependencies.
- [x] Move tracks and shared instruments, then update score loads, sample paths, saved sessions, Nix entry points and render tooling. Keep the frozen render snapshot self-contained.
- [x] Replace the root README with a quick start and folder map; preserve detailed track notes locally. Update AGENTS paths and ignore exceptions.
- [x] Verify Python tests, SuperCollider compilation and form checks, offline audio output, Nix rendering and saved session references. Review all relocations against the starting manifest.

## Review focus

Frozen render dependencies; sample allowlists; relative paths from sketches versus the main score; saved sessions; historical provenance; editor buffers and concurrent changes.

## Execution notes

The folder refactor was performed in the requested checkout, preserving all existing untracked experiments. No commit or push was made. Open Windows advanced concurrently from 96 to 168 bars; its composing chat adopted the new shared paths, and temporary aliases were removed. Its musical changes belong to that chat. Pre-existing editor locks remain in `pieces/`.

Verification so far: 17 Python tests passed; 2,136 Same Way Home arrangement checks passed; all 51 original score/shared-voice sources compiled; 51 dependency paths were checked with actual SuperCollider path handling; 8 browser audio tests and the browser build passed; the Nix Copper Current render passed. Source samples, archived JSON evidence, and shared voices retain their original bytes. Saved session references and documentation links resolve.

The first full capture completed naturally with zero remaining synths and buffers and a silent ending. Lifecycle interruption, reevaluation, and emergency stop passed. The strict timing audit rejected that recording for three late bar starts (maximum 0.122814 seconds) under concurrent work; a separate-processor capture is running. Lifecycle evidence is reused only after verifying identical complete input manifests. Logs and starting manifests are in `/tmp/sc-track-refactor-lr0i12cu/`.

Final validation is recorded in `docs/refactor-verification.json`. The second long recording was rejected after disk exhaustion interrupted its evidence/audio writes; no full capture was published. Only the original, unmodified short vocal sketch was rendered as an additional path check: 32.010667 s, stereo 48 kHz, finite samples, peak 0.234341 and a silent ending. Clearing 19 unreferenced refactor source snapshots restored 34.5 GiB. All existing project recordings were preserved. Full capture certification remains an environment-limited check, separate from the passing source, dependency, test and build checks.
