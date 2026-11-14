"""Check the retained wear/backing and prepare same-passage V2/V3 audio."""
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
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
sys.path.insert(0,str(ROOT))
from tools.studio.audio import read_wav, validate_audio


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def rms(data):
    return float(np.sqrt(np.mean(data*data)))


parser = argparse.ArgumentParser()
parser.add_argument("run",type=Path)
run = parser.parse_args().run.resolve()
manifest = json.loads((run/"input-manifest.json").read_text())
timing = json.loads((run/"timing-dynamics-checks.json").read_text())
for name,record in manifest["inputs"].items():
    assert sha(run/"inputs"/name) == record["sha256"], name
for relative,expected in manifest["source_hashes"].items():
    assert sha(run/"snapshot"/relative) == expected,relative
for name in ["drums-language.log","drums-render.log","worn-language.log","worn-render.log"]:
    assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan|inf detected",
                         (run/name).read_text(),re.I),name
old_evidence = json.loads((run/"inputs/v2-verification.json").read_text())
processor = run/"snapshot/tracks/haunted-two-step/sketches/worn-shuffle-eight-bars-v2.scd"
assert sha(processor) == old_evidence["processing_source_sha256"]
assert sha(run/"stumble-with-frozen-music-six-channel.wav") == timing["source_sha256"]
original,rate = sf.read(run/"inputs/v1-original-six-channel.wav",always_2d=True)
v2,other_rate = sf.read(run/"inputs/v2-processed-eight-channel.wav",always_2d=True)
current,current_rate = sf.read(run/"worn-eight-channel.wav",always_2d=True)
reference,reference_rate = sf.read(run/"inputs/v2-delivered-mix.wav",always_2d=True)
assert rate == other_rate == current_rate == reference_rate == 48000
assert current.shape[1] == v2.shape[1] == 8 and np.isfinite(current).all()
offset = round(.1*rate)
take = current[offset:offset+len(original)]
old = v2[offset:offset+len(original)]
assert take.shape == old.shape == (len(original),8)
assert np.array_equal(take[:,6:8],old[:,6:8]), "Processed backing differs from V2"
assert not np.array_equal(take[:,:2],old[:,:2]), "Candidate has not changed"
stem_error = float(np.max(np.abs(take[:,:2]-take[:,4:6]-take[:,6:8])))
assert stem_error < 2e-7
active = slice(round(.35*rate),round((.35+32*60/132)*rate))
gain = rms(reference[active])/rms(take[active,:2])
gain_db = 20*math.log10(gain)
gain_relative_v2_db = gain_db-old_evidence["gain_compensation_db"]
candidate = take[:,:2]*gain
drums = take[:,4:6]*gain
music = take[:,6:8]*gain
assert abs(rms(candidate[active])-rms(reference[active])) < 1e-10
assert np.max(np.abs(candidate)) < .85
gap = np.zeros((round(.8*rate),2))
comparison = np.concatenate([reference,gap,candidate])
outputs = {}
for name,data in [("mix",candidate),("drums",drums),("music",music),("before-after",comparison)]:
    path = run/("haunted-two-step-stumble-v3-"+name+".wav")
    if path.exists():
        saved,saved_rate = sf.read(path,always_2d=True)
        assert saved_rate == rate and np.array_equal(saved,data.astype(np.float32))
    else:
        sf.write(path,data,rate,subtype="FLOAT")
    measured = validate_audio(read_wav(path),expected_seconds=len(data)/rate,
                              active_range=(.35,.35+32*60/132))
    outputs[name] = dict(path=str(path.relative_to(ROOT)),sha256=sha(path),**measured)
changes = [name for name,expected in manifest["source_hashes"].items()
           if not (ROOT/name).is_file() or sha(ROOT/name) != expected]
evidence = dict(
    created_utc=datetime.now(timezone.utc).isoformat(),track="haunted-two-step",version=3,
    bpm=132,bars=8,music_start=.35,music_end=.35+32*60/132,seconds=len(original)/rate,
    user_feedback=manifest["feedback"],source_reference=manifest["source_reference"],
    base_commit=manifest["base_commit"],input_manifest="input-manifest.json",
    drum_events=timing["drum_events"],musical_events=timing["musical_events"],
    timing_range_ms=timing["timing_range_ms"],mean_absolute_shift_ms=timing["mean_absolute_shift_ms"],
    amplitude_ratio_range=timing["amplitude_ratio_range"],
    timing_choice="Recurring role-specific pushes/drags and accents; anchored bar-opening kicks, delayed backbeats/clap, uneven hats, early/late ghost/object replies. No random jitter or new hits.",
    attacks_and_sources="Original sample/envelope/rate/pan/hold/send controls and all175 drum hits retained. Only time and amplitude changed. Actual exported OSC checked by node identity.",
    non_drum_events_unchanged=timing["non_drum_events_unchanged"],
    source_synthdefs_unchanged=timing["source_synthdefs_unchanged"],
    frozen_unprocessed_music_identical=timing["frozen_music_identical"],
    worn_processor_identical_to_v2=True,processed_music_bit_identical_before_level_match=True,
    gain_compensation_db=gain_db,gain_relative_to_v2_processing_db=gain_relative_v2_db,
    matching="One constant candidate gain matches V2's active-passage stereo RMS. Candidate stems share that gain; backing differs only by this comparison gain. Equal measured RMS does not establish equal perceived loudness.",
    comparison_second_pass_seconds=(len(reference)+len(gap))/rate,
    second_pass_groove_seconds=(len(reference)+len(gap))/rate+.35+.0035,
    stem_sum_max_error=stem_error,outputs=outputs,source_changes_since_freeze=changes,
    logs={name:sha(run/name) for name in ["drums-language.log","drums-render.log","worn-language.log","worn-render.log"]},
    score_hashes={name:sha(run/name) for name in ["drums-score.osc","worn-score.osc"]},
    rhythm_audio_sha256=sha(run/"rhythm-six-channel.wav"),
    raw_processed_audio_sha256=sha(run/"worn-eight-channel.wav"),
    helper_hashes={name:sha(TRACK/"sketches"/name) for name in ["prepare-stumble-v3.py","package-stumble-v3.py"]},
    scope="Pinned SC3.14.1 native offline score/render and audition checks. The new sketch has no supported studio preview/compare adapter; no whole-song/live/Emacs/loading-interruption/reevaluation/emergency-stop/runtime-tier claim.",
    musical_acceptance="V2 worn production received a closer response and is retained. V3 timing/dynamics awaits user listening; exact amounts are assistant choices.",
    rights="Existing sources/credits apply; no new recording, sample acquisition, engine or plugin. Restricted one-shots stay local and ignored.",
)
(run/"verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
(TRACK/"docs/stumble-eight-bars-v3.json").write_text(json.dumps(evidence,indent=2)+"\n")
for name in ["prepare-stumble-v3.py","package-stumble-v3.py"]:
    shutil.copy2(TRACK/"sketches"/name,run/name)
print(json.dumps(dict(gain_compensation_db=gain_db,gain_relative_to_v2_db=gain_relative_v2_db,
                     timing_range_ms=timing["timing_range_ms"],amplitude_ratio_range=timing["amplitude_ratio_range"],
                     processed_music_identical=True,wear_unchanged=True,outputs=outputs,
                     source_changes=changes),indent=2))
