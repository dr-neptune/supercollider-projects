# Production notes before the folder refactor

Short pieces for headphones or stereo speakers. Each score contains the instruments and the arrangement, so you can change a few notes, play it again, and hear the difference.

## The pieces

| Score | What to listen for |
| --- | --- |
| [Afterglow](../../afterglow/score.scd) · 42 seconds | Bell-like keys and a hi-hat open a C-minor groove. When the bass enters, listen for the octave jump just after beat two. Change `bpm` near the top to hear how the same phrase feels at a different pace. |
| [Neon Stairwell](../../neon-stairwell/score.scd) · 30 seconds | The same plucked riff plays five times, first dry, then through stereo delay, reverb, distortion, and finally all three. Each pass leaves a quiet bar for the tail. Swap the two values in `echoBeats` to reverse which ear hears the echo first. |
| [Copper Current](../../copper-current/score.scd) · 56 seconds | A metallic mallet plays three hits across eight eighth notes while the bass plays five across sixteen sixteenth notes. Both land together on the next downbeat. Change `bassHits` from `5` to `7` to give the bass a busier rhythm. |
| [Contact Bounce](../../contact-bounce/score.scd) · 25 seconds | A prepared-piano riff opens into double-tracked baritone strings, plucked bass, and punchy drums. Dark stereo delay carries the notes between hits. |
| [Same Way Home](../score.scd) · 2 minutes 38 seconds | An EP opener with a sparse DiffSinger vocal intro, sampled guitar, bass and piano, interlocking angular phrases, and a rising Surge XT string pad. |

## Play Same Way Home

Use the project's `bin/sclang` launcher from Emacs as described below, then evaluate the whole score. The flake supplies VSTPlugin, sfizz, Surge XT, and the instrument libraries. The first launch downloads the instrument and drum archives and builds VSTPlugin and the patched sfizz engine. The Virtuosity drum archive adds approximately 1.3 GB to the initial download.

After upgrading from the earlier version, evaluate `s.quit;`, run **M-x sclang-stop**, then **M-x sclang-start** so both the language and audio server load the new extension. In Emacs, **C-c C-s** stops the score. Evaluating the file again reloads the instruments and restarts playback.

For a single restart-and-play shortcut, load the project's Emacs helper once with **M-:**, or add this expression to your Emacs init file.

```elisp
(load "/home/neptune/Documents/supercollider/emacs/supercollider-project.el")
```

Then press **C-c r** in a `.scd` buffer, or run **M-x supercollider-project-restart-and-play**. The command reloads the score from disk, stops the audio server, restarts sclang through this checkout's launcher, waits for initialization, and evaluates the whole file. It asks before discarding unsaved edits. **C-g** cancels a wait.

The guitar uses pickup and microphone recordings with alternate takes, a 3.8-second decay, and a 2.2-second release. The bass is a native monophonic synth with a firm 4 ms attack, 1.15-second decay, a sine fundamental and warm filtered harmonics. The piano carries the opening and recurring lamp figure. The pad is derived from Surge XT's MKS-70 Warm Pad with a 4.8-second decay and 6.5-second release.

The guitar lines and pad also feed a stereo chorus, dark rhythmic delay, and eight-second modulated JPverb reverb with gentle saturation. The dry instrument signal carries the initial attack while the effects sustain between notes. The final fade lasts 8.5 seconds.

The accepted bass and kick share a repeating two-bar pattern in the walking sections. The intro, lamp, swell and arrival retain their sparse drum patterns, with bass notes following the kick accents. The voice is defined in [same-way-home-round-bass.scd](../../../instruments/round-bass.scd); [the audition](../sketches/synth-bass-preview.scd) preserves the sampled-bass comparison.

The pinned sfizz build attempts realtime scheduling once per sample-loading worker. When the session cannot grant it, sfizz emits one fallback notice and continues loading samples at the worker's current priority.

### Accepted DiffSinger intro

[The full song](../score.scd) now opens with the approved lamp-backed DiffSinger arrangement and enters the latest guitar part at bar 13. [The standalone intro](../sketches/lamplit-intro.scd) and [the original listening preview](../sketches/diffsinger-preview.scd) use the same vocal, backing and glassy doubles, with Hoshino Hanami's **LoveSong DiffSinger** voicebank. It blends 80% Nectar (soft) with 20% Root, uses the model's pitch phrasing, and reserves short endings for consonants so vowels sustain across the notes. The written melody stays D4–F4–D4 / A3–E4–D4 at 116 BPM.

This pass uses natural formants, clearer dry vocals and more high-frequency detail. Long reverb and dark delays remain around the sustained phrases. Its voice level is 0.58; the earlier recessed pass used 0.40. The listening file is `tracks/same-way-home/renders/same-way-home-diffsinger.wav`; `tracks/same-way-home/renders/same-way-home-diffsinger-dry.wav` isolates the first phrase. Source, credits and settings are in `tracks/same-way-home/samples/same-way-home-diffsinger.json`. The earlier intro-integration recording is at `tracks/same-way-home/renders/same-way-home-diffsinger-full.wav`; `tracks/same-way-home/renders/same-way-home-diffsinger-transition.wav` excerpts bars 9 onward, with the heavy riff entering about 8.3 seconds in. Integration checks and source hashes are recorded in `tracks/same-way-home/samples/same-way-home-diffsinger-integration.json`.

```sh
nix develop path:. -c OpenUtau tracks/same-way-home/openutau/same-way-home-diffsinger.ustx
```

The flake installs the pinned LoveSong voicebank. OpenUtau's launcher also runs `swh-install-ezv`, which downloads **EZv 2.0** directly from its author's release and verifies the archive's SHA-256 before installing it into the user's OpenUtau Dependencies directory. The model files are unmodified and are not bundled with this repository or its Nix outputs. First launch downloads approximately 133 MB for this dependency.

Voice credit: **Hoshino Hanami / Lotte V**. The [voicebank's terms](https://lottev.moe/utau/voicebank-license/) permit commercial songs with attribution. Decoder credit: **EZv / TABI**; its [license](https://github.com/matax2bi/ezv-for-diffsinger/blob/main/LICENSE.txt) explicitly permits royalty-free commercial audio. The bank's original non-commercial decoder is omitted and replaced through its configuration. The DiffSinger treatment is the accepted intro; prior takes remain available below.

### Later vocal entries

The [vocal cue plan](../openutau/same-way-home-vocal-plan.json) is implemented in the 72-bar arrangement. [The singer-return layer](../parts/singer-returns.scd) adds three freshly rendered DiffSinger phrases; the accepted intro remains intact.

| Bars | Vocal idea | Shape |
| --- | --- | --- |
| 31–34 | “I left the light on” as a short reply | E4–G4–D4 over Cadd9/E into B-flat; one clear lead with a lingering tail. |
| 57–60 | “Take your time” as the strongest return | D5–A4–F4–E4–D4 over G minor into D minor; a quiet wide unison supports the central voice. |
| 69–70 | One final “time” | E4–D4 above the sustained D foundation; leave the last two bars to the lamp and the fading vocal effects. |

Bars 13–28 and 37–52 retain their instrumental writing; vocal effects can linger into a following passage. The voice remains Hanami's 80% Nectar / 20% Root blend through EZv with natural formants. Levels are 0.58 for the lamp reply, 0.62 for the swell, and 0.43 for the final echo. A quiet delayed unison widens the swell phrase, and the pad drops by 1.5 dB during bars 57–60. The “time” endings carry one vowel across changing notes before the final consonant.

Each phrase has an editable OpenUtau score: `tracks/same-way-home/openutau/same-way-home-lamp-answer.ustx`, `tracks/same-way-home/openutau/same-way-home-swell-return.ustx`, and `tracks/same-way-home/openutau/same-way-home-door-echo.ustx`. They use four beats of pickup; their exact position in the full song is recorded in the cue plan. Source audio, pitch measurements and credits are in `tracks/same-way-home/samples/same-way-home-singer-returns.json`. The song preloads these samples and releases their buffers and effects on stop or reevaluation. Pattern voices finish their scheduled stop before the buffers are freed, keeping quick reloads quiet.

A full listening snapshot is `tracks/same-way-home/renders/same-way-home-singer-returns-full.wav`, captured with the new breakbeat drum arrangement. Short listening files are `tracks/same-way-home/renders/same-way-home-lamp-answer-preview.wav`, `tracks/same-way-home/renders/same-way-home-swell-return-preview.wav`, and `tracks/same-way-home/renders/same-way-home-door-echo-preview.wav`.

### Earlier vocal experiments

[The first OpenUtau listening sketch](../sketches/openutau-preview.scd) preserves the accepted ROT version at its original level. Its editable score is `tracks/same-way-home/openutau/same-way-home.ustx`, source is `tracks/same-way-home/samples/same-way-home-openutau.wav`, and preview is `tracks/same-way-home/renders/same-way-home-openutau.wav`. The quieter ROT comparison is `tracks/same-way-home/renders/same-way-home-openutau-tucked.wav`. ROT is voiced by Asher Mortis and configured by IrunaBara / Kaishikuon; its commercial-use permission requirement led to the Hanami experiments.

[The Lily/Callum intro](../sketches/lily-callum-intro.scd) preserves the earlier ElevenLabs arrangement. [The glassy listening sketch](../sketches/glassy-vocal-preview.scd) plays Lily alone, and [the original vocal sketch](../parts/vocal-melody.scd) auditions those layers without the backing. Generation settings and provenance remain beside the samples.

The flake also supplies Rubber Band 4.0.0 and REAPER 7.83. The earlier [REAPER session](../reaper/same-way-home-vocals.rpp) edits Lily's comp, with the riff reference muted for export. Open it with `nix develop path:. -c pw-jack reaper tracks/same-way-home/reaper/same-way-home-vocals.rpp`.

An optional future hybrid is to render the melody in OpenUtau, transform that dry performance with ElevenLabs Voice Changer, check the resulting pitches, then use the same SuperCollider effects. The accepted DiffSinger intro is synthesized locally and does not depend on ElevenLabs.

### Tape-loop experiment

[The tape-loop sketch](../sketches/tape-loop.scd) plays eight bars of the original with a quiet recorded loop return. SooperLooper 1.7.9 recirculates the guitar performance and a sustained vocal fragment, with a light overdub and brief reversals. Chow Tape Model 2.11.4 supplies the tape processing. The default return sits about 20 dB below the original. `SWH_TAPE_LEVEL` adjusts its playback level, and `SWH_TAPE_REFERENCE=1` plays the reference alone.

The editable session is [same-way-home-tape.slsess](../sooperlooper/same-way-home-tape.slsess). Source recordings, exact loop and plugin settings, credits, and checks are recorded in [the tape metadata](../samples/same-way-home-tape.json). SooperLooper is included in both development environments. Chow Tape is included on x86-64 Linux; its pinned Nix package is marked broken on ARM. The recorded listening sketch plays on either architecture.

### Synthetic drums

The main arrangement uses fully synthesized percussion throughout: bent sine/FM kicks, noise/FM snares, small metallic hats, filtered ghost notes, bending tom tones and digital spray accents. The intro keeps its approved rhythm using the same synthesized voices. The walking sections develop over eight bars, with accelerating snare rushes, triplet pickups and brief pitched glitches. The ghost taps stay quiet, and the last rush leaves a short gap before the phrase repeats.

[The sound definitions](../../../instruments/synthetic-drums.scd) and [rush patterns](../parts/synthetic-rushes.scd) load with the score. [The eight-bar comparison](../sketches/synthetic-rushes-preview.scd) plays the same guitar riff with the new pattern. Listen to `tracks/same-way-home/renders/same-way-home-synthetic-rushes-after.wav`, with its reference at `tracks/same-way-home/renders/same-way-home-synthetic-rushes-before.wav`. Settings, source hashes and verification are in `tracks/same-way-home/samples/same-way-home-synthetic-rushes.json`.

The complete current recording is `tracks/same-way-home/renders/same-way-home-full.mp3`, with an uncompressed copy at `tracks/same-way-home/renders/same-way-home-full.wav`. Full playback, section transitions, the final release, loading interruption, reevaluation and emergency stop have been checked; source and audio hashes are in `tracks/same-way-home/samples/same-way-home-full.json`. The earlier `tracks/same-way-home/renders/same-way-home-synthetic-rushes-full.wav` preserves the version with the original intro drums.

Earlier sound and mix experiments remain available: [the first synthetic kit](../sketches/synthetic-drums-preview.scd), [electronic/acoustic voicing](../sketches/drum-voicing-preview.scd), [rebalanced kit](../sketches/drum-mix-preview.scd), and [soft ghost notes](../sketches/ghost-drums-preview.scd). Their recordings and provenance remain in `renders/` and `samples/`.

The flake also retains [Virtuosity Drums](https://versilian-studios.com/virtuosity-drums/) for the earlier sampled experiments. It provides the full SFZ library plus 58 prepared stereo hits across ten articulations, mixed from close, overhead and room microphones. The sampled experiment is [preserved separately](../sketches/breakbeat-preview.scd).

### Instrument sources

- Shinyguitar and Fashionbass were played and mapped by D. Smolken for Karoryfer Samples, released under CC0. The project adjusts their SFZ release envelopes. [Shinyguitar](https://github.com/sfzinstruments/karoryfer.shinyguitar) · [Fashionbass](https://github.com/sfzinstruments/karoryfer.fashionbass)
- Salamander Grand Piano V3 was recorded by Alexander Holm, retuned by Markus Fiedler, and remapped by kinwie. The sample library is released under CC BY 3.0. [Salamander Grand Piano](https://github.com/sfzinstruments/SalamanderGrandPiano)
- Virtuosity Drums is by Versilian Studios and Karoryfer, performed by Austin McMahon and released under CC0. The full library, original license and sample-preparation provenance are retained in the Nix output. [Virtuosity Drums](https://github.com/sfzinstruments/virtuosity_drums)
- The native Linux engines and host extension are supplied by the pinned flake. [sfizz](https://sfz.tools/sfizz/) · [Surge XT](https://surge-synthesizer.github.io/) · [VSTPlugin](https://github.com/Spacechild1/vstplugin)

## Play Contact Bounce

From the repository root, open the score with the flake's SC3-enabled SuperCollider.

```sh
nix develop -c pw-jack scide tracks/contact-bounce/score.scd
```

The environment supplies the SC3 plugins, including the stiff-string physical model and MDA piano used by this score. Select all and press **Ctrl+Enter** to play. Press **Ctrl+.** to stop.

### Play from Emacs

Set SCEL's interpreter to this checkout's launcher. Evaluate the following with **M-:**, using your checkout's absolute path.

```elisp
(setq sclang-program "/home/neptune/Documents/supercollider/bin/sclang")
```

If a server is already running, evaluate `s.quit;` in the current SuperCollider session. Run **M-x sclang-start** to restart the interpreter, then evaluate the score. The launcher loads the pinned SC3 plugins, the SCEL language bridge, and PipeWire support. It works from an existing Emacs session and from any working directory.

To save the interpreter setting, use **M-x customize-variable**, choose `sclang-program`, enter the same launcher path, and save it.

## Play on NixOS

On a NixOS desktop running PipeWire, select your speakers or headphones in the desktop sound settings. Then clone the repository and open Afterglow in the SuperCollider IDE.

```sh
git clone https://github.com/dr-neptune/supercollider-projects.git
cd supercollider-projects
nix-shell -p supercollider pipewire.jack git --run \
  'env PIPEWIRE_PROPS="{ jack.default-as-system = true }" pw-jack scide tracks/afterglow/score.scd'
```

With the cursor in the score, press **Ctrl+A**, then **Ctrl+Enter**. The score starts the audio server and plays to the end. Press **Ctrl+.** to stop early. Use **File → Open** to try another score from `pieces/`.

Afterglow and Neon Stairwell run with stock SuperCollider. For **Copper Current**, install the Bjorklund rhythm package once by evaluating this line in a new IDE document with **Ctrl+Enter**.

```supercollider
Quarks.install("Bjorklund");
```

When the Post window reports that Bjorklund is installed, choose **Language → Recompile Class Library**, then open and run Copper Current. [SuperCollider's Quarks guide](https://doc.sccode.org/Guides/UsingQuarks.html)

## Render Copper Current with the flake

From the repository root, build the default flake package.

```sh
nix build
```

Open **`result/copper-current.mp3`** in your audio player. The flake renders the score offline at 48 kHz in stereo, then encodes it with FFmpeg. It supplies its own pinned SuperCollider and Bjorklund, so you can build the MP3 on a headless Linux machine or before installing the Quark in the IDE.

If Nix reports that experimental features are disabled, use `nix --extra-experimental-features 'nix-command flakes' build`. After editing the score, run the build again to hear your changes.
