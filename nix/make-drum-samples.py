"""Prepare a small stereo kit from the pinned CC0 Virtuosity recordings."""

from pathlib import Path
import json
import sys

import numpy as np
import soundfile as sf

library, output = map(Path, sys.argv[1:])
output.mkdir(parents=True, exist_ok=True)

def hits(part, articulation, layers, repeats=None):
    return [
        (part, f"{articulation}_vl{layer}" + (f"_rr{repeat}" if repeat else ""))
        for layer in layers for repeat in (repeats or [None])
    ]

kit = {
    "kick": hits("kick", "kick_snoff", [3, 4], [1, 2, 3, 4]),
    "snare": hits("snare", "snare_center", [23, 26, 29, 32, 35, 36]),
    "ghost": hits("snare", "snare_offcenter", [8, 11, 14, 17]),
    "rim": hits("snare", "snare_rimshot", [6, 8, 10, 12]),
    "hat": hits("hh", "hh_closed", [2, 3], [1, 2, 3, 4]),
    "openhat": hits("hh", "hh_open", [2, 3], [1, 2, 3]),
    "ride": hits("ride", "ride_ride", [2, 3], [1, 2, 3]),
    "crash": hits("crash", "crash_crash", [2, 3], [1, 2, 3, 4]),
    "tomhi": hits("htom", "htom_center", [10, 12, 14, 16]),
    "tomlo": hits("ltom", "ltom_center", [10, 12, 14, 16]),
}
index = {}
provenance = {}
for name, recordings in kit.items():
    mixes = []
    sources = []
    for part, take in recordings:
        close = "kickmic" if part == "kick" else "snaremic"
        mics = [(close, 0.82), ("oh", 0.48), ("room", 0.14)] if part in {"kick", "snare"} else [("oh", 1.0), ("room", 0.18)]
        streams = []
        used = []
        sample_rate = None
        for mic, gain in mics:
            path = library / "Samples" / mic / part / f"{mic}_{take}.flac"
            data, rate = sf.read(path, dtype="float32", always_2d=True)
            if sample_rate is None:
                sample_rate = rate
            assert rate == sample_rate, (path, rate, sample_rate)
            if data.shape[1] == 1:
                data = np.repeat(data, 2, axis=1)
            assert data.shape[1] == 2
            streams.append((data, gain))
            used.append(str(path.relative_to(library)))
        audio = np.zeros((max(len(a) for a, _ in streams), 2), np.float32)
        for data, gain in streams:
            audio[:len(data)] += data * gain
        # Retain the shared mic timing and the original attack.
        active = np.flatnonzero(np.max(np.abs(audio), axis=1) > 0.0001)
        assert len(active), name
        audio = audio[max(0, active[0] - round(rate * 0.002)):]
        max_seconds = 6 if name in {"crash", "ride", "openhat"} else 2
        audio = audio[:max_seconds * rate]
        fade = min(round(rate * 0.01), len(audio))
        audio[-fade:] *= np.linspace(1, 0, fade)[:, None]
        mixes.append(audio)
        sources.append(used)
    # One gain per articulation retains the recorded velocity differences.
    gain = 0.85 / max(float(np.max(np.abs(a))) for a in mixes)
    index[name] = []
    for number, audio in enumerate(mixes):
        destination = output / f"{name}-{number}.wav"
        sf.write(destination, audio * gain, sample_rate, subtype="PCM_24")
        index[name].append(str(destination))
    provenance[name] = {"source_files": sources, "normalization_gain": gain}

(output / "index.scd").write_text(
    "// Generated from pinned Virtuosity Drums; CC0.\n(\n~swhDrumFiles = (\n"
    + ",\n".join(f"    {key}: [" + ", ".join(json.dumps(p) for p in paths) + "]" for key, paths in index.items())
    + "\n);\n)\n"
)
(output / "sources.json").write_text(json.dumps(provenance, indent=2) + "\n")
