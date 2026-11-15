"""Restore the locally licensed drum kit from the existing pinned package."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess


root = Path(__file__).resolve().parents[3]
destination = Path(__file__).resolve().parents[1] / "samples/tanzbar"
credits = json.loads((destination / "credits.json").read_text())
package = subprocess.check_output(
    [
        "nix", "--extra-experimental-features", "nix-command flakes",
        "build", "--impure", "--file", str(root / "nix/runtime.nix"),
        "--argstr", "projectRoot", str(root), "lattice-bloom-sounds",
        "--no-link", "--print-out-paths",
    ],
    text=True,
).strip()

for name, expected in credits["source_files"].items():
    source = Path(package) / "samples" / name
    actual = hashlib.sha256(source.read_bytes()).hexdigest()
    if actual != expected:
        raise ValueError(f"Pinned drum sample hash differs for {name}")
    target = destination / name
    if target.exists():
        if hashlib.sha256(target.read_bytes()).hexdigest() != expected:
            raise ValueError(f"Local drum sample differs for {name}")
    else:
        shutil.copyfile(source, target)

license_path = destination / "wa_licensing_agreement.pdf"
if not license_path.exists():
    shutil.copyfile(Path(package) / license_path.name, license_path)
print("Verified four Tanzbar samples and restored the local kit.")
