"""Retain more groove/body through the V12 dub edit; preserve its exact tape cue."""
from datetime import datetime, timezone
from pathlib import Path
import importlib.util
import json
import math
import shutil
import subprocess
import tempfile

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
V9 = TRACK / "renders/compact-song-v9-_5b9ix4g"
V12 = TRACK / "renders/interlude-tape-v12-j3t2ykiy"
RATE = 48000
BEAT = 60 / 132
BAR = 4 * BEAT
REFERENCE = "chat:2026-11-14-v12-warp-great-dub-too-much-drop"


def rms(x):
    return float(np.sqrt(np.mean(x*x)))


def db(x):
    return 20 * math.log10(x)


def main():
    spec = importlib.util.spec_from_file_location("hts_tools", TRACK / "sketches/render-cohesion-v2.py")
    h = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(h)
    run = Path(tempfile.mkdtemp(prefix="interlude-dub-v13-", dir=TRACK / "renders"))
    print("RUN " + str(run), flush=True)
    snap, sources = run / "snapshot", run / "sources"
    sources.mkdir()
    manifest = dict(created_utc=datetime.now(timezone.utc).isoformat(), source_reference=REFERENCE,
        base_commit=subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(), source_hashes={})

    def freeze(p):
        rel = p.resolve().relative_to(ROOT)
        dest = snap / rel
        if not dest.exists():
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, dest)
            manifest["source_hashes"][str(rel)] = h.sha(dest)
        return dest

    names = ["full", "drums", "fugue", "shared-room", "rainbow"]
    paths = {n: V9 / f"haunted-two-step-compact-v9-{n}.wav" for n in names}
    prior_name = "haunted-two-step-tape-v12-reverse-room.wav"
    warp_name = "haunted-two-step-tape-v12-warp-fold.wav"
    files = list(paths.values()) + [V9 / "verification.json", V12 / "verification.json", V12 / "cues.scd",
        V12 / "tape.wav", V12 / prior_name, V12 / warp_name, V12 / "source-credits.json",
        TRACK / "score.scd", TRACK / "parts/compact-song-v9.scd", TRACK / "parts/fugue-v1.json",
        TRACK / "sketches/interlude-tape-v12.scd", TRACK / "sketches/render-cohesion-v2.py",
        TRACK / "docs/interlude-dub-v13-plan.md", Path(__file__), ROOT / "bin/sclang", ROOT / "flake.nix", ROOT / "flake.lock"]
    files += [V12 / "sources" / (n + ".wav") for n in ["dub-entrance-music", "development-music", "warp-entrance-music"]]
    files += [p for p in (ROOT / "nix").rglob("*") if p.is_file() and "after" not in p.relative_to(ROOT / "nix").parts]
    for p in files:
        freeze(p)
    frozen = lambda p: snap / p.relative_to(ROOT)
    prior = json.loads(frozen(V12 / "verification.json").read_text())
    original = json.loads(frozen(V9 / "verification.json").read_text())
    for name in [prior_name, warp_name]:
        assert h.sha(frozen(V12 / name)) == prior["outputs"][name]["sha256"]
    data = {}
    for n, p in paths.items():
        assert h.sha(frozen(p)) == original["outputs"][p.name]["sha256"]
        data[n] = h.audio(frozen(p), 2)
    passage = prior["passages"][0]
    length, first = passage["frames"], passage["source_start_frame"]
    reference = h.audio(frozen(V12 / prior_name), 2, length/RATE)
    music = sum(data[n][first:first+length] for n in ["fugue", "shared-room", "rainbow"])
    drums = data["drums"][first:first+length]
    full = data["full"][first:first+length]
    assert np.max(abs(full - drums - music)) < 2e-7
    t = np.arange(length) / RATE
    onset, landing = 2*BAR, 4*BAR
    knots = [0, onset, onset+BEAT, landing-.2, landing, length/RATE]
    mg = np.interp(t, knots, [1, 1, .68, .68, 1, 1])
    dg = np.interp(t, knots, [1, 1, .92, .92, 1, 1])
    bed = drums * dg[:, None] + music * mg[:, None]
    edit = (t >= onset) & (t <= landing)
    bed[~edit] = full[~edit]
    fade = np.ones(length)
    fade[:960], fade[-9600:] = np.linspace(0, 1, 960), np.linspace(1, 0, 9600)
    bed *= fade[:, None]
    for name, x in [("reference", reference), ("bed", bed)]:
        sf.write(sources / (name+".wav"), x, RATE, subtype="FLOAT")
    reference, bed = [h.audio(sources / (n+".wav"), 2) for n in ["reference", "bed"]]
    for n in ["dub-entrance-music", "development-music", "warp-entrance-music"]:
        shutil.copy2(frozen(V12 / "sources" / (n+".wav")), sources / (n+".wav"))
    cue = json.loads(frozen(V12 / "cues.scd").read_text())[0]
    cue_file = run / "cues.scd"
    cue_file.write_text(json.dumps([cue]) + "\n")
    h.compile_score(run, "dub", frozen(TRACK / "sketches/interlude-tape-v12.scd"),
        dict(HTS_TAPE12_OSC=run / "dub.osc", HTS_TAPE12_DIR=sources,
             HTS_TAPE12_CUES=cue_file, HTS_TAPE12_SECONDS=length/RATE))
    h.render(run, "dub", 6)
    raw = h.audio(run / "dub.wav", 6, length/RATE+.14)[4800:4800+length]
    assert np.array_equal(raw[:, :2], reference)
    assert np.array_equal(raw[:, 2:4], bed)
    old_raw = h.audio(frozen(V12 / "tape.wav"), 6)[4800:4800+length, 4:6]
    assert np.array_equal(raw[:, 4:6], old_raw)
    events = h.read_osc(run / "dub.osc")
    nodes = [e for e in events if e["address"] == "/s_new" and e["args"][0] == "htsTapeImageV12"]
    assert len(nodes) == 1 and abs(nodes[0]["seconds"] - (.1+cue[0])) < 1e-7
    for key, expected in zip(["buf", "rate", "startFrame", "hold", "attack", "release"], cue[1:]):
        assert abs(h.controls(nodes[0])[key]-expected) < 1e-6
    for address in ["/b_allocRead", "/b_free"]:
        assert [e["args"][0] for e in events if e["address"] == address] == list(range(5))
    tape_gain_db = passage["scene_gain_db"] - 5
    tape = raw[:, 4:6] * 10**(tape_gain_db/20)
    candidate = bed + tape
    # Compare unrounded underlying mixes outside the two-bar edit.
    support = np.zeros(length, dtype=bool)
    a, b = round(onset*RATE), round(landing*RATE)
    support[a-1:b+2] = True
    unchanged = full * fade[:, None]
    assert np.max(abs(candidate[~support]-unchanged[~support])) < 1e-7
    gain = rms(reference) / rms(candidate)
    ceiling = min(1, .84/max(float(np.max(abs(reference))), float(np.max(abs(candidate)))*gain))
    before, after = reference * ceiling, candidate * gain * ceiling
    outputs = {}

    def deliver(name, x):
        p = run / ("haunted-two-step-dub-v13-"+name+".wav")
        sf.write(p, x, RATE, subtype="FLOAT")
        y = h.audio(p, 2, len(x)/RATE)
        assert np.max(abs(y)) < .85 and np.max(abs(y[-1])) < 1e-9
        outputs[p.name] = dict(path=str(p.relative_to(ROOT)), sha256=h.sha(p), seconds=len(y)/RATE,
            rate=RATE, channels=2, peak_dbfs=db(float(np.max(abs(y)))), rms_dbfs=db(rms(y)))

    deliver("continuity", after)
    deliver("v12-reference", before)
    deliver("before-after", np.concatenate([before, np.zeros((round(.8*RATE), 2)), after]))
    deliver("bed", bed*gain*ceiling)
    deliver("reverse-solo", tape*gain*ceiling)
    assert abs(db(rms(after)/rms(before))) < 1e-10
    first_bar = slice(a, a+round(BAR*RATE))
    energy_gain = db(rms(after[first_bar])/rms(before[first_bar]))
    assert energy_gain > 0, energy_gain
    seams = []
    for sec in [onset, landing]:
        k = round(sec*RATE)
        delta = float(np.max(abs(np.diff(after[k-3:k+4], axis=0))))
        assert delta < .08
        seams.append(dict(seconds=sec, adjacent_sample_delta=delta))
    for rel in ["tracks/haunted-two-step/score.scd", "tracks/haunted-two-step/parts/compact-song-v9.scd"]:
        saved = subprocess.check_output(["git", "show", prior["checkpoint_commit"]+":"+rel], cwd=ROOT)
        assert (ROOT / rel).read_bytes() == saved
    for rel, want in manifest["source_hashes"].items():
        assert h.sha(snap / rel) == want and h.sha(ROOT / rel) == want, rel
    manifest["generated_sources"] = {p.name: h.sha(p) for p in sources.iterdir()}
    (run / "input-manifest.json").write_text(json.dumps(manifest, indent=2)+"\n")
    evidence = dict(created_utc=datetime.now(timezone.utc).isoformat(), run=str(run.relative_to(ROOT)),
        source_reference=REFERENCE, checkpoint_commit=prior["checkpoint_commit"], bpm=132, bars=[21, 28],
        interlude_seconds=onset, handoff_seconds=landing, editorial_fades_seconds=[.02, .2],
        changes=dict(drums_floor=[.60, .92], forward_music_floor=[.10, .68], duck_entry_seconds=[.16, BEAT],
                     recovery_seconds=[.10, .20], reverse_gain_change_db=-5),
        reverse_signal_identical_before_gain=True, native_reference_and_bed_exact=True,
        scene_gain_db=tape_gain_db, comparison_gain_db=dict(reference=db(ceiling), candidate=db(gain*ceiling)),
        first_interlude_bar_rms_change_db=energy_gain, edit_boundary_deltas=seams,
        actual_tape_nodes=1, buffer_allocations_frees=5, frozen_input_count=len(manifest["source_hashes"]),
        accepted_warp_sha256=h.sha(frozen(V12 / warp_name)), accepted_v9_master_sha256=h.sha(frozen(paths["full"])),
        all_frozen_and_current_inputs_match=True, outputs=outputs,
        logs={p.name: h.sha(p) for p in run.glob("*.log")},
        credits="Same V12 own-song stereo prints and rights; source-credits.json retained from V12. No new source/library.",
        scope="One six-channel native offline compile/render of eight bars. Buffer/event/source/audio/level/continuity checks. "
              "V12 warp preserved; no full-song integration or live lifecycle test.",
        musical_status="V12 warp accepted. V12 dub energy drop rejected; V13 continuity revision awaits listening.")
    shutil.copy2(frozen(V12 / "source-credits.json"), run / "source-credits.json")
    (run / "verification.json").write_text(json.dumps(evidence, indent=2)+"\n")
    (TRACK / "docs/interlude-dub-v13.json").write_text(json.dumps(evidence, indent=2)+"\n")
    print(json.dumps(dict(run=evidence["run"], gain_db=evidence["comparison_gain_db"],
                         first_bar_energy_change_db=energy_gain, outputs=outputs), indent=2), flush=True)


if __name__ == "__main__":
    main()
