{ lib, stdenv, fetchurl, autoPatchelfHook }:

# Upstream publishes this Linux release only for x86-64. Keep it out of ARM
# runtime paths; using the x64 binaries there would silently produce no UGens.
assert lib.assertMsg (stdenv.hostPlatform.system == "x86_64-linux")
  "FluCoMa 1.0.10 is packaged from the official x86_64-linux release; ARM requires a separate source build.";

stdenv.mkDerivation rec {
  pname = "supercollider-flucoma";
  version = "1.0.10";

  src = fetchurl {
    url = "https://github.com/flucoma/flucoma-sc/releases/download/${version}/FluCoMa-SC-Linux-x64.tar.gz";
    hash = "sha256-rZ//x9q5Evmwd3GZauwXdHZwlxSyvPXSUd5xwBhoPb4=";
  };
  sourceRoot = "FluidCorpusManipulation";

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontConfigure = true;
  dontBuild = true;

  postPatch = ''
    # Main.packages omits --include-path roots. Locate bundled example audio
    # beside the class instead, so Nix's immutable extension works in sclang.
    sed -i '/resourcePath = resourcePath ? Main\.packages\.collect/,/}\.flatten\[0\]\.dirname;/c\
        resourcePath = resourcePath ? (this.filenameSymbol.asString.dirname.dirname +/+ "Resources/AudioFiles");' \
      Classes/FluidFilesPath.sc
  '';

  installPhase = ''
    runHook preInstall

    extension="$out/share/SuperCollider/Extensions/FluidCorpusManipulation"
    mkdir -p "$extension" "$out/lib/SuperCollider/plugins"
    cp -R Classes HelpSource Examples Resources QuickStart.md LICENSE.md "$extension/"
    cp Plugins/*.so "$out/lib/SuperCollider/plugins/"
    install -Dm644 LICENSE.md "$out/share/licenses/$pname/LICENSE.md"

    runHook postInstall
  '';

  meta = {
    description = "FluCoMa audio decomposition, analysis, and corpus manipulation for SuperCollider";
    homepage = "https://github.com/flucoma/flucoma-sc";
    changelog = "https://github.com/flucoma/flucoma-sc/releases/tag/${version}";
    license = [ lib.licenses.bsd3 lib.licenses.mpl20 ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };
}
