# Calm bowed body: full-song checks

The user accepted the gentler KOL-46 bowed-pad audition and requested the whole
song. KOL-47 promotes that source into the existing 104-bar form. The added stereo
bus is `base+14`/`base+15`, inside the player's existing 16-channel allocation.
The fixed Ab2 floor remains separate. Original pad pitches and envelopes supply
the new bodies; D natural receives zero added amplitude and MIDI 72 upward
receives the accepted quarter-weight taper.

`tests/lattice-bloom-bowed-full.scd` checks actual canonical Scores without
booting a server. It independently reads the native 1664-frame growth trace,
checks its 60 shared-budget fields, and checks every expected growth/harmony-field
update against each bowed node's actual envelope lifetime. It uses a nondefault
bus (48), group (7000), buffer IDs, and a supplied node-ID allocator. It does not
call the production weighting/growth helpers to derive its expected values.

The full Score has 74 original pads, exactly 74 matched calm bowed bodies, and
553 growth controls. Each body retains its source pad's pitch, pan, attack,
hold, release, and resumed phase, uses supplied `bufferIDs[3]`, and writes to the
owned bowed bus. The source floor stays singular and receives no bowed body.
Controls target live owned node IDs, remain inside passage bounds, and preserve
the native field's bounded activity. The test also verifies section levels
`0, .25, .45, .50, .12, .70, 1, .40`, the bar 77 rise, bar 101 reduction to .16,
bar 103 reduction to zero, and correct initial levels in late previews.

Checked ranges (all include the complete 17.2-second release):

| Bars | Bowed bodies | Growth controls | Score seconds |
| --- | ---: | ---: | ---: |
| 1–104 | 74 | 553 | 364.216667 |
| 1–8 | 8 | 36 | 44.216667 |
| 57–64 | 11 | 35 | 44.216667 |
| 77–88 | 13 | 60 | 57.550000 |
| 81–88 | 10 | 37 | 44.216667 |
| 101–104 | 5 | 15 | 30.883333 |
| 103–104 | 5 | 5 | 24.216667 |
| 104 (oversized request clipped) | 5 | 5 | 20.883333 |

Invalid indices/counts are rejected. Supplied buffers and groups are not
reallocated by the Score, and natural completion frees the supplied group.
Changing `~lbBloomBowedEnabled` alone cannot change an already loaded form:
loading with false produces no bowed bodies, and reloading with true restores
all 74. Default loading enables the accepted addition.

## Evidence from 2026-11-08

Both final runs exited 0, retained unchanged before/after input hashes, and used
exactly the same source/sample/runtime inputs:

- `renders/.gentle-full-lifecycle/behavior-20261108T170654/behavior.log`
  contains `LATTICE_BLOOM_BOWED_FULL_CHECKS_PASSED`.
- `renders/.gentle-full-lifecycle/lifecycle-20261108T170706/lifecycle.log`
  contains `LB_BLOOM_LIFECYCLE_PASSED`.
- Each directory's `run.json` records every source/sample/runtime hash, the
  private audio runtime, dedicated server ports, and the process result. These
  include `parts/gentle-bloom.scd`, `parts/calm-bowed-pad.scd`, and both growth
  trace files. The retained private `run-private.py` reproduces either run with
  its `behavior` or `lifecycle` argument.

The canonical lifecycle run used the existing dedicated-server harness and
pinned `bin/sclang`/filtered `nix/runtime.nix`. It exercised loading interruption,
reevaluation and stale stop closures, repeated explicit/emergency stop,
stop immediately followed by emergency stop, invalid-input preservation,
cold-start memory/wire configuration, running-option rejection, and the actual
small-memory-pool guard. Bar 104 included five added bowed bodies and reached
natural completion after its full release. Every completed stop returned owned
bus and buffer allocations to zero. The unrelated sibling group/synth survived
explicit stop and scoped emergency stop with global freeing disabled.

There were zero server `/fail` replies, unhandled errors, allocation failures,
or buffer-UGen warnings in either final log. Private runtime directories were
removed after the owned processes exited. No player, server-option, launcher,
engine-package, or Emacs changes were required. Earlier behavior runs at
`170615` and `170636` diagnosed and corrected a test-only SC comparison
precedence error; they are retained and are not passing evidence.

Key SHA-256 values:

- Behavioral test: `3c8cb535f39c54f4b6a4a69fdb4bd65df2af77e91827c317c44e9f05c282748c`
- Canonical score: `fc2c4bf4be85a878a5649930f46065d97735dc3345a86bf0ce00608449269bb5`
- Gentle form wrapper: `deb2c3381cc8e9b6c9c28bba0d9cc4192e7b80ae7288c7dde139f5b024aa83f6`
- Calm source: `704557044a694e2f599262cd33db2f4a9b1bb368345abda14735683769362855`
- Behavioral log: `d34318efd7ee3708b240efa17470210949cf311d035809961daff70325da6d96`
- Lifecycle log: `ac7c29aab232987564a44ae0051bc825287a86f2f6c59898780729ef94ac8341`

These are structural and scoped live-lifecycle results. They do not claim a
full-song live run, a studio integration/runtime tier, Emacs playback, or musical
acceptance of the new full-song render. Whole-song audio verification belongs
with the integrator's rendered artifact.

## Additional dense live passage: timing limitation

One additional bounded private run played the actual bars 81–88 Score through
natural cleanup, including the full release. Evidence is retained in
`renders/.gentle-full-lifecycle/bloom-load-20261108T171322/` (`load.log`,
`status.csv`, `metrics.json`, `run.json`, and the private recording). Inputs
remained unchanged. The server ran at nominal 48 kHz with SC DSP blocks of 64
samples and JACK driver blocks of 1024, using 65536 KB memory and 1024 wire
buffers. No core music, DSP, launcher, or device settings were changed.

This run reached seven simultaneous bowed bodies and seven glass voices. Across
144 active-passage status replies, mean reported average CPU was 77.21%, maximum
average CPU was 100.01%, and maximum reported peak CPU was 102.30%. One timing
warning appeared: `late 0.138909139`. No server `/fail`, allocation, buffer-UGen,
or explicit xrun/underrun marker was logged. Status actual-rate estimates ranged
from 34754.7 to 48075.5 Hz.

The four-channel private recording contains finite main stereo output (peak
0.30225) and finite nonzero bowed-bus stereo output (peak 0.02043, RMS 0.00395),
confirming the added route produced signal. However, the recording contains only
36.821333 seconds of audio for the 44.216667-second Score. It therefore does not
establish reliable realtime delivery of this dense passage. The load runner
returned 3 because it detected the timing-warning marker; the SC probe itself
returned 0 after verifying natural cleanup. Both the main take and recording
resources returned to zero nodes, buffers, and bus allocations, and the private
audio runtime was removed. No additional performance was attempted.

The earlier structural/lifecycle checks remain valid within their stated scope.
Dense Bloom playback in this environment has a demonstrated timing/headroom
limitation; the offline full-song render is separate evidence. Eight-second
private mix and bowed-bus excerpts are retained only as signal-path evidence,
not as a new listening approval or complete realtime audition.
