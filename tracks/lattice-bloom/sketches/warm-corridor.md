# Warm corridor — KOL-42

New listening material following the user's request to retire the previous
composition. The new image is an infinitely large corridor expanding in
every direction except downward, very warm and evoking infinitude.

## Listen

`../renders/lattice-bloom-warm-corridor-eight-bars.wav`

Eight bars at **72 BPM**, with 0.35 s lead-in and 17.2 s of release:
**44.217 seconds** total. Piano first appears at **1.183 s**. Harmonic
openings begin around **7.017, 13.683 and 20.35 s**; the second melodic
statement reaches higher while the reflections spread outward.

The musical interpretation is a stable low A-flat acting as a floor,
with upward-opening upper harmony and stereo depth. The preview is
stereo; no literal vertical spatialization is claimed.

## Fresh composition

The old hook, chord progression, drum pattern and tempo are not used.
The assistant's new choices are A-flat Lydian, a sparse sampled-piano
arch and overlapping vocal-cycle harmony, with no percussion.

- Floor: A-flat2 (MIDI 44), fixed pitch and centered.
- Initial upper voices: C4 / E-flat4 / G4 / B-flat4 / D5.
- One voice at a time opens upward: C4→F4, E-flat4→C5, G4→G5.
- B-flat4 and D5 carry through. Changes overlap gradually.
- Melody: C5–E-flat5–B-flat5–G5–F5–E-flat5, then
  C5–E-flat5–B-flat5–D6–C6–B-flat5. The ending remains open.

Native Orca generates twelve sparse melodic attacks and four harmonic
field events. Its bang-driven counter advances only on notes. The layout
builder includes a cell-overlap guard; repeated native executions produced
identical traces. This first theme test uses a fixed phrase, without the
old predictive-drum mechanism or Brownian kick layer.

The piano is an existing sfizz-rendered Salamander D5 recording from
Same Way Home. Harmony reuses prepared UW/AA voice cycles and the
breathing-chord technique from Between Two Steps. Exact credited copies
are in `../samples/warm-corridor/`; no new voice inference or library.

The space develops existing project JPverb/early-reflection techniques:
8.5 s T60, dark damping, long asymmetric echoes, gentle saturation and
room width growing from 0.70 to 1.45. A same-pitch piano reflection follows
at +1.17 s; a quieter octave-up reflection follows at +2.83 s. There are
no octave-down reflections. The low floor bypasses the room feed.

## Rendering and evidence

`warm-corridor.scd` is an **offline listening sketch**. Export through
`LB_CORRIDOR_SCORE_OSC` with this checkout's `bin/sclang`, then render
with the pinned `scsynth -N` through `nix/runtime.nix` / `devShell`, at
48 kHz float WAV with six output channels. Channels 0/1 are the mix,
2/3 the diagnostic dry reference, 4/5 the room. No live server is booted.

Native source: `warm-corridor.orca`, laid out by
`make-warm-corridor-orca.py`; the existing pinned native compiler exports
128 frames at 72 BPM. Saved trace: `../docs/warm-corridor-trace.tsv`.

Metadata, exact events, samples/credits, native core/source/audio hashes
and actual checks: `../docs/warm-corridor.json`. Frozen sources, compiled
trace/OSC, logs, raw audio and export script:
`../renders/.kol42-warm-corridor/`.

The actual offline render passed: exact note/field timing, fixed lowest
register, upward-only harmonic changes, finite stereo 48 kHz float audio,
expected duration within one 64-sample NRT block, headroom and zero final
half-second. Mix peak **-11.68 dBFS**; active-body RMS **0.052**. A gentle
four-second excerpt fade finishes the long release. The diagnostic dry
reference uses the same gain and is not a separately normalized comparison.

This is an uncommitted new composition sketch, with previous versions and
main entry point preserved. No full-song, live Orca, Emacs or live
reevaluation/emergency-stop result is claimed. Musical fit awaits the
user's response: does this evoke warmth and boundlessness with a floor?
