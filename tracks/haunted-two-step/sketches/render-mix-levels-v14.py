"""Native full-song rebalance, transition assembly and constant loudness trim."""
from datetime import datetime, timezone
from pathlib import Path
import importlib.util
import json
import math
import re
import shutil
import subprocess
import tempfile

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / "tracks/haunted-two-step"
V9 = TRACK / "renders/compact-song-v9-_5b9ix4g"
V12 = TRACK / "renders/interlude-tape-v12-j3t2ykiy"
V13 = TRACK / "renders/interlude-dub-v13-audixx9w"
RATE, BEAT, BAR, LEAD = 48000, 60/132, 240/132, .35
SECONDS = LEAD + 96*BAR + 10.24
REFERENCE = "chat:2026-11-14-whole-song-sudden-drops-gains-normalize"
FFMPEG = Path("/nix/store/vjxi9938pbj85yzlq71hhas4wyvglp6d-ffmpeg-headless-9.0.2-bin/bin/ffmpeg")


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def rms(x):
    return float(np.sqrt(np.mean(x*x)))


def db(x):
    return 20*math.log10(x)


def level_cues(old):
    """Change gain targets only; retain all pitches, filter/FX settings and clocks."""
    result = json.loads(json.dumps(old))
    for row in result:
        c, bar = row["controls"], row.get("bar")
        if bar == 0:
            c.update(musicLevel=1.7, shakerLevel=1)
        elif bar == 4:
            c.update(musicLevel=2.0, shakerLevel=1)
        elif bar == 8:
            c.update(coreLevel=.88)
        elif bar == 24:
            c.update(coreLevel=.62, musicLevel=1.2)
        elif bar == 28:
            c.update(coreLevel=.66)
        elif bar == 32:
            c.update(coreLevel=.85)
        elif bar == 48:
            c.update(coreLevel=.78, shakerLevel=.90, musicLevel=1.10)
        elif bar == 56:
            c.update(musicLevel=1.05)
        elif bar in [60, 62]:
            c.update(musicLevel=1.02)
        elif bar == 64:
            c.update(coreLevel=.88)
        elif bar == 88:
            c.update(coreLevel=.72, musicLevel=1)
        elif bar == 92:
            c.update(coreLevel=.48, musicLevel=.85)
        elif bar == 94:
            c.update(coreLevel=.18, musicLevel=.65)
        elif bar == 95:
            c.update(musicLevel=.45)
        # The two one-beat development kit dips and their restores.
        elif c.get("coreLevel") == .12:
            c["coreLevel"] = .45
        elif c.get("coreLevel") == .9:
            c["coreLevel"] = .85
        # Keep an intake before return without killing every direct bus.
        if c.get("musicLevel") == 0 and c.get("shakerLevel") == 0 and row["seconds"] < 120:
            c.update(coreLevel=.60, shakerLevel=.80, musicLevel=.85, fxLevel=.95)
    allowed = {"coreLevel", "shakerLevel", "musicLevel", "fxLevel"}
    for a,b in zip(old,result):
        assert a["seconds"] == b["seconds"]
        assert set(a["controls"]) == set(b["controls"])
        for k,v in a["controls"].items():
            if k not in allowed:
                assert b["controls"][k] == v
    # Fade in the existing loop during the last two arrival bars rather than jumping
    # from silence to the full kit at9; all rhythm sample phases stay unchanged.
    for i in range(1,33):
        result.append(dict(seconds=LEAD+6*BAR-.08+(i-1)*BAR/16,
            controls=dict(coreLevel=.88*i/32),purpose="two-bar kit arrival fade"))
    return sorted(result,key=lambda r:r["seconds"])


def loudness(path, log):
    with log.open("w") as f:
        result = subprocess.run([str(FFMPEG), "-nostdin", "-hide_banner", "-i", str(path),
            "-af", "ebur128=peak=true", "-f", "null", "-"], cwd=ROOT,
            stdout=f, stderr=subprocess.STDOUT, timeout=90)
    assert result.returncode == 0
    text = log.read_text().split("Summary:")[-1]
    def number(pattern):
        m = re.search(pattern, text)
        assert m, text
        return float(m.group(1))
    return dict(integrated_lufs=number(r"I:\s*(-?[\d.]+) LUFS"),
                loudness_range_lu=number(r"LRA:\s*([\d.]+) LU"),
                true_peak_dbtp=number(r"Peak:\s*(-?[\d.]+) dBFS"))


def main():
    h = module("hts_helpers", TRACK / "sketches/render-cohesion-v2.py")
    checker = module("hts_continuity", TRACK / "sketches/check-mix-levels-v14.py")
    run = Path(tempfile.mkdtemp(prefix="mix-levels-v14-", dir=TRACK / "renders"))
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

    files = [Path(__file__), TRACK / "sketches/compact-levels-v14.scd",
        TRACK / "sketches/check-mix-levels-v14.py", TRACK / "sketches/render-cohesion-v2.py",
        TRACK / "sketches/check-mix-levels-v14-integration.py",
        TRACK / "docs/mix-levels-v14-plan.md", TRACK / "score.scd", TRACK / "parts/compact-song-v9.scd",
        TRACK / "parts/fugue-v1.json", V9 / "verification.json", V9 / "arrangement.json",
        V9 / "arranged-notes.json", V9 / "checks/integration.json", V9 / "sources/credits.json",
        V9 / "guide.osc", V9 / "full.osc", V12 / "verification.json", V12 / "tape.wav",
        V12 / "source-credits.json", V13 / "verification.json", ROOT / "bin/sclang",
        ROOT / "flake.nix", ROOT / "flake.lock"]
    files += [V9 / "sources" / (n+".wav") for n in ["core", "shaker", "music"]]
    files += [V9 / ("haunted-two-step-compact-v9-"+n+".wav") for n in ["full", "drums", "fugue", "shared-room", "rainbow"]]
    files += [V12 / ("haunted-two-step-tape-v12-"+n+".wav") for n in ["warp-fold", "reverse-room"]]
    files += [p for p in (ROOT / "nix").rglob("*") if p.is_file() and "after" not in p.relative_to(ROOT / "nix").parts]
    for p in files:
        freeze(p)
    frozen = lambda p: snap / p.relative_to(ROOT)
    old = json.loads(frozen(V9 / "verification.json").read_text())
    prior = json.loads(frozen(V12 / "verification.json").read_text())
    dub = json.loads(frozen(V13 / "verification.json").read_text())
    old_path = V9 / "haunted-two-step-compact-v9-full.wav"
    assert h.sha(frozen(old_path)) == "519c1731ab1972996b44f0bd9b77fba6d683cb025e86a4cfae4d0842249c55b4"
    reference = h.audio(frozen(old_path), 2, SECONDS)
    # Preserve the already-tested recorded note sequence and rhythm sources.
    for name in ["core", "shaker", "music"]:
        shutil.copy2(frozen(V9 / "sources" / (name+".wav")), sources / (name+".wav"))
    arrangement = json.loads(frozen(V9 / "arrangement.json").read_text())
    original_cues = arrangement["cues"]
    cues = level_cues(original_cues)
    arrangement["cues"] = cues
    (run / "arrangement.json").write_text(json.dumps(arrangement, indent=2)+"\n")
    cue_path = run / "cues.scd"
    cue_path.write_text("[\n"+",\n".join("["+str(c["seconds"])+","+
        ",".join("\\"+k+","+str(v) for k,v in c["controls"].items())+"]" for c in cues)+"\n]\n")
    h.compile_score(run, "foundation", frozen(TRACK / "sketches/compact-levels-v14.scd"),
        dict(HTS_COMPACT_OSC=run / "foundation.osc", HTS_COMPACT_DIR=sources,
             HTS_COMPACT_CUES=cue_path, HTS_COMPACT_TRACE=run / "automation.tsv"))
    h.render(run, "foundation", 14)
    raw = h.audio(run / "foundation.wav", 14, SECONDS+.14)[4800:4800+len(reference)]
    assert np.max(abs(raw[:, :2]-sum(raw[:, k:k+2] for k in [2,4,6,8]))) < 3e-7
    base_gain = 10**(old["master_gain_db"]/20)
    stems = {n:raw[:, k:k+2].copy()*base_gain for n,k in [("drums",2),("fugue",4),("shared-room",6),("rainbow",8)]}
    foundation = sum(stems.values())
    tape_stem = np.zeros_like(foundation)
    old_tapes = h.audio(frozen(V12 / "tape.wav"), 6)
    assembled_support = np.zeros(len(reference), dtype=bool)
    transitions = []
    for i, p in enumerate(prior["passages"]):
        start = .35+(p["preview_bar"]+2)*BAR
        a, b = round(start*RATE), round((start+2*BAR)*RATE)
        # Copy the exact old native tape signal, excluding montage/setup silence.
        old_start = 4800+p["montage_offset_frames"]+round(2*BAR*RATE)
        n = b-a
        piece = old_tapes[old_start:old_start+n, 4:6].copy()
        old_region = reference[a:b]
        scene_gain_db = dub["scene_gain_db"] if i == 0 else p["scene_gain_db"]
        relative_gain = rms(foundation[a:b])/rms(old_region)
        piece *= 10**(scene_gain_db/20)*relative_gain
        t = np.arange(n)/RATE
        hold = n/RATE
        if i == 0:
            knots = [0, BEAT, hold-.2, hold]
            mg = np.interp(t, knots, [1,.68,.68,1])
            dg = np.interp(t, knots, [1,.92,.92,1])
        else:
            mg = np.interp(t, [0,.16,hold-.10,hold], [1,.07,.07,1])
            dg = np.interp(t, [0,.16,hold-BEAT,hold-.10,hold], [1,.45,.45,.10,1])
        stems["drums"][a:b] *= dg[:,None]
        for key in ["fugue", "shared-room", "rainbow"]:
            stems[key][a:b] *= mg[:,None]
        tape_stem[a:b] += piece
        if i == 1:
            # The accepted warp gesture's first reversed bar is louder than its
            # forward/backward answer. Ride that whole image, linked stereo and
            # across all stems, without changing its cuts or sound design.
            ride_db = np.interp(t, [0,.20,BAR-.20,BAR+.20,hold-.15,hold],
                [0,-1.6,-1.6,1.4,1.4,0])
            ride = 10**(ride_db/20)
            for key in ["drums","fugue","shared-room","rainbow"]:
                stems[key][a:b] *= ride[:,None]
            tape_stem[a:b] *= ride[:,None]
        assembled_support[a:b] = True
        transitions.append(dict(name=p["name"], start_seconds=a/RATE, end_seconds=b/RATE,
            retained_native_tape_sha256=h.sha(frozen(V12 / "tape.wav")),
            gain_db=scene_gain_db+db(relative_gain), level_adaptation_db=db(relative_gain),
            linked_image_gain_ride_db=[-1.6,1.4] if i==1 else None,
            musical_status="V13 provisional gentler dub gesture" if i==0 else "V12 accepted warp gesture; level adapted"))
    stems["tape-transitions"] = tape_stem
    mix = sum(stems.values())
    assert np.max(abs(mix[~assembled_support]-foundation[~assembled_support])) < 1e-12
    pre_master = run / "pre-normalization.wav"
    sf.write(pre_master, mix, RATE, subtype="FLOAT")
    before_loud = loudness(frozen(old_path), run / "reference-loudness.log")
    pre_loud = loudness(pre_master, run / "pre-normalization-loudness.log")
    gain_db = min(-18-pre_loud["integrated_lufs"], -1.5-pre_loud["true_peak_dbtp"])
    gain = 10**(gain_db/20)
    outputs = {}

    def deliver(name, x, edited=False):
        p = run / ("haunted-two-step-mix-v14-"+name+".wav")
        sf.write(p, x, RATE, subtype="FLOAT")
        y = h.audio(p, 2, len(x)/RATE)
        peak = float(np.max(abs(y)))
        assert .001 < peak < .9, (name,peak)
        if edited:
            assert np.max(abs(y[-1])) < 1e-10
        else:
            assert np.max(abs(y[-24000:])) < .0001
        outputs[p.name] = dict(path=str(p.relative_to(ROOT)), sha256=h.sha(p), seconds=len(y)/RATE,
            rate=RATE, channels=2, peak_dbfs=db(peak), rms_dbfs=db(rms(y)), edited=edited)
        return p

    master = deliver("full", mix*gain)
    for name,x in stems.items():
        deliver(name, x*gain)
    deliver("foundation", foundation*gain)
    after_loud = loudness(master, run / "master-loudness.log")
    assert after_loud["true_peak_dbtp"] <= -1.4
    before_metrics, after_metrics = checker.metrics(frozen(old_path)), checker.metrics(master)
    # Match original to revised by one whole-song loudness gain, not per-section
    # normalization, so the internal continuity improvement remains audible.
    comparison_gain_db = after_loud["integrated_lufs"]-before_loud["integrated_lufs"]
    ref_gain = 10**(comparison_gain_db/20)
    montage = []
    for name,start_bar in [("dub-boundary",20),("dub-development",28),("warp-boundary",44)]:
        a = round((LEAD+start_bar*BAR)*RATE)
        b = round((LEAD+(start_bar+8)*BAR)*RATE)
        first,second = reference[a:b].copy()*ref_gain,mix[a:b].copy()*gain
        fade = np.ones(b-a)
        fade[:960] = np.linspace(0,1,960)
        fade[-9600:] = np.linspace(1,0,9600)
        first *= fade[:,None]
        second *= fade[:,None]
        deliver(name, second, True)
        deliver(name+"-before-after", np.concatenate([first,np.zeros((38400,2)),second]), True)
        montage.extend([second,np.zeros((38400,2))])
    deliver("three-boundaries", np.concatenate(montage[:-1]), True)
    mp3 = run / "haunted-two-step-mix-v14-full.mp3"
    h.run_command(run, "mp3", [str(FFMPEG),"-nostdin","-hide_banner","-loglevel","error","-i",str(master),
        "-codec:a","libmp3lame","-q:a","2",str(mp3)])
    for rel,want in manifest["source_hashes"].items():
        assert h.sha(snap/rel) == want and h.sha(ROOT/rel) == want, rel
    manifest["generated_sources"] = {str(p.relative_to(run)):h.sha(p) for p in sources.iterdir()}
    manifest["compiled_scores"] = {p.name:h.sha(p) for p in run.glob("*.osc")}
    manifest["packager_tool"] = dict(path=str(FFMPEG),sha256=h.sha(FFMPEG))
    (run / "input-manifest.json").write_text(json.dumps(manifest,indent=2)+"\n")
    evidence = dict(created_utc=datetime.now(timezone.utc).isoformat(),run=str(run.relative_to(ROOT)),
        source_reference=REFERENCE,bpm=132,bars=96,seconds=SECONDS,
        retained_note_count=old["notes"],retained_note_map_sha256=h.sha(frozen(V9/"arranged-notes.json")),
        base_delivery_gain_db=old["master_gain_db"],normalization_gain_db=gain_db,
        comparison_reference_gain_db=comparison_gain_db,comparison_candidate_gain_db=0,
        before_loudness=before_loud,after_loudness=after_loud,before_metrics=before_metrics,after_metrics=after_metrics,
        transitions=transitions,original_cues=original_cues,cues=cues,outputs=outputs,
        mp3=dict(path=str(mp3.relative_to(ROOT)),sha256=h.sha(mp3)),
        logs={p.name:h.sha(p) for p in run.glob("*.log")},
        checkpoint_commit=prior["checkpoint_commit"],
        scope="Full native re-render of retained recorded notes/loops with revised gain automation, "
              "two printed transition assemblies, constant normalization and full-song checks. "
              "Original note synthesis not recompiled; no live/plugin/routing lifecycle change.",
        musical_status="Whole-song mix audition pending listening. V12 warp gesture accepted; V13 dub gesture remains provisional.")
    (run / "verification.json").write_text(json.dumps(evidence,indent=2)+"\n")
    (TRACK / "docs/mix-levels-v14.json").write_text(json.dumps(evidence,indent=2)+"\n")
    print(json.dumps(dict(run=evidence["run"],before=before_loud,after=after_loud,
        section_rms_before=before_metrics["section_rms_dbfs"],section_rms_after=after_metrics["section_rms_dbfs"],
        max_bar_step_before=before_metrics["max_adjacent_active_bar_change_db"],
        max_bar_step_after=after_metrics["max_adjacent_active_bar_change_db"],gain_db=gain_db),indent=2),flush=True)
    checker.check(after_metrics)
    assert after_loud["loudness_range_lu"] <= 8


if __name__ == "__main__":
    main()
