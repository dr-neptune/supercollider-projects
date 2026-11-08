import workletUrl from "./worklet.js?worker&url";

// Vite bundles worklet imports. No worker instance is created on the UI thread.
export class AudioClient {
  constructor(onReport, onError) {
    this.onReport = onReport;
    this.onError = onError;
    this.context = null;
    this.node = null;
    this.ready = null;
  }
  async init(params, settings) {
    if (this.ready) {
      await this.ready;
      await this.context.resume();
      return;
    }
    this.ready = (async () => {
      this.context = new AudioContext({ latencyHint: "interactive" });
      await this.context.audioWorklet.addModule(workletUrl);
      this.node = new AudioWorkletNode(this.context, "drum-laboratory", {
        outputChannelCount: [2],
      });
      const started = new Promise((resolve, reject) => {
        const timeout = setTimeout(
          () => reject(new Error("Audio processor did not start")),
          5000,
        );
        this.node.port.onmessage = ({ data }) => {
          if (data.type === "ready") {
            clearTimeout(timeout);
            resolve();
          } else {
            this.onReport(data);
          }
        };
        this.node.onprocessorerror = () => {
          clearTimeout(timeout);
          reject(new Error("Audio processor stopped"));
          this.onError?.();
        };
      });
      this.analyser = this.context.createAnalyser();
      this.analyser.fftSize = 2048;
      this.analyser.smoothingTimeConstant = 0.75;
      this.gain = this.context.createGain();
      this.gain.gain.value = settings.volume;
      this.node
        .connect(this.gain)
        .connect(this.analyser)
        .connect(this.context.destination);
      this.send("params", { params });
      this.send("bpm", { value: settings.bpm });
      this.send("solo", { voice: settings.solo });
      this.send("strike", { value: settings.strike });
      await this.context.resume();
      await started;
    })();
    try {
      await this.ready;
    } catch (error) {
      await this.close();
      throw error;
    }
  }
  send(type, payload = {}) {
    this.node?.port.postMessage({ type, ...payload });
  }
  setVolume(value) {
    if (this.gain)
      this.gain.gain.setTargetAtTime(value, this.context.currentTime, 0.015);
  }
  async close() {
    this.node?.disconnect();
    if (this.context && this.context.state !== "closed")
      await this.context.close();
    this.context = null;
    this.node = null;
    this.ready = null;
  }
}
