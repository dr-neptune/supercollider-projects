# Carnatic-inspired flourishes over footwork

The user redirected the initial subdivision experiment toward flourishes only, with the footwork groove dominant. This audition returns to the Lamp Reply's existing drums and changes ornamental hits inside three brief windows.

The source is bars 81–90 at 156 BPM. The first eight bars carry three flourishes, and two following bars expose the landing. Each clip lasts 27.505 seconds with the existing effect release.

| Time in preview | Flourish |
| --- | --- |
| 2.81–3.20 seconds | One beat of five strokes with 3+2 accents |
| 5.89–6.27 seconds | One beat of seven strokes with 3+2+2 accents |
| 11.58–12.43 seconds | Three short three-stroke phrases, separated by one fifth-beat rest |

The ending uses eleven fifth-beat units, beginning 2.2 beats before the downbeat. Its arithmetic is 3+1+3+1+3. These original kit phrases adapt the previously researched rhythmic ideas. The existing kicks and principal backbeats remain at their original times and gains. Only hats, ghosts and quieter snare decorations inside the three windows are replaced. All non-drum event data is preserved.

The new eight-bar passage has 77 drum attacks, compared with 60 in the original and 178 in the previous continuous-subdivision audition. The windows occupy 4.2 of 32 beats. This placement and the chosen strokes are audition choices awaiting listening feedback.

## Listening and reproduction

Audio is in `tracks/same-way-home/renders/karnatic-flourishes-v1/`: `candidate.wav`, `control.wav` and `current-then-flourishes.wav`. The latter switches to the revision at 28.305 seconds. Candidate gain is −0.003012 dB for equal active-passage RMS. No per-section gain compensation is applied.

Run `render.py --project <main-checkout> --work <new-take-directory>` with the project's Python environment. The source export accepts `SWK_MODE=control` or `candidate` and `SWK_SCORE_OSC`. The renderer freezes dependencies, uses the project interpreter and pinned server, and retains compiler logs, OSC, raw audio and verification.

Checks cover preservation of core groove and music event data, exact flourish windows, cadence arithmetic, finite stereo 48 kHz audio, duration, headroom and silent endings. This is a short offline audition. Full-song integration awaits the user's listening response.
