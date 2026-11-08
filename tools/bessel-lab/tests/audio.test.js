import test from "node:test";
import assert from "node:assert/strict";
import { KitEngine } from "../src/audio/engine.js";
import { Plate } from "../src/audio/plate.js";
import { besselJ, besselI, besselK0 } from "../src/audio/math.js";
import { copyDefaults, MODELS } from "../src/models.js";
import { grooveEvents } from "../src/audio/groove.js";

function render(engine, seconds) {
  const left = new Float32Array(Math.round(seconds * engine.rate));
  const right = new Float32Array(left.length);
  engine.render(left, right);
  assert.ok(
    left.every(Number.isFinite) && right.every(Number.isFinite),
    "finite samples",
  );
  assert.ok(
    left.every((v) => Math.abs(v) <= 0.85) &&
      right.every((v) => Math.abs(v) <= 0.85),
    "bounded output",
  );
  return left;
}
const energy = (data) => data.reduce((sum, v) => sum + v * v, 0) / data.length;

test("Bessel quadrature agrees with reference values", () => {
  assert.ok(Math.abs(besselJ(0, 0) - 1) < 1e-12);
  assert.ok(Math.abs(besselJ(1, 1) - 0.4400505857) < 1e-9);
  assert.ok(Math.abs(besselI(0, 1) - 1.2660658778) < 1e-9);
  assert.ok(Math.abs(besselK0(1) - 0.4210244382) < 1e-8);
});

test("the original eight bars retain every hit before the closing downbeat", () => {
  const events = grooveEvents();
  assert.equal(events.length, 129);
  assert.deepEqual([...new Set(events.map((e) => e.voice))].sort(), [
    "crash",
    "hat",
    "kick",
    "ride",
    "rim",
    "snare",
    "tom",
  ]);
  assert.ok(events.every((e) => e.position >= 0 && e.position < 128));
  assert.ok(events.every((e, i) => !i || events[i - 1].position <= e.position));
});

test("each voice produces finite non-silent output at both browser sample rates", () => {
  for (const rate of [44100, 48000])
    for (const model of MODELS) {
      const engine = new KitEngine(rate);
      engine.trigger(model.id);
      assert.ok(energy(render(engine, 1)) > 1e-8, model.id + " is audible");
    }
});

test("all controls change rendered audio, including the contact gap", () => {
  for (const model of MODELS)
    for (const control of model.controls) {
      const outputs = [control.min, control.max].map((value) => {
        const engine = new KitEngine();
        const params = copyDefaults();
        params[model.id][control.id] = value;
        engine.setParams(params);
        if (model.id === "snare") {
          engine.solo = "snare";
          engine.params.tom.frequency = 99;
          engine.strike = 1;
          engine.trigger("tom", 0.9);
        } else if (model.id === "hat") {
          // b multiplies the previous state. It is silent on the first
          // iteration of the (0, 1) seed and influences subsequent strokes.
          engine.trigger("hat", 0.8);
          render(engine, 0.15);
          engine.trigger("hat", 0.8);
        } else engine.trigger(model.id, 0.8);
        return render(engine, 0.6);
      });
      let difference = 0;
      for (let i = 0; i < outputs[0].length; i++)
        difference += Math.abs(outputs[0][i] - outputs[1][i]);
      assert.ok(
        difference > 1e-4,
        model.id + "." + control.id + " changes audio",
      );
    }
});

test("nonlinear plate transfers energy into initially resting upper modes", () => {
  const linear = new Plate(48000, 468, 1, 0, 0.9);
  const nonlinear = new Plate(48000, 468, 1, 32, 0.9);
  for (let i = 0; i < 1800; i++) {
    linear.next();
    nonlinear.next();
  }
  assert.equal(energy(linear.v.slice(4)), 0);
  assert.ok(energy(nonlinear.v.slice(4)) > 1e-5);
});

test("tom coupling reaches the shared wire model and zero coupling is silent", () => {
  const rms = [0, 0.65].map((coupling) => {
    const engine = new KitEngine();
    engine.params.snare.coupling = coupling;
    engine.params.tom.frequency = 99;
    engine.solo = "snare";
    engine.strike = 1;
    engine.trigger("tom", 0.9);
    return energy(render(engine, 0.6));
  });
  assert.equal(rms[0], 0);
  assert.ok(rms[1] > 1e-5);
});

test("tempo changes advance continuously and stop clears all residual audio", () => {
  const engine = new KitEngine();
  engine.start();
  render(engine, 0.5);
  const position = engine.position;
  engine.bpm = 80;
  render(engine, 0.25);
  assert.ok(
    Math.abs(engine.position - position - ((0.25 * 80) / 60) * 4) < 1e-8,
  );
  engine.stop();
  assert.equal(energy(render(engine, 0.1)), 0);
});

test("start restarts a reproducible groove and extremes stay finite", () => {
  const engine = new KitEngine();
  engine.start();
  const first = render(engine, 0.7);
  engine.start();
  assert.deepEqual(render(engine, 0.7), first);
  for (const extreme of ["min", "max"]) {
    const params = copyDefaults();
    for (const m of MODELS)
      for (const c of m.controls) params[m.id][c.id] = c[extreme];
    engine.setParams(params);
    engine.start();
    const output = render(engine, 18);
    assert.ok(energy(output) > 1e-7);
  }
});
