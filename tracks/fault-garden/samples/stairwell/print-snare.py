"""Print the reflected snare at 48 kHz from Fault Garden's fitted break."""

from hashlib import sha256
from itertools import product
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile


HERE = Path(__file__).resolve().parent
BREAK = HERE.parents[2] / "lattice-bloom/samples/breaks/break-164-fitted-160.wav"
SOURCE_HASH = "07e0975609782e7b1063a3391ed9c714549df3fe74f3433ae9d81cef4b960783"
RATE = 48_000
LENGTH = round(1.65 * RATE)


def filtered(x, cutoff, kind="lowpass"):
    sos = signal.butter(2, cutoff, btype=kind, fs=RATE, output="sos")
    return signal.sosfilt(sos, x)


def early_reflections(mic):
    # Approximate a hard, narrow shaft with a source two landings below the mics.
    # Sum image sources with delay relative to the close snare on the drum bus.
    room = np.array([3.2, 7.8, 15.0])
    source = np.array([0.95, 1.55, 1.3])
    taps = np.zeros((3, LENGTH))
    for index in product(range(-4, 5), repeat=3):
        tile = np.array(index)
        order = abs(tile).sum()
        if order == 0 or order > 5:
            continue
        position = tile * room + np.where(tile % 2, room - source, source)
        distance = np.linalg.norm(position - mic)
        frame = distance / 343 * RATE
        start = int(frame)
        amplitude = 0.87**order / distance
        band = min((order - 1) // 2, 2)
        taps[band, start : start + 2] += amplitude * np.array([1 - frame % 1, frame % 1])

    # Shafts give a distinct second arrival from the next landing, then another
    # weaker one. Put these paths back through the stairwell's reflections.
    early = sum(filtered(t, hz) for t, hz in zip(taps, [8500, 5900, 3700]))
    first, second = round(0.068 * RATE), round(0.141 * RATE)
    result = early.copy()
    result[first:] += 0.31 * early[:-first]
    result[second:] += 0.16 * filtered(early[:-second], 3200)
    return result


def diffuse_tail(rng):
    # Dense high frequencies die first. Delay the swell to expose wall slaps.
    t = np.maximum(0, np.arange(LENGTH) / RATE - 0.055)
    rise = 1 - np.exp(-t / 0.032)
    tail = np.zeros(LENGTH)
    for band, rt60, gain in [
        ([150, 620], 1.62, 0.58), ([620, 2900], 1.30, 1), ([2900, 7400], 0.69, 0.49)
    ]:
        noise = filtered(rng.standard_normal(LENGTH), band, "bandpass")
        tail += gain * noise / noise.std() * np.exp(-np.log(1000) * t / rt60)
    return tail * rise


def print_snare():
    if sha256(BREAK.read_bytes()).hexdigest() != SOURCE_HASH:
        raise ValueError(f"Unexpected source break: {BREAK}")
    rate, original = wavfile.read(BREAK)
    if rate != RATE or original.ndim != 2 or original.shape[1] != 2:
        raise ValueError("Expected the fitted 48 kHz stereo WAV")
    hit = original[89_232:95_376].mean(axis=1, dtype=np.float64)  # snareHard, 1.859 s
    hit[:32] *= np.linspace(0, 1, 32)
    hit[-480:] *= np.linspace(1, 0, 480)
    hit = filtered(hit, 190, "highpass")

    rng = np.random.default_rng(65080)
    common = diffuse_tail(rng)
    left, right = (early_reflections(np.array([x, 6.5, 7.0])) for x in [1.50, 1.70])
    center = (left + right) / 2
    wet = []
    for early in [left, right]:
        # Shared diffuse energy keeps the mono return intact. The independent
        # field and the pair of receiver positions provide the stereo width.
        diffuse = (0.72 * common + 0.69 * diffuse_tail(rng)) * 0.009
        impulse = 0.72 * early + 0.28 * center + diffuse
        wet.append(signal.fftconvolve(hit, impulse)[:LENGTH])
    stereo = np.column_stack(wet)
    stereo[:round(0.018 * RATE)] = 0  # remove roundoff before the first reflection
    stereo[-2400:] *= np.linspace(1, 0, 2400)[:, None]
    return (stereo * (0.70 / np.abs(stereo).max())).astype("<f4")


if __name__ == "__main__":
    wavfile.write(HERE / "snare-stairwell.wav", RATE, print_snare())
