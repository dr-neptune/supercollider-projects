# Same Way Home — short and album edits

Evaluate the saved `score.scd` for the 102-bar short cut at 156 BPM. Set `SWE_VERSION=album` for the 152-bar album cut. Both move from the F–A pickup into the walking groove at 0:03, and both reach the first chromatic crossing at 0:37. In the short cut the returning bass appears at 0:59 and the second crossing opens at 1:58. The album form brings the earlier walking theme back between the two crossings.

`map.scd` lists retained source ranges from the 160-bar Crossing Lines score, with zero-based starts and exclusive ends. The continuous bass, space, grain and master nodes carry across each join. The incoming section takes over their controls and the outgoing pads release across the downbeat.

In the short cut, the high A at 0:43 rings over F(add9), G(add9) and B♭maj9. The second rush lands on C over B♭maj9 at 2:06. Three beats later the bass moves to F and two pad voices carry across the change. `first-crossing.scd` and `second-crossing.scd` set these voicings.

The project Emacs helper plays the saved entry with `C-c r`. After loading, `~swhEditPlay.(12, 8)` plays the first join. For an offline render, run the shared renderer into a fresh directory.

```sh
result-lb-python/bin/python tracks/same-way-home/sketches/reflected-arp/render.py \
  --arrangement crossing-lines-short --work tracks/same-way-home/renders/short-edit-next
```

Use `--arrangement crossing-lines-album` for the longer version. Both support `--start-bar` (one-based) and `--bars`. When using the remix worktree, pass `--project` with the path to the checkout that supplies the studio runtime.
