{ lib, buildNpmPackage, fetchFromGitHub, electron, makeWrapper, makeDesktopItem, copyDesktopItems }:

buildNpmPackage {
  pname = "orca-livecoding";
  version = "unstable-2025-11-16";

  src = fetchFromGitHub {
    owner = "hundredrabbits";
    repo = "Orca";
    rev = "223e45c84db14cb77fb1d31e29a3ad94652080d8";
    hash = "sha256-2jNkyoQBw8kFkEFLPgQsskbIACPCR2BPdFz4Z3nixTs=";
  };
  sourceRoot = "source/desktop";
  patches = [ ./electron-compat.patch ];

  # Use Nix's Electron instead of downloading upstream's Electron 8 and
  # electron-packager. Keep the OSC library and the modern remote bridge pinned.
  postPatch = ''
    cp ${./package.json} package.json
    cp ${./package-lock.json} package-lock.json
    cp ${./project-startup.js} sources/scripts/project-startup.js
    cp ${./project-protocol.js} sources/scripts/project-protocol.js
    substituteInPlace sources/index.html \
      --replace-fail '<title>Orca</title>' \
        '<script src="scripts/project-protocol.js"></script><script src="scripts/project-startup.js"></script><title>Orca</title>' \
      --replace-fail "client.acels.inject('Orca')" \
        "client.acels.inject('Orca'); startOrcaProject(client)"
    substituteInPlace sources/scripts/core/io/udp.js \
      --replace-fail 'this.selectInput()' \
        'this.selectInput(Number(process.env.ORCA_PROJECT_UDP_PORT || 49160))'
    substituteInPlace sources/scripts/core/io/udp.js \
      --replace-fail 'this.listener.bind(port)' \
        "this.listener.bind(port, '127.0.0.1')"
  '';
  npmDepsHash = "sha256-W7z9HwZL0id0ggXVe8tlXCSIi4B2XjPZPeXox2O5KKY=";
  # @electron/remote's peer runtime is supplied by Nix.
  npmFlags = [ "--legacy-peer-deps" ];
  dontNpmBuild = true;

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  desktopItems = [ (makeDesktopItem {
    name = "orca-livecoding";
    desktopName = "Orca";
    comment = "Livecoding environment for MIDI, OSC and UDP sequencers";
    exec = "orca";
    icon = "orca-livecoding";
    categories = [ "AudioVideo" "Music" ];
  }) ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/orca" "$out/bin" "$out/share/applications"
    cp -r main.js package.json sources node_modules "$out/share/orca/"
    cp icon.png "$out/share/orca/"
    install -Dm644 icon.svg "$out/share/icons/hicolor/scalable/apps/orca-livecoding.svg"
    install -Dm644 ../LICENSE.md "$out/share/licenses/orca-livecoding/LICENSE.md"
    makeWrapper ${lib.getExe electron} "$out/bin/orca" \
      --add-flags "$out/share/orca"
    runHook postInstall
  '';

  meta = {
    description = "Hundred Rabbits' graphical livecoding environment for procedural sequencers";
    homepage = "https://github.com/hundredrabbits/Orca";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    mainProgram = "orca";
  };
}
