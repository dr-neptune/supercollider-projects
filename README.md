# SuperCollider projects

Short pieces for headphones or stereo speakers. Each score contains the instruments and the arrangement, so you can change a few notes, play it again, and hear the difference.

## The pieces

| Score | What to listen for |
| --- | --- |
| [Afterglow](pieces/afterglow.scd) · 42 seconds | Bell-like keys and a hi-hat open a C-minor groove. When the bass enters, listen for the octave jump just after beat two. Change `bpm` near the top to hear how the same phrase feels at a different pace. |
| [Neon Stairwell](pieces/neon-stairwell.scd) · 30 seconds | The same plucked riff plays five times, first dry, then through stereo delay, reverb, distortion, and finally all three. Each pass leaves a quiet bar for the tail. Swap the two values in `echoBeats` to reverse which ear hears the echo first. |
| [Copper Current](pieces/copper-current.scd) · 56 seconds | A metallic mallet plays three hits across eight eighth notes while the bass plays five across sixteen sixteenth notes. Both land together on the next downbeat. Change `bassHits` from `5` to `7` to give the bass a busier rhythm. |
| [Contact Bounce](pieces/contact-bounce.scd) · 25 seconds | A prepared-piano riff opens into double-tracked baritone strings, plucked bass, and punchy drums. Dark stereo delay carries the notes between hits. |
| [Same Way Home](pieces/same-way-home.scd) · 2 minutes 38 seconds | An EP opener with a sparse DiffSinger vocal intro, sampled guitar, bass and piano, interlocking angular phrases, and a rising Surge XT string pad. |

## Play Same Way Home

Use the project's `bin/sclang` launcher from Emacs as described below, then evaluate the whole score. The flake supplies VSTPlugin, sfizz, Surge XT, and the instrument libraries. The first launch downloads approximately 1.4 GB of sample archives and builds VSTPlugin and the patched sfizz engine.

After upgrading from the earlier version, evaluate `s.quit;`, run **M-x sclang-stop**, then **M-x sclang-start** so both the language and audio server load the new extension. In Emacs, **C-c C-s** stops the score. Evaluating the file again reloads the instruments and restarts playback.

For a single restart-and-play shortcut, load the project's Emacs helper once with **M-:**, or add this expression to your Emacs init file.

```elisp
(load "/home/neptune/Documents/supercollider/emacs/supercollider-project.el")
```

Then press **C-c r** in a `.scd` buffer, or run **M-x supercollider-project-restart-and-play**. The command reloads the score from disk, stops the audio server, restarts sclang through this checkout's launcher, waits for initialization, and evaluates the whole file. It asks before discarding unsaved edits. **C-g** cancels a wait.

The guitar uses pickup and microphone recordings with alternate takes, a 3.8-second decay, and a 2.2-second release. The bass uses five velocity layers and three alternate takes. The piano carries the opening and recurring lamp figure. The pad is derived from Surge XT's MKS-70 Warm Pad with a 4.8-second decay and 6.5-second release.

The guitar lines and pad also feed a stereo chorus, dark rhythmic delay, and eight-second modulated JPverb reverb with gentle saturation. The dry instrument signal carries the initial attack while the effects sustain between notes. The final fade lasts 8.5 seconds.

The pinned sfizz build attempts realtime scheduling once per sample-loading worker. When the session cannot grant it, sfizz emits one fallback notice and continues loading samples at the worker's current priority.

### Accepted DiffSinger intro

[The full song](pieces/same-way-home.scd) now opens with the approved lamp-backed DiffSinger arrangement and enters the latest guitar part at bar 13. [The standalone intro](pieces/same-way-home-lamplit-intro.scd) and [the original listening preview](pieces/same-way-home-diffsinger-preview.scd) use the same vocal, backing and glassy doubles, with Hoshino Hanami's **LoveSong DiffSinger** voicebank. It blends 80% Nectar (soft) with 20% Root, uses the model's pitch phrasing, and reserves short endings for consonants so vowels sustain across the notes. The written melody stays D4–F4–D4 / A3–E4–D4 at 116 BPM.

This pass uses natural formants, clearer dry vocals and more high-frequency detail. Long reverb and dark delays remain around the sustained phrases. Its voice level is 0.58; the earlier recessed pass used 0.40. The listening file is `renders/same-way-home-diffsinger.wav`; `renders/same-way-home-diffsinger-dry.wav` isolates the first phrase. Source, credits and settings are in `samples/same-way-home-diffsinger.json`.

```sh
nix develop path:. -c OpenUtau openutau/same-way-home-diffsinger.ustx
```

The flake installs the pinned LoveSong voicebank. OpenUtau's launcher also runs `swh-install-ezv`, which downloads **EZv 2.0** directly from its author's release and verifies the archive's SHA-256 before installing it into the user's OpenUtau Dependencies directory. The model files are unmodified and are not bundled with this repository or its Nix outputs. First launch downloads approximately 133 MB for this dependency.

Voice credit: **Hoshino Hanami / Lotte V**. The [voicebank's terms](https://lottev.moe/utau/voicebank-license/) permit commercial songs with attribution. Decoder credit: **EZv / TABI**; its [license](https://github.com/matax2bi/ezv-for-diffsinger/blob/main/LICENSE.txt) explicitly permits royalty-free commercial audio. The bank's original non-commercial decoder is omitted and replaced through its configuration. The DiffSinger treatment is the accepted intro; prior takes remain available below.

### Planned later vocal entries

The draft [vocal cue plan](openutau/same-way-home-vocal-plan.json) follows the current 72-bar arrangement. Later cues are proposed and have not been added to playback.

| Bars | Vocal idea | Shape |
| --- | --- | --- |
| 31–34 | “I left the light on” as a short reply | E4–G4–D4 over Cadd9/E into B-flat; one clear lead with a lingering tail. |
| 57–60 | “Take your time” as the strongest return | D5–A4–F4–E4–D4 over G minor into D minor; a quiet wide unison supports the central voice. |
| 69–70 | One final “time” | E4–D4 above the sustained D foundation; leave the last two bars to the lamp and the fading vocal effects. |

Keep bars 13–28 and 37–52 instrumental so the heavy guitars, phaser and reverse answers have space. The next listening pass should be the lamp response, using bars 29–36. Keep natural formants and the accepted vocal presence; ease the accompaniment when necessary instead of burying the singer. The voice remains Hanami's 80% Nectar / 20% Root blend through EZv.

### Earlier vocal experiments

[The first OpenUtau listening sketch](pieces/same-way-home-openutau-preview.scd) preserves the accepted ROT version at its original level. Its editable score is `openutau/same-way-home.ustx`, source is `samples/same-way-home-openutau.wav`, and preview is `renders/same-way-home-openutau.wav`. The quieter ROT comparison is `renders/same-way-home-openutau-tucked.wav`. ROT is voiced by Asher Mortis and configured by IrunaBara / Kaishikuon; its commercial-use permission requirement led to the Hanami experiments.

[The Lily/Callum intro](pieces/same-way-home-lily-callum-intro.scd) preserves the earlier ElevenLabs arrangement. [The glassy listening sketch](pieces/same-way-home-glassy-vocal-preview.scd) plays Lily alone, and [the original vocal sketch](pieces/same-way-home-vocal-melody.scd) auditions those layers without the backing. Generation settings and provenance remain beside the samples.

The flake also supplies Rubber Band 4.0.0 and REAPER 7.83. The earlier [REAPER session](reaper/same-way-home-vocals.rpp) edits Lily's comp, with the riff reference muted for export. Open it with `nix develop path:. -c pw-jack reaper reaper/same-way-home-vocals.rpp`.

An optional future hybrid is to render the melody in OpenUtau, transform that dry performance with ElevenLabs Voice Changer, check the resulting pitches, then use the same SuperCollider effects. The accepted DiffSinger intro is synthesized locally and does not depend on ElevenLabs.

### Instrument sources

- Shinyguitar and Fashionbass were played and mapped by D. Smolken for Karoryfer Samples, released under CC0. The project adjusts their SFZ release envelopes. [Shinyguitar](https://github.com/sfzinstruments/karoryfer.shinyguitar) · [Fashionbass](https://github.com/sfzinstruments/karoryfer.fashionbass)
- Salamander Grand Piano V3 was recorded by Alexander Holm, retuned by Markus Fiedler, and remapped by kinwie. The sample library is released under CC BY 3.0. [Salamander Grand Piano](https://github.com/sfzinstruments/SalamanderGrandPiano)
- The native Linux engines and host extension are supplied by the pinned flake. [sfizz](https://sfz.tools/sfizz/) · [Surge XT](https://surge-synthesizer.github.io/) · [VSTPlugin](https://github.com/Spacechild1/vstplugin)

## Play Contact Bounce

From the repository root, open the score with the flake's SC3-enabled SuperCollider.

```sh
nix develop -c pw-jack scide pieces/contact-bounce.scd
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
  'env PIPEWIRE_PROPS="{ jack.default-as-system = true }" pw-jack scide pieces/afterglow.scd'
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
