"""Audio-level continuity guard, distinct from a musical acceptance judgment."""
from pathlib import Path
import json
import sys
import numpy as np
import soundfile as sf

RATE = 48000
BAR = 240 / 132
SECTIONS = [(0, 8, "arrival"), (8, 16, "groove"), (24, 8, "dub"),
            (32, 16, "development"), (48, 16, "warp"), (64, 24, "return"), (88, 8, "dissolve")]


def metrics(path):
    x, sr = sf.read(path, always_2d=True)
    assert sr == RATE and x.shape[1] == 2 and np.isfinite(x).all()
    assert abs(len(x)/sr-(.35+96*BAR+10.24)) < .004
    db = lambda a: float(10*np.log10(max(float(np.mean(a*a)), 1e-20)))
    bars = [db(x[round((.35+i*BAR)*sr):round((.35+(i+1)*BAR)*sr)]) for i in range(96)]
    sections = {name: db(x[round((.35+a*BAR)*sr):round((.35+(a+b)*BAR)*sr)]) for a,b,name in SECTIONS}
    active = [sections[n] for n in ["groove", "dub", "development", "warp", "return"]]
    diffs = np.diff(bars[8:88])
    k = int(np.argmax(abs(diffs)))
    return dict(section_rms_dbfs=sections, bar_rms_dbfs=bars,
        active_section_range_db=max(active)-min(active),
        max_adjacent_active_bar_change_db=float(np.max(abs(diffs))),
        largest_bar_change_into_bar=k+10, peak=float(np.max(abs(x))),
        ending_peak=float(np.max(abs(x[-24000:]))))


def check(m):
    assert m["active_section_range_db"] <= 4, m
    assert m["max_adjacent_active_bar_change_db"] <= 4, m
    assert .001 < m["peak"] < .9 and m["ending_peak"] < .0001, m


if __name__ == "__main__":
    m = metrics(Path(sys.argv[1]))
    print(json.dumps({k:v for k,v in m.items() if k != "bar_rms_dbfs"}, indent=2), flush=True)
    check(m)
