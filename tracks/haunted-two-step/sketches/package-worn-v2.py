"""Verify the new SC processing pass and prepare a level-matched A/B."""
from pathlib import Path
from datetime import datetime, timezone
import argparse
import hashlib
import json
import math
import re
import shutil
import sys

import numpy as np
from scipy.signal import welch
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
sys.path.insert(0, str(ROOT))
from tools.studio.audio import read_wav, validate_audio


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rms(audio):
    return float(np.sqrt(np.mean(audio * audio)))


def spectrum(audio, rate):
    freq, power = welch(audio, fs=rate, nperseg=4096, axis=0)
    power = power.mean(axis=1)
    total = float(np.sum(power))
    return {"low_mid_200_900_fraction": float(np.sum(power[(freq>=200)&(freq<900)])/total),
            "above_5000_fraction": float(np.sum(power[freq>=5000])/total)}


parser = argparse.ArgumentParser()
parser.add_argument("run", type=Path)
args = parser.parse_args()
run = args.run.resolve()
manifest = json.loads((run / "input-manifest.json").read_text())
for relative, expected in manifest["source_hashes"].items():
    assert sha(run / "snapshot" / relative) == expected, relative
source = run / "inputs/v1-raw-six-channel.wav"
assert sha(source) == manifest["source_sha256"]
for name in ["language.log", "render.log"]:
    log = (run / name).read_text()
    assert not re.search(r"ERROR:|FAILURE IN SERVER|exception|alloc failed|nan|inf detected", log, re.I), name
assert "HTS_WORN_V2_EXPORTED" in (run / "language.log").read_text()

original, rate = sf.read(source, always_2d=True)
raw, raw_rate = sf.read(run / "raw-eight-channel.wav", always_2d=True)
assert rate == raw_rate == 48000 and original.shape[1] == 6 and raw.shape[1] == 8
assert np.isfinite(raw).all()
offset = round(.1 * rate)
take = raw[offset:offset+len(original)]
assert take.shape == (len(original), 8)
assert np.array_equal(take[:, 2:4], original[:, :2]), "Untouched reference differs from exact V1 recording"
stem_error = float(np.max(np.abs(take[:, :2] - take[:, 4:6] - take[:, 6:8])))
assert stem_error < 2e-7

active = slice(round(.35*rate), round((.35+32*60/132)*rate))
reference = take[:, 2:4]
gain = rms(reference[active]) / rms(take[active, :2])
gain_db = 20 * math.log10(gain)
candidate = take[:, :2] * gain
dirty_drums = take[:, 4:6] * gain
dirty_music = take[:, 6:8] * gain
assert abs(rms(candidate[active])-rms(reference[active])) < 1e-10
assert np.max(np.abs(candidate)) < .85

gap = np.zeros((round(.8*rate), 2))
comparison = np.concatenate([reference, gap, candidate])
outputs = {}
for name, data in [("mix", candidate), ("drums", dirty_drums), ("music", dirty_music),
                   ("reference", reference), ("before-after", comparison)]:
    path = run / ("haunted-two-step-worn-v2-" + name + ".wav")
    # Do not rewrite or delete a previously delivered file; identical audio is reused.
    if path.exists():
        saved, saved_rate = sf.read(path, always_2d=True)
        assert saved_rate == rate and np.array_equal(saved, data.astype(np.float32))
    else:
        sf.write(path, data, rate, subtype="FLOAT")
    expected_duration = len(data)/rate
    measured = validate_audio(read_wav(path), expected_seconds=expected_duration,
                              active_range=(.35, .35+32*60/132))
    outputs[name] = dict(path=str(path.relative_to(ROOT)), sha256=sha(path), **measured)

before_spectrum = spectrum(reference[active], rate)
after_spectrum = spectrum(candidate[active], rate)
changes = [relative for relative, expected in manifest["source_hashes"].items()
           if not (ROOT/relative).is_file() or sha(ROOT/relative) != expected]
evidence = dict(
    created_utc=datetime.now(timezone.utc).isoformat(), track="haunted-two-step", version=2,
    bpm=132, bars=8, seconds=len(original)/rate, music_start=.35, music_end=.35+32*60/132,
    source=manifest["source"], source_sha256=manifest["source_sha256"],
    source_reference=manifest["source_reference"], user_feedback=manifest["feedback"],
    input_manifest="input-manifest.json", base_commit=manifest["base_commit"],
    exact_v1_reference=True, source_playback_offset_seconds=.1,
    raw_sha256=sha(run/"raw-eight-channel.wav"), osc_sha256=sha(run/"score.osc"),
    processing_source_sha256=sha(TRACK/"sketches/worn-shuffle-eight-bars-v2.scd"),
    packaging_source_sha256=sha(Path(__file__)),
    compiler_log_sha256=sha(run/"language.log"), render_log_sha256=sha(run/"render.log"),
    gain_compensation_db=gain_db, reference_gain_db=0,
    gain_method="Active-passage stereo RMS match over the same eight bars; not a claim of equal perceived loudness",
    comparison_second_pass_seconds=(len(reference)+len(gap))/rate,
    second_pass_groove_seconds=(len(reference)+len(gap))/rate+.35+.0035,
    stem_sum_max_error=stem_error, original_spectrum=before_spectrum,
    processed_spectrum=after_spectrum, outputs=outputs,
    source_changes_since_freeze=changes, procedural_seed=82167,
    settings=dict(drum_low_mid_hz=310, drum_low_mid_db=3.5, drum_high_shelf_hz=2600,
        drum_high_shelf_db=-5.5, drum_lowpass_hz=3850, saturation_drive=4.4,
        saturation_bias=.08, saturation_wet=.75, allpass_seconds=[.0137,.0199],
        allpass_decay=.09, allpass_wet=.18, room_wet=.16, room_band_hz=[180,2100],
        common_delay_seconds=.0035, wow_hz=.28, wow_seconds=.0007,
        noise_drift_hz=.65, noise_drift_seconds=.00045, flutter_hz=5.7,
        flutter_seconds=.000035, music_lowpass_hz=1900, music_side_gain=.60,
        music_low_mid_hz=460, music_low_mid_db=1.7,
        surface="Procedural bandlimited pink/brown grain and rounded Dust2 ticks; not recorded vinyl or a hardware emulation"),
    musical_changes="No new notes or rescheduling: the exact V1 performance is the input. Continuous media drift and filtering alter the heard attacks. All processing amounts are assistant listening proposals.",
    rights="Existing recorded mix and source credits apply; no additional sample/library/engine acquisition. Original restricted one-shots remain local and ignored.",
    scope="Pinned native SC offline processing, exact reference playback identity, finite stereo 48k float/headroom/ending and matched-level checks. No supported studio compare/preview adapter for this sketch, no whole-song/live/Emacs/runtime-tier result claimed.",
    musical_acceptance="V1 production rejected as too electro/precise/clean; V2 awaits listening.",
)
(run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
(TRACK/"docs/worn-shuffle-eight-bars-v2.json").write_text(json.dumps(evidence,indent=2)+"\n")
shutil.copy2(Path(__file__),run/"package-worn-v2.py")
print(json.dumps(dict(gain_compensation_db=gain_db, original_spectrum=before_spectrum,
                     processed_spectrum=after_spectrum, outputs=outputs,
                     exact_reference=True, second_pass=evidence["comparison_second_pass_seconds"],
                     source_changes=changes),indent=2))
