# V14 — whole-song level consistency

User reports sudden volume drops/gains throughout the song and requests a
normalized, well-mixed full version. Source:
chat:2026-11-14-whole-song-sudden-drops-gains-normalize.

Diagnosis from accepted V9 stems: groove−19.33dBFS RMS → dub−28.43 →
development−20.04; arrival−33.59 versus groove−19.33. Warp−23.64, return−19.26.
The cue sheet simultaneously drops core1→0.22, music1→0.75 and thins the
arranged counterpoint at dub; the return from dub reverses that change. Short
12–25ms gain ramps make these differences abrupt. One-beat kit cutouts and
the pre-return full mute introduce further localized level loss. A single
normalization gain cannot remove internal differences. V9 measured−18.8LUFS,
10.5LU range,−3.2dBTP with pinned FFmpeg.

Audible question: can the sections retain their distinct textures while keeping
a steady listening level? Numerical targets below are assistant choices,
technical checks do not establish a good mix.

Re-render the existing printed native fugue and core/shaker loops through the
same native DSP. No notes, instruments, samples, tempo, pitches or filter/warp
character changes. Preserve phase/rate clock. Rebalance section level cues:
arrival more present, dub less attenuated, warp compensated, development/return
slightly restrained. Relax the single-beat gain cuts and pre-return total mute.
Lengthen only gain smoothing to180/220/300ms for core/shaker/music and300ms FX.
Bring the existing kit up during the last two arrival bars with32 small gain
cues; the rhythm clock/attacks remain those of the same loop. A one-bar fade
to0.45 still left a5.02dB arrival step in the second trial; the final two-bar
fade reaches0.88 at the normal groove. Dub core floor0.62/0.66.

Use accepted V12 warp tape gesture at its existing placement, adjusting overall
level to the new mix. Carry provisional V13 gentler dub gesture into this full
audition; its separate sound has not been accepted. No V10/11 sources. Integrate
by two-bar music/drum duck envelopes and existing printed tape signals, keeping
stereo/timing and restoring the new foundation exactly outside those windows.
The first full trial found a4.86dB bar-to-bar step inside the warp gesture:
ride the entire first image down1.6dB and its quieter answer up1.4dB with smooth
linked fades. This changes volume only, retaining its accepted tape motion.

Measure first, render the actual native full foundation, make an eight-bar
matched A/B for the problematic groove→dub boundary, then export/check the
entire96bar/185.135s preview. Normalize the final master with one constant gain
toward−18LUFS with at least1.5dB true-peak headroom; no fast AGC, peak limiter or
blanket compression. Keep original attacks/dynamics. Aim for active-section
RMS gaps≤4dB and adjacent active-bar average changes≤4dB, overall range≤8LU.
Keep introduction/dissolve/tail free to fade naturally.

Freeze source recordings, cue sheets, sketches, runtime and exact tool hashes.
Check exported controls, buffers/rate times, unchanged note-source/map hashes,
additive stems, bounded transition edits, original-tape identity before gain,
source and output hashes, stereo48k format/duration/finiteness/headroom/tail,
whole-song loudness/bar/section metrics and comparison level match. Recheck the
V9 master/entry/score and accepted warp alternatives. No live runtime change;
do not claim V9's separate note-export tests were rerun. New full mix remains
an audition pending listening; keep accepted checkpoint and all previous takes.
