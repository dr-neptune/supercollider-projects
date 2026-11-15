# Same Way Home — full cloud and footwork arrangement

The user approved the 40-second footwork/dub transformation and requested the direction across the complete song, with breathing transitions and a more ornate major feel. The source checkpoint is `188ed3b`. This plan implements that request in a new full-song entry.

## Composition

Use 176 bars at 156 BPM, approximately 4 minutes 43 seconds including twelve seconds of release. The faster clock retains long harmonic spans. F major supplies the tonic, with major ninths, sixths, suspended inversions and occasional B-flat Lydian colour. Flowing ornaments answer the A–E–D motif. Held bass and overlapping cloud voices keep the accepted articulation.

| Zero-based bars | Section | Function |
| --- | --- | --- |
| 0–16 | First light | Spacious major harmony and an intact vocal opening. |
| 16–40 | Footsteps | Vocal cuts introduce the first groove, then develop into the hook. |
| 40–48 | Echo crossing | Eight-bar transition with decaying dub returns. |
| 48–72 | Open street | A brighter, broader groove with piano and melodic answers. |
| 72–88 | High windows | Quiet suspended harmony and sparse ornaments. |
| 88–112 | Through the square | Rhythmic return with contrapuntal detail. |
| 112–128 | Still air | Extended vocal and harmonic breathing space. |
| 128–152 | Homeward | Most developed groove, opening gradually into the sung phrase. |
| 152–164 | Light everywhere | Clear final major-key statement. |
| 164–176 | Door ajar | Gradual instrumental withdrawal and final echoes. |

## Implementation

- [x] Root defines `form.scd`, vocal windows, the integrated `score.scd` and mix routing. Source event durations use quarter-note beats. Samples use seconds for `position` and playback ratios for `rate`.
- [x] Harmony worker owns `harmony.scd`, exposing `~swxTonalEvents` with `pad`, `bass`, `lead`, `piano` events. Chord identity and tonic-major weight must survive the ornamentation.
- [x] Rhythm worker owns `rhythm.scd`, exposing `~swxRhythmEvents` with `kick`, `snare`, `hat`, `ghost`, `chop`, `motif` events. Reuse the accepted cells, vary their placement and density, leave the vocal windows and transition centres open.
- [x] Verification worker owns `checks.scd`, `render.py`, `live-check.scd`. Reuse existing frozen-input rendering and isolated audio supervision, checking full form, passage cropping, source bounds, effect order and lifecycle.
- [x] Render an early major-key transformation passage, then the complete arrangement. Preserve diagnostics and exact source hashes. Check section levels and endpoints, review the score independently, and correct recoverable problems.
- [x] Mirror the new files to the main checkout, save a Git checkpoint, update KOL-13 and the listening state, and deliver the full render with short listening excerpts.

## Interfaces and verification

`~swxBpm = 156`, `~swxBars = 176`, `~swxSections` contains `first`, `last`, `name`, `energy`. `~swxVocalEvents` and `~swxVocalWindows` come from the root-owned form. All event arrays contain absolute `beat`, `duration`, `amp` and optional `pitch`, `pan`, `wet`, `attack`, `release`. `sample` indexes the six buffers. Voice sources occupy 0–3, piano 4, wet motif 5.

`~swxSetupOnly` loads definitions without playback. `SWX_SCORE_OSC`, `SWX_START_BAR` and `SWX_BARS` control offline export. `~swxMakeScore.(first=0,bars=176,bus=16,group=1000,createGroup=true,nextID,bufferIDs)` and `~swxPlay.(first=0,bars=176)` share the performance. `~swxStop`, `~swxReady` and `~swxResources` retain the tested lifecycle contract. `~swxAllEvents`, `~swxFiles`, `~swxAllDefinitions` expose inputs for checks. Passage end time is `0.12 + bars * 4 * 60 / 156 + 12` seconds.

Check notes crossing passage starts, vocal crop bounds, positive holds, intentional drum/bass gaps, mixed SuperCollider arithmetic precedence, ordered bus processors and cleanup after interrupted loads. Check complete finite stereo 48 kHz audio, headroom, clean ending and all transitions. Technical results establish runtime behaviour. The new major harmony and full form await listening feedback.
