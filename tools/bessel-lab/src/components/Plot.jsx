import { useEffect, useRef } from "react";
import { besselJ, besselK0, henonStep } from "../audio/math.js";
import { OMEGA2 } from "../audio/plate.js";

export default function Plot({ model, params, analyser, mode, running }) {
  const canvas = useRef(null);
  useEffect(() => {
    const el = canvas.current;
    let animation;
    const draw = () => {
      cancelAnimationFrame(animation);
      const width = el.clientWidth,
        height = el.clientHeight,
        ratio = window.devicePixelRatio || 1;
      if (
        el.width !== Math.round(width * ratio) ||
        el.height !== Math.round(height * ratio)
      ) {
        el.width = width * ratio;
        el.height = height * ratio;
      }
      const ctx = el.getContext("2d");
      ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
      ctx.clearRect(0, 0, width, height);
      const pad = 30,
        w = width - pad * 2,
        h = height - pad * 2;
      ctx.lineWidth = 1;
      ctx.strokeStyle = "#28312c";
      for (let i = 0; i <= 8; i++) {
        ctx.beginPath();
        ctx.moveTo(pad + (i * w) / 8, pad);
        ctx.lineTo(pad + (i * w) / 8, height - pad);
        ctx.stroke();
      }
      for (let i = 0; i <= 4; i++) {
        ctx.beginPath();
        ctx.moveTo(pad, pad + (i * h) / 4);
        ctx.lineTo(width - pad, pad + (i * h) / 4);
        ctx.stroke();
      }
      ctx.font = '10px "IBM Plex Mono",monospace';
      ctx.fillStyle = "#7c8b80";
      const path = (points, color = "#d8fa9c", pointsOnly = false) => {
        ctx.strokeStyle = color;
        ctx.fillStyle = color;
        ctx.lineWidth = 1.8;
        ctx.beginPath();
        points.forEach(([x, y], i) => {
          const px = pad + x * w,
            py = pad + (1 - y) * h;
          if (pointsOnly) ctx.fillRect(px, py, 1.8, 1.8);
          else if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        });
        if (!pointsOnly) ctx.stroke();
      };
      if (mode === "wave") {
        const data = new Float32Array(2048);
        analyser?.getFloatTimeDomainData(data);
        path(
          Array.from(data, (v, i) => [i / (data.length - 1), 0.5 + v * 0.6]),
        );
        ctx.fillText("0", pad - 15, pad + h / 2 + 3);
      } else if (model.id === "hat") {
        let prev = 0,
          current = 1;
        const points = [];
        for (let i = 0; i < 1000; i++) {
          const [nextPrev, next] = henonStep(prev, current, params.a, params.b);
          if (i > 60) points.push([(current + 1.6) / 3.2, (next + 1.6) / 3.2]);
          prev = nextPrev;
          current = next;
        }
        path(points, "#d8fa9c", true);
      } else if (model.id === "ride" || model.id === "rim") {
        const frequencies =
          model.id === "ride"
            ? OMEGA2.map((v) => Math.sqrt(v) * params.frequency)
            : [
                5.183072, 5.391181, 5.965934, 10.443247, 10.894432, 15.688425,
              ].map((v) => (v / 5.183072) * params.frequency);
        frequencies.forEach((frequency, i) => {
          const x = pad + ((i + 0.5) * w) / frequencies.length,
            barHeight = (h * frequency) / (model.id === "ride" ? 7000 : 4300);
          ctx.fillStyle = i < 4 ? "#d8fa9c" : "#f5a079";
          ctx.fillRect(x - 7, pad + h - barHeight, 14, barHeight);
          ctx.fillStyle = "#9cab9e";
          ctx.fillText(
            (frequency / 1000).toFixed(1) + "k",
            x - 13,
            pad + h - barHeight - 9,
          );
        });
      } else if (model.id === "crash") {
        for (const [band, color] of [
          [0.84, "#d8fa9c"],
          [1.68, "#f5a079"],
        ]) {
          path(
            Array.from({ length: 250 }, (_, i) => {
              const time = (i / 249) * 3;
              return [
                i / 249,
                besselK0(0.19 + 4.5 * band * Math.min(1, time / params.decay)) /
                  besselK0(0.19),
              ];
            }),
            color,
          );
        }
      } else {
        const points = Array.from({ length: 300 }, (_, i) => {
          const x = (i / 299) * 2 - 1;
          let y;
          if (model.id === "kick")
            y = besselJ(1, 3 * x + params.warp * x * x * x);
          if (model.id === "tom") y = (x + params.hardness * x * x * x) / 7;
          if (model.id === "snare")
            y = (params.stiffness * Math.max(0, x - params.gap) ** 1.5) / 10;
          return [i / 299, 0.5 + y * 0.43];
        });
        // A quiet reference makes parameter changes easy to see.
        if (model.id === "tom")
          path(
            Array.from({ length: 100 }, (_, i) => [
              i / 99,
              0.5 + (((i / 99) * 2 - 1) / 7) * 0.43,
            ]),
            "#53604d",
          );
        path(points);
        ctx.fillText("−1", pad - 4, height - 10);
        ctx.fillText("0", pad + w / 2 - 3, height - 10);
        ctx.fillText("1", width - pad - 4, height - 10);
      }
      if (running && mode === "wave") animation = requestAnimationFrame(draw);
    };
    draw();
    const resize = new ResizeObserver(draw);
    resize.observe(el);
    return () => {
      cancelAnimationFrame(animation);
      resize.disconnect();
    };
  }, [model, params, analyser, mode, running]);
  return (
    <canvas
      ref={canvas}
      className="model-canvas"
      role="img"
      aria-label={mode === "wave" ? "Live audio waveform" : model.plot}
    />
  );
}
