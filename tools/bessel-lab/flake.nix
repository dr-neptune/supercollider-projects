{
  description = "React drum laboratory with a browser audio engine";
  inputs.nixpkgs.url = "https://codeload.github.com/NixOS/nixpkgs/tar.gz/085af13c1607f4f73ab1e7a51071faf6577a7e87";
  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
      pkgsFor = system: import nixpkgs { inherit system; };
      siteFor = system:
        let pkgs = pkgsFor system;
        in pkgs.buildNpmPackage {
          pname = "bessel-lab";
          version = "0.1.0";
          src = pkgs.lib.cleanSourceWith {
            src = ./.;
            filter = path: type:
              !(builtins.elem (baseNameOf path) [ "node_modules" "dist" "result" ]);
          };
          nodejs = pkgs.nodejs_24;
          npmDepsHash = "sha256-U2UswHIaLBCHmFDJbTXkp/gQtIuZn6nc+SCjyJCY07k=";
          doCheck = true;
          checkPhase = "npm test";
          installPhase = "mkdir -p $out; cp -r dist/. $out/";
        };
    in {
      packages = eachSystem (system: { default = siteFor system; });
      apps = eachSystem (system:
        let
          pkgs = pkgsFor system;
          server = pkgs.writeShellApplication {
            name = "drum-lab";
            text = ''
              exec ${pkgs.python3}/bin/python -m http.server "''${1:-5173}" --bind 127.0.0.1 --directory ${siteFor system}
            '';
          };
        in { default = { type = "app"; program = "${server}/bin/drum-lab"; }; });
      devShells = eachSystem (system:
        let pkgs = pkgsFor system;
        in { default = pkgs.mkShell { packages = [ pkgs.nodejs_24 ]; }; });
    };
}
