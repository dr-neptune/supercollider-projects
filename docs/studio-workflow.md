# Listening workflow

The ChatGPT app and chat are the central workspace. Describe the audible
question here; the agent runs preparation, rendering and checks in the
background, presents the actual audio inline, and records your free-form
listening response. Browser controls are optional, and further player
development waits for an explicit request.

The shared tool preserves current scores and produces source-bound listening
passes. It uses stdlib Python 3.11 or newer; audio compilation and rendering use the project's
pinned SuperCollider. Development can target another source checkout explicitly.

```sh
./bin/studio preview open-windows --start-bar 17 --bars 8 --label baseline
```

Each take has a distinct directory under `tracks/<track>/renders/studio/`.
It contains frozen inputs, commands, compilation/server logs, `preview.wav`
and `manifest.json`. A failed take keeps its diagnostics with `status: failed`.
The manifest records actual phase times and technical checks; musical acceptance
remains pending until a sourced listening decision is recorded.

An alternate score can be supplied using `--entry` with a project-relative path.
It must implement the same adapter's passage/export contract. The current Open
Windows adapter uses OW_START_BAR / OW_BAR_COUNT / OW_SCORE_OSC. Its selected
passage starts effects from a fresh state, matching the existing preview recipe;
use an earlier start when the question requires a transition or prior effect state.

Run `./bin/studio --help` for the commands currently available.

## Runtime and retained takes

`studio doctor` reports the filtered runtime, launcher, audio service and free
storage. Preview checks capacity before copying sources or recording.
`studio archive SOURCE DESTINATION` copies and verifies an entire take,
publishing the copy only on success; the original remains in place.

`studio preview lattice-bloom-room --label room-control` records the existing
KOL-37 Surge/Tanzbar sketch at its fixed bars 9–16 / 96 BPM. The current source
checkout must contain its sketches, copied Tanzbar sources and pinned sounds
package at `result-lb-surge-chord-sounds`. Other requested ranges fail explicitly.
Raw mix/stems/marker channels are retained, and the delivered stereo file is
trimmed using the actual start impulse. Every invocation has its own processes,
ports, PipeWire socket directory, XDG state and VST temporary directory.

Use `between-two-steps-v3` for new previews of the 120-bar score. The older
`between-two-steps` name retains its 240-bar interpretation for historical takes.
`things-that-answer` now renders the fixed 100-bar main version. Frozen
eight-bar handover takes retain their original verification settings.

## Verification tiers

`studio check RUN --tier audition` rechecks audio and every frozen input hash.
`--tier integration` renders the complete frozen offline score and runs its
snapshotted musical contract. `--tier runtime` exercises supported VST loading,
reload and emergency stop with actual playback; unsupported checks fail explicitly.
Results and logs remain under the take's `checks/` folder. These commands leave
listening acceptance unchanged. The legacy Same Way Home renderer keeps its
four stages and shares the same process cleanup implementation.

Randomized voices can vary slightly across two renders of byte-identical sources.
The workflow records this honestly rather than changing score seeds. A null
comparison of a copied take proves player identity; independent rerenders are
judged with their source identities, event contracts and measured differences.

## Current direction and listening memory

`studio status` prints the tracks that have a saved studio state. `studio summary TRACK`
produces a short Linear-ready update. The records are snapshots with source
references, so reread current Linear/chat feedback before updating them.

```sh
./bin/studio decision open-windows --dimension tone --verdict accepted \
  --note 'Keep this tone; reduce the later echo.' --source 'chat:actual-feedback-reference' \
  --run /absolute/path/to/the/take --at 6.2
```

Record only actual feedback. `--source` is required; accepting a take rechecks
its source/audio hashes. A dimension update preserves other accepted choices.
The append-only journal is durable before the compact state is replaced, and
state reading replays it if an interrupted write left the summary behind.
A technically verified take remains musically pending until feedback arrives.

## Reuse an auditioned source

`studio palette --role lead` lists existing sources, credits, prior listening
outcomes and previews. Rejected/superseded contexts stay visible. Unknown
general pitch ranges remain unqualified rather than becoming invented facts.
`studio palette --audition surge-leads --label source-check` replays the existing
Digital Lead → Radon → Flawed Science comparison through the actual pinned
Surge engine. It preserves preset/note data and matches each active phrase to
RMS .04 with headroom limits; gains are recorded in the manifest. This is a
source audition, so a preference still needs an in-context test on the new song.

## Compare and listen

Prepare a matched comparison with `studio compare`, then present A and B inline
in chat with their entry point, gain compensation and one focused question.
Record the user's response with `studio decision` and its chat source reference;
preserve accepted choices in other dimensions and update Linear at meaningful
milestones. The user does not need to operate a separate feedback form.

```sh
./bin/studio compare /absolute/take-A /absolute/take-B \
  --question 'Does the longer release connect the phrase?' --label release-comparison
```

### Optional browser player

Start this only when the user requests it:

```sh
./bin/studio serve /absolute/path/to/the/comparison
```

Open the printed loopback URL. A and B start together on one audio clock;
switching changes their gains, preserving position. Scrub, pause, or loop a
selected interval. Each complete mix receives one recorded linear gain, with
common attenuation if headroom requires it. Gains stay visible in the player.
RMS matching supports comparison but does not establish equal perceived loudness.

Feedback is attached to the selected take, time and musical dimension. It
requires a note and uses the existing decision journal. The server rechecks the
original take identity before saving. It exposes only the player and copied
comparison audio, binds to 127.0.0.1, and accepts feedback only from its own
session. Stop the serving command to close it. The browser smoke check makes
no listening decision and does not write into the real track's journal.

`studio metrics` includes failed preview attempts and elapsed setup, compile,
render/capture and validation phases. It excludes comparison bundles and user
listening time. Collect the next ten real passes before deciding which further
optimization to build.

## Supported entry points

The adapter registry in `tools/studio/adapters.py` defines the accepted ranges in the studio checkout. Each take records its settings in its manifest.

| Adapter | Passage | Engine | Checks |
| --- | --- | --- | --- |
| open-windows | Valid bars within 1–232 of the source performance | Offline | Audition, integration |
| between-two-steps-v3 | Valid bars within 1–120 | Offline | Audition, integration for the canonical score with a frozen contract |
| between-two-steps | Historical 240-bar takes | Offline | Recheck against the frozen take |
| things-that-answer | Fixed 100-bar main version | Offline | Audition, integration for the canonical score with a frozen contract |
| fault-garden / fault-garden-held-chorus / fault-garden-crossed-hooks | Fixed sketches of 8 / 8 / 12 bars respectively | Offline | Audition |
| fault-garden-full | Fixed 88-bar score | Offline | Audition, integration for the canonical score with a frozen contract |
| lattice-bloom-room | Fixed bars 9–16, 96 BPM KOL-37 control | Actual Surge capture | Audition, runtime |
| lattice-bloom-palette | Existing three-patch motif, 116 BPM | Actual Surge capture | Audition |
| Same Way Home — Short Return | 102-bar album score via `SWE_START_BAR`, `SWE_BARS` and `SWE_SCORE_OSC` | Offline | [Track-specific playback and export](../tracks/same-way-home/README.md) |
| Same Way Home — earlier arrangement | 120-bar score via its separate renderer | Actual VST capture | [Prepare, capture, lifecycle and finish](../tracks/same-way-home/README.md#earlier-120-bar-arrangement) |

The Open Windows adapter renders the source score. The approved [5:02 Light EP edit](../tracks/open-windows/README.md) is assembled from that performance.

The room adapter deliberately preserves KOL-37 as a reproducible control; current
Lattice Bloom composition is tracked separately in the compact state and Linear.
New passage/score contracts should be explicit adapters, with expected duration,
source dependencies and actual checks. Effects begin at the selected passage's
existing initialization point; include lead-in/preroll by selecting an earlier
passage when appropriate. No reusable-stem cache or new warm-reload shortcut is
introduced by this first refactor.

## Verification and references

Run the full Python tests in the project's existing NumPy/SciPy environment:
`python3 -m unittest discover -s tests -p 'test_*.py'`. The new tools themselves
use stdlib Python. `node --test tests/studio-player.test.mjs` checks the common
clock/loop behavior. With Chromium available, run
`node tests/studio-browser-smoke.mjs URL /absolute/screenshot.png` against a
serving comparison to decode/play/switch/loop actual audio and capture the UI.

Web Audio timing and loop behavior follow the
[AudioBufferSourceNode interface](https://developer.mozilla.org/en-US/docs/Web/API/AudioBufferSourceNode).
The implementation plan and execution record link actual render evidence and
separate historical checks from fresh verification.

## Review corrections and limits

Termination signals unwind capture/setup and retain a failed manifest. A take
must contain finite non-silent audio inside the selected active passage, not
only in its lead-in or tail; acceptance rechecks this for older manifests too.
The Between Two Steps adapter supplies its documented 32768KB server memory
in both passage and full-song renders. Server allocation failures are failures
even when a process exits with status zero.

Integration currently certifies the adapter's canonical score only. An alternate
`--entry` can be auditioned and compared, but its full integration requires an
explicitly bound musical contract; it cannot inherit a passing baseline test.
Runtime checks observe fresh natural completion as well as loading/reload/stop,
and measure audible playback only from mix L/R, excluding timing impulses.

Accepted choices and latest observations are stored separately. Rejecting a
candidate retains the accepted reference in that same dimension, and the first
journal record preserves the seeded choice history. The player serves the exact
verified in-memory audio bytes, so a later path replacement cannot change what
the listener hears or expose another file.

Adapters declare musical file/sample families rather than copying all sketches
and mutable listening-state JSON. External symlinks are rejected except for the
immutable pinned Nix store, and setup failures retain their diagnostics.
A rare UDP port allocation race remains during handoff to SuperCollider; a
collision requires a retry and must not be reported as a successful take.
