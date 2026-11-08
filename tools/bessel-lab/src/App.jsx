import { useEffect, useRef, useState } from "react";
import katex from "katex";
import { MODELS, copyDefaults, formatValue } from "./models.js";
import { AudioClient } from "./audio/client.js";
import { grooveEvents } from "./audio/groove.js";
import Plot from "./components/Plot.jsx";
import Spectrum from "./components/Spectrum.jsx";

const groove = grooveEvents();
const icons = {
  kick: "◉",
  snare: "⊙",
  tom: "◔",
  hat: "≋",
  ride: "◎",
  rim: "⊡",
  crash: "✳",
};

function KnobControl({ control, value, onChange }) {
  const percentage =
    ((value - control.min) / (control.max - control.min)) * 100;
  return (
    <div className="parameter">
      <div className="parameter-heading">
        <label htmlFor={control.id}>
          {control.label} <i>{control.symbol}</i>
        </label>
        <output htmlFor={control.id}>
          {formatValue(value, control)}
          <span>{control.unit || ""}</span>
        </output>
      </div>
      <input
        id={control.id}
        type="range"
        min={control.min}
        max={control.max}
        step={control.step}
        value={value}
        aria-valuetext={
          formatValue(value, control) + (control.unit ? " " + control.unit : "")
        }
        style={{ "--value": percentage + "%" }}
        onChange={(e) => onChange(Number(e.target.value))}
      />
      <div className="range-ends">
        <span>{control.min}</span>
        <span>
          {control.max}
          {control.unit ? " " + control.unit : ""}
        </span>
      </div>
      {control.hint && <p className="control-hint">{control.hint}</p>}
    </div>
  );
}

export default function App() {
  const [params, setParams] = useState(copyDefaults);
  const [selected, setSelected] = useState("tom");
  const [playing, setPlaying] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [bpm, setBpm] = useState(116);
  const [tempoDraft, setTempoDraft] = useState("116");
  const [volume, setVolume] = useState(0.65);
  const [strike, setStrike] = useState(0.8);
  const [solo, setSolo] = useState(null);
  const [step, setStep] = useState(-1);
  const [flash, setFlash] = useState({});
  const [analyser, setAnalyser] = useState(null);
  const [plotMode, setPlotMode] = useState("model");
  const [peak, setPeak] = useState(0);
  const client = useRef(null);
  const latest = useRef({});
  const model = MODELS.find((m) => m.id === selected);
  latest.current = { params, bpm, volume, strike, solo, playing };
  if (!client.current)
    client.current = new AudioClient(
      (report) => {
        setStep(report.step);
        setPeak(report.peak);
        if (report.hits.length)
          setFlash((old) => ({
            ...old,
            ...Object.fromEntries(
              report.hits.map((id) => [id, performance.now()]),
            ),
          }));
      },
      () => {
        setPlaying(false);
        setAnalyser(null);
        setError(
          "The audio processor stopped. Press Play to restart the engine.",
        );
        void client.current.close();
      },
    );

  const ensureAudio = async () => {
    setError("");
    setLoading(true);
    try {
      await client.current.init(latest.current.params, latest.current);
      const current = latest.current;
      client.current.send("params", { params: current.params });
      client.current.send("solo", { voice: current.solo });
      client.current.send("bpm", { value: current.bpm });
      client.current.send("strike", { value: current.strike });
      client.current.setVolume(current.volume);
      setAnalyser(client.current.analyser);
      return true;
    } catch {
      setError(
        "Audio could not start. Open this app on localhost or HTTPS in a browser with Web Audio support.",
      );
      return false;
    } finally {
      setLoading(false);
    }
  };
  const play = async () => {
    if (latest.current.playing) {
      client.current.send("stop");
      setPlaying(false);
      setStep(-1);
      return;
    }
    if (await ensureAudio()) {
      client.current.send("start");
      setPlaying(true);
    }
  };
  const hit = async (id = selected) => {
    if (await ensureAudio()) client.current.send("hit", { voice: id });
  };
  useEffect(() => {
    client.current.send("params", { params });
  }, [params]);
  useEffect(() => {
    client.current.send("bpm", { value: bpm });
    setTempoDraft(String(bpm));
  }, [bpm]);
  useEffect(() => {
    client.current.send("solo", { voice: solo });
  }, [solo]);
  useEffect(() => {
    client.current.send("strike", { value: strike });
  }, [strike]);
  useEffect(() => {
    client.current.setVolume(volume);
  }, [volume]);
  useEffect(
    () => () => {
      void client.current.close();
    },
    [],
  );
  useEffect(() => {
    const onKey = (e) => {
      if (e.key === "Escape") {
        client.current.send("stop");
        setPlaying(false);
        setStep(-1);
        return;
      }
      if (
        ["INPUT", "SELECT", "TEXTAREA"].includes(e.target.tagName) ||
        e.ctrlKey ||
        e.metaKey ||
        e.altKey
      )
        return;
      if (e.code === "Space" && e.target.tagName !== "BUTTON") {
        e.preventDefault();
        void play();
      }
      const voice = MODELS.find((m) => m.key === e.key);
      if (voice && !e.repeat) {
        setSelected(voice.id);
        void hit(voice.id);
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  });
  const reset = () => {
    setParams((old) => ({
      ...old,
      [selected]: { ...copyDefaults()[selected] },
    }));
    client.current.send("orbit");
  };
  const bar = step < 0 ? 0 : Math.floor(step / 16);
  const visibleStep = step < 0 ? -1 : step % 16;
  const equation = katex.renderToString(model.equation, {
    throwOnError: false,
    displayMode: true,
  });
  return (
    <div className="app-shell">
      <header className="topbar">
        <a href="./" className="wordmark" aria-label="Drum laboratory home">
          <span className="brand-mark" aria-hidden="true" />
          <span>
            drum<span className="wordmark-muted"> / laboratory</span>
          </span>
        </a>
        <span className="audio-status">
          <span className={analyser ? "status-dot ready" : "status-dot"} />
          {analyser ? "AUDIO READY" : "AUDIO OFF"}
        </span>
      </header>
      <main>
        <div className="page-heading">
          <div>
            <div className="eyebrow">SOUND, BY EQUATION</div>
            <h1>Explore the drum kit.</h1>
            <p>Choose a drum, change its parameters, and listen.</p>
          </div>
          <button
            className={"play-button " + (playing ? "playing" : "")}
            onClick={play}
            disabled={loading}
            aria-label={playing ? "Stop groove" : "Play groove"}
          >
            <span aria-hidden="true">{playing ? "■" : "▶"}</span>
            {loading
              ? "Starting audio…"
              : playing
                ? "Stop groove"
                : "Play groove"}
            <kbd>space</kbd>
          </button>
        </div>
        {error && (
          <div className="error" role="alert">
            {error}
          </div>
        )}
        <section className="instrument" aria-label="Instrument editor">
          <aside className="voice-panel">
            <div className="panel-label">
              THE KIT <span>7 voices</span>
            </div>
            <nav aria-label="Select drum">
              {MODELS.map((m) => (
                <button
                  key={m.id}
                  className={"voice " + (selected === m.id ? "selected" : "")}
                  onClick={() => setSelected(m.id)}
                  aria-pressed={selected === m.id}
                >
                  <span className="voice-symbol" aria-hidden="true">
                    {icons[m.id]}
                  </span>
                  <span>{m.name}</span>
                  <span
                    key={flash[m.id]}
                    className={
                      flash[m.id] ? "voice-light pulse" : "voice-light"
                    }
                    aria-hidden="true"
                  />
                  <kbd>{m.key}</kbd>
                </button>
              ))}
            </nav>
            <div className="kit-help">
              {solo ? (
                <>
                  Soloing {MODELS.find((m) => m.id === solo).name}.{" "}
                  <button className="text-button" onClick={() => setSolo(null)}>
                    Clear solo
                  </button>
                  <br />
                </>
              ) : null}
              Press 1–7 to strike a drum.
              <br />
              Escape stops all sound.
            </div>
            <label className="strike-label" htmlFor="strike">
              Strike strength <output>{Math.round(strike * 100)}%</output>
            </label>
            <input
              id="strike"
              type="range"
              min=".25"
              max="1"
              step=".01"
              value={strike}
              style={{ "--value": ((strike - 0.25) / 0.75) * 100 + "%" }}
              onChange={(e) => setStrike(Number(e.target.value))}
            />
          </aside>
          <div className="voice-editor">
            <div className="editor-heading">
              <div>
                <div className="eyebrow model-family">{model.subtitle}</div>
                <h2>{model.name}</h2>
              </div>
              <div className="voice-actions">
                <button
                  className={
                    "button solo " + (solo === selected ? "active" : "")
                  }
                  aria-pressed={solo === selected}
                  onClick={() => setSolo(solo === selected ? null : selected)}
                >
                  Solo
                </button>
                <button
                  className="button strike-button"
                  onClick={() => hit()}
                  disabled={loading}
                >
                  Strike <span aria-hidden="true">↗</span>
                </button>
              </div>
            </div>
            <div className="editor-columns">
              <div className="equation-side">
                <div
                  className="equation"
                  aria-label={model.subtitle + " equation"}
                  dangerouslySetInnerHTML={{ __html: equation }}
                />
                <p className="model-description">{model.description}</p>
                <div className="plot">
                  <div className="plot-toolbar">
                    <span>
                      {plotMode === "model" ? model.plot : "Audio waveform"}
                    </span>
                    <div className="segmented" aria-label="Plot view">
                      <button
                        aria-pressed={plotMode === "model"}
                        onClick={() => setPlotMode("model")}
                      >
                        Model
                      </button>
                      <button
                        aria-pressed={plotMode === "wave"}
                        onClick={() => setPlotMode("wave")}
                      >
                        Output
                      </button>
                    </div>
                  </div>
                  <Plot
                    model={model}
                    params={params[selected]}
                    analyser={analyser}
                    mode={plotMode}
                    running={Boolean(analyser)}
                  />
                  <div className="plot-axis">
                    <span>
                      {plotMode === "model" ? model.yLabel : "AMPLITUDE"}
                    </span>
                    <span>
                      {plotMode === "model" ? model.xLabel : "TIME"} →
                    </span>
                  </div>
                </div>
                <p className="model-note">
                  {model.note ||
                    (model.id === "hat"
                      ? "The same seed starts every groove. An escaped orbit restarts from that seed."
                      : "Switch to Output to see the sound as you play. New settings apply on the next strike.")}
                </p>
              </div>
              <div className="parameters">
                <div className="parameter-title">
                  <span>PARAMETERS</span>
                  <button
                    className="text-button"
                    onClick={reset}
                    aria-label={"Reset " + model.name + " parameters"}
                  >
                    ↺ Reset
                  </button>
                </div>
                {model.controls.map((c) => (
                  <KnobControl
                    key={selected + c.id}
                    control={c}
                    value={params[selected][c.id]}
                    onChange={(value) =>
                      setParams((old) => ({
                        ...old,
                        [selected]: { ...old[selected], [c.id]: value },
                      }))
                    }
                  />
                ))}
              </div>
            </div>
          </div>
        </section>

        <section className="groove-panel" aria-label="Groove pattern">
          <div className="groove-toolbar">
            <div>
              <h3>The groove</h3>
              <span>
                8 bars · 4/4{" "}
                <span className="groove-position">
                  {playing ? "Bar " + (bar + 1) + " / 8" : "Ready to play"}
                </span>
              </span>
            </div>
            <div className="tempo">
              <button
                aria-label="Decrease tempo"
                onClick={() => setBpm((v) => Math.max(60, v - 1))}
              >
                −
              </button>
              <label htmlFor="tempo">
                <input
                  id="tempo"
                  aria-label="Tempo"
                  type="number"
                  min="60"
                  max="170"
                  value={tempoDraft}
                  onChange={(e) => {
                    setTempoDraft(e.target.value);
                    const value = Number(e.target.value);
                    if (value >= 60 && value <= 170) setBpm(value);
                  }}
                  onBlur={() => {
                    const value = Number(tempoDraft);
                    const next =
                      tempoDraft && Number.isFinite(value)
                        ? Math.min(170, Math.max(60, value))
                        : bpm;
                    setBpm(next);
                    setTempoDraft(String(next));
                  }}
                  onKeyDown={(e) => {
                    if (e.key === "Enter") e.currentTarget.blur();
                  }}
                />
                <span>BPM</span>
              </label>
              <button
                aria-label="Increase tempo"
                onClick={() => setBpm((v) => Math.min(170, v + 1))}
              >
                +
              </button>
            </div>
          </div>
          <div
            className="sequencer"
            aria-label={"Pattern for bar " + (bar + 1)}
          >
            <div className="step-labels">
              <span />
              {Array.from({ length: 16 }, (_, i) => (
                <span key={i}>{i % 4 === 0 ? i / 4 + 1 : "·"}</span>
              ))}
            </div>
            {MODELS.map((m) => (
              <div
                key={m.id}
                className={
                  "track " + (selected === m.id ? "track-selected" : "")
                }
              >
                <button onClick={() => setSelected(m.id)}>{m.name}</button>
                {Array.from({ length: 16 }, (_, i) => {
                  const active = groove.some(
                    (e) =>
                      e.voice === m.id &&
                      Math.floor(e.position / 16) === bar &&
                      Math.floor(e.position % 16) === i,
                  );
                  return (
                    <span
                      key={i}
                      className={
                        "step " +
                        (active ? "on " : "") +
                        (visibleStep === i ? "now " : "") +
                        (i % 4 === 0 ? "beat" : "")
                      }
                      aria-label={
                        active ? m.name + " on step " + (i + 1) : undefined
                      }
                    />
                  );
                })}
              </div>
            ))}
          </div>
        </section>
        <section className="output-panel" aria-label="Audio output">
          <div className="output-label">
            <span className="eyebrow">LIVE OUTPUT</span>
            <span className="peak">
              {peak > 0.001
                ? (20 * Math.log10(peak * volume)).toFixed(1) + " dBFS"
                : "— dBFS"}
            </span>
          </div>
          <div className="spectrum">
            <Spectrum analyser={analyser} />
            <div className="spectrum-labels">
              <span>LOW</span>
              <span>MID</span>
              <span>HIGH</span>
            </div>
          </div>
          <div className="volume">
            <label htmlFor="volume">
              Volume <span>{Math.round(volume * 100)}%</span>
            </label>
            <input
              id="volume"
              type="range"
              min="0"
              max=".9"
              step=".01"
              value={volume}
              style={{ "--value": (volume / 0.9) * 100 + "%" }}
              onChange={(e) => setVolume(Number(e.target.value))}
            />
          </div>
        </section>
        <footer>
          <span>Built from the Same Way Home drum experiments.</span>
          <span>
            {analyser
              ? Math.round(analyser.context.sampleRate / 1000) + " kHz"
              : "Web Audio"}{" "}
            <span className="footer-dot">·</span> Synthesized in your browser
          </span>
        </footer>
      </main>
    </div>
  );
}
