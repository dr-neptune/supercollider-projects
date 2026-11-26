# Fault Garden

**Final mix approved November 26, 2026.** 2:09 at 170 BPM. [Listen to the MP3](renders/fault-garden-final.mp3) or [download the 48 kHz stereo WAV](renders/fault-garden-final.wav).

## Full song

The [main score](score.scd) plays 88 bars at 170 BPM in 4/4. The twelve-bar Minor Turn arrangement is the first hook. A bass feature, a stripped breakdown and a gradual rebuild lead into a longer final hook. The score keeps the same Terra voice and credited recorded break on a continuous timeline, so each section carries the previous section's release.

| Bars | Section | Musical cue |
| --- | --- | --- |
| 1–8 | Intro | Bowed E and B, a fragment of the hook and a B-to-E bass answer. A reversed tail cues the break. |
| 9–20 | First hook | The selected twelve-bar arrangement. The minor turn lands in the last two beats. |
| 21–36 | Bass feature | Low E answers the turn. In bar 29 the bass scoops up to B3. Its release answers once at B4 on the right, just ahead of the next low D♯. |
| 37–48 | Second hook | The Terra lead returns. The five-eighth-note voice waits until the seventh bar of the hook. The last backbeat sets A, E and B ringing into the breakdown. |
| 49–56 | Breakdown | The backbeat falls away. A rising swell exposes the slow slide from C♯ to C over A, E and B. |
| 57–64 | Rebuild | Pitched accents every three eighth notes cross a sparse break that grows back into full time. |
| 65–80 | Final hook | Brighter sustained lead notes and a four-bar reply. Chopped stairwell reflections answer the snares and fall away before the final minor turn. |
| 81–88 | Outro | An E downbeat resolves the turn. The texture thins to bowed E and B. |

Open [the score](score.scd) and use `C-c r` with the project Emacs helper to play the song. Render the whole piece and its release from the project root with:

```sh
./bin/studio preview fault-garden-full --label full-song
```

The [snare-into-strings sketch](sketches/snare-into-strings.scd) plays the selected breakdown treatment on its own full-song reference. The main score also uses the [bass harmonic](parts/full-song-bass-reflection.scd) and [stairwell edits](parts/full-song-stairwell.scd). The stairwell sound comes from the break's snare convolved with a modeled space. Its [preparation script](samples/stairwell/print-snare.py) recreates the stereo print.

## Crossed Hooks with a Minor Turn

The [selected twelve-bar sketch](sketches/crossed-hooks-minor-turn.scd) starts from the Articulated Bass take and is the reference for the full-song form. The harmony is Eadd9 → Badd9/D♯ → C♯m7 → Aadd9 in E major, with one chord per bar and three passes. A held B connects the voicings while the bass anchors descend E, D♯, C♯ and A.

On the last bar's third beat, the inner C♯ glides down to C natural. A, E and B keep ringing, which turns Aadd9 into Am(add9). This borrowed chord from E minor points back toward E if the sequence loops.

```sh
./bin/studio preview fault-garden-crossed-hooks \
  --entry tracks/fault-garden/sketches/crossed-hooks-minor-turn.scd --label minor-turn
```

## Crossed Hooks with Articulated Bass

This [twelve-bar sketch](sketches/crossed-hooks-articulated-bass.scd) starts from Bass Replies and keeps its bass entrances and pitch targets. Shorter releases leave room between notes. Muted pickups lead into stronger answers, and four answers scoop up into pitch. The final A has a longer release.

Open the sketch with the project Emacs helper, or render the audition from the project root:

```sh
./bin/studio preview fault-garden-crossed-hooks \
  --entry tracks/fault-garden/sketches/crossed-hooks-articulated-bass.scd --label articulated-bass
```

## Crossed Hooks with Bass Replies

The [Bass Replies audition](sketches/crossed-hooks-bass-replies.scd) keeps the Crossed Hooks rhythm, chord cycle and lead phrasing. The bass moves from downbeat anchors into short fifths, octave replies and chord-tone pickups. It leaves space before the lead's three-octave jump. The lead uses a rounder setting on the same voice and a quieter octave-related part whose slower attack fills out the held notes and selected high hits.

Open the score and use `C-c r` with the project Emacs helper to play it. Render the same passage as Crossed Hooks from the project root with:

```sh
./bin/studio preview fault-garden-crossed-hooks \
  --entry tracks/fault-garden/sketches/crossed-hooks-bass-replies.scd --label bass-replies
```

## Crossed Hooks

The [twelve-bar sketch](sketches/crossed-hooks.scd) builds on the Held Chorus harmony and drum pocket at 170 BPM in 4/4. The lead alternates 42–60 ms clipped gates with 438–621 ms held gates. A pair of adjacent sixteenths jumps from E3 to E6 near 0:07. Held notes can ring over separate clipped replies.

A clipped harmony on the left accents every three eighth notes starting around 0:02. A longer one on the right enters around 0:06 and accents every five. Both keep their spacing through the bar lines and follow the existing Eadd9, Badd9/D♯, C♯m7 and Aadd9 cycle. The added four bars bring back the opening contour and settle on a held A.

Open the sketch and use `C-c r` with the project Emacs helper to play it. Render the full twelve bars from the project root with:

```sh
./bin/studio preview fault-garden-crossed-hooks --label crossed-hooks
```

## Held Chorus

The eight-bar [Held Chorus sketch](sketches/held-chorus.scd) is in 4/4 at 170 BPM. The harmony moves through Eadd9, Badd9/D♯, C♯m7 and Aadd9. A held B changes function with each chord. The bass follows the chord changes, upper notes overlap into them, and the short hook returns at the start of the second four-bar phrase.

All four synth roles use the same voice. The lead releases in 0.19 seconds, the answer notes in 0.43, the bass in 0.74 and the upper harmony in 1.04–1.48. The recorded break keeps the snare on beats two and four. Short chopped fills answer the melody at the ends of even bars.

Open the sketch and use `C-c r` with the project Emacs helper to play it. From the project root, render it with:

```sh
./bin/studio preview fault-garden-held-chorus --label held-chorus
```

## Original outline

The first eight bars are in **7/4 at 170 BPM**. The low C♯ and the bent upper voices move freely over a break grouped roughly 3+2+2.

| Bars | Approx. time | Arrangement |
| --- | --- | --- |
| 1–2 | 0:00 | Low synth swells into two overlapping held voices. A reversed drum tail and a short pickup enter late in bar 2. |
| 3–4 | 0:05 | Full break enters. Kick and snare accents hold the grouping while the intervening cuts change pitch and length. |
| 5 | 0:10 | The bass shifts to B and the drums leave a hole for a bending upper voice. |
| 6–8 | 0:13 | The break rebuilds into denser rolls. The synth returns to C♯ in a wider register, then the break slows its slice rates and drops away into the release. |

### Play and render the original

Open the [original outline](sketches/original-outline.scd) and use `C-c r` with the project Emacs helper. `C-c C-s` stops playback. From the project root, render and check the eight bars with:

```sh
./bin/studio preview fault-garden --label outline
```

The [break credits](samples/README.md) identify the CC0 source and the exact WAV used for the slice positions.

## Play the synth on its own

The [shared voice](../../instruments/fault-garden-voice.scd) is a native SuperCollider SynthDef. A phase-coupled low body stays present while a bowed resonator bank morphs into a folded FM reed. Its pitch and macro controls can change mid-note. The performance cues come from the [SOMA Terra](https://somasynths.com/terra/), particularly its per-note tuning and pressure-sensitive timbre.

| Control | Gesture |
| --- | --- |
| `freq`, `glide` | Set each voice’s pitch directly in Hz and its glide time in seconds. Use `(midi + (cents / 100)).midicps` for microtonal pitches. |
| `pressure` | Move between a softer sustained tone and a brighter, more assertive sound. Pressure at note-on affects the attack. |
| `morph` | Move from bowed resonances toward a folded FM reed. |
| `motion` | Add vibrato, pitch drift and scrape. |
| `gate`, `release` | Set `gate` to `0` to release the note. `release` is in seconds. |

The three performance macros run from `0` to `1`. With the server already booted, evaluate the block. The following two lines can then be evaluated separately to change the sustained note and release it.

```supercollider
(
Routine({
    "/home/neptune/Documents/supercollider/instruments/fault-garden-voice.scd".load.send(s);
    s.sync;
    ~heldFault = Synth(\faultGardenVoice, [\freq, 49.86.midicps, \pressure, 0.46, \seed, 3701]);
}).play(SystemClock);
)

~heldFault.set(\freq, 52.24.midicps, \pressure, 0.83, \morph, 0.71, \motion, 0.62);
~heldFault.set(\gate, 0);
```
