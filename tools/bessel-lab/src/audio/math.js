export const TAU = Math.PI * 2;
export const clamp = (x, lo, hi) => Math.max(lo, Math.min(hi, x));

export function besselJ(order, x) {
  let sum = 0;
  for (let i = 0; i < 64; i++) {
    const angle = (TAU * i) / 64;
    sum += Math.cos(order * angle - x * Math.sin(angle));
  }
  return sum / 64;
}

export function besselI(order, x) {
  let sum = 0;
  for (let i = 0; i < 64; i++) {
    const angle = (TAU * i) / 64;
    sum += Math.exp(x * Math.cos(angle)) * Math.cos(order * angle);
  }
  return sum / 64;
}

export function besselK0(x) {
  let sum = 0;
  for (let i = 0; i < 96; i++)
    sum += Math.exp(-x * Math.cosh((i + 0.5) * 0.085));
  return sum * 0.085;
}

export function henonStep(previous, current, a, b) {
  const value = 1 - a * current * current + b * previous;
  // Parameter changes can leave the bounded attractor. Restart the same seed.
  return Number.isFinite(value) && Math.abs(value) < 2
    ? [current, value]
    : [0, 1];
}

export function tableLookup(table, x, lo = -1, hi = 1) {
  const index = clamp((x - lo) / (hi - lo), 0, 1) * (table.length - 1);
  const i = Math.min(Math.floor(index), table.length - 2);
  return table[i] + (table[i + 1] - table[i]) * (index - i);
}

export function percussionEnvelope(t, decay, attack = 0.001) {
  if (t < attack) return t / attack;
  const progress = (t - attack) / decay;
  return progress < 1
    ? (Math.exp(-5 * progress) - Math.exp(-5)) / (1 - Math.exp(-5))
    : 0;
}

export class Filter {
  constructor(type, frequency, q, rate) {
    const w = (TAU * Math.min(frequency, rate * 0.45)) / rate;
    const c = Math.cos(w),
      a = Math.sin(w) / (2 * q);
    const divisor = 1 + a;
    const n =
      type === "highpass"
        ? [(1 + c) / 2, -(1 + c), (1 + c) / 2]
        : type === "lowpass"
          ? [(1 - c) / 2, 1 - c, (1 - c) / 2]
          : [a, 0, -a];
    this.b0 = n[0] / divisor;
    this.b1 = n[1] / divisor;
    this.b2 = n[2] / divisor;
    this.a1 = (-2 * c) / divisor;
    this.a2 = (1 - a) / divisor;
    this.z1 = 0;
    this.z2 = 0;
  }
  next(x) {
    const out = this.b0 * x + this.z1;
    this.z1 = this.b1 * x - this.a1 * out + this.z2;
    this.z2 = this.b2 * x - this.a2 * out;
    return out;
  }
}
