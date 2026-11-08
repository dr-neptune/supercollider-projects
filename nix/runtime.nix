# Evaluate the studio from its build inputs, before Nix snapshots the flake.
# Music, renders, credentials, and Git history stay in the working checkout.
{ projectRoot }:
let
  root = toString (builtins.toPath projectRoot);
  source = builtins.path {
    path = builtins.toPath root;
    name = "supercollider-runtime-source";
    filter = path: _type:
      let
        relative = builtins.substring
          (builtins.stringLength root + 1) 100000 (toString path);
      in builtins.elem relative [
        "flake.nix"
        "flake.lock"
        "nix"
        "tools"
        "tools/orca-session"
        "tools/orca-session/session.py"
        "tracks"
        "tracks/copper-current"
        "tracks/copper-current/score.scd"
      ] || builtins.match "nix/.*" relative != null;
  };
  project = builtins.getFlake
    (builtins.unsafeDiscardStringContext ("path:" + toString source));
in project.packages.${builtins.currentSystem} // {
  inherit source;
  devShell = project.devShells.${builtins.currentSystem}.default;
}
