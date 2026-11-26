"""Integration checks for playable tracks and self-contained render snapshots."""
import importlib.machinery
import importlib.util
from pathlib import Path
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
loader = importlib.machinery.SourceFileLoader('layout_render', str(ROOT / 'bin/render-same-way-home'))
spec = importlib.util.spec_from_loader(loader.name, loader)
render = importlib.util.module_from_spec(spec)
loader.exec_module(render)


class ProjectLayoutTests(unittest.TestCase):
    def test_prepared_snapshot_contains_playback_dependencies_in_their_relative_layout(self):
        with tempfile.TemporaryDirectory(prefix='swh-layout-test-') as directory:
            work = Path(directory)
            render.prepare(work)
            for relative in (
                'tracks/same-way-home/score-120-bars.scd',
                'tracks/same-way-home/parts/form.scd',
                'tracks/same-way-home/parts/diffsinger-vocal.scd',
                'tracks/same-way-home/parts/singer-returns.scd',
                'tracks/same-way-home/parts/synthetic-rushes.scd',
                'instruments/round-bass.scd',
                'instruments/electronic-voice-am.scd',
                'instruments/synthetic-drums.scd',
                'tracks/same-way-home/samples/same-way-home-diffsinger.wav',
            ):
                with self.subTest(relative=relative):
                    frozen = work / 'frozen' / relative
                    self.assertTrue(frozen.is_file(), relative)
                    self.assertEqual(frozen.read_bytes(), (ROOT / relative).read_bytes())
            self.assertTrue((work / 'frozen/tracks/same-way-home/capture-score.scd').is_file())


if __name__ == '__main__':
    unittest.main()
