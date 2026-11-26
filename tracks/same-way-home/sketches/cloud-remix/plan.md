# Same Way Home cloud integration

The user accepted cloud-pass-v5 and requested the same treatment throughout the complete song. The target is 128 bars at 116 BPM, with a twelve-second final release, approximately 4:37.

## Implementation

- Root adapts the existing shared live/offline score builder in `score.scd`, with approved voices in `voices.scd` and the accepted preview gain compensation.
- The composition task builds `form.scd` with longer connected melody and bass across every section, retaining the original pad, piano, drum and vocal material. Bars 9–20 retain the approved notes and effects settings.
- The verification task builds `checks.scd` for phrase acceptance, retained material, ranges, routing and sustained bass releases.
- The rendering task adapts `render.py` and `live-check.scd`, freezing dependencies and exercising private-server playback.

## Arrangement choices

The lamp opening introduces the new sound quietly. Broader upper-register phrases lead into the complete voice. The contrasting middle gives piano and soft vocal grains the foreground. Longer melodic arcs and additional height make the final return bloom. The closing phrases lose density and resolve through the existing open-D harmony.

These extensions are compositional choices made under the user's full-song instruction. The approved cloud passage defines the sound and phrasing reference.

## Verification and delivery

Check the approved phrase and all inherited pad/piano/drum/vocal events. Verify bass gaps and continuous changes, finite synthesis, output headroom, complete duration and ending. Exercise loading interruption, reevaluation, stop, natural completion and emergency cleanup on an isolated server. Render the complete stereo WAV and listening MP3, record source hashes and results, update KOL-13 and save a local Git checkpoint. Deliver the full audio in chat.
