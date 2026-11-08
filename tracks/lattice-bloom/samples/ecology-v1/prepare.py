"""Recreate the two ecology support derivatives from retained CC0 source bytes.

Run with result-lb-python/bin/python3. NumPy/SciPy are sufficient; decoding the
retained public MP3 preview also requires ffmpeg (the checked Nix build is used
as a fallback). No download, source mutation, score edit, or audio server.
"""

from pathlib import Path
import glob
import hashlib
import json
import shutil
import subprocess
import warnings

import numpy as np
from scipy import signal
from scipy.io import wavfile

ROOT = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def wav(path):
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", wavfile.WavFileWarning)
        return wavfile.read(path)


def stats(path):
    sr, data = wav(path)
    if np.issubdtype(data.dtype, np.integer):
        data = data.astype(float) / (2 ** (np.iinfo(data.dtype).bits - 1))
    return {
        "filename": path.name,
        "sha256": sha(path),
        "bytes": path.stat().st_size,
        "sample_rate_hz": sr,
        "frames": len(data),
        "channels": 1 if data.ndim == 1 else data.shape[1],
        "seconds": len(data) / sr,
        "peak_linear": float(np.max(np.abs(data))),
        "peak_dbfs": float(20 * np.log10(np.max(np.abs(data)))),
        "rms_linear": float(np.sqrt(np.mean(data * data))),
        "finite": bool(np.isfinite(data).all()),
        "first_sample": float(data[0]),
        "last_sample": float(data[-1]),
        "end_to_start_step": float(data[0] - data[-1]),
    }


source = ROOT / "ironface-c3-source.wav"
assert sha(source) == "c6a4a9f42f61aca13ab320a49423f0b0eb1171f603119557683a7da2b778e6b9"
sr, raw = wav(source)
body = raw.astype(np.float64) / 32768
frames = round(len(body) * 48000 / sr)
# This is an authored whole-file loop. Periodic Fourier resampling preserves its
# seam; the three-repeat filter pad avoids an artificial attack/release.
body = signal.resample(body, frames)
sos = signal.butter(2, [38, 2800], fs=48000, btype="bandpass", output="sos")
body = signal.sosfiltfilt(sos, np.tile(body, 3))[frames:2 * frames]
body -= body.mean()
body_gain = 0.12 / np.sqrt(np.mean(body * body))
body *= body_gain
wavfile.write(ROOT / "ironface-c3-body-loop.wav", 48000, body.astype(np.float32))

preview = ROOT / "water-steps-nox-sound-490951-hq-preview.mp3"
assert sha(preview) == "51cff806618c3c1b1a94fe1a9260eb4f1092385f3ca058a183037fdd3968c98c"
ffmpeg = shutil.which("ffmpeg")
if ffmpeg is None:
    builds = sorted(glob.glob("/nix/store/*ffmpeg-9.0.1-bin/bin/ffmpeg"))
    if not builds:
        raise RuntimeError("ffmpeg is required to decode the retained preview")
    ffmpeg = builds[0]
decode = subprocess.run(
    [ffmpeg, "-hide_banner", "-loglevel", "error", "-i", str(preview),
     "-f", "f32le", "-acodec", "pcm_f32le", "-ac", "1", "-ar", "48000", "pipe:1"],
    check=True, capture_output=True,
)
water = np.frombuffer(decode.stdout, dtype="<f4")
water = water[round(11.38 * 48000):round(12.46 * 48000)].astype(float)
sos = signal.butter(2, [140, 5500], fs=48000, btype="bandpass", output="sos")
water = signal.sosfiltfilt(sos, water)
water -= water.mean()
fade_in, fade_out = round(0.008 * 48000), round(0.080 * 48000)
water[:fade_in] *= np.sin(np.linspace(0, np.pi / 2, fade_in)) ** 2
water[-fade_out:] *= np.cos(np.linspace(0, np.pi / 2, fade_out)) ** 2
water_gain = 0.45 / np.max(np.abs(water))
water *= water_gain
water[0] = water[-1] = 0
wavfile.write(ROOT / "water-step-soft.wav", 48000, water.astype(np.float32))

results = {
    "body_gain_db": float(20 * np.log10(body_gain)),
    "water_gain_db": float(20 * np.log10(water_gain)),
    "files": [stats(ROOT / name) for name in
              ("ironface-c3-source.wav", "ironface-c3-body-loop.wav", "water-step-soft.wav")],
}
for result in results["files"]:
    assert result["finite"] and 0 < result["peak_linear"] < 1
assert water[0] == water[-1] == 0
print(json.dumps(results, indent=2))
