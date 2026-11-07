# SuperCollider projects

Three short pieces for headphones or stereo speakers. Each score contains the instruments and the arrangement, so you can change a few notes, play it again, and hear the difference.

## The pieces

| Score | What to listen for |
| --- | --- |
| [Afterglow](pieces/afterglow.scd) · 42 seconds | Bell-like keys and a hi-hat open a C-minor groove. When the bass enters, listen for the octave jump just after beat two. Change `bpm` near the top to hear how the same phrase feels at a different pace. |
| [Neon Stairwell](pieces/neon-stairwell.scd) · 30 seconds | The same plucked riff plays five times, first dry, then through stereo delay, reverb, distortion, and finally all three. Each pass leaves a quiet bar for the tail. Swap the two values in `echoBeats` to reverse which ear hears the echo first. |
| [Copper Current](pieces/copper-current.scd) · 56 seconds | A metallic mallet plays three hits across eight eighth notes while the bass plays five across sixteen sixteenth notes. Both land together on the next downbeat. Change `bassHits` from `5` to `7` to give the bass a busier rhythm. |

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
