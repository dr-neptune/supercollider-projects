"""Wrap pinned Surge patches as VST3 presets and prepare a private Tanzbar kit."""
import hashlib
import json
import math
from pathlib import Path
import struct
import sys
import xml.etree.ElementTree as ET
import zipfile

output, surge, archive = map(Path, sys.argv[1:])
(output / "presets").mkdir(parents=True)
(output / "samples").mkdir()

patches = {
    "digital-lead": "patches_3rdparty/Inigo Kennedy/Leads/Digital Lead.fxp",
    "radon": "patches_factory/Leads/Radon.fxp",
    "flawed-science": "patches_factory/Leads/Flawed Science.fxp",
    "flawed-science-poly": "patches_factory/Leads/Flawed Science.fxp",
    "dark-bass": "patches_3rdparty/Inigo Kennedy/Basses/Dark Bass.fxp",
}
manifest = {"engine": "Surge XT 1.3.4", "presets": {}, "samples": {}}
for name, source in patches.items():
    original = (surge / source).read_bytes()
    assert original[:4] == b"CcnK" and original[8:12] == b"FPCh"
    payload = original[60:]
    assert payload[:4] == b"sub3"
    xml_size = struct.unpack_from("<I", payload, 4)[0]
    doc = ET.fromstring(payload[32:32 + xml_size])
    changes = {}
    # Keep the authored oscillator/filter/modulation configuration and attack.
    # Shorten only amplitude releases to fit this deliberate, gated groove.
    release = 0.10 if name == "dark-bass" else 0.18
    for scene in ("a", "b"):
        key = f"{scene}_env1_release"
        param = doc.find(f"parameters/{key}")
        if param is not None and float(param.get("value")) > math.log2(release):
            changes[key] = {"from": param.get("value"), "to": math.log2(release)}
            param.set("value", str(math.log2(release)))
    if name == "flawed-science-poly":
        # pm_poly = 0 in the pinned Surge XT play_mode enum. The original
        # Flawed Science scene A uses mono single-trigger/fingered portamento.
        # Keep its attacks, oscillators and filters, but permit voiced chords.
        for scene in ("a", "b"):
            for key, value in {
                f"{scene}_polymode": 0,
                f"{scene}_env1_release": math.log2(0.16),
            }.items():
                param = doc.find(f"parameters/{key}")
                changes[key] = {"from": param.get("value"), "to": value}
                param.set("value", str(value))
    doc.find("meta").set("name", "Lattice Bloom - " + name)
    xml = ET.tostring(doc, encoding="utf-8", xml_declaration=True)
    component = payload[:4] + struct.pack("<I", len(xml)) + payload[8:32]
    component += xml + payload[32 + xml_size:]
    header = b"VST3" + struct.pack("<I", 1)
    header += b"ABCDEF019182FAEB566D624153675854"
    header += struct.pack("<Q", 48 + len(component))
    table = b"List" + struct.pack("<I", 1) + b"Comp" + struct.pack("<QQ", 48, len(component))
    prepared = header + component + table
    (output / "presets" / (name + ".vstpreset")).write_bytes(prepared)
    manifest["presets"][name] = {
        "source": source, "author": doc.find("meta").get("author"),
        "source_sha256": hashlib.sha256(original).hexdigest(),
        "prepared_sha256": hashlib.sha256(prepared).hexdigest(), "changes": changes,
    }

selected = ["kick_10", "snare_02", "snare_16", "hihat_02", "hihat_05",
            "rimshot_04", "clap_02", "tom_04"]
with zipfile.ZipFile(archive) as pack:
    for stem in selected:
        filename = "wa_tanzbar_" + stem + ".wav"
        data = pack.read("wa_free_tanzbar_drums/" + filename)
        assert data[:4] == b"RIFF" and data[8:12] == b"WAVE"
        (output / "samples" / filename).write_bytes(data)
        manifest["samples"][filename] = hashlib.sha256(data).hexdigest()
    for filename in ("wa_licensing_agreement.pdf", "wa_contact_info.pdf"):
        (output / filename).write_bytes(pack.read("wa_free_tanzbar_drums/" + filename))
manifest["sample_source"] = {
    "publisher": "Wave Alchemy", "instrument": "MFB Tanzbar",
    "page": "https://www.wavealchemy.co.uk/blog/free-mfb-tanzbar-drum-samples/",
    "archive_url": "https://www.wavealchemy.co.uk/wp-content/uploads/2022/11/wa_free_tanzbar_drums.zip",
    "archive_sha256": hashlib.sha256(archive.read_bytes()).hexdigest(),
    "usage": "Royalty-free for musical compositions. Raw samples are not public repository assets; retain the included license.",
}
(output / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
