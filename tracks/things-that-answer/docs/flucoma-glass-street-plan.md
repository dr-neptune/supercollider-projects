# FluCoMa glass to street listening pass

The user approved adding FluCoMa and hearing the proposed glass-to-street
transformation. Preserve the existing eight-bar sketch as the baseline. Use the
same samples, seven-note sentence, note onsets, object scene and short room.

- [x] Add the pinned official FluCoMa 1.0.10 Linux x64 release to Nix packaging
  and both server-plugin and language-extension paths. Preserve the concurrent
  filtered runtime work and existing ARM package evaluation.
- [x] Add a separate listening sketch that retains glass impacts and uses
  FluidAudioTransport to morph the ringing body toward the existing bus sample
  over bars 5–8. Account for the processor's 1024-sample latency explicitly.
- [x] Render baseline and transformed versions of the same passage at comparable
  levels, with enough release. Keep the earlier previews intact.
- [x] Verify installed classes and plugin processing, audio channels/duration,
  finite non-silent samples, headroom, word onsets and endings. Test the new live
  sketch's lifecycle and confirm the new runtime through Emacs on the desktop.
- [x] Save exact settings, sample/source hashes, previews and checks in Linear.

Musical choices for this pass: retain a pitched glass anchor and the first
25 ms of each impact, introduce the morph gradually over the final two
statements, and gate the street input with each syllable. This is a texture
transformation around the existing sentence; no new Solresol translation is
assigned to the resulting spectral material.

The official SuperCollider example uses windowSize 1024, hopSize 64, fftSize
2048. FluCoMa reports latency equal to windowSize. Start transformed nodes early
by that latency and delay the dry branch to keep attacks on the original score
times. The source API research and successful NRT smoke checks will be preserved
with the listening evidence.
