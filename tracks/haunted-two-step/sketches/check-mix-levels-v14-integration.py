"""Independent source/score/full-audio verification for the V14 mix audition."""
from datetime import datetime, timezone
from pathlib import Path
import hashlib
import importlib.util
import json
import re
import subprocess
import sys

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
RATE, BEAT, BAR = 48000, 60/132, 240/132


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main(run):
    h = module("hts_audit_tools", TRACK / "sketches/render-cohesion-v2.py")
    levels = module("hts_audit_levels", TRACK / "sketches/check-mix-levels-v14.py")
    v = json.loads((run / "verification.json").read_text())
    m = json.loads((run / "input-manifest.json").read_text())
    for rel, want in m["source_hashes"].items():
        assert h.sha(run / "snapshot" / rel) == want, rel
        assert h.sha(ROOT / rel) == want, rel
    for rel, want in m["generated_sources"].items():
        assert h.sha(run / rel) == want, rel
    for rel, want in m["compiled_scores"].items():
        assert h.sha(run / rel) == want, rel
    for name, want in v["logs"].items():
        p = run / name
        assert h.sha(p) == want
        assert not re.search(r"ERROR:|FAILURE IN SERVER|alloc failed|exception|nan detected|inf detected", p.read_text(), re.I)
    score = h.read_osc(run / "foundation.osc")
    nodes = [e for e in score if e["address"] == "/s_new"]
    assert len(nodes) == 1 and nodes[0]["args"][0] == "htsCompactLevelsV14"
    assert abs(nodes[0]["seconds"] - .37) < 1e-7
    assert [e["args"] for e in score if e["address"] == "/b_allocRead"] == [
        [i,str(run / "sources" / (n+".wav"))] for i,n in enumerate(["core","shaker","music"])]
    assert [e["args"] for e in score if e["address"] == "/b_free"] == [[0],[1],[2]]
    assert any(e["address"] == "/n_free" and e["args"] == [1000] for e in score)
    changes = [e for e in score if e["address"] == "/n_set"]
    assert len(changes) == len(v["cues"])
    rates = []
    for e,c in zip(changes, v["cues"]):
        actual = dict(zip(e["args"][1::2],e["args"][2::2]))
        assert set(actual) == set(c["controls"])
        assert abs(e["seconds"] - (.1+c["seconds"])) < 1e-7
        assert all(abs(actual[k]-x) < 1e-5 for k,x in c["controls"].items())
        if "coreRate" in actual:
            rates.append((e["seconds"], actual["coreRate"]))
    assert len(rates) == 3 and [r for _,r in rates] == [1,.5,1]
    assert abs(rates[1][0]-(.1+.35+48*BAR)) < 1e-7
    assert abs(rates[2][0]-(.1+.35+64*BAR)) < 1e-7
    assert abs((rates[2][0]-rates[1][0])*.5*RATE-sf.info(run/"sources/core.wav").frames) < 1
    old_base = Path("tracks/haunted-two-step/renders/compact-song-v9-_5b9ix4g")
    for n in ["core","shaker","music"]:
        assert h.sha(run / "sources" / (n+".wav")) == h.sha(run / "snapshot" / old_base / "sources" / (n+".wav"))
    notes = json.loads((run / "snapshot" / old_base / "arranged-notes.json").read_text())
    assert len(notes) == v["retained_note_count"] == 473
    assert h.sha(run/"snapshot"/old_base/"arranged-notes.json") == v["retained_note_map_sha256"]
    master_path = run / "haunted-two-step-mix-v14-full.wav"
    full = h.audio(master_path, 2, v["seconds"])
    metrics = levels.metrics(master_path)
    levels.check(metrics)
    assert abs(metrics["active_section_range_db"]-v["after_metrics"]["active_section_range_db"]) < 1e-9
    assert abs(metrics["bar_rms_dbfs"][8]-metrics["bar_rms_dbfs"][7]) <= 4
    for name, info in v["outputs"].items():
        p = run / name
        assert h.sha(p) == info["sha256"]
        x = h.audio(p, 2, info["seconds"])
        assert .001 < np.max(abs(x)) < .9
        if info["edited"]:
            assert np.max(abs(x[-1])) < 1e-10
        else:
            assert len(x) == len(full) and np.max(abs(x[-24000:])) < .0001
    stem_names = ["drums","fugue","shared-room","rainbow","tape-transitions"]
    summed = np.zeros_like(full)
    for n in stem_names:
        summed += h.audio(run / ("haunted-two-step-mix-v14-"+n+".wav"), 2)
    stem_error = float(np.max(abs(summed-full)))
    assert stem_error < 2e-7
    support = np.zeros(len(full), dtype=bool)
    for t in v["transitions"]:
        support[round(t["start_seconds"]*RATE):round(t["end_seconds"]*RATE)] = True
    foundation = h.audio(run / "haunted-two-step-mix-v14-foundation.wav", 2)
    assert np.max(abs(full[~support]-foundation[~support])) < 2e-7
    seams = []
    for t in v["transitions"]:
        for sec in [t["start_seconds"],t["end_seconds"]]:
            k = round(sec*RATE)
            delta = float(np.max(abs(np.diff(full[k-3:k+4],axis=0))))
            assert delta < .08
            seams.append(dict(seconds=sec, adjacent_sample_delta=delta))
    for rel in ["tracks/haunted-two-step/score.scd", "tracks/haunted-two-step/parts/compact-song-v9.scd"]:
        saved = subprocess.check_output(["git","show",v["checkpoint_commit"]+":"+rel],cwd=ROOT)
        assert (ROOT/rel).read_bytes() == saved
    assert h.sha(ROOT/old_base/"haunted-two-step-compact-v9-full.wav") == "519c1731ab1972996b44f0bd9b77fba6d683cb025e86a4cfae4d0842249c55b4"
    warp = TRACK / "renders/interlude-tape-v12-j3t2ykiy/haunted-two-step-tape-v12-warp-fold.wav"
    assert h.sha(warp) == "59ed0d84c81ac56e98286d25be94ea33bad27e7ab03cef661686bcf755f6500d"
    meter = module("hts_audit_meter", run/"snapshot/tracks/haunted-two-step/sketches/render-mix-levels-v14.py")
    fresh_loudness = meter.loudness(master_path, run / "independent-master-loudness.log")
    assert abs(fresh_loudness["integrated_lufs"]+18) <= .15
    assert fresh_loudness["true_peak_dbtp"] <= -1.4
    assert fresh_loudness["loudness_range_lu"] <= 8
    assert h.sha(Path(m["packager_tool"]["path"])) == m["packager_tool"]["sha256"]
    mp3 = ROOT / v["mp3"]["path"]
    assert h.sha(mp3) == v["mp3"]["sha256"]
    decoded = run / "checks/mp3-decoded.wav"
    decoded.parent.mkdir(exist_ok=True)
    subprocess.run([m["packager_tool"]["path"],"-nostdin","-hide_banner","-loglevel","error","-y", "-i",str(mp3),"-c:a","pcm_f32le",str(decoded)],check=True)
    dec = h.audio(decoded, 2, v["seconds"])
    assert np.max(abs(dec)) < 1
    report = dict(checked_utc=datetime.now(timezone.utc).isoformat(),run=v["run"],
        checker_sha256=h.sha(Path(__file__)),frozen_current_inputs_verified=len(m["source_hashes"]),
        actual_control_events=len(changes),buffers_loaded_and_freed=3,source_audio_buffers_exact=True,
        retained_note_count=473,note_source_status="Retained V9 recording/map; original guide synthesis not rerun.",
        original_phase_rate_times_preserved=True,additive_stem_max_error=stem_error,
        transition_edit_bounds_verified=True,boundary_sample_deltas=seams,
        delivered_wavs_verified=len(v["outputs"]),mp3_decoded_peak=float(np.max(abs(dec))),
        before_metrics=v["before_metrics"],after_metrics=metrics,loudness=fresh_loudness,
        introduction_to_groove_bar_change_db=abs(metrics["bar_rms_dbfs"][8]-metrics["bar_rms_dbfs"][7]),
        accepted_checkpoint_and_warp_alternatives_intact=True,
        scope=v["scope"],status="Technical full-song checks passed; musical fit awaits listening.")
    (run / "checks/integration.json").write_text(json.dumps(report,indent=2)+"\n")
    print(json.dumps({k:x for k,x in report.items() if k not in ["before_metrics","after_metrics"]},indent=2))


if __name__ == "__main__":
    main(Path(sys.argv[1]).resolve())
