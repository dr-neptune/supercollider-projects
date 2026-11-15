# Small CC0 subset of VSCO 2 CE. Exact, unmodified stereo recordings.
# Track-local map/measurements and acquisition script live beside the samples.
{ fetchurl, linkFarm }:
let
  revision = "440300901dfe9275fd84e0b7763af1f8443ae62e";
  sample = name: sha256: {
    name = "${name}.wav";
    path = fetchurl {
      url = "https://raw.githubusercontent.com/sgossner/VSCO-2-CE/${revision}/Strings/Harp/${name}.wav";
      inherit sha256;
    };
  };
in linkFarm "lattice-bloom-vsco2ce-harp-${builtins.substring 0 7 revision}" [
  (sample "KSHarp_A4_mf" "3665f3975cad4a33f46784aa4f896f4b4319ba2b7831e892d975bc38c9f09f23")
  (sample "KSHarp_C5_mf" "7c8b862f6fd3f1442ed87537af976d84bda8c05a5b4900e8907d570b5202a517")
  (sample "KSHarp_E5_mf" "95dd9ddb0bd15bee7687906e00f25aafcaa43020cc9501f0e8b6cabf0e9a53ec")
  (sample "KSHarp_G5_mf" "f2004dfc617997fbabc6f849add2af06f4f859361c44a8fca0f993dc7f999540")
  (sample "KSHarp_B5_mf" "f2757b674c6b7301bed52e17a1ae3e3d34d628b3f7edc5773ebb25798d2541f7")
  (sample "KSHarp_D6_mf" "b040b61fb279efa1a9b9c60dcbd8626a37f57ffb30f3b50747a2123ee4db5bd2")
  { name = "LICENSE-CC0.txt"; path = fetchurl {
      url = "https://raw.githubusercontent.com/sgossner/VSCO-2-CE/${revision}/LICENSE";
      sha256 = "36ffd9dc085d529a7e60e1276d73ae5a030b020313e6c5408593a6ae2af39673";
  }; }
]
