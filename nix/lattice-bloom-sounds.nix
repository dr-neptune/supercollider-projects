{ runCommand, fetchurl, python3, surge-xt }:
let
  tanzbar = fetchurl {
    url = "https://www.wavealchemy.co.uk/wp-content/uploads/2022/11/wa_free_tanzbar_drums.zip";
    sha256 = "3aeaa0826e3f125d7921e5ec25cfa4c10659a805f1ce38c8197e64441060dee5";
  };
in runCommand "lattice-bloom-surge-tanzbar-sounds-1" {
  nativeBuildInputs = [ python3 ];
} ''
  python ${./make-lattice-bloom-sounds.py} "$out" \
    "${surge-xt}/share/surge-xt" "${tanzbar}"
''
