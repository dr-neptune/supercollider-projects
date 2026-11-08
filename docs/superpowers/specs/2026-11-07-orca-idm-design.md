# Lattice Bloom

The user requested Orca synchronized with SuperCollider and an original track,
then specified generative IDM. The implementation stays in a separate track
folder and reuses the existing AM voice, round bass and circuit drums.

Orca owns the clock and the triggers. Local OSC carries the sixteenth-note
position and independently cycling drum/note lanes. SuperCollider maps their
values into a harmonically constrained arrangement and plays each received
event, with no competing sequencer clock. Pausing Orca therefore pauses attacks.
This is preferable here to two clocks set to the same BPM, which can drift, or
MIDI, which would require a separate virtual-device setup.

Assistant choices: title Lattice Bloom, 116 BPM, D Dorian with contrasting
voicings, and 64 bars: 8 opening, 16 groove, 8 breakdown, 16 fractured groove,
8 return, 8 dissolve. Preserve instrument attacks; vary density, note length,
register and tempo-related echo. The user's listening response decides fit.

A single launcher opens a dedicated Orca window and a dedicated SC interpreter
and server. It must preserve other sessions, use separate UDP ports and clean
up only its own processes. Reevaluate, loading interruption, natural completion
and emergency stop must release the track's listeners, nodes and audio buses.

Use the exact pinned Orca core to compile the same patch into an event trace
for offline audio, and use the same SC event-to-synth function live and offline.
First audition: bars 9–16, including the full effect tail. Then render the
complete draft and verify its duration, stereo format, finite signal, headroom
and ending. Record current source hashes and actual checks in KOL-16.

Latest direction: preserve a stronger two-bar hook while making phrase lengths,
inner-note rewrites and turnarounds more ornate. The sourcehut examples inform
native I/X/P memory, Q/G projection, V/K sharing and F/T gating. The hook's two
anchor notes remain fixed. A six-operator native FM voice replaces the main AM
lead for the new audition; Orca selects parallel stacks, a cascade or a bounded
feedback network, plus modulation index and velocity. An AM comparison retains
the same note trace. Native nonzero starts require a silent preroll from frame 0.
