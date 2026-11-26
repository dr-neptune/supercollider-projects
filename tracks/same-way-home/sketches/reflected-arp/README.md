# Same Way Home — Reflected Arpeggios

Evaluate the saved `score.scd` to play the full 160 bars at 156 BPM. The project Emacs helper uses `C-c r` to load the saved file and `C-c C-s` to stop. To play just the encounter again, evaluate `~swhReflectionPlay.(58, 10)`. This function takes a zero-based first bar and a bar count.

The upper hand accents C–G–E in groups of seven eighths. Lower picks gradually fill the spaces. A second hand reflects the contour an octave down at half speed. The central encounter gathers into A5 at beat 255. A single C6 at beat 520 carries the last large percussion flourish into the final melodic peak. The original pads, bass and eight ornamental drum windows come from the preceding instrumental arrangement.

The lead uses the project's SC3 plucked stiff-string model, a short tine attack and a soundboard. The mono pickup also feeds two overlapping streams of grains, roughly three quarters and one and three eighths of a beat behind the pluck. The quieter low answer sends a higher proportion to the reflections. Synthesis uses the existing pinned runtime. The inherited score checks its six original sample paths at setup. Playback of this instrumental arrangement uses zero sample buffers.

## Render

Run from the project root with its NumPy/SciPy Python environment. Supply `--project /home/neptune/Documents/supercollider` when rendering from the remix worktree. Each render takes a fresh output directory.

```sh
result-lb-python/bin/python tracks/same-way-home/sketches/reflected-arp/render.py \
  --work tracks/same-way-home/renders/reflected-arp-next
```

Use `--start-bar 59 --bars 10` for the short diagnostic. `--layer lead` and `--layer backing` render the corresponding stems at the mix settings. The published 16.92-second excerpt comes from bars 59–69 of the continuous full master so the earlier pads and returns carry through the cut.
