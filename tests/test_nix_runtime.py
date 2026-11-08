"""Run the music launchers without copying working audio into Nix."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
LAUNCHERS = ("sclang", "orca", "orca-track")


@unittest.skipUnless(shutil.which("nix"), "requires the Nix CLI")
class NixRuntimeTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory(prefix="nix-runtime-test-")
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name) / "project"
        self.root.mkdir()
        for name in LAUNCHERS:
            destination = self.root / "bin" / name
            destination.parent.mkdir(exist_ok=True)
            shutil.copy2(ROOT / "bin" / name, destination)
        runtime = ROOT / "nix/runtime.nix"
        self.write("nix/untracked.nix", "{ answer = 1; }\n")
        if runtime.exists():
            shutil.copy2(runtime, self.root / "nix/runtime.nix")
        bash = os.path.realpath(shutil.which("bash"))
        tools = Path(os.path.realpath(shutil.which("mkdir"))).parent.parent
        readlink = tools / "bin/readlink"
        bash_root = Path(bash).parent.parent
        if not all(str(p).startswith("/nix/store/") for p in (bash_root, tools)):
            self.skipTest("sandbox fixtures require Nix-provided Bash and coreutils")
        for name in ("sclang", "orca", "orca-session"):
            self.write(f"nix/probe-{name}", f'#!{bash}\nprintf "%s\\n" "$({readlink} -f -- "$0")" "$@"\n')
            (self.root / f"nix/probe-{name}").chmod(0o755)
        flake = '''{
          outputs = { self }: let
            bash = builtins.storePath "BASH_ROOT";
            tools = builtins.storePath "TOOLS_ROOT";
            app = name: { type = "app"; program = "${self}/nix/probe-${name}"; };
            probe = builtins.derivation {
              name = "nix-runtime-test-app";
              system = builtins.currentSystem;
              builder = "${bash}/bin/bash";
              args = [ "-c" ''
                ${tools}/bin/mkdir -p "$out/bin"
                for name in sclang orca orca-session; do
                  ${tools}/bin/ln -s ${self}/nix/probe-$name "$out/bin/$name"
                done
              '' ];
            };
            package = name: probe // { meta.mainProgram = name; };
            programs = {
              sclang = package "sclang";
              orca = package "orca";
              orca-session = package "orca-session";
            };
            apps = { sclang = app "sclang"; orca = app "orca"; orca-session = app "orca-session"; };
          in {
            packages = { x86_64-linux = programs; aarch64-linux = programs; };
            apps = { x86_64-linux = apps; aarch64-linux = apps; };
          };
        }\n'''
        self.write("flake.nix", flake.replace("BASH_ROOT", str(bash_root))
                   .replace("TOOLS_ROOT", str(tools)))
        self.write("flake.lock", '{"nodes":{"root":{}},"root":"root","version":7}\n')
        self.write("tools/orca-session/session.py", "# required runner\n")
        self.write("tracks/copper-current/score.scd", "// required build score\n")
        self.working_files = (
            "tracks/example/renders/preview.wav",
            "tracks/example/samples/local.wav",
            ".git/objects/local", ".venv/cache", ".env.local",
            "tools/orca-session/__pycache__/session.pyc",
            "tools/bessel-lab/node_modules/cache",
        )
        for name in self.working_files:
            self.write(name, "working data\n")

    def write(self, name, content):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)

    def launch(self, name):
        args = ["--test-argument", "a value with spaces", "literal$argument"]
        result = subprocess.run(
            [str(self.root / "bin" / name), *args],
            cwd="/", capture_output=True, text=True, timeout=40,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        lines = result.stdout.splitlines()
        program = "orca-session" if name == "orca-track" else name
        self.assertEqual(Path(lines[0]).name, "probe-" + program)
        expected = ["--project-root", str(self.root), *args] if name == "orca-track" else args
        self.assertEqual(lines[1:], expected)
        return Path(lines[0]).parent.parent

    def test_launchers_only_copy_build_inputs(self):
        for launcher in LAUNCHERS:
            with self.subTest(launcher=launcher):
                source = self.launch(launcher)
                for name in self.working_files:
                    self.assertFalse((source / name).exists(), f"{launcher} copied {name}")
                for name in ("nix/untracked.nix", "tools/orca-session/session.py",
                             "tracks/copper-current/score.scd"):
                    self.assertTrue((source / name).is_file(), f"{launcher} omitted {name}")

    def test_new_audio_reuses_source_but_changed_recipes_refresh_it(self):
        for launcher in LAUNCHERS:
            with self.subTest(launcher=launcher):
                before = self.launch(launcher)
                self.write("tracks/example/renders/preview.wav", launcher + " new audio\n")
                self.write(".git/objects/local", launcher + " new history\n")
                self.assertEqual(self.launch(launcher), before,
                                 f"{launcher} snapshots changed audio or Git history")
                self.write("nix/untracked.nix", f'{{ answer = "{launcher}"; }}\n')
                self.assertNotEqual(self.launch(launcher), before,
                                    f"{launcher} ignored a changed build recipe")

    def test_checkout_path_can_contain_spaces(self):
        relocated = self.root.parent / "studio with spaces"
        self.root.rename(relocated)
        self.root = relocated
        for launcher in LAUNCHERS:
            with self.subTest(launcher=launcher):
                self.assertTrue(self.launch(launcher).is_dir())

    def test_orca_runner_changes_refresh_the_source(self):
        before = self.launch("orca-track")
        self.write("tools/orca-session/session.py", "# updated required runner\n")
        after = self.launch("orca-track")
        self.assertNotEqual(after, before)
        self.assertEqual((after / "tools/orca-session/session.py").read_text(),
                         "# updated required runner\n")


if __name__ == "__main__":
    unittest.main()
