export function grooveEvents() {
  const events = [];
  const add = (bar, step, voice, strength, extra = {}) => {
    const swing = Math.floor(step) % 2 ? 0.075 : 0;
    events.push({
      position: bar * 16 + step + swing,
      voice,
      strength,
      ...extra,
    });
  };
  const hats = [];
  for (let bar = 0; bar < 8; bar++) {
    const kicks = [
      [0, 5.5, 10],
      [0, 6, 9.5, 14],
      [0, 5.5, 10, 14.5],
      [0, 6, 10],
      [0, 5.5, 10],
      [0, 6, 9.5, 14],
      [0, 5.5, 10, 15],
      [0, 6],
    ][bar];
    kicks.forEach((step, i) =>
      add(bar, step, "kick", [0.82, 0.62, 0.72, 0.57][i]),
    );
    let ticks = bar < 4 ? [0, 2, 4, 6, 8, 10, 12, 14] : [2, 6, 10, 14];
    if (bar === 7) ticks = [2, 6];
    if (bar === 1 || bar === 5)
      ticks = [...ticks, 13, 15].sort((a, b) => a - b);
    const opens = [[14], [], [6], [14], [], [14], [6], []][bar];
    ticks.forEach((step) =>
      hats.push({
        bar,
        step,
        open: opens.includes(step) ? 1 : 0,
        strength: step % 2 ? 0.12 : step % 4 ? 0.24 : 0.32,
      }),
    );
    add(bar, 4.05, "snare", 0.66, { strike: 0.31 });
    if (bar !== 7) add(bar, 12.05, "snare", 0.72, { strike: 0.46 });
    if ([1, 2, 5].includes(bar)) add(bar, 11, "snare", 0.16, { strike: 0.84 });
    if ([0, 2, 4, 6].includes(bar)) add(bar, 7, "rim", 0.32);
    if ([1, 5].includes(bar)) add(bar, 15.5, "rim", 0.23, { tune: 891 / 735 });
    if (bar >= 4)
      (bar === 7 ? [0, 3] : [0, 3, 6, 8, 11, 14]).forEach((step, i) =>
        add(bar, step, "ride", [0.31, 0.15, 0.2, 0.26, 0.14, 0.21][i], {
          bell: step === 0 ? 0.72 : 0.24,
        }),
      );
  }
  hats.forEach((hit, i) => {
    const next = hats[i + 1];
    const steps = next
      ? (next.bar - hit.bar) * 16 +
        next.step -
        hit.step +
        ((next.step % 2) - (hit.step % 2)) * 0.075
      : 8;
    add(hit.bar, hit.step, "hat", hit.strength, {
      open: hit.open,
      chokeSteps: steps,
    });
  });
  [
    [3, 13.5, 173, -0.36, 0.48],
    [3, 15, 111, 0.34, 0.57],
    [7, 8, 184, -0.42, 0.59],
    [7, 10.5, 148, -0.15, 0.48],
    [7, 12, 121, 0.18, 0.63],
    [7, 14, 99, 0.42, 0.68],
  ].forEach(([bar, step, f, pan, level]) =>
    add(bar, step, "tom", level, { tune: f / 136, pan }),
  );
  add(4, 0, "crash", 0.32, { decayScale: 1.36 / 1.75, pan: -0.15 });
  add(7, 15.25, "snare", 0.22, { strike: 0.72 });
  return events.sort((a, b) => a.position - b.position);
}
