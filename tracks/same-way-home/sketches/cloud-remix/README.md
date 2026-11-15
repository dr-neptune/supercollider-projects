# Same Way Home — Cloud remix

The complete 128-bar arrangement applies the user's approved cloud-pass-v5 melody and bass treatment at 116 BPM. The full recording is 4:36.948 including release. Connected bass and overlapping upper notes carry chorus, stereo delay and diffuse reverb. The piano-led middle opens into a higher final return.

## Playback

Open `score.scd` in Emacs and use the project's `C-c r` shortcut. Use `C-c C-s` to stop. From the checkout root, direct playback uses the project launcher.

```sh
./bin/sclang tracks/same-way-home/sketches/cloud-remix/score.scd
```

`form.scd` contains the new melodic and bass writing and section effects settings. `voices.scd` carries the three approved cloud voices. The score reuses the Long Way remix's original pads, piano, drums and recorded vocal performances. It honors written bass holds and gaps, including playback begun inside a sustained note.

`SWF_START_BAR` and `SWF_BARS` select a passage. `SWF_SCORE_OSC` exports the offline score. The matching audio and evidence are under `tracks/same-way-home/renders/cloud-remix-v2/`.

## Reproduction and checks

The renderer supplies four stages, `prepare`, `capture`, `lifecycle` and `finish`. `all` runs them together. Use a fresh output directory and Python with NumPy and SciPy from the project environment.

```sh
./result-lb-python/bin/python tracks/same-way-home/sketches/cloud-remix/render.py all --work /absolute/path/to/a/new/take
```

The take freezes source and sample inputs with hashes. Score checks cover the approved passage, inherited instruments, new note ranges and holds, bass release and reconstruction, routing and invalid ranges. Audio checks cover the full recording and encoded listening file. Private-server checks exercise actual loading, interruption, reevaluation, stop and natural completion. Interactive Emacs keypresses are outside that automated check.

The accepted treatment comes from the user's cloud-pass-v5 listening response. Higher phrases elsewhere, the quieter middle and the final melodic lift are full-song extensions made for this implementation. Full-song listening feedback can refine them.

## Credits

Hoshino Hanami / LoveSong AI for DiffSinger Beta2, voice provider Lotte V, uses the existing OpenUtau performance with 80% Nectar and 20% Root and the EZv 2.0.0 decoder. The model is CC BY 4.0. Generation and commercial-song terms are recorded in `../../samples/same-way-home-diffsinger.json`.

The piano uses the existing Salamander Grand Piano D5 recording by Alexander Holm, CC BY 3.0. Sound preparation and source credits are retained in the Long Way remix documentation and sample metadata. Melody, bass, drums and effects use this project's SuperCollider synthesis and pinned runtime.
