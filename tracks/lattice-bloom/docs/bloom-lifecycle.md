# Native Bloom playback and lifecycle

This player belongs to the 104-bar, 72 BPM warm-corridor arrangement. The previous
116 BPM Orca receiver is preserved in `sketches/native-fm-legacy.scd`; its older
receiver tests are not evidence for this implementation.

`parts/bloom-player.scd` installs functions without playing. The canonical score
supplies `~lbBloomDefinitions`, `~lbBloomFiles`, and `~lbBloomMakeScore` before
loading it. `~lbBloomSetupOnly=true` suppresses canonical export and autoplay.

- `~lbBloomPlay.(first=0,count=104)` takes a zero-based first bar and positive
  integer count. It clips the count at bar 104. Invalid inputs and insufficient
  running-server options are rejected before interrupting the current take.
- `~lbBloomStop.value` stops this take and cancels its pending load/performance.
  It frees the owned group after already timestamped messages have arrived,
  waits for pending server reads, then returns its buffer IDs and 16-channel
  bus. It leaves the selected server and unrelated nodes running.
- `~lbBloomReady`, `~lbBloomLastError`, and `~lbBloomResources` expose startup,
  failure, and ownership state. The resource event contains server, bus, group,
  buffers, phase, and, after construction, score. Playback captures `s` (or the
  default server when `s` is nil) when called; later default changes cannot
  redirect that take's work or cleanup.

A cold server receives at least 65536 KB audio memory and 1024 wire buffers.
An already running server must advertise those options. The player also queries
its actual memory pool and requires 48 MiB free with a 32 MiB contiguous chunk,
so changing options after boot cannot bypass the memory check. Wire capacity is
checked through ServerOptions; there is no corresponding running-pool query in
this harness. The player never quits a server or kills a process.

The cleanup closure remains registered until its resources are returned, and a
repeated stop recreates cleanup if CmdPeriod cleared its clock. Each replacement
waits for the previous resource event to reach `freed`; stale closures cannot
clear newer state. Natural server group completion triggers cleanup through
`group.onFree` while preserving the score's full release.

SuperCollider 3.14.1's NodeWatcher emits synthetic `n_end` notifications during
CmdPeriod even when `CmdPeriod.freeServers=false`. The onFree callback defers one
clock turn and checks CmdPeriod's era. A synthetic notification therefore cannot
masquerade as natural completion and strand an owned synth while its buffers are
freed. CmdPeriod with global freeing disabled explicitly stops this group;
ordinary CmdPeriod retains SuperCollider's normal global stop behavior.

## Verification on 2026-11-08

The dedicated harness is `tests/lattice-bloom-lifecycle.scd`. It uses
`LB_BLOOM_PROJECT_ROOT`, `LB_BLOOM_TEST_PORT`, and `LB_BLOOM_UNUSED_PORT`; run it
only in a separate interpreter with private PipeWire and dedicated ports. The
private evidence runner uses the existing `tools.studio.runtime.Session` process
and runtime boundaries and launches the pinned `bin/sclang` through
`nix/runtime.nix`. It records input hashes before and after each bounded run.

Both final runs exited 0 with their matching lifecycle-pass marker, unchanged
input hashes, zero server `/fail` replies, and no unhandled error, allocation, or
buffer-UGen warning. Their private audio runtime directories were removed after
the owned processes exited. Final evidence is retained under
`renders/.bloom-lifecycle/`:

- `canonical-20261108T155356/lifecycle.log` and `run.json`: the actual canonical
  score with five source buffers. Bar 104 plays to natural completion with its
  complete release; score duration is 20.883333333333 seconds.
- `fixture-20261108T155356/lifecycle.log` and `run.json`: the same lifecycle with
  three real source buffers and a short probe Score. This separately checks
  dynamic buffer ownership; it is not a musical audition.

The assertions cover setup-only loading, interrupted asynchronous sample load,
cold-start memory and wire configuration, invalid-input preservation of an
active take, running-option rejection, reevaluation, calling a stale stop closure,
repeated explicit stop, natural completion, ordinary/repeated emergency stop,
stop followed immediately by emergency stop, and actual low-memory rejection
when language options incorrectly claim a larger pool. A silent sibling group
and synth survive explicit stop and scoped emergency stop; the latter verifies
the sibling with a fresh server query rather than NodeWatcher's reset state.
Each completed phase checks actual server synth counts, zero remaining owned
buffer/bus allocations, cleared resource state, and every server `/fail` reply.

The initial scoped-emergency failure is retained in
`fixture-20261108T155033/` and the instrumented diagnosis in
`fixture-20261108T155110/`. These exposed the synthetic NodeWatcher completion
above. Earlier fixture attempts also include a corrected test-only server-default
assumption and a corrected probe channel mismatch. They are not final results.

Player SHA-256:
`6e720b0a7174f5ad1743c5d850a6380d284a321bae6dff9f7448c6eda7195ef7`.
Harness SHA-256:
`cc79536af7172f24e70fa2aa58b36865bcf6bf9b7a7adb2918db1916771d885a`.
The matching run JSON records canonical score, form, voices, imported voices,
trace, sample, launcher, and runtime hashes. These checks cover the native live
lifecycle and the selected real passage; they do not claim a full-song live run,
Emacs playback, a supported studio runtime tier, or musical acceptance.
