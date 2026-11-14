# Fugue in the drums' ghostly space

User source: `chat:2026-11-09-v7-fugue-separate-reverb-minus1db-rainbow`.
V7 still feels spatially separate. User suggests ghostly treatment on the fugue,
a little reverb, about1dB lower and Rainbow Machine delay. V7 drum body/level
has not been accepted. Keep that drum stem as this audition's control, and keep
accepted notes, slosh motion, groove and basic fugue sound.

Audible question: does the fugue now inhabit the same ghostly space as the beat?
Fugue bars5–12,132BPM, same processed V7 audio. Add3s to both reference and
candidate endings for the new effects' release, total25.135s. New effects start
from rest at this excerpt; no claim of preceding full-song effect state.

Reuse native project character: the dark3.1s JPverb room/filtering from HTS dub
V4 and primary/octave cross-feedback from Between Two Steps' Rainbow network.
This is an original native Rainbow-inspired effect, not a hardware pedal model.
No plugin/library/sample acquisition. Adapt tracking/secondary/echo times from
120 to132BPM. Main delay slowly detunes by about5–8cents; the quiet secondary
is an octave up. Small magic blooms at four/eight-bar endings; no played-note,
note-onset, duration, articulation, oscillator or dry tone rewrite.

Assistant settings: music send band220–3200Hz; primary feedback0.55+magic*0.32,
cross-feedback0.08+magic*0.12 and0.45;85/120ms pitch windows, seeded64192,
magic0.14→0.34/0.40 at phrase endings. Dark primary240–3100Hz and
secondary330–3000Hz. Room3.1s,24ms predelay, damping0.73/size1.8 with the HTS
V4 dark filtering. Room receives music plus a small0.04 drum send; the drum's
direct waveform stays fixed. Duck wet returns modestly around hits/playing.
New room and Rainbow active RMS calibrated to−17/−19dB below the previous
fugue, respectively. Then trim the entire fugue-plus-added-effects layer to
exactly−1dB active RMS versus V7 before uniform full-mix playback matching.
This treats1dB as a bus balance target; the direct-only fader is reported
separately because returns contribute energy. Room contains the small drum
send and is therefore labelled shared, not isolated fugue-only reverb.

Approaches considered: reducing the fader alone doesn't test spatial cohesion;
replacing the source reopens an accepted sound. Use the requested small family
of level/reverb/pitch-delay adjustments on exact current audio. Keep rendered
returns as separate stems for later fader adjustments without another synthesis
run. A−1dB gain-only control is retained, matched in playback level.

Compile/render actual native processing through bin/sclang and filtered Nix
runtime. Freeze audio/code/runtime/accepted-note/model sources, preserve logs.
Check actual one-node controls/buffer cleanup, original reference/drum/music
identity before gains, accepted hashes, finite effects, additive stems, actual
combined−1dB ratio, target return ratios and comparison match. Stereo48kHz,
expected25.135s duration including10.24s tail, headroom/quiet ending; inspect
late-return levels before the final0.6s fade/0.2s zero hold. These fades affect
only new wet returns. No full-song/live integration or musical acceptance claim.
