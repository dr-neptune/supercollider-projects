"""Lifecycle/provenance regressions for the render tool; no audio server needed."""
import ctypes
import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
loader = importlib.machinery.SourceFileLoader('swh_render', str(ROOT / 'bin/render-same-way-home'))
spec = importlib.util.spec_from_loader(loader.name, loader)
render = importlib.util.module_from_spec(spec)
loader.exec_module(render)
REAL_POPEN = subprocess.Popen

TREE = '''import os, signal, subprocess, sys, time
from pathlib import Path
mode, record = sys.argv[1:]
with open(record, 'a') as f:
    f.write(str(os.getpid()) + '\\n'); f.flush()
with open(record + '.groups', 'a') as f:
    f.write(str(os.getpid()) + ' ' + str(os.getpgrp()) + ' ' + str(os.getsid(0)) + '\\n'); f.flush()
child = None
if mode in ('parent', 'child'):
    child = subprocess.Popen([sys.executable, __file__, 'child' if mode == 'parent' else 'grandchild', record])
def stop(signum, frame):
    if child is not None:
        child.wait(timeout=3)
    sys.exit(0)
signal.signal(signal.SIGTERM, stop)
while True: time.sleep(.01)
'''


def exists(pid):
    return Path('/proc', str(pid)).exists()


class ProcessCleanupTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Reap orphan descendants from the failing implementation in this test
        # process, instead of leaving zombies to the container's PID 1.
        cls.libc = ctypes.CDLL(None, use_errno=True)
        if cls.libc.prctl(36, 1, 0, 0, 0) != 0:
            raise OSError(ctypes.get_errno(), 'PR_SET_CHILD_SUBREAPER')

    @classmethod
    def tearDownClass(cls):
        cls.libc.prctl(36, 0, 0, 0, 0)

    def test_forced_timeout_reaps_owned_tree_and_preserves_unrelated_process(self):
        self.check_owned_tree_cleanup(subprocess.TimeoutExpired)

    def test_interruption_reaps_owned_tree_and_preserves_unrelated_process(self):
        self.check_owned_tree_cleanup(KeyboardInterrupt)

    def test_real_emacs_call_process_descendants_are_reaped(self):
        self.check_owned_tree_cleanup(subprocess.TimeoutExpired, use_emacs=True)

    def check_owned_tree_cleanup(self, interruption, use_emacs=False):
        with tempfile.TemporaryDirectory(prefix='swh-process-test-') as directory:
            w = Path(directory)
            script = w / 'tree.py'
            script.write_text(TREE)
            record = w / 'pids'
            elisp = w / 'check.el'
            elisp.write_text(';;; -*- lexical-binding: t; -*-\n(call-process ' + json.dumps(sys.executable) + ' nil t nil ' + json.dumps(str(script)) + ' "parent" ' + json.dumps(str(record)) + ')\n')
            sentinel = REAL_POPEN([sys.executable, '-c', 'import time; time.sleep(60)'], start_new_session=True)
            launched = []
            class FastTimeoutPopen(REAL_POPEN):
                interrupted = False
                def wait(self, timeout=None):
                    if interruption is KeyboardInterrupt and not self.interrupted:
                        self.interrupted = True
                        time.sleep(.5)
                        raise KeyboardInterrupt()
                    return super().wait(timeout=min(timeout, .5) if timeout is not None else None)
            def launch(command, **kwargs):
                if not launched:
                    Path(kwargs['env']['PIPEWIRE_RUNTIME_DIR'], 'pipewire-0').touch()
                    args = [sys.executable, '-c', 'import time; time.sleep(60)']
                    process = REAL_POPEN(args, **kwargs)
                else:
                    command = (['/home/neptune/.nix-profile/bin/emacs', '--quick', '--batch', '--load', str(elisp)] if use_emacs else [sys.executable, str(script), 'parent', str(record)])
                    process = FastTimeoutPopen(command, **kwargs)
                launched.append(process)
                return process
            pids = []
            try:
                with mock.patch.object(render.subprocess, 'Popen', side_effect=launch):
                    with self.assertRaises(interruption):
                        render.run(w, 'lifecycle')
                pids = [int(p) for p in record.read_text().splitlines()]
                self.assertEqual(len(pids), 3, 'fixture must start parent, child and grandchild')
                if use_emacs:
                    groups = [list(map(int, row.split())) for row in Path(str(record)+'.groups').read_text().splitlines()]
                    self.assertNotEqual(groups[0][1], launched[-1].pid, 'real Emacs must exercise the separate child group')
                    self.assertEqual(groups[0][0], groups[0][2], 'Emacs child starts a separate session')
                deadline = time.monotonic() + 3
                while any(exists(p) for p in pids) and time.monotonic() < deadline:
                    for pid in pids:
                        try: os.waitpid(pid, os.WNOHANG)
                        except ChildProcessError: pass
                    time.sleep(.01)
                self.assertEqual([p for p in pids if exists(p)], [], 'owned descendants survived timeout cleanup')
                self.assertIsNone(sentinel.poll(), 'unrelated sentinel must survive')
                self.assertTrue(all(p.poll() is not None for p in launched))
            finally:
                if record.exists(): pids = [int(p) for p in record.read_text().splitlines()]
                # Terminate bottom-up and reap anything adopted during RED runs.
                for pid in reversed(pids):
                    try: os.kill(pid, signal.SIGTERM)
                    except ProcessLookupError: pass
                    time.sleep(.03)
                for process in launched:
                    if process.poll() is None: process.kill()
                    process.wait()
                for pid in pids:
                    try: os.waitpid(pid, 0)
                    except ChildProcessError: pass
                sentinel.terminate(); sentinel.wait()


    def test_cleanup_escalates_for_a_process_ignoring_term(self):
        process = render.owned_popen([sys.executable, '-c',
            'import signal,time; signal.signal(signal.SIGTERM, signal.SIG_IGN); print("ready",flush=True); time.sleep(60)'],
            stdout=subprocess.PIPE, text=True)
        try:
            self.assertEqual(process.stdout.readline().strip(), 'ready')
            render.stop_owned_process(process, grace=.05)
            self.assertEqual(process.returncode, -signal.SIGKILL)
            self.assertFalse(exists(process.pid))
        finally:
            if process.poll() is None: process.kill(); process.wait()
            process.stdout.close()

    def test_cleanup_reaches_descendants_after_leader_exits(self):
        with tempfile.TemporaryDirectory(prefix='swh-exited-leader-') as directory:
            w = Path(directory)
            script = w/'tree.py'; script.write_text(TREE)
            record = w/'pids'
            leader = render.owned_popen([sys.executable, '-c',
                'import subprocess,sys; subprocess.Popen(sys.argv[1:])',
                sys.executable, str(script), 'child', str(record)])
            leader.wait(timeout=3)
            deadline = time.monotonic()+3
            while (not record.exists() or len(record.read_text().splitlines())<2) and time.monotonic()<deadline:
                time.sleep(.01)
            pids = [int(p) for p in record.read_text().splitlines()]
            try:
                self.assertEqual(len(pids), 2)
                render.stop_owned_process(leader, grace=.1)
                for pid in pids:
                    try: os.waitpid(pid, 0)
                    except ChildProcessError: pass
                self.assertTrue(all(not exists(pid) for pid in pids))
            finally:
                for pid in reversed(pids):
                    try: os.kill(pid, signal.SIGKILL)
                    except ProcessLookupError: pass
                    try: os.waitpid(pid, 0)
                    except ChildProcessError: pass


class ProvenanceTests(unittest.TestCase):
    def prepare(self, directory):
        with mock.patch.object(sys, 'argv', ['render-same-way-home', 'prepare', '--work', str(directory)]):
            render.main()

    def test_prepare_refuses_old_evidence_without_modifying_any_bytes(self):
        with tempfile.TemporaryDirectory(prefix='swh-stale-test-') as directory:
            w = Path(directory)
            for name in ['sources.json', 'raw.wav', 'capture.log', 'lifecycle.log']:
                (w / name).write_bytes(('old ' + name).encode())
            before = {p.name: p.read_bytes() for p in w.iterdir()}
            with self.assertRaisesRegex(ValueError, 'empty|initialized'):
                self.prepare(w)
            self.assertEqual({p.name: p.read_bytes() for p in w.iterdir()}, before)

    def test_finish_refuses_missing_capture_binding_before_reading_audio(self):
        with tempfile.TemporaryDirectory(prefix='swh-binding-test-') as directory:
            w = Path(directory)
            self.prepare(w)
            (w / 'capture.log').write_text('old log')
            (w / 'lifecycle.log').write_text('old lifecycle')
            with self.assertRaisesRegex(ValueError, 'capture.*binding|binding.*capture'):
                render.finish(w)


    def test_finish_rejects_changed_gain_input_and_replaced_raw_audio(self):
        with tempfile.TemporaryDirectory(prefix='swh-capture-binding-') as directory:
            w = Path(directory)
            self.prepare(w)
            render.begin_capture(w)
            (w/'raw.wav').write_bytes(b'original captured frames')
            (w/'capture.log').write_text('original capture log')
            render.complete_capture(w)
            self.assertTrue(render.verify_capture_binding(w)['complete'])
            frozen_score = w/'frozen/pieces/same-way-home.scd'
            original = frozen_score.read_bytes()
            # A gain-only edit leaves pitch rows unchanged, yet invalidates audio.
            frozen_score.write_bytes(original.replace(b'masterLevel = 0.82', b'masterLevel = 0.81'))
            self.assertNotEqual(frozen_score.read_bytes(), original)
            with self.assertRaisesRegex(ValueError, 'prepared inputs'):
                render.finish(w)
            frozen_score.write_bytes(original)
            manifest = w/'sources.json'
            original_manifest = manifest.read_bytes()
            manifest.write_bytes(original_manifest + b' ')
            with self.assertRaisesRegex(ValueError, 'prepared inputs'):
                render.finish(w)
            manifest.write_bytes(original_manifest)
            (w/'raw.wav').write_bytes(b'replaced captured frames')
            with self.assertRaisesRegex(ValueError, 'recorded output'):
                render.finish(w)

    def test_capture_refuses_snapshot_that_disagrees_with_source_manifest(self):
        with tempfile.TemporaryDirectory(prefix='swh-snapshot-mismatch-') as directory:
            w=Path(directory)
            self.prepare(w)
            frozen = w/'frozen/pieces/same-way-home.scd'
            frozen.write_bytes(frozen.read_bytes().replace(b'masterLevel = 0.82', b'masterLevel = 0.81'))
            with self.assertRaisesRegex(ValueError, 'prepared inputs'):
                render.begin_capture(w)
            self.assertFalse((w/'capture-binding.json').exists())

    def test_finish_rejects_incomplete_capture_and_second_capture(self):
        with tempfile.TemporaryDirectory(prefix='swh-incomplete-binding-') as directory:
            w=Path(directory)
            self.prepare(w)
            render.begin_capture(w)
            with self.assertRaisesRegex(ValueError, 'incomplete'):
                render.finish(w)
            with self.assertRaisesRegex(ValueError, 'already initialized'):
                render.begin_capture(w)


if __name__ == '__main__':
    unittest.main()
