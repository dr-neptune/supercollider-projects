# More forward, fuller drums against the fugue

Feedback source: `chat:2026-11-09-v6-better-drums-still-7-fugue-10-thicker`.
User says V6 feels better but is still too far back: fugue feels 10, shaker/drums
7; maybe drums need to be thicker. This is improvement feedback, not acceptance
of V6's exact level. Accepted motion, groove, notes and fugue sound remain fixed.

Audible question: does a fuller, more forward drum bed balance the fugue?
Same eight bars, fugue5–12,132BPM,0.35s entry and existing7.24s release. Use the
rendered V6 mix/music/shaker as source; their difference yields the remaining
processed kit, including the previously documented small shared-bus interactions.
No new sample/engine, note, trigger, timing or reverb changes. Original fugue
performance stays the control; relaxed-phrasing preference remains open.

Assistant choices: whole kit+4dB, shaker another+6dB relative to V6. Preserve
the dry kit path. Add a parallel85–2400Hz body layer derived from the non-shaker
kit: linked stereo compression (threshold0.035, slope0.28,12ms clamp/160ms
release), gentle tanh drive5, makeup2.8, blend0.65. A20ms/80ms entry/exit envelope
affects only this return. The shaker bypasses the body processor, retaining its
accepted intra-stroke motion and dynamics. These exact faders/processing values
are audition choices, not user-approved musical decisions.

Compared approaches: raising the kit alone addresses prominence but may leave
the same short body; replacing samples adds a new source question. Audition the
existing kit with a parallel body and forward faders. Retain an otherwise
identical gain-only control, matched to the body candidate for optional diagnosis.

Compile/render the native processor with bin/sclang and filtered runtime. Freeze
source audio/code/runtime and preserve logs/failures. Verify source/output and
accepted-note/model hashes; music/reference identity, unchanged dry-path and
shaker waveforms apart from prescribed gains; summed stems, actual native node
controls and buffer allocation/free. Match active full-mix RMS to V6, report
uniform comparison gain and peak ceiling. Check stereo48kHz, finite non-silent
samples,22.135s duration, expected entry/release, headroom/clean ending. Check
body-band energy and crest change as measurements, not proof of musical success.
No full-song integration or live lifecycle claim. Keep all takes; deliver actual
in-context audio and one balance question, then record the user's response.
