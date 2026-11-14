"""Prepare the first listening palette from credited public audio previews.

Requires ffmpeg, numpy, scipy and soundfile. No network access is performed here.
Pass the ffmpeg executable as the sole argument. Settings and hashes are written
beside the resulting samples so preparation is reproducible.
"""
from pathlib import Path
import hashlib
import json
import subprocess
import sys
import tempfile

import numpy as np
import scipy
from scipy.signal import butter, find_peaks, sosfilt
import soundfile as sf

ROOT = Path(__file__).resolve().parents[1]
RATE = 48000
FFMPEG = sys.argv[1]
OUT = ROOT / "samples/prepared-v1"
OUT.mkdir(parents=True, exist_ok=True)
sources = {
    "glass": "household-source/glass-spoon-eneasz-206066.mp3",
    "keys": "household-source/keys-mootmcnoodles-426336.mp3",
    "latch": "household-source/latch-chewiesmissus-213394.mp3",
    "paper": "household-source/paper-benjaminnelan-353125.mp3",
    "steps": "street-source/freefire66-175954-sidewalk-boots-hq-preview.mp3",
    "bus": "street-source/ryding-110130-bus-passing-by-hq-preview.mp3",
}


def decode(relative):
    with tempfile.TemporaryDirectory(prefix="tta-decode-") as temporary:
        path = Path(temporary) / "mono.wav"
        subprocess.run([FFMPEG, "-v", "error", "-i", str(ROOT / "samples" / relative),
                        "-ar", str(RATE), "-ac", "1", "-c:a", "pcm_f32le", str(path)], check=True)
        signal, rate = sf.read(path)
        assert rate == RATE and np.isfinite(signal).all()
        return signal


def onset(signal, first, last):
    a, b = int(first * RATE), min(len(signal), int(last * RATE))
    region = signal[a:b]
    energy = np.convolve(region * region, np.ones(96) / 96, mode="same")
    threshold = energy.max() * 0.12
    positions = np.flatnonzero(energy > threshold)
    return max(first, (a + int(positions[0])) / RATE - 0.004)


def save(name, signal, start, seconds, peak, highpass, fade_in=.001, fade_out=.025):
    cut = signal[int(start * RATE):int((start + seconds) * RATE)].copy()
    cut = sosfilt(butter(2, highpass, "highpass", fs=RATE, output="sos"), cut)
    cut -= cut.mean()
    for duration, reverse in [(fade_in, False), (fade_out, True)]:
        n = min(round(duration * RATE), len(cut))
        ramp = np.linspace(0, 1, n)
        if reverse:
            cut[-n:] *= ramp[::-1]
        else:
            cut[:n] *= ramp
    gain = peak / np.max(np.abs(cut))
    cut *= gain
    path = OUT / (name + ".wav")
    sf.write(path, cut, RATE, subtype="FLOAT")
    return cut, {"path": str(path.relative_to(ROOT)), "source": sources[name],
                 "source_sha256": hashlib.sha256((ROOT / "samples" / sources[name]).read_bytes()).hexdigest(),
                 "start_seconds": start, "duration_seconds": len(cut) / RATE,
                 "highpass_hz": highpass, "filter": "second-order Butterworth, causal",
                 "fade_in_seconds": fade_in, "fade_out_seconds": fade_out,
                 "gain": gain, "peak": float(np.max(np.abs(cut))),
                 "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}


audio = {name: decode(path) for name, path in sources.items()}
records = {}
# The second impact begins at 0.626 s; a threshold alone would pick the decay
# of the preceding impact. Keep 0.5 ms of lead rather than swallowing the attack.
glass_start = .6255
glass, records["glass"] = save("glass", audio["glass"], glass_start, .45, .75, 80)
window = glass[round(.035 * RATE):round(.18 * RATE)]
fft = np.abs(np.fft.rfft(window * np.hanning(len(window)), 262144))
frequencies = np.fft.rfftfreq(262144, 1 / RATE)
region = (frequencies > 1500) & (frequencies < 2500)
root_hz = float(frequencies[np.flatnonzero(region)[np.argmax(fft[region])]])
assert 1900 < root_hz < 2100
records["glass"]["measured_ring_hz"] = root_hz
for name, seconds, peak, hp in [("keys", 1.2, .65, 250), ("latch", .7, .65, 65),
                                ("paper", 1.1, .65, 180)]:
    start = onset(audio[name], 0, min(.5, len(audio[name]) / RATE))
    _, records[name] = save(name, audio[name], start, seconds, peak, hp)
steps, records["steps"] = save("steps", audio["steps"], 2, 7.5, .75, 70)
energy = np.array([np.sqrt(np.mean(steps[i:i + 480] ** 2)) for i in range(0, len(steps), 480)])
peaks, _ = find_peaks(energy, distance=28, prominence=energy.max() * .18)
step_positions = [max(0, round(float(i) * .01 - .025, 4)) for i in peaks[:8]]
assert len(step_positions) >= 4
records["steps"]["hit_positions_seconds"] = step_positions
bus = audio["bus"]
energy = np.array([np.sqrt(np.mean(bus[i:i + RATE] ** 2)) for i in range(0, len(bus), RATE)])
bus_start = float(max(0, int(np.argmax(energy)) - 3))
_, records["bus"] = save("bus", bus, bus_start, 8, .65, 85, .2, .45)
report = {"quality": "Derivatives of Freesound public HQ MP3 previews, not original upload WAV quality",
          "sample_rate": RATE, "channels": 1, "format": "32-bit float WAV",
          "dependencies": {"numpy": np.__version__, "scipy": scipy.__version__, "soundfile": sf.__version__,
                           "ffmpeg": subprocess.check_output([FFMPEG, "-version"], text=True).splitlines()[0]},
          "sources": records}
(OUT / "preparation.json").write_text(json.dumps(report, indent=2) + "\n")
data = "// Measured source properties; generated by prepare-samples.py.\n(\n"
data += "~ttaGlassRoot = %.9f;\n" % root_hz
data += "~ttaStepPositions = %s;\n)\n" % json.dumps(step_positions)
(ROOT / "parts/prepared-data.scd").write_text(data)
print(json.dumps({"glass_start": glass_start, "glass_root_hz": root_hz,
                  "steps": step_positions, "bus_start": bus_start}, indent=2))
