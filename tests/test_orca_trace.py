"""Exercise the pinned Orca interpreter, including the actual track program."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(os.environ.get('ORCA_APP_DIR') and shutil.which('node'),
                     'run with the pinned Orca app and Node on PATH')
class OrcaTraceTests(unittest.TestCase):
    def compile(self, frames=128):
        with tempfile.TemporaryDirectory(prefix='orca-trace-test-') as folder:
            output = Path(folder) / 'trace.json'
            result = subprocess.run([
                'node', str(ROOT / 'tools/orca-session/compile.mjs'),
                os.environ['ORCA_APP_DIR'],
                str(ROOT / 'tracks/lattice-bloom/lattice-bloom.orca'),
                str(frames), str(output),
            ], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            return json.loads(output.read_text())

    def test_every_frame_has_exactly_one_clock_before_its_notes(self):
        trace = self.compile()
        clocks = [e for e in trace['events'] if e['path'] == '/t']
        self.assertEqual([(e['frame'], e['args']) for e in clocks],
                         [(i, [i, 116]) for i in range(128)])
        for frame in range(128):
            events = [e for e in trace['events'] if e['frame'] == frame]
            self.assertEqual(events[0]['path'], '/t')

    def test_backbeat_and_changing_musical_lanes_survive_execution(self):
        trace = self.compile(256)
        events = trace['events']
        self.assertEqual([e['frame'] for e in events if e['path'] == '/s'],
                         list(range(4, 256, 8)))
        for path in ('/k', '/b', '/h', '/m', '/x', '/c'):
            lane = [e for e in events if e['path'] == path]
            self.assertGreater(len(lane), 3, path)
            self.assertTrue(all(len(e['args']) == (3 if path == '/m' else 2) for e in lane), path)
        for path in ('/b', '/h', '/m', '/x'):
            values = {e['args'][0] for e in events if e['path'] == path}
            self.assertGreater(len(values), 2, path)
        self.assertEqual(trace, self.compile(256))

    def test_native_memory_changes_inner_notes_and_controls_fm(self):
        trace = self.compile(512)
        notes = [e['args'] for e in trace['events'] if e['path'] == '/m']
        self.assertEqual([e[0] for e in notes[:8]], [0,4,6,2,1,0,4,6])
        phrases = [notes[i:i+8] for i in range(0,len(notes),8)]
        self.assertTrue(all(phrase[0][0]==0 and phrase[-1][0]==6 for phrase in phrases))
        self.assertGreater(len({tuple(e[0] for e in phrase) for phrase in phrases}), 3)
        self.assertEqual({e[2] for e in notes}, {0,1,2})
        self.assertEqual({e['args'][0] for e in trace['events'] if e['path']=='/a'}, {0,1,2})

    def test_two_bar_hook_repeats_at_the_same_rhythmic_positions(self):
        trace = self.compile(128)
        self.assertEqual([e['frame'] for e in trace['events'] if e['path'] == '/m'],
                         [base + step for base in range(0,128,32)
                          for step in (0,3,6,8,11,14,16,22)])


if __name__ == '__main__':
    unittest.main()
