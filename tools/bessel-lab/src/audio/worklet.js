import { KitEngine } from "./engine.js";

class DrumProcessor extends AudioWorkletProcessor {
  constructor() {
    super();
    this.engine = new KitEngine(sampleRate);
    this.report = 0;
    this.port.onmessage = ({ data }) => {
      if (data.type === "params") this.engine.setParams(data.params);
      if (data.type === "start") this.engine.start();
      if (data.type === "stop") this.engine.stop();
      if (data.type === "hit") this.engine.trigger(data.voice, 0.82);
      if (data.type === "solo") this.engine.solo = data.voice;
      if (data.type === "bpm")
        this.engine.bpm = Math.max(60, Math.min(170, data.value));
      if (data.type === "strike") this.engine.strike = data.value;
      if (data.type === "orbit") this.engine.resetOrbit();
    };
    this.port.postMessage({ type: "ready" });
  }
  process(_inputs, outputs) {
    const [left, right] = outputs[0];
    this.engine.render(left, right);
    this.report += left.length;
    if (this.report >= sampleRate / 30) {
      this.port.postMessage({
        step: this.engine.step,
        hits: [...new Set(this.engine.hits)],
        peak: this.engine.peak,
      });
      this.engine.hits = [];
      this.engine.peak = 0;
      this.report = 0;
    }
    return true;
  }
}
registerProcessor("drum-laboratory", DrumProcessor);
