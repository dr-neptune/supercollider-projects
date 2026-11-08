import { useEffect, useRef } from "react";
export default function Spectrum({ analyser }) {
  const ref = useRef(null);
  useEffect(() => {
    const canvas = ref.current;
    let frame;
    const bins = new Uint8Array(1024);
    const draw = () => {
      const w = canvas.clientWidth,
        h = canvas.clientHeight,
        r = window.devicePixelRatio || 1;
      if (canvas.width !== w * r || canvas.height !== h * r) {
        canvas.width = w * r;
        canvas.height = h * r;
      }
      const ctx = canvas.getContext("2d");
      ctx.setTransform(r, 0, 0, r, 0, 0);
      ctx.clearRect(0, 0, w, h);
      if (analyser) analyser.getByteFrequencyData(bins);
      else bins.fill(0);
      const count = 68,
        gap = 3,
        width = (w - gap * (count - 1)) / count;
      for (let i = 0; i < count; i++) {
        const from = Math.floor((i / count) ** 2 * 1000),
          to = Math.max(from + 1, Math.floor(((i + 1) / count) ** 2 * 1000));
        let peak = 0;
        for (let n = from; n < to; n++) peak = Math.max(peak, bins[n]);
        const bar = Math.max(2, (peak / 255) * (h - 3));
        ctx.fillStyle =
          peak > 205 ? "#f5a079" : peak > 90 ? "#c3dc9a" : "#53634a";
        ctx.fillRect(i * (width + gap), h - bar, width, bar);
      }
      frame = requestAnimationFrame(draw);
    };
    draw();
    return () => cancelAnimationFrame(frame);
  }, [analyser]);
  return (
    <canvas
      ref={ref}
      className="spectrum-canvas"
      role="img"
      aria-label="Live output frequency spectrum"
    />
  );
}
