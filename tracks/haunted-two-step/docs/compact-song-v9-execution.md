# Compact V9 execution ledger

Plan: `compact-song-v9-plan.md`. User-approved form:96bars/132BPM.

- Task1 complete: frozen accepted sources,473 arranged notes, two documented
  dub edit trims and all158 final source notes, original guide SynthDefs intact.
- Task2 native guide/blend/full renders and WAV checks complete in r2pfr_1s;
  first zq28d8b2 failed optional MP3 lookup, corrected to the installed Nix binary.
- Task3 fresh reviewer completed one independent review in
  `compact-song-v9-review.md`. Important finding:80ms warp core phase lag.
  Actual score-grid regression failed on r2pfr_1s (RED log retained). Correct
  rate changes to musical downbeats while retaining early gain/filter openings.
  Render corrected source and require both OSC and audio-attack checks to pass.
- Final render/checks, review resolution and delivery pending below.

No other material findings. No new musical source/engine or live framework;
no commits/merges/publishing. All intermediate takes retained. Technical success
will establish rendered behavior; user's next listening response judges the form.

## Completed final pass

- Tasks2/3/4 complete in `compact-song-v9-_5b9ix4g`: three native renders, two score exports, full185.135s master, MP3 and58.182s actual-master excerpt.
- Fresh actual-score grid regression: RED on r2pfr_1s, GREEN on final. Half-speed rate changes now on musical downbeats; gain/filter openings retain the80ms source lead.
- Final observed core threshold offsets: {"9": 0.002399621212122227, "49": 0.004981060606070287, "57": 0.00648484848485964, "65": 0.002301136363641376} seconds.16-bar span/phase remains within0.182sample.
- Independent checker passed50 source hashes,473 events, final158 notes,16 engine definitions,29 cues,3 freed buffers,8 WAVs, additive stems, exact preview interior and decoded MP3. Master peak−3.184dBFS, uniform gain+0.011284dB; tail quiet.
- Prepared rhythm copies/credits verified under samples/compact-v9; restricted sources remain ignored. Runtime/Emacs unchanged, no live check or commit claimed. All prior runs retained.
- Master SHA256 `519c1731ab1972996b44f0bd9b77fba6d683cb025e86a4cfae4d0842249c55b4`. Listening acceptance pending; next question is whether warp/return provides enough lift.
