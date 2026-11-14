"""Prepare existing recorded sources for the authorized eight-bar listening spike."""
from pathlib import Path
import hashlib
import json
import shutil

import numpy as np
import scipy
from scipy.signal import butter, resample_poly, sosfilt
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
RATE = 48000


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


records = []


def prepare(name, relative, start, seconds, hp, lp, peak, private=False):
    source = ROOT / relative
    audio, rate = sf.read(source, always_2d=True)
    audio = audio.mean(axis=1)
    first = round(start * rate)
    audio = audio[first:first + round(seconds * rate)]
    assert len(audio) > 200, (name, len(audio))
    if rate != RATE:
        from math import gcd
        divisor = gcd(rate, RATE)
        audio = resample_poly(audio, RATE // divisor, rate // divisor)
    if hp:
        audio = sosfilt(butter(2, hp, "highpass", fs=RATE, output="sos"), audio)
    if lp:
        audio = sosfilt(butter(2, lp, "lowpass", fs=RATE, output="sos"), audio)
    fade_in, fade_out = 24, min(round(.012 * RATE), len(audio) // 4)
    audio[:fade_in] *= np.linspace(0, 1, fade_in)
    audio[-fade_out:] *= np.linspace(1, 0, fade_out)
    gain = peak / np.max(np.abs(audio))
    audio *= gain
    directory = TRACK / "samples" / ("private-tanzbar" if private else "prepared-v1")
    directory.mkdir(parents=True, exist_ok=True)
    output = directory / (name + ".wav")
    sf.write(output, audio, RATE, subtype="FLOAT")
    records.append(dict(name=name, source=relative, source_sha256=sha(source),
                        output=str(output.relative_to(ROOT)), sha256=sha(output),
                        crop_start=start, crop_seconds=seconds, highpass=hp,
                        lowpass=lp, peak=peak, gain=float(gain), private=private,
                        seconds=len(audio)/RATE))


# Actual recordings already acquired by this project. No artist audio is sampled.
machine = "tracks/lattice-bloom/samples/tanzbar/wa_tanzbar_"
prepare("kick", machine + "kick_10.wav", 0, .348, 29, 4000, .85, True)
prepare("hat-tight", machine + "hihat_02.wav", 0, .090, 3200, 12500, .65, True)
prepare("hat-open", machine + "hihat_05.wav", 0, .28, 2800, 11500, .65, True)
prepare("rim", machine + "rimshot_04.wav", 0, .099, 500, 7200, .65, True)
prepare("clap", machine + "clap_02.wav", 0, .22, 950, 10000, .65, True)
breaks = "tracks/open-windows/samples/freesound/"
# The source is an HQ MP3-preview derivative fitted to 160 BPM, not a raw WAV.
prepare("snare-air", breaks + "break-128-fitted-160.wav", .369, .185, 180, 9200, .75)
prepare("snare-ghost", breaks + "break-128-fitted-160.wav", 1.300, .17, 340, 6600, .70)
prepare("break-tick", breaks + "break-164-fitted-160.wav", .555, .085, 3500, 12000, .60)
objects = "tracks/things-that-answer/samples/prepared-v1/"
prepare("keys", objects + "keys.wav", .13, .105, 1900, 9800, .60)
prepare("latch", objects + "latch.wav", 0, .14, 700, 6800, .65)

voice_dir = TRACK / "samples/voice"
voice_dir.mkdir(parents=True, exist_ok=True)
for vowel in ["uw", "aa"]:
    source = ROOT / ("tracks/between-two-steps/samples/chord-support-v2/vowel-" + vowel + ".wav")
    output = voice_dir / source.name
    shutil.copyfile(source, output)
    records.append(dict(name="vowel-" + vowel, source=str(source.relative_to(ROOT)),
                        source_sha256=sha(source), output=str(output.relative_to(ROOT)),
                        sha256=sha(output), processing="Unmodified existing voice-cycle copy"))

shutil.copyfile(ROOT / "tracks/lattice-bloom/samples/tanzbar/wa_licensing_agreement.pdf",
                TRACK / "samples/private-tanzbar/wa_licensing_agreement.pdf")

credits = dict(
    purpose="Original eight-bar haunted two-step prototype; title/notes/mix are assistant proposals.",
    sample_rate=RATE, channels=1, format="FLOAT WAV",
    dependencies={"numpy": np.__version__, "scipy": scipy.__version__, "soundfile": sf.__version__},
    sources=[
        dict(creator="Wave Alchemy", title="Free MFB Tanzbar Drums",
             page="https://www.wavealchemy.co.uk/blog/free-mfb-tanzbar-drum-samples/",
             archive_sha256="3aeaa0826e3f125d7921e5ec25cfa4c10659a805f1ce38c8197e64441060dee5",
             rights="Royalty-free musical compositions; raw/derived library one-shots remain local and ignored.",
             reproduction="Existing nix/lattice-bloom-sounds.nix fixed-hash package; prepare selected hits with this script."),
        dict(creator="deadrobotmusic", title="Crunchy Drum Breaks 1 and 2",
             pages=["https://freesound.org/people/deadrobotmusic/sounds/629051/",
                    "https://freesound.org/people/deadrobotmusic/sounds/629052/"],
             rights="CC0 1.0", quality="Existing fitted derivatives of HQ MP3 previews, not original upload WAVs",
             upstream_credits="tracks/open-windows/samples/freesound/credits.json"),
        dict(creator="MootMcnoodles", title="Keys.wav", rights="CC0 1.0",
             page="https://freesound.org/people/MootMcnoodles/sounds/426336/"),
        dict(creator="chewiesmissus", title="DoorLatchClick.wav", rights="CC0 1.0",
             page="https://freesound.org/people/chewiesmissus/sounds/213394/"),
        dict(creator="Hoshino Hanami / Lotte V", title="Existing LoveSong DiffSinger vowel cycles",
             rights="CC BY 4.0 voicebank; existing source/model/decoder provenance retained",
             processing="Phase-aligned prepared single cycles, used as pitched oscillators; no new inference or words",
             decoder="EZv 2.0 / TABI",
             upstream_credits="tracks/between-two-steps/samples/three-flashes-v1/credits.json",
             generation_notes="tracks/open-windows/samples/presence/presence-quiet-v1.json"),
    ], files=records,
)
(TRACK / "samples/credits-v1.json").write_text(json.dumps(credits, indent=2) + "\n")
print(json.dumps({"prepared": len(records), "sample_rate": RATE, "credits": str(TRACK / "samples/credits-v1.json")}))
