# Peak focus V2 — listening revision

The accepted full song was backed up first in Git commit **006d44b**. This
revision implements the proposed focused experiment around2:29. The earlier
3:30 arrangement, short hinge and their source files remain unchanged.

## Listen

- A — accepted mix: `renders/things-that-answer-peak-focus-v2-a-current.wav`
- B — peak focus: `renders/things-that-answer-peak-focus-v2-b-focus.wav`
- Full revised3:30: `renders/things-that-answer-full-song-peak-focus-v2.mp3`
  and `.wav`.
- Saved playable source: `sketches/peak-focus-v2.scd`. Use the existing project
  helper's `C-c r` / `C-c C-s`; default version is focus.

Both comparison files cover eight bars from **2:25.18 to2:41.73**. The foreground
sentence arrives **4.14seconds** into each clip. They have identical8ms entry and
350ms exit fades. No gain compensation is applied: both use gain1.0, with only
0.0006dB difference in passage RMS. These are excerpts of continuous full renders;
the shared exit fade is not presented as the song's natural ending.

Listening question: **Does B bring the phrase forward without losing momentum?**
The user approved this experiment direction; musical acceptance of B is pending.

## Exact change

Only the key and paper events starting at beats288–304 have their gain multiplied
by **0.70 (−3.10dB)**. Their samples, cuts, attacks and times are preserved,
including the doubled peak accents. Glass/Solresol notes, phrasing, harmony,
footsteps, frozen street cells, hinge, form and open reply space are unchanged.

A quiet additional reverb return reads the existing foreground stereo bus and
is placed after the original room. The return has35ms predelay,220Hz high-pass,
4.8kHz low-pass,1.8s reverb and1.25 stereo width. Its gain moves gently between
0.025 and0.10 near the word gaps, then fades to0 and frees itself after the peak.
The original dry path and main room remain intact. These exact settings are the
assistant's choices for the authorized audition. No new sample or engine.

The baseline contains the same extra return at zero gain. Its rendered PCM is
**identical to the accepted full-song WAV**. The focus render is identical before
the new effect starts. After the return ends, the maximum remaining numerical
difference is1.61e−7. This establishes a localized comparison rather than a new
performance of the whole song.

## Verification and reproducibility

Actual pinned SuperCollider/FluCoMa NRT renders were compiled from frozen inputs.
Both full WAVs are finite, non-silent stereo48kfloat, with210seconds of music and
release after removing32 extra silent server frames. Full focus peak is−2.88dBFS;
final200ms and the accepted hinge gap are silent. The320kbps MP3 decodes to
exactly210seconds with peak−2.88dBFS and a clean ending. Comparison peaks are
−4.95/−4.97dBFS. No normalization or limiting was added.

The new score contract failed before implementation and then passed. It checks
retention of the original events, localized gain changes, duration, unique node
IDs and effect ownership with default and alternate runtime allocations. The
original complete-song contract also passed again. A separate OSC audit checks
all original voice counts are retained, the baseline return is silent and all
return gains are bounded. Source/audio hashes and actual logs are recorded in
`peak-focus-v2.json`; frozen sources and raw renders remain in its run directory.

Fresh read-only review found no important production defect. It identified minor
coverage limitations in existential event matching and alternate-ID assertions;
the independent voice-count/zero-return audit and unchanged baseline PCM provide
additional evidence for this specific render. These are not claims of exhaustive
testing of future edits.

The initial lifecycle test's active-effect injection used an Event property
instead of its stored group key and failed before natural completion. The harness
was corrected to explicit key access; its failed log is retained separately.
The corrected run passed loading interruption, reevaluation, explicit stop with
the new return active, natural completion of the full 210-second score and
emergency stop with an active return. All owned synths, seven buffers and the
six-channel bus allocation were released; the private audio runtime was removed.
No engine/launcher change or new Emacs desktop test is claimed.

Export with `TTA_PEAK_SCORE_OSC`; choose `TTA_PEAK_VERSION=baseline` or`focus`.
Use the checkout launcher and filtered `nix/runtime.nix` server, stereo48kHz
floating-point WAV and32-frame blocks. The new return owns no extra buffers/buses
and belongs to the track's existing group.
