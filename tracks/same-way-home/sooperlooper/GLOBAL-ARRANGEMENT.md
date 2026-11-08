# Same Way Home — global tape arrangement

Open `tracks/same-way-home/sketches/tape-arrangement.scd` with the project Emacs helper and
use `C-c r`. This is a separate 72-bar version based on the main score's fully
synthetic drums, lamp-backed intro and three later singer returns.

The printed tape return begins at bar 13. Bars 27–28 contain a short reversal and
piano answer. Bars 49–52 contain a guitar, D5 piano, D4 vowel and guitar exchange
in 5 + 3 + 3 + 5 beats. Held bass notes keep the chord changes grounded. The
original accompaniment resumes at bar 53. The optional bar-36 exchange is left
out of this first version.

`SWH_GLOBAL_TAPE_LEVEL` controls the whole return, with a default of `0.10`.
The printed return contains the local level automation, rising to about `0.14`
for the second interlude and receding under the sung lines. A small send joins it
to the score's existing room. Changing this variable preserves those proportions.

The native source session is `sooperlooper/same-way-home-global.slsess`.
It contains four loops from three source families. Its audio paths point to this
checkout's `samples/tape/` directory. If the checkout moves, update those paths
before opening the session. Loop 0 is the complete eight-bar guitar, loop 1 the
D4 vowel, loop 2 the D5 piano and loop 3 the two-beat D-minor guitar ending.

The performed cue list and Chow Tape settings are in
`tracks/same-way-home/sketches/tape-performance.scd`. To record that performance again on
the current Linux setup, run from the repository root:

```sh
nix --extra-experimental-features 'nix-command flakes' develop path:. \
  -c python3 tracks/same-way-home/sooperlooper/print-global.py
```

The printer creates a private audio runtime and reports its temporary output
directory. It records three channels: stereo tape plus a timing marker. It also
refreshes the native session and saves the guitar after its overdub. It does not
replace the normalized playback return automatically. Keep the printed WAV's
timing correction and RMS normalization from
`samples/same-way-home-tape-global.json` when preparing a replacement return.

Source preparation, licensing references, measured timing, actual preview checks
and source hashes are recorded in that metadata file. The main score can continue
to evolve independently; this rendition keeps the version used for its audition.
