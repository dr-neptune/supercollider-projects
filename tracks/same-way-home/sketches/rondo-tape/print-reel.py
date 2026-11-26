#!/usr/bin/env python3
"""Cut the four stereo slots from the approved First Minute Lift release."""
import argparse
from hashlib import sha256
from pathlib import Path
import wave

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

TRACK = Path(__file__).resolve().parents[2]
MASTER = TRACK / "renders/first-minute-lift-v1/same-way-home-first-minute-lift.wav"
OUTPUT = TRACK / "samples/rondo-tape/splice-reel.wav"
MASTER_HASH = "2c7777a4b6be7051f95a559f48e0f7b87d7332380cde721d8ec70de22cd1b554"
RATE = 48000

# Master seconds, filter band in Hz, and stereo peak for a one-second slot.
# Trim near the audible attack of each scored event, after the mixer's latency.
CUTS = [
    ("F/A kick and bass, beat 8",             3.210,  (24, 1150),   0.31),
    ("opening C5, F5, D5 string call, beat 1", 0.522, (215, 6600),  0.25),
    ("circuit snare and room, beat 10",       3.982,  (430, 8650),  0.285),
    ("F5 pedal bloom after beat 64",         24.829,  (135, 3600),  0.275),
]


def print_reel(master, output):
    if sha256(master.read_bytes()).hexdigest() != MASTER_HASH:
        raise ValueError("Expected the approved 24-bit First Minute Lift master")
    rate, audio = wavfile.read(master)
    if rate != RATE or audio.shape[1] != 2 or audio.dtype != np.int32:
        raise ValueError("Expected a stereo, 48 kHz, 24-bit PCM recording")

    slots = []
    for label, seconds, band, peak in CUTS:
        start = round(seconds * rate)
        # Let the filter settle on the preceding material before the cut.
        lead = rate // 4
        capture = audio[start - lead:start + rate].astype(np.float64) / 2**31
        filter_bank = butter(2, band, btype="bandpass", fs=rate, output="sos")
        slot = sosfilt(filter_bank, capture, axis=0)[lead:]
        edge = round(0.002 * rate)
        ramp = np.sin(np.linspace(0, np.pi / 2, edge)) ** 2
        slot[:edge] *= ramp[:, None]
        slot[-edge:] *= ramp[::-1, None]
        gain = peak / np.max(np.abs(slot))
        slot *= gain
        slots.append(slot)
        print(f"{label}: {seconds:.3f}s, gain {20*np.log10(gain):+.2f} dB, "
              f"RMS {np.mean(slot**2)**0.5:.4f}, peak {np.abs(slot).max():.4f}")

    # Little-endian three-byte PCM. Slot starts are exactly 0, 1, 2 and 3 s.
    pcm = np.rint(np.concatenate(slots) * 2**23).astype("<i4", order="C")
    packed = pcm.view("u1").reshape(-1, 4)[:, :3].tobytes()
    output.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(output), "wb") as file:
        file.setparams((2, 3, rate, 0, "NONE", "not compressed"))
        file.writeframes(packed)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("master", type=Path, nargs="?", default=MASTER)
    parser.add_argument("--output", type=Path, default=OUTPUT)
    args = parser.parse_args()
    print_reel(args.master, args.output)
