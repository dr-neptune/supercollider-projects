"""Two short printed-stereo interlude auditions; the accepted score stays intact."""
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
OLD = TRACK / "renders/compact-song-v9-_5b9ix4g"
RATE = 48000
BEAT = 60 / 132
BAR = 4 * BEAT
CHECKPOINT = "ff7abf64a5e775b06c34224e45c20aff271887fe"
REFERENCE = "chat:2026-11-14-continue-transition-pieces-after-harp-rejection"
SCENES = [dict(name="reverse-room", preview_bar=20, music_duck=.10, drum_duck=.60, target_db=-2),
          dict(name="warp-fold", preview_bar=44, music_duck=.07, drum_duck=.45, target_db=-1)]


def rms(x):
    return float(np.sqrt(np.mean(x * x)))


def db(x):
    return 20 * math.log10(x) if x else None


def main():
    spec = importlib.util.spec_from_file_location("hts_tools", TRACK / "sketches/render-cohesion-v2.py")
    h = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(h)
    run = Path(tempfile.mkdtemp(prefix="interlude-tape-v12-", dir=TRACK / "renders"))
    print("RUN " + str(run), flush=True)
    snap, sources = run / "snapshot", run / "sources"
    sources.mkdir()
    manifest = dict(created_utc=datetime.now(timezone.utc).isoformat(), source_reference=REFERENCE,
                    base_commit=subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
                    checkpoint_commit=CHECKPOINT, source_hashes={})

    def freeze(p):
        rel = p.resolve().relative_to(ROOT)
        dest = snap / rel
        if not dest.exists():
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, dest)
            manifest["source_hashes"][str(rel)] = h.sha(dest)
        return dest

    paths = {n: OLD / f"haunted-two-step-compact-v9-{n}.wav"
             for n in ["full", "drums", "fugue", "shared-room", "rainbow"]}
    files = list(paths.values()) + [OLD / "verification.json", OLD / "input-manifest.json",
        TRACK / "score.scd", TRACK / "parts/compact-song-v9.scd", TRACK / "parts/fugue-v1.json",
        TRACK / "sketches/interlude-tape-v12.scd", Path(__file__),
        TRACK / "sketches/render-cohesion-v2.py", TRACK / "docs/interlude-tape-v12-plan.md",
        TRACK / "docs/github-v9-checkpoint-receipt.json", TRACK / "samples/credits-v1.json",
        ROOT / "bin/sclang", ROOT / "flake.nix", ROOT / "flake.lock"]
    # Freeze native runtime recipes, but not another song's optional renderer.
    files += [p for p in (ROOT / "nix").rglob("*") if p.is_file() and "after" not in p.relative_to(ROOT / "nix").parts]
    for p in files:
        freeze(p)
    old = json.loads((snap / (OLD / "verification.json").relative_to(ROOT)).read_text())
    data = {}
    for name, p in paths.items():
        frozen = snap / p.relative_to(ROOT)
        assert h.sha(frozen) == old["outputs"][p.name]["sha256"]
        data[name] = h.audio(frozen, 2)
    assert all(x.shape == data["full"].shape for x in data.values())
    music = data["fugue"] + data["shared-room"] + data["rainbow"]
    assert np.max(abs(data["full"] - data["drums"] - music)) < 2e-7
    # The saved main entry and arrangement must still be the accepted checkpoint.
    for rel in ["tracks/haunted-two-step/score.scd", "tracks/haunted-two-step/parts/compact-song-v9.scd"]:
        saved = subprocess.check_output(["git", "show", CHECKPOINT + ":" + rel], cwd=ROOT)
        assert (ROOT / rel).read_bytes() == saved, rel

    sample_dir = TRACK / "samples/interlude-tape-v12"
    sample_dir.mkdir(exist_ok=True)
    source_notes = []
    for name, bar, bars in [("dub-entrance-music", 24, 2), ("development-music", 46, 1),
                            ("warp-entrance-music", 48, 1)]:
        a, b = [round((.35 + q * BAR) * RATE) for q in [bar, bar + bars]]
        p = sample_dir / (name + ".wav")
        sf.write(p, music[a:b], RATE, subtype="FLOAT")
        shutil.copy2(p, sources / p.name)
        source_notes.append(dict(name=p.name, source_bars=[bar + 1, bar + bars], frames=b-a,
                                 sha256=h.sha(p), rate=RATE, channels=2,
                                 origin="accepted V9 fugue + shared-room + Rainbow, existing balance"))
    credits = dict(source_reference=REFERENCE, sources=source_notes,
        rights="Own printed song material, including room spill from previously credited private drums. "
               "Keep source prints and isolated derivatives local/ignored. No artist recordings or other track sources.",
        processing="Stereo, native pitch/rate, no extra synthesis/filter/reverb/flutter; fades and reversal only.")
    (sample_dir / "credits.json").write_text(json.dumps(credits, indent=2) + "\n")
    shutil.copy2(sample_dir / "credits.json", run / "source-credits.json")

    # Both passages share the same eight-bar length. The final 200ms is an
    # editorial fade of the continuing song, not a natural full-song release.
    length = round(8 * BAR * RATE)
    gap = round(.8 * RATE)
    count = 2 * length + gap
    reference = np.zeros((count, 2))
    bed = np.zeros_like(reference)
    passages = []
    for i, scene in enumerate(SCENES):
        a = round((.35 + scene["preview_bar"] * BAR) * RATE)
        x = data["full"][a:a+length].copy()
        d = data["drums"][a:a+length]
        m = music[a:a+length]
        t = np.arange(length) / RATE
        onset, landing = 2 * BAR, 4 * BAR
        knots = [0, onset, onset+.16, landing-.10, landing, length/RATE]
        music_gain = np.interp(t, knots, [1, 1, scene["music_duck"], scene["music_duck"], 1, 1])
        if i == 0:
            drum_gain = np.interp(t, knots, [1, 1, scene["drum_duck"], scene["drum_duck"], 1, 1])
        else:
            drum_gain = np.interp(t, [0, onset, onset+.16, landing-BEAT, landing-.10, landing, length/RATE],
                                   [1, 1, scene["drum_duck"], scene["drum_duck"], .10, 1, 1])
        edited = d * drum_gain[:, None] + m * music_gain[:, None]
        # Exactly preserve the stored V9 mix outside the declared edit, rather
        # than introducing a fresh summation rounding error everywhere.
        support = (t >= onset) & (t <= landing)
        edited[~support] = x[~support]
        fade = np.ones(length)
        fade[:960] = np.linspace(0, 1, 960)
        fade[-9600:] = np.linspace(1, 0, 9600)
        offset = i * (length + gap)
        reference[offset:offset+length] = x * fade[:, None]
        bed[offset:offset+length] = edited * fade[:, None]
        passages.append(dict(scene, montage_offset_frames=offset, frames=length,
            source_start_frame=a, source_start_seconds=a/RATE, preview_bars=[scene["preview_bar"]+1, scene["preview_bar"]+8],
            interlude_seconds=onset, handoff_seconds=landing, fade_in_seconds=.02, editorial_fade_out_seconds=.2))
    for name, x in [("reference", reference), ("bed", bed)]:
        sf.write(sources / (name + ".wav"), x, RATE, subtype="FLOAT")
    # Compare actual float32 playback inputs, not pre-write float64 edit curves.
    reference, bed = [h.audio(sources / (name + ".wav"), 2) for name in ["reference", "bed"]]
    a_on = passages[0]["montage_offset_frames"] / RATE + 2 * BAR
    c_on = passages[1]["montage_offset_frames"] / RATE + 2 * BAR
    dub_frames = sf.info(sources / "dub-entrance-music.wav").frames
    development_frames = sf.info(sources / "development-music.wav").frames
    half = round(2 * BEAT * RATE)
    cues = [[a_on, 2, -1, dub_frames-1, 2*BAR, 2*BAR*.70, .12],
            [c_on, 3, -1, development_frames-1, BAR, .06, .10],
            [c_on+BAR, 4, 1, 0, 2*BEAT, .06, .08],
            [c_on+BAR+2*BEAT, 4, -1, half-1, 2*BEAT, .15, .12]]
    cue_file = run / "cues.scd"
    cue_file.write_text(json.dumps(cues) + "\n")
    h.compile_score(run, "tape", snap / "tracks/haunted-two-step/sketches/interlude-tape-v12.scd",
        dict(HTS_TAPE12_OSC=run / "tape.osc", HTS_TAPE12_DIR=sources,
             HTS_TAPE12_CUES=cue_file, HTS_TAPE12_SECONDS=count/RATE))
    h.render(run, "tape", 6)
    raw = h.audio(run / "tape.wav", 6, count/RATE+.14)[4800:4800+count]
    assert np.array_equal(raw[:, :2], reference)
    assert np.array_equal(raw[:, 2:4], bed)
    events = h.read_osc(run / "tape.osc")
    nodes = [e for e in events if e["address"] == "/s_new" and e["args"][0] == "htsTapeImageV12"]
    assert len(nodes) == len(cues) == 4
    for node, cue in zip(nodes, cues):
        assert abs(node["seconds"] - (.1+cue[0])) < 1e-7
        for key, expected in zip(["buf", "rate", "startFrame", "hold", "attack", "release"], cue[1:]):
            assert abs(h.controls(node)[key] - expected) < 1e-6, (key, node)
    assert [e["args"][0] for e in events if e["address"] == "/b_allocRead"] == list(range(5))
    assert [e["args"][0] for e in events if e["address"] == "/b_free"] == list(range(5))
    outputs = {}

    def deliver(name, x):
        p = run / ("haunted-two-step-tape-v12-" + name + ".wav")
        sf.write(p, x, RATE, subtype="FLOAT")
        y = h.audio(p, 2, len(x)/RATE)
        peak = float(np.max(abs(y)))
        assert peak < .85, (name, peak)
        assert np.max(abs(y[-1])) < 1e-9, name
        outputs[p.name] = dict(path=str(p.relative_to(ROOT)), sha256=h.sha(p), seconds=len(y)/RATE,
            rate=RATE, channels=2, peak_dbfs=db(peak), rms_dbfs=db(rms(y)), ending_peak=float(np.max(abs(y[-1]))))

    for p in passages:
        offset = p["montage_offset_frames"]
        sl = slice(offset, offset+length)
        before, ducked, tape = reference[sl], bed[sl], raw[sl, 4:6].copy()
        a, b = round(2*BAR*RATE), round(4*BAR*RATE)
        assert np.max(abs(tape[:a-1])) < 1e-8
        assert np.max(abs(tape[b+2:])) < 1e-8
        scene_gain = rms(before[a:b]) * 10**(p["target_db"]/20) / rms(tape[a:b])
        tape *= scene_gain
        after = ducked + tape
        support = np.zeros(length, dtype=bool)
        support[a-1:b+2] = True
        assert np.max(abs(after[~support] - before[~support])) < 1e-7
        match = rms(before) / rms(after)
        ceiling = min(1, .84 / max(float(np.max(abs(before))), float(np.max(abs(after)))*match))
        p.update(scene_gain_db=db(scene_gain), actual_scene_vs_reference_rms_db=db(rms(tape[a:b])/rms(before[a:b])),
                 comparison_gain_db=dict(reference=db(ceiling), candidate=db(match*ceiling)),
                 pre_gain_outside_edit_max_error=float(np.max(abs(after[~support]-before[~support]))))
        before *= ceiling
        after *= match*ceiling
        assert abs(db(rms(after)/rms(before))) < 1e-10
        deliver(p["name"], after)
        deliver(p["name"]+"-reference", before)
        deliver(p["name"]+"-before-after", np.concatenate([before, np.zeros((gap, 2)), after]))
        deliver(p["name"]+"-tape-solo", tape*match*ceiling)
        deliver(p["name"]+"-bed", ducked*match*ceiling)
    for rel, want in manifest["source_hashes"].items():
        assert h.sha(snap / rel) == want, rel
    changed = [rel for rel, want in manifest["source_hashes"].items() if h.sha(ROOT / rel) != want]
    assert not changed, changed
    manifest["generated_sources"] = {p.name: h.sha(p) for p in sources.iterdir()}
    (run / "input-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    evidence = dict(created_utc=datetime.now(timezone.utc).isoformat(), run=str(run.relative_to(ROOT)),
        checkpoint_commit=CHECKPOINT, source_reference=REFERENCE, bpm=132, preview_bars=8,
        passages=passages, outputs=outputs, frozen_input_count=len(manifest["source_hashes"]),
        frozen_and_current_inputs_match=True, reference_and_bed_native_playback_exact=True,
        actual_tape_nodes=4, buffer_allocations_frees=5,
        logs={p.name: h.sha(p) for p in run.glob("*.log")},
        scope="One native six-channel offline score compile/render; event/routing/buffer/source/audio/level checks. "
              "Two eight-bar local alternatives only. No main-score integration or live lifecycle test.",
        musical_status="Awaiting listening; V9 remains accepted. V10 quality and V11 harp direction remain rejected.",
        credits=credits)
    (run / "verification.json").write_text(json.dumps(evidence, indent=2) + "\n")
    (TRACK / "docs/interlude-tape-v12.json").write_text(json.dumps(evidence, indent=2) + "\n")
    print(json.dumps(dict(run=evidence["run"], passages=passages, frozen_inputs=evidence["frozen_input_count"]), indent=2), flush=True)


if __name__ == "__main__":
    main()
