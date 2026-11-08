# Native Orca lab

The 90 × 55 patch was auditioned and promoted byte-for-byte to the main
Lattice Bloom program. This preserved sketch requires the receiver to support
`/m [degree, velocity, algorithm]` and `/a [algorithm, index]`.

The hook keeps the main patch's exact two-bar attack pattern: frames
`0, 3, 6, 8, 11, 14, 16, 22` modulo 32. Its initial eight degrees are
`0, 4, 6, 2, 1, 0, 4, 6`, retaining the original D5–A4–C5–F5–E5–D5–A4–C5
hook under the agreed Dorian mapping. The musical choices below are an assistant experiment,
pending an in-context listening pass.

## What actually drives the music

- `F` gates a lowercase `i8`, so the melody advances on hook attacks rather
  than every clock tick. `T` reads an eight-cell phrase.
- A separate lowercase `i7` advances once every two bars. `V` publishes its
  value, `X` places it at a lowercase `p6` input, and `P` rewrites one of the
  six interior phrase cells per two bars. The first and last degree anchors
  stay at 0 and 6; the initial write matches the existing cell, preserving the
  whole first hook. `Q` reads that persistent ring and `G` projects it into
  the melody reader. Projection sees a write on the following frame; this is
  intentional. Degrees always stay in `0..6`.
- `V`/`K` distribute the hook flag, degree, accent, algorithm and modulation
  index. Orca clears its variable dictionary each frame; temporal memory lives
  in the `I` feedback cells and `P` ring, rather than in `V` itself.
- The bass reads the latest melody degree through `V`, while its 3-in-13
  Euclidean rhythm interlocks with the kick's 5-in-16, hat's 7-in-12 and
  glitch's 2-in-9. The backbeat remains on beats 2 and 4.
- Algorithm selection follows `00110022`, one table step per two bars:
  four bars of algorithm 0, four of 1, four of 0, then four of 2.
  The matching index table is `12,14,20,20,12,16,26,26`. This proposes a
  round opening voice, a firmer answer, a return, and a brighter turnaround;
  the six-operator engine defines the actual topology. Melody velocities
  cycle through `19,22,20,18`, one value per bar. All note-lane velocities
  remain between 11 and 22.

## Reproduction and transport

No random operator or self-command is used, so a fresh load is deterministic
without a random seed. A nonzero start or seek **must silently execute the
patch from frame 0 to the destination**, or restore a matching complete grid
snapshot. Setting only `orca.f` cannot reconstruct the `I`/`P` state. Plain
pause/resume retains that state. Native frame changes can intentionally retain
the current edited grid and memory; reload the source for a fresh replay.

The native `/t` contains the sixteenth-note step; the project's existing
startup/compiler wrapper supplies the absolute frame and BPM.

## Sources and checks

Explored the actual [orca-examples repository](https://git.sr.ht/~rabbits/orca-examples)
at commit `da9f09eeab23eb9d61d735042ee3ab81c2598182`. Relevant examples:
`basics/g.orca`, `basics/i.orca`, `basics/v.orca`, `benchmarks/rw.orca`,
`misc/if+else.orca`, `misc/arpeggio.orca`, and `setups/sequencer.orca`.
These informed the operator techniques; this grid and its musical data are
new. The example repository is MIT licensed, copyright Devine Lu Linvega.

The pinned Orca core (`223e45c84db14cb77fb1d31e29a3ad94652080d8`) compiled
1,024 frames into 2,886 packets: 1,024 clock, 64 macro, 256 melody, 320 kick,
597 hat, 237 bass, 228 glitch, 32 chord and 128 snare packets. The project
compiler's trace is `/tmp/orca-native-research-nYNOei/lab-1024.json` with its
adjacent TSV. A temporary VM harness checked 4,096 frames twice: 11,542 packets,
identical traces, the exact hook rhythm, clock before musical packets on every
frame, and constrained values/velocities. Disabling the state `I`, `X`, `P`,
`Q` or `G` independently changed 31, 28, 27, 47 or 27 of the first 64 melody
degrees respectively, confirming that each mechanism affects the output.

Sketch SHA-256: `0e7541b20d4c9a05b175fb89b0fb6af28eaa6096f5fa0d14481f80072e6c9f84`.
The operator study itself rendered no audio. The integrated FM listening files
and live packet comparison are recorded in `../docs/experiment.json`.
