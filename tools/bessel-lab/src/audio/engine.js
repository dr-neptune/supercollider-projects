import { copyDefaults, MODELS } from "../models.js";
import {
  besselJ,
  besselI,
  besselK0,
  tableLookup,
  percussionEnvelope as env,
  clamp,
  TAU,
  Filter,
  henonStep,
} from "./math.js";
import { Plate } from "./plate.js";
import { grooveEvents } from "./groove.js";

const kickTable = Float64Array.from({ length: 1025 }, (_, i) =>
  besselJ(1, (i / 1024) * 20 - 10),
);
const k0 = besselK0(0.19);
const crashTable = Float64Array.from(
  { length: 513 },
  (_, i) => besselK0(0.19 + (4.5 * i) / 512) / k0,
);
const hatWeights = [1.5, 5].map((k) =>
  Array.from({ length: 6 }, (_, n) => besselI(n, k) / besselI(0, k)),
);
const snareModes = [
  [0, 2.40483],
  [1, 3.83171],
  [2, 5.13562],
  [0, 5.52008],
  [3, 6.38016],
  [1, 7.01559],
  [2, 8.41724],
].map(([order, root]) => ({
  ratio: root / 2.40483,
  inner: besselJ(order, 0.24 * root),
  outer: besselJ(order, 0.68 * root),
}));
const ringRoots = [
  5.183072, 5.391181, 5.965934, 10.443247, 10.894432, 15.688425,
];
const crashFreq = [1049, 1597, 2417, 3271, 4481, 5791, 7147, 9397, 11443];
const PAN = {
  kick: 0,
  snare: -0.1,
  tom: 0,
  hat: 0.29,
  ride: -0.29,
  rim: -0.38,
  crash: 0.1,
};

class Voice {
  constructor(id, params, strength, rate, extra) {
    this.id = id;
    this.p = { ...params };
    this.strength = strength;
    this.rate = rate;
    this.time = 0;
    this.phase = 0;
    this.feed = 0;
    this.extra = extra;
    const pan = extra.pan ?? PAN[id];
    this.left = Math.cos(((pan + 1) * Math.PI) / 4);
    this.right = Math.sin(((pan + 1) * Math.PI) / 4);
    this.frequency = params.frequency * (extra.tune ?? 1);
    this.phases = new Float64Array(16);
    this.duration =
      id === "tom"
        ? params.decay + 0.03
        : id === "kick"
          ? params.decay + 0.002
          : id === "ride"
            ? params.decay
            : id === "rim"
              ? params.decay + 0.003
              : id === "snare"
                ? 0.25
                : id === "crash"
                  ? params.decay * (extra.decayScale ?? 1)
                  : 0.5;
    if (id === "tom") {
      this.q = 0;
      this.v = clamp(strength * 1.68, 0, 1.2);
      this.h = (TAU * this.frequency) / (rate * 2);
      this.damp = Math.exp(-13.82 / (params.decay * rate * 2));
      this.sympathetic = new Filter("bandpass", 104, 1 / 0.26, rate);
    }
    if (id === "ride") {
      this.plate = new Plate(
        rate,
        params.frequency,
        clamp(strength / 0.31, 0.05, 1.18),
        params.coupling,
        params.decay,
      );
      this.high = new Filter("highpass", 1550, 0.707, rate);
    }
    if (id === "snare")
      this.filters = [
        new Filter("bandpass", 2280, 1 / 0.95, rate),
        new Filter("bandpass", 5480, 1 / 0.72, rate),
      ];
    if (id === "hat") {
      this.open = extra.open;
      this.duration = Math.min(
        0.055 + this.open * 0.37,
        extra.chokeSeconds ?? 1,
      );
      this.high = new Filter("highpass", 6600, 0.707, rate);
    }
    if (id === "crash")
      this.filters = crashFreq.map(
        (f) => new Filter("bandpass", f * params.brightness, 1 / 0.28, rate),
      );
  }
  next(noise) {
    const { id, p, rate, strength: s, time: t } = this;
    const dt = 1 / rate;
    let out = 0;
    this.feed = 0;
    if (id === "kick") {
      const pitch =
        this.frequency + 94 * Math.exp(-t * 260) + 16 * Math.exp(-t * 65);
      this.phase += TAU * pitch * dt;
      const x = Math.sin(this.phase + Math.sin(this.phase * 1.51) * 0.18);
      const shape = tableLookup(kickTable, 3 * x + p.warp * x * x * x, -10, 10);
      out =
        (x * 0.72 + shape * env(t, 0.082, 0.0009) * 0.83) *
        env(t, p.decay, 0.0015) *
        s;
    } else if (id === "tom") {
      for (let i = 0; i < 2; i++) {
        this.v =
          this.v * this.damp -
          this.h * this.q * (1 + p.hardness * this.q * this.q);
        this.q += this.h * this.v;
      }
      const fade =
        Math.min(1, t / 0.001) * Math.min(1, (this.duration - t) / 0.028);
      const shell =
        [1.4303, 1.8346, 2.2243].reduce(
          (sum, r, i) =>
            sum +
            Math.sin(TAU * this.frequency * r * t) * [0.24, 0.13, 0.07][i],
          0,
        ) *
        env(t, 0.12) *
        s *
        1.68;
      out = (this.q + shell) * fade * 0.69;
      this.feed =
        this.sympathetic.next(this.q) *
        clamp((118 / this.frequency) ** 4, 0.06, 2) *
        fade;
    } else if (id === "snare") {
      let head = 0;
      for (let i = 0; i < snareModes.length; i++) {
        const mode = snareModes[i];
        this.phases[i] +=
          TAU * 179 * mode.ratio * (1 + 0.22 * Math.exp(-t * 160)) * dt;
        const weight =
          mode.inner + (mode.outer - mode.inner) * (this.extra.strike ?? 0.38);
        head +=
          Math.sin(this.phases[i]) *
          weight *
          env(t, 0.17 / Math.sqrt(mode.ratio));
      }
      const wires =
        (this.filters[0].next(noise) + this.filters[1].next(noise) * 0.72) *
        env(t, 0.17) *
        1.15;
      out = Math.tanh(head * 0.9 + wires) * s;
      this.feed = head * s * 0.95;
    } else if (id === "hat") {
      for (let n = 0; n < 6; n++) {
        const w =
          hatWeights[0][n] + (hatWeights[1][n] - hatWeights[0][n]) * this.open;
        for (let b = 0; b < 2; b++) {
          const carrier = [7187, 8723][b],
            gap = [851, 1153][b];
          out += Math.sin(TAU * (carrier + n * gap) * t + n * 0.73) * w;
          if (n) out += Math.sin(TAU * (carrier - n * gap) * t + n * 0.73) * w;
        }
      }
      const pedal = Math.min(1, (this.duration - t) / 0.009);
      out =
        (out * 0.14 + this.high.next(noise) * 0.42) *
        env(t, 0.055 + this.open * 0.37, 0.0008) *
        pedal *
        s;
    } else if (id === "rim") {
      for (let i = 0; i < 6; i++)
        out +=
          Math.sin(((TAU * this.frequency * ringRoots[i]) / ringRoots[0]) * t) *
          [0.49, 0.21, 0.17, 0.31, 0.18, 0.12][i] *
          env(t, p.decay * [1, 0.69, 0.56, 0.4, 0.35, 0.23][i], 0.0006);
      out *= s;
    } else if (id === "ride") {
      const plate = this.plate.next();
      const pickup =
        t < 0.032
          ? 0.18 + 0.82 * (t / 0.032)
          : 0.8 + 0.2 * Math.exp(-(t - 0.032) / 0.1);
      const tap =
        Math.sin(TAU * 2311 * t) *
        env(t, 0.082, 0.0005) *
        (this.extra.bell ?? 0.4) *
        clamp(s / 0.31, 0.05, 1.18);
      out =
        (this.high.next(plate) * 1.25 * pickup + plate * 0.17 + tap * 0.26) *
        0.44 *
        Math.min(1, t / 0.0007) *
        Math.min(1, (this.duration - t) / 0.09);
    } else if (id === "crash") {
      for (let i = 0; i < 9; i++) {
        const weight = tableLookup(
          crashTable,
          (t / this.duration) * (0.84 + 0.105 * i),
          0,
          1,
        );
        out +=
          (this.filters[i].next(noise) * 0.88 +
            Math.sin(TAU * crashFreq[i] * p.brightness * t + i * 0.87) *
              0.085) *
          weight;
      }
      out =
        (Math.tanh(out * 0.6) / 0.6) *
        Math.min(1, t / 0.004) *
        Math.min(1, (this.duration - t) / 0.086) *
        s;
    }
    this.time += dt;
    return Number.isFinite(out) ? out : 0;
  }
}

class Wires {
  constructor(rate) {
    this.rate = rate;
    this.q = new Float64Array(3);
    this.v = new Float64Array(3);
    this.old = 0;
    this.shake = 0;
    this.high = new Filter("highpass", 1280, 0.707, rate);
    this.bands = [
      new Filter("bandpass", 2780, 1 / 0.9, rate),
      new Filter("bandpass", 5240, 1 / 0.78, rate),
    ];
    this.damp = Math.exp(-260 / (rate * 2));
    this.release = Math.exp(-6.908 / (0.022 * rate));
  }
  next(drive, noise, params) {
    let total = 0;
    drive = clamp(drive, -2, 2);
    for (let i = 0; i < 3; i++) {
      const h = (TAU * [727, 1123, 1697][i]) / (this.rate * 2);
      let force = 0;
      for (let step = 1; step <= 2; step++) {
        const depth = Math.max(
          0,
          this.old +
            ((drive - this.old) * step) / 2 -
            this.q[i] -
            params.gap * [0.87, 1, 1.16][i],
        );
        force = params.stiffness * depth * Math.sqrt(depth);
        this.v[i] = this.damp * this.v[i] + h * (force - this.q[i]);
        this.q[i] += h * this.v[i];
      }
      total += force / 3;
    }
    this.old = drive;
    this.shake = this.shake * this.release + total * (1 - this.release);
    const rattle =
      (this.bands[0].next(noise) + this.bands[1].next(noise)) *
      Math.sqrt(Math.max(0, this.shake));
    return Math.tanh(rattle * 1.1 + this.high.next(total) * 0.9) * 0.92;
  }
}

export class KitEngine {
  constructor(rate = 48000) {
    this.rate = rate;
    this.params = copyDefaults();
    this.events = grooveEvents();
    this.bpm = 116;
    this.solo = null;
    this.strike = 0.8;
    this.frame = 0;
    this.position = 0;
    this.playing = false;
    this.step = -1;
    this.hits = [];
    this.seed = 1973;
    this.voices = [];
    this.wires = new Wires(rate);
    this.henon = [0, 1];
    this.peak = 0;
  }
  setParams(params) {
    for (const model of MODELS)
      for (const c of model.controls) {
        const value = params[model.id]?.[c.id];
        if (Number.isFinite(value))
          this.params[model.id][c.id] = clamp(value, c.min, c.max);
      }
  }
  noise() {
    this.seed = (Math.imul(this.seed, 1664525) + 1013904223) >>> 0;
    return this.seed / 2147483648 - 1;
  }
  resetOrbit() {
    this.henon = [0, 1];
  }
  start() {
    this.stop();
    this.playing = true;
    this.frame = 0;
    this.position = 0;
    this.index = 0;
    this.cycle = 0;
    this.resetOrbit();
    this.seed = 1973;
  }
  stop() {
    this.playing = false;
    this.voices = [];
    this.wires = new Wires(this.rate);
    this.hits = [];
    this.step = -1;
    this.peak = 0;
  }
  trigger(voice, strength = 0.7, extra = {}) {
    if (!this.params[voice]) return;
    if (voice === "hat") {
      const p = this.params.hat;
      this.henon = henonStep(this.henon[0], this.henon[1], p.a, p.b);
      const value = this.henon[1];
      const opening = clamp((value + 1.3) / 2.6, 0, 1);
      extra = {
        ...extra,
        open: clamp(
          (extra.open ?? 0) * 0.56 +
            opening * opening * 0.43 +
            (p.opening - 0.35) * 0.8,
          0,
          1,
        ),
      };
      strength *= 0.77 + 0.4 * opening;
      // A new stroke closes the sounding pair, including isolated audition hits.
      for (const v of this.voices)
        if (v.id === "hat") v.duration = Math.min(v.duration, v.time + 0.009);
    }
    if (this.voices.length >= 48) this.voices.shift();
    this.voices.push(
      new Voice(
        voice,
        this.params[voice],
        strength * this.strike,
        this.rate,
        extra,
      ),
    );
    this.hits.push(voice);
  }
  render(left, right) {
    for (let i = 0; i < left.length; i++) {
      if (this.playing) {
        const secondsPerStep = 60 / this.bpm / 4;
        const position = this.position;
        // Audio-thread scheduling avoids drift and throttled UI timers.
        while (
          this.cycle * 128 + this.events[this.index].position <=
          position
        ) {
          const e = this.events[this.index];
          this.trigger(e.voice, e.strength, {
            ...e,
            chokeSeconds: e.chokeSteps * secondsPerStep - 0.006,
          });
          this.index++;
          if (this.index === this.events.length) {
            this.index = 0;
            this.cycle++;
          }
        }
        this.step = Math.floor(position) % 128;
        this.position += 1 / (this.rate * secondsPerStep);
        this.frame++;
      }
      let l = 0,
        r = 0,
        drive = 0;
      const noise = this.noise();
      for (const voice of this.voices) {
        const out = voice.next(noise);
        const audible = !this.solo || this.solo === voice.id;
        if (audible) {
          l += out * voice.left;
          r += out * voice.right;
        }
        if (voice.id === "snare" && (!this.solo || this.solo === "snare"))
          drive += voice.feed;
        if (
          voice.id === "tom" &&
          (!this.solo || ["tom", "snare"].includes(this.solo))
        )
          drive += voice.feed * this.params.snare.coupling;
      }
      const wire = this.wires.next(drive, noise, this.params.snare);
      if (!this.solo || ["tom", "snare"].includes(this.solo)) {
        l += wire * 0.905;
        r += wire * 0.426;
      }
      for (let v = this.voices.length - 1; v >= 0; v--)
        if (this.voices[v].time >= this.voices[v].duration)
          this.voices.splice(v, 1);
      // Smooth saturation also bounds overlapping hits at extreme settings.
      left[i] = Math.tanh(l * 0.75) * 0.85;
      right[i] = Math.tanh(r * 0.75) * 0.85;
      this.peak = Math.max(this.peak, Math.abs(left[i]), Math.abs(right[i]));
    }
  }
}
