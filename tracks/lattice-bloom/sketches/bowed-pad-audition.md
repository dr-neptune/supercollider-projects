# Bowed pads with shared growth — KOL-46

The user chose bowed warmth with interdependent motion after accepting the
full six-minute song. This is a separate listening alternative; its audio has
not yet been accepted or integrated into the main score.

Listen to the eight-bar bloom, bars 81–88, at 72 BPM. The handoffs begin around
2.02 seconds, then 7.85, 13.68, 19.52 and 25.35 seconds. A present bowed body
and a wider grain surface gradually trade prominence between chord tones.
The existing vowel envelopes and pitches supply the shape of every new body.

- Candidate mix: `../renders/lattice-bloom-bowed-pads-candidate-mix-v2.mp3`
- Control mix: `../renders/lattice-bloom-bowed-pads-control-mix-v2.mp3`
- Candidate pads alone: `../renders/lattice-bloom-bowed-pads-candidate-pad-solo-v2.mp3`
- Control pads alone: `../renders/lattice-bloom-bowed-pads-control-pad-solo-v2.mp3`

The two full mixes have matching active RMS .063050747. Control gain is
+0.54343 dB; candidate gain is +0.21844 dB, so the candidate receives 0.325 dB
less compensation. Each solo retains the gain of its corresponding full mix.

Both are the same independent passage reconstruction, with four bars of
pre-roll rendered before the audible crop and the full release retained.
They are not exact crops of the earlier full-song waveform. All four files
are 44.217333 seconds, stereo 48 kHz float WAV with MP3 listening copies.
Full-mix peaks are -9.51 dBFS; all samples are finite and endings are silent.

The new source is the existing credited CC0 Ironface loop, root
130.808230907031 Hz. Native GrainBuf uses long overlapping grains, small
pitch drift, slow source-position wander and bounded filtering. No new
plugin, download or runtime change is involved. Exact settings are in
`../docs/bowed-pad-audition.json` and the saved voice definition.

The separate native Orca grid emits five activity weights every 28 frames
(seven beats). Their sum is always 35. Mapping those weights to the sorted
current chord pitches makes activity slip against eight-beat harmonic fields;
2.5-second smoothing turns each handoff into a gradual change. This is a
constant control budget, not a claim of constant acoustic power.

Independent review decoded all four actual OSC scores: the control and
candidate differ only in thirteen bowed amount controls; solos remove only
non-pad source instances. At most seven bowed instances overlap and every
activity update targets a live node. Subtracting pad solos from full dry
diagnostics gives an unchanged non-pad backing within 2.24e-8 peak.
The native grid test passes timing, all five states, constant budget,
deterministic replay, trace agreement and editable-cell causality.

Frozen music, samples, runtime recipes, exact commands, OSC, six-channel raw
audio and logs are under `../renders/.kol46-bowed-pad-v2/`. The exact accepted
recording and slice used for gain matching are retained in
`level-reference.json`; its SHA matches the accepted full render. The first
failed attempt is preserved separately under `.kol46-bowed-pad-v1/` (string
identity validation corrected to value equality; no audio server booted).

Broad Python discovery also encountered three errors in concurrent,
untracked `test_bts_v3_adapter.py`: missing `Adapter.expected_duration` and
unknown `between-two-steps-v3` adapter contracts. These are outside this pad
audition and were left untouched. Exact test names and the retained log are
in `../docs/bowed-pad-audition.json`. No full-suite pass is claimed.

To make a distinct take, run `render-bowed-pad-audition.py --revision v3`
with the existing NumPy/SoundFile Python environment. It uses the project
launcher and frozen filtered runtime, and keeps earlier evidence. This is an
offline prototype: no full-song live/Emacs/lifecycle or shared studio tier is
inferred from these checks.

Listening question: does this give the pads a fuller living texture while
keeping the warm, open identity and the glass melody clear?
