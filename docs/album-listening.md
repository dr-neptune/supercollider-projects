# Around the Usual Time listening guide

## November 28 listening editions

Open either M3U from the studio checkout. The playlists, continuous mix, and their `manifest.json` receipts are local files under `listening/`. The Sun Ra film excerpts are local listening material with unverified sampling and redistribution rights.

### Dark EP · 25:13

1. Same Way Home
2. Fault Garden
3. To the Future
4. Haunted Two-Step
5. A Joyful Noise
6. Between Two Steps
7. Silvering

The 12:00 finale uses *Vivace* with Dexed and the two approved accents. The rising tine bloom answers at 0:14.41, and the three spoon-on-glass strokes begin at 7:16.69. The whole-song *Lift* treatment and the short *Undertow* band arrangement are separate auditions. See `tracks/silvering/README.md` in the studio checkout for arrangement and audition notes.

```sh
./bin/strawberry --load "$PWD/listening/dark-ep-vivace-accents-18857c28/around-the-usual-time-dark-ep.m3u8"
```

The earlier Dexed playlist is in `listening/dark-ep-vivace-dexed-b46a981d/`. The first finale playlist is in `listening/20261128-dark-ep-silvering-587f3184/`.

### Light EP · 21:09

1. Common Air
2. Open Windows
3. Unknown Regions
4. The Day Doubles Back
5. His Story
6. Things That Answer
7. Anatomy of a Rainbow
8. Mister Mystery
9. Folded Light
10. The Other Side of Nowhere
11. Lattice Bloom

*Open Windows* uses the approved **5:02** edit. Its high vocal enters **4:00 into track 2**. *Common Air* overlaps its opening, and *Unknown Regions* enters at **5:19.2 on the continuous EP**. Track 7 uses the **2:18** EP edit of *Anatomy of a Rainbow*. [Open Windows source score and edit notes](../tracks/open-windows/README.md)

```sh
./bin/strawberry --load "$PWD/listening/20261128-light-ep-shorter-open-windows/around-the-usual-time-light-ep.m3u8"
```

The same folder contains `around-the-usual-time-light-ep.flac`, the continuous 24-bit stereo mix. The assembly receipt records the exact track boundaries and source files.

## November 27 dark-to-light album queue

From the project folder, run:

```sh
./bin/listen-album
```

This checks and queues the earlier 17 complete recordings in dark-to-light
order, **36:28** including their releases. It opens Strawberry from the
project's flake by default. Strawberry is also included in the development
shell and can be launched directly with `./bin/strawberry`. The first use may
download it. This does not install an application into your system profile or
start SuperCollider.

In Strawberry, use the visible play/pause and previous/next controls. Close the
window or stop its queue to end the listen. With optional mpv, **Space**
pauses/resumes, **>** and **<** move between songs, and **q** quits.

```sh
./bin/listen-album --list
./bin/listen-album --playlist-only
./bin/listen-album --player mpv
./bin/listen-album --player strawberry
./bin/listen-album --player vlc
./bin/listen-album --player default
```

`--player default` uses your desktop's playlist association. The generated
UTF-8 M3U playlist is `listening/around-the-usual-time.m3u8`. Open it in another
music player if you prefer. Use `--output /absolute/path/album.m3u8` to choose
another destination. Run the script from any folder; it finds this checkout
from its own location. Python 3.11 or newer is required.

### November 27 selected recordings

**Dark-to-light local listening pass — November 27, 2026 · 17 pieces · 36:28.**

This is Michael’s exact proposed order, preserving the screenshot’s 11 core tracks in their relative order.

| Position | Piece | Selected version |
| --- | --- | --- |
| 1 | Same Way Home | approved Short Return album version, 2:49 |
| 2 | Fault Garden | approved final production mix, 2:09 |
| 3 | To the Future | approved Through the Wall interlude, 0:44 |
| 4 | Haunted Two-Step | approved final V18, 3:05 |
| 5 | A Joyful Noise | Doorstep first listening take, 0:25 |
| 6 | Between Two Steps | accepted full V4, 4:00 |
| 7 | Common Air | Across the Yard listening draft, 0:19 |
| 8 | Open Windows | accepted vocal-synth full mix, 6:01 |
| 9 | Unknown Regions | Museum gallery first listening take, 0:19 |
| 10 | The Day Doubles Back | accepted full V14, 3:00 |
| 11 | His Story | Letterpress first listening take, 0:20 |
| 12 | Things That Answer | accepted moving-reverb main version, 3:30 |
| 13 | Anatomy of a Rainbow | latest Garden dub full draft, 3:19 |
| 14 | Mister Mystery | Tabletop theatre first listening take, 0:17 |
| 15 | Folded Light | saved stereo room mix, 1:31 |
| 16 | The Other Side of Nowhere | Stairwell first listening take, 0:21 |
| 17 | Lattice Bloom | approved final master, 4:18 |

The six Sun Ra selections use the verified byte-identical copies in the
November 27 handoff at `listening/sun-ra-album-handoff-20261127.json`. They are
local auditions/drafts; the source recordings’ sampling and redistribution
rights remain unverified. Their source chat, original paths, checksums,
receipts and listening status are retained in the manifest and handoff.

Common Air uses the latest short **Across the Yard**. The original short
**Courtyard** is retained as the alternate in the Sun Ra handoff;
it is not an extra queue item. Anatomy of a Rainbow uses the complete **3:19
Garden Dub** draft at its original delivered gain, with its credited CC BY /
CC BY-NC sources. Newer short Anatomy excerpts do not replace that full mix.

**Paper Planetarium remains in the previous selection.** The dated
previous manifest, playlist,
and previous listening guide are preserved in
`listening/dark-to-light-20261127/previous/`.

Every selected recording plays in full, including its original release tail.
No fades, crossfades, normalization, silence inserts, re-encoding or musical
edits are applied. The files stay local; nothing is publicly shared.

Strawberry is loaded in the existing desktop session and left stopped/paused
for Michael to start. Repeat staging checks the same 17-piece selection and
reuses the existing playlist; it does not create another playlist or replace
the dated previous selection.

Verification for this pass: all 17 selected hashes matched, the entire queue
decoded successfully in order to null output, and the existing Strawberry
session reported the exact 17 file URLs in order with playback **Paused**.
It already held this sequence, so no extra desktop playlist or reload was needed.
Checks and source-copy comparisons are recorded in
`listening/dark-to-light-20261127/verification.json`.

### November 27 queue manifest and listening history

The version choices and SHA-256 checksums live in
`docs/album-listening.json` in the studio checkout, with evidence and Linear links.
Select the latest delivered complete version of each song in the current
running order, including full drafts. Each selected miniature is the complete
piece used for this listen. Newer excerpt-only auditions keep their own record.
The script deliberately selects exact full takes rather than guessing from
modification dates, names or the newest short preview. If a selected take is
missing or its bytes have changed, it stops before writing or opening a partial
playlist. When a newer full recording is chosen, update its path, version,
duration, checksum, evidence and acceptance status in the track list.

The generated playlist contains absolute paths to these local recordings.
Regenerate it after moving the checkout. It is not a portable audio export;
the audio files stay in their original render folders and retain their existing credits.

Delivery checks on November 14, 2026 covered all seven selected files: exact
hashes and durations, stereo 48 kHz finite non-silent audio, headroom and quiet
endings. The pinned mpv decoded the complete queue to a null output. CLI checks
covered another working directory, paths with spaces, missing/changed-file
refusal and protection against overwriting a selected master. The local receipt
is `listening/verification.json`, with the player log beside it. These checks
establish file and playback behavior; they do not add a musical approval or a
new SuperCollider/Emacs lifecycle result.

Strawberry follow-up on November 14: version 1.2.31 was built from the flake
and opened in the existing desktop session. Its live track-list metadata
confirmed all seven selected file URLs in the correct order. The album command
now defaults to this flake-backed player and explicitly loads the playlist.
Evidence is in `listening/strawberry-verification.json`; the earlier mpv receipt
remains attributed to the initial utility revision.

November 26 refresh: all nine selected hashes passed, the three newly added or
updated recordings passed duration/format/finite-audio/headroom/ending checks,
and mpv decoded the complete nine-item queue to null output. Strawberry's live
track metadata matched all nine file URLs in order. Evidence and the previous
selection are retained in `listening/20261126-album-update-15aa35af/`.

Folded Light save, November 26: the tenth selection passed its exact-source
checksum and audio checks, and the ten-item playlist was regenerated. Its full
isolated SuperCollider playback capture matched the saved master sample for
sample. Evidence: `tracks/folded-light/docs/saved-version.json`. No new
Strawberry desktop check was performed for this addition.

The subsequent chat audit read 31 saved SuperCollider chats, including compressed
archives. Native chat-reading tools were unavailable, so saved transcripts were
cross-checked with current track receipts and Linear. The audit and previous
selection are retained in `listening/20261126-chat-selection-7a7ef8c0/`. This is a
dated selection; later music work requires another playlist refresh.

For the November 26 twelve-piece selection, all twelve file hashes were rechecked and the
complete queue decoded successfully to null output. Fresh audio checks covered
Short Return, Folded Light, the decoded Garden dub MP3 and Paper Planetarium.
Strawberry's live metadata matched all twelve selected URLs in order. The
receipt is `verification.json` in the chat-selection evidence directory above.

November 27 dark-to-light listening pass. The prior selection and the current
queue verification are stored in
`listening/20261127-dark-to-light/`.

## Listening applications

- [Strawberry](https://www.strawberrymusicplayer.org/) is the recommended desktop
  choice and the selected default, supplied by the project flake. It supports
  WAV, FLAC and MP3 and offers Linux audio-device configuration.
- [mpv](https://mpv.io/) is the simple keyboard-controlled choice bundled for
  this command through Nix. Its playlist and playback controls are documented
  in the [mpv manual](https://mpv.io/manual/stable/).
- [VLC](https://www.videolan.org/vlc/) is another option if you already use it;
  select it with `--player vlc` or open the M3U playlist directly.
