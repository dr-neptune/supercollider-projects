{ writeShellApplication, coreutils, curl, python3 }:
writeShellApplication {
  name = "swh-install-ezv";
  runtimeInputs = [ coreutils curl python3 ];
  text = ''
    # Fetch from the author's release. The model permits commercial audio but
    # forbids redistribution, so its weights are never bundled with this flake.
    dependency_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/OpenUtau/Dependencies"
    target="$dependency_dir/ezv_for_diffsinger"
    if [ -f "$target/ezv_for_diffsinger.onnx" ] && [ -f "$target/vocoder.yaml" ]; then
      exit 0
    fi
    if [ -e "$target" ]; then
      echo "Incomplete EZv installation at $target; move it aside before retrying." >&2
      exit 1
    fi
    mkdir -p "$dependency_dir"
    staging=$(mktemp -d "$dependency_dir/.ezv-install.XXXXXX")
    trap 'rm -rf "$staging"' EXIT
    curl --fail --location --silent --show-error --retry 2 \
      'https://github.com/matax2bi/ezv-for-diffsinger/releases/download/v2.0.0/ezv_for_diffsinger_v2.0.zip' \
      --output "$staging/ezv.zip"
    echo '02305b5814e8cc832b20b1c84daa95505b6fa7445c496269227ce5ec49ff9129  '"$staging/ezv.zip" | sha256sum --check --status
    python3 - "$staging" <<'PY'
    from pathlib import Path
    import sys, zipfile
    root = Path(sys.argv[1])
    expected = {"LICENSE.txt", "ezv_for_diffsinger.onnx", "oudep.yaml", "vocoder.yaml"}
    destination = root / "ezv_for_diffsinger"
    destination.mkdir()
    seen = set()
    with zipfile.ZipFile(root / "ezv.zip") as archive:
        for entry in archive.infolist():
            parts = entry.filename.replace("\\", "/").split("/")
            if len(parts) != 2 or parts[0] != "ezv_for_diffsinger" or parts[1] not in expected:
                raise ValueError("Unexpected file in EZv release: " + entry.filename)
            (destination / parts[1]).write_bytes(archive.read(entry))
            seen.add(parts[1])
    if seen != expected:
        raise ValueError("Incomplete EZv release")
    PY
    mv "$staging/ezv_for_diffsinger" "$target"
  '';
}
