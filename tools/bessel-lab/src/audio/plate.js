import { TAU } from "./math.js";

// Direct port of nix/equation-drums/EquationDrums.cpp.
// Cosine modes of a periodic rectangular plate, aspect ratio 1.13.
// Eliminating the Airy stress creates a positive stretching potential.
export const MODES = [
  [1, 0],
  [0, 1],
  [1, 1],
  [1, -1],
  [2, 1],
  [1, 2],
  [2, -1],
  [2, 2],
  [3, 1],
  [1, 3],
];
const norm = ([x, y]) => x * x + y * y * 1.13 * 1.13;
export const OMEGA2 = MODES.map((k) => (norm(k) ** 2 + 0.28 * norm(k)) / 1.28);
const pickup = MODES.map(
  ([x, y]) => Math.cos(0.48 * x + 0.89 * y) / Math.sqrt(norm([x, y])),
);
const stressModes = [];
const pairs = [];
for (let i = 0; i < MODES.length; i++) {
  for (let j = i + 1; j < MODES.length; j++) {
    const [ax, ay] = MODES[i],
      [bx, by] = MODES[j];
    const cross = 1.13 * (ax * by - ay * bx);
    if (!cross) continue;
    for (const sign of [-1, 1]) {
      let x = ax + sign * bx,
        y = ay + sign * by;
      if (x < 0 || (!x && y < 0)) {
        x = -x;
        y = -y;
      }
      let stress = stressModes.findIndex((k) => k[0] === x && k[1] === y);
      if (stress < 0) {
        stress = stressModes.length;
        stressModes.push([x, y]);
      }
      pairs.push({ i, j, stress, weight: (cross * cross) / norm([x, y]) });
    }
  }
}

export class Plate {
  constructor(rate, frequency, strength, coupling, decay) {
    this.q = new Float64Array(10);
    this.v = new Float64Array([
      0.98 * strength,
      0.8 * strength,
      0.24 * strength,
      -0.13 * strength,
      0,
      0,
      0,
      0,
      0,
      0,
    ]);
    this.stress = new Float64Array(stressModes.length);
    this.gradient = new Float64Array(10);
    this.h = (TAU * frequency) / (rate * 2);
    this.coupling = coupling;
    this.damping = OMEGA2.map((v) =>
      Math.exp((-(11 + 2 * Math.sqrt(v)) * (0.9 / decay)) / (rate * 2)),
    );
  }
  next() {
    const { q, v, stress, gradient } = this;
    for (let step = 0; step < 2; step++) {
      stress.fill(0);
      gradient.fill(0);
      for (const p of pairs) stress[p.stress] += p.weight * q[p.i] * q[p.j];
      for (const p of pairs) {
        const g = stress[p.stress] * p.weight;
        gradient[p.i] += g * q[p.j];
        gradient[p.j] += g * q[p.i];
      }
      for (let i = 0; i < 10; i++) {
        v[i] =
          this.damping[i] * v[i] -
          this.h * (OMEGA2[i] * q[i] + this.coupling * gradient[i]);
        q[i] += this.h * v[i];
      }
    }
    let out = 0;
    for (let i = 0; i < 10; i++) out += pickup[i] * v[i];
    return out;
  }
}
