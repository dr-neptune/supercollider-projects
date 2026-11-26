# Same Way Home — Crossing Lines

Evaluate the saved `score.scd` for the complete instrumental arrangement, 160 bars at 156 BPM with a 12-second release. The project Emacs helper plays the file with `C-c r`. After loading the score, `~swhReflectionPlay.(124, 10)` plays the final climb starting at bar 125.

The electric-string arpeggios place their main accents on the first, fourth and seventh eighths. Short low-register outlines open into running figures as the section grows. At the encounter the rising hand is joined by the approved D–G–E shape, which shifts by semitones and accelerates into the held A. The returning bass has the first downbeat to itself. The second crossing arrives over the late F and B-flat harmonies. Its two registers move in opposing directions before D-flat and B surround the landing on C. The accompaniment finally thins to A and E.

## Render

From the project root with the project's NumPy/SciPy environment, run the shared renderer into a new directory.

```sh
result-lb-python/bin/python tracks/same-way-home/sketches/reflected-arp/render.py \
  --arrangement crossing-lines-full \
  --work tracks/same-way-home/renders/crossing-lines-next
```

Add `--start-bar 59 --bars 10` for the close encounter, or `--start-bar 125 --bars 10` for the final climb. From a separate source worktree, `--project` takes the checkout with the pinned runtime and studio tools.
