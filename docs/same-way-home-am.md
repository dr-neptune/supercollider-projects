# Same Way Home — AM lead arrangement

The main `pieces/same-way-home.scd` score uses the selected AM lead and upper
counterline throughout its 72 bars. It retains the lamp-backed DiffSinger intro,
later vocal returns, synthetic drum kit and rushes, and the round mono synth bass
with the linked kick/bass rhythm.

Use the project Emacs helper and `C-c r` to restart and play the saved score.
The preceding guitar interpretation remains available by setting
`SWH_LEAD_VOICE=guitar` before loading the file. `SWH_AM_LEVEL` changes only the
AM-channel gain; its default is `1.6972`, as in the selected eight-bar audition.

The reusable voice is `pieces/same-way-home-electronic-voice-am.scd`. Two sine
carriers receive positive audio-rate gain modulation, at ratios 1.501 and 3.001
to the played pitch, blended 70/30. The note has an 8 ms attack and 0.72-second
release. Modulation depth and the low-pass filter settle during the note. A small
detuned saw layer and low sine retain body, followed by soft drive and the song's
shared delay/reverb.

The sound matches the selected motif's oscillator and effect settings. AM gain
is reduced 3 dB during the intro, lamp and arrival passages, and 1.5 dB during the
higher vocal return at bars 57–60. These are mix choices for keeping the singer
clear. Notes, entrances and harmony retain the existing arrangement.

The score owns the intro vocal buffer through the same delayed cleanup path as
the later vocals, allowing queued voices to finish reading before buffers are
released when playback is interrupted.

Full recording: `renders/same-way-home-am-full.wav`.
Passage checks: `renders/same-way-home-am-opening.wav` and
`renders/same-way-home-am-swell.wav`.
Exact source hashes, recording offsets and verification results are recorded in
`samples/same-way-home-am-full.json`. Listening recordings follow the repository's
ignored-render policy.
