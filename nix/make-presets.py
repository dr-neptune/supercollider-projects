"""Build sfizz and Surge XT presets against the flake's immutable sample paths."""

from pathlib import Path
import math
import struct
import sys
import xml.etree.ElementTree as ET

output, guitar, bass, piano, surge = map(Path, sys.argv[1:])
output.mkdir(parents=True, exist_ok=True)
tuning = output / "12tet.scl"
tuning.write_text("! 12tet.scl\nEqual temperament\n12\n" + "\n".join(f"{n * 100}.0" for n in range(1, 13)) + "\n")


def write_preset(name, plugin_id, component):
    # VST3 preset header, component state, then its chunk-table entry.
    assert len(plugin_id) == 32
    header = b"VST3" + struct.pack("<I", 1) + plugin_id.encode("ascii")
    header += struct.pack("<Q", 48 + len(component))
    table = b"List" + struct.pack("<I", 1)
    table += b"Comp" + struct.pack("<QQ", 48, len(component))
    (output / (name + ".vstpreset")).write_bytes(header + component + table)


def sfizz_preset(name, instrument):
    path = str(instrument).encode("utf-8") + b"\0"
    # sfizz's version-one state includes an explicit equal-temperament tuning.
    component = struct.pack("<QI", 1, len(path)) + path
    component += struct.pack("<fiii", 0.0, 96, 0, 8192)
    scala = str(tuning).encode("utf-8") + b"\0"
    component += struct.pack("<I", len(scala)) + scala
    component += struct.pack("<iff", 60, 440.0, 0.0)
    write_preset(name, "E8FAB71815ED46E38B5983101E12993F", component)


guitar_programs = output / "guitar"
guitar_programs.mkdir()
for source in (guitar / "Programs").glob("*.sfz"):
    text = source.read_text()
    text = text.replace("ampeg_release=0.250", "ampeg_release=2.200")
    text = text.replace("ampeg_decay=1\n", "ampeg_decay=3.8\n")
    text = text.replace("ampeg_sustain=100\n", "ampeg_sustain=78\n")
    text = text.replace("set_cc100=0", "set_cc100=18")
    text = text.replace("set_cc101=127", "set_cc101=92")
    text = text.replace("set_cc106=0", "set_cc106=18")
    (guitar_programs / source.name).write_text(text)

guitar_entry = guitar_programs / "instrument.sfz"
guitar_entry.write_text(
    f'#define $sample_dir {guitar / "Samples"}\n#include "main.sfz"\n'
)
sfizz_preset("guitar", guitar_entry)

bass_entry = output / "bass.sfz"
bass_mapping = (bass / "fashionbass_clean.sfz").read_text()
bass_entry.write_text(
    f"<control> default_path={bass}/\n"
    + bass_mapping.replace("ampeg_release=0.150", "ampeg_release=0.350")
)
sfizz_preset("bass", bass_entry)
sfizz_preset("piano", piano / "Salamander Grand Piano V3.sfz")

# Surge's FXP chunk contains the same 'sub3' payload used by its VST3 state.
patch = (surge / "patches_factory/Pads/MKS-70 Warm Pad.fxp").read_bytes()
assert patch[:4] == b"CcnK" and patch[8:12] == b"FPCh"
payload = patch[60:]
assert payload[:4] == b"sub3"
xml_size = struct.unpack_from("<I", payload, 4)[0]
document = ET.fromstring(payload[32:32 + xml_size])
document.find("meta").set("name", "Same Way Home - Warm Strings")
parameters = document.find("parameters")
for name, value in {
    "a_env1_attack": math.log2(1.1),
    "a_env1_decay": math.log2(4.8),
    "a_env1_sustain": 0.88,
    "a_env1_release": math.log2(6.5),
    "a_osc1_octave": 0,
    "a_osc2_octave": 0,
}.items():
    parameters.find(name).set("value", str(value))
xml = ET.tostring(document, encoding="utf-8", xml_declaration=True)
component = payload[:4] + struct.pack("<I", len(xml)) + payload[8:32]
component += xml + payload[32 + xml_size:]
write_preset("swell", "ABCDEF019182FAEB566D624153675854", component)
