#!/usr/bin/env python3
"""Acquire the pinned CC0 harp subset and measure its unmodified stereo WAVs.

Run from any directory using the project measurement environment:
  result-lb-python/bin/python3 tracks/lattice-bloom/samples/harp-v1/prep.py
Add --download to fetch missing source files. Existing files must match the
manifest. NumPy and SciPy are required. There is no destructive processing,
normalization, resampling, trimming, channel conversion, or tail shortening.
"""

import argparse
import hashlib
import json
from pathlib import Path
import urllib.request
import warnings

import numpy as np
from scipy.io import wavfile

ROOT = Path(__file__).resolve().parent


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def db(value):
    return float(20 * np.log10(max(float(value), 1e-12)))


def fundamental(channel, sr, expected):
    # The fundamental is isolated within +/-3% of the nominal root, avoiding
    # upper partials. Three post-attack windows reveal natural beating/drift.
    # Log-magnitude parabolic interpolation refines the Hann FFT peak. Values
    # are pitch estimates for playback tuning, not precision metrology.
    values = []
    for start, stop in ((0.05, 0.55), (0.12, 0.85), (0.25, 1.25)):
        part = channel[round(start * sr):round(stop * sr)]
        nfft = 2 ** 20
        spectrum = np.abs(np.fft.rfft(part * np.hanning(len(part)), nfft))
        freqs = np.fft.rfftfreq(nfft, 1 / sr)
        lo, hi = np.searchsorted(freqs, (expected * 0.97, expected * 1.03))
        index = int(np.argmax(spectrum[lo:hi]) + lo)
        logs = np.log(np.maximum(spectrum[index - 1:index + 2], 1e-30))
        fraction = (logs[0] - logs[2]) / (2 * (logs[0] - 2 * logs[1] + logs[2]))
        values.append(float((index + fraction) * sr / nfft))
    return float(np.median(values)), values


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--download', action='store_true')
    args = parser.parse_args()
    manifest = json.loads((ROOT / 'download-manifest.json').read_text())
    results = []
    mapping = []
    for item in manifest['files']:
        path = ROOT / item['filename']
        if not path.exists() and args.download:
            with urllib.request.urlopen(item['url'], timeout=60) as response:
                data = response.read()
            assert hashlib.sha256(data).hexdigest() == item['sha256'], item['filename']
            path.write_bytes(data)
        assert path.exists(), f'Missing {path}; use --download'
        assert sha(path) == item['sha256'], f'Source mismatch: {path}'
        assert path.stat().st_size == item['bytes'], f'Byte length mismatch: {path}'
        if 'midi_root' not in item:
            continue
        with warnings.catch_warnings():
            warnings.simplefilter('ignore', wavfile.WavFileWarning)
            sr, source = wavfile.read(path)
        assert source.dtype == np.int16
        assert source.ndim == 2 and source.shape[1] == 2
        data = source.astype(np.float64) / 32768
        assert np.isfinite(data).all()
        nominal = 440 * 2 ** ((item['midi_root'] - 69) / 12)
        hz, windows = fundamental(data[:, 0], sr, nominal)
        start = data[:sr]
        tail = data[-round(0.1 * sr):]
        peak = float(np.max(np.abs(data)))
        assert 0 < peak < 1
        result = {
            'filename': item['filename'],
            'sha256': sha(path),
            'midi_root': item['midi_root'],
            'nominal_hz': nominal,
            'measured_hz': hz,
            'measured_windows_hz': windows,
            'measured_cents_from_nominal': float(1200 * np.log2(hz / nominal)),
            'sample_rate_hz': int(sr),
            'channels': 2,
            'encoding': 'PCM16',
            'frames': len(data),
            'duration_seconds': len(data) / sr,
            'peak_linear': peak,
            'peak_dbfs': db(peak),
            'rms_full_dbfs': db(np.sqrt(np.mean(data * data))),
            'rms_first_second_dbfs': db(np.sqrt(np.mean(start * start))),
            'tail_last_100ms_rms_dbfs': db(np.sqrt(np.mean(tail * tail))),
            'first_frame': data[0].tolist(),
            'last_frame': data[-1].tolist(),
            'stereo_correlation': float(np.corrcoef(data.T)[0, 1]),
            'finite': True,
            'non_silent': True,
        }
        results.append(result)
        mapping.append(f"{item['filename']}\t{item['midi_root']}\t{hz:.5f}")
    output = {
        'schema_version': 1,
        'source_commit': manifest['commit'],
        'prep_sha256': sha(Path(__file__)),
        'audio_processing': 'none; exact upstream stereo PCM16 WAV bytes',
        'pitch_method': 'median of three Hann FFT fundamental peaks, left channel; 0.05-0.55, 0.12-0.85, 0.25-1.25 seconds; +/-3% of nominal root; log-parabolic interpolation',
        'map_format': 'no header; filename<TAB>nominal MIDI root<TAB>measured fundamental Hz',
        'mapping_range_midi': [68, 86],
        'maximum_transposition_semitones_in_range': 2,
        'normalization': 'none; use a common voice gain, preserving source dynamics',
        'verification_scope': 'source integrity and sample measurements only; no in-context musical acceptance or server playback test',
        'files': results,
    }
    (ROOT / 'measurements.json').write_text(json.dumps(output, indent=2) + '\n')
    (ROOT / 'map.tsv').write_text('\n'.join(mapping) + '\n')
    print(json.dumps({'verified_files': len(manifest['files']), 'audio_files': len(results), 'map': str(ROOT / 'map.tsv')}))


if __name__ == '__main__':
    main()
