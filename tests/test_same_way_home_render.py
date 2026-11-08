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
import contextlib
import hashlib
import threading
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
            frozen_score = w/'frozen/tracks/same-way-home/score.scd'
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
            frozen = w/'frozen/tracks/same-way-home/score.scd'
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


class PublicationTests(unittest.TestCase):
    """Replay the recorded schedule with a controlled codec boundary, not music."""
    @classmethod
    def setUpClass(cls):
        import numpy as np
        from scipy.io import wavfile
        cls.np, cls.wavfile = np, wavfile
        cls.frames = round((120*4*60/116+9.1)*48000)
        cls.audio = np.zeros((cls.frames, 3), dtype=np.float32)
        cls.audio[:-24000, :2] = .01
        cls.audio[:480, :2] = .1
        cls.audio[960, 2] = 1

    def fixture(self, w, destination, late_failure=False, evidence=None):
        if evidence is None:
            evidence = json.loads((ROOT/'tracks/same-way-home/samples/same-way-home-120-bars.json').read_text())
        migrations = json.loads((ROOT/'docs/path-migrations.json').read_text())
        for asset in render.publication_assets(evidence):
            asset['path'] = migrations.get(asset['path'], asset['path'])
        trace = (ROOT/evidence['audit']['event_trace']['path']).read_text().replace('\t', '|')
        lines = trace.splitlines()
        start = float(next(line.split('|')[1] for line in lines if line.startswith('AUDIT_START|')))
        if late_failure:
            # Keep helper/actual note agreement and scale validity, but remove
            # the final E so the real late validation rejects the staged take.
            lines = [line.replace('AUDIT_NOTE|lamp|76|1.4|', 'AUDIT_NOTE|lamp|74|1.4|') for line in lines]
        expected=[]
        for line in lines:
            row=line.split('|')
            if row[0]=='AUDIT_NOTE':
                step=round((float(row[-1])-start)/(60/116/4)*4)/4
                expected.append(f'EXPECTED|{row[1]}|{step}|{row[2]}|{row[3]}')
        (w/'expected.log').write_text('\n'.join(expected)+'\n')
        log = '\n'.join(line for line in evidence['capture_log_without_event_rows'] if not line.startswith('RUNTIME|'))
        (w/'capture.log').write_text(log+'\n'+'\n'.join(lines)+'\n')
        (w/'lifecycle.log').write_text('\n'.join(evidence['lifecycle_log']))
        for name in ['raw.wav','capture.scd','lifecycle.scd','check.el','instrumentation.diff']:
            (w/name).write_bytes(b'controlled test fixture')
        (w/'frozen/tracks/same-way-home').mkdir(parents=True)
        (w/'frozen/tracks/same-way-home/capture-score.scd').write_text('// controlled test fixture')
        (w/'capture-binding.json').write_text('{}')
        (w/'capture-command.json').write_text('{}')
        (w/'lifecycle-command.json').write_text('{}')
        (w/'sources.json').write_text('{}')
        (w/'nix-closure.json').write_text('{}')
        (w/'revision.txt').write_text('publication-test')
        names = [evidence['capture']['path'],evidence['mp3']['path']]
        names += [item['path'] for item in evidence['excerpts']]
        names += ['tracks/same-way-home/samples/same-way-home-120-bars.json', 'tracks/same-way-home/samples/same-way-home-120-bars-events.tsv', 'tracks/same-way-home/samples/same-way-home-120-bars-runtime.json']
        before={}
        for name in names:
            p=destination/name; p.parent.mkdir(parents=True,exist_ok=True)
            before[name]=('previous verified '+name).encode(); p.write_bytes(before[name])
        return before

    def test_fixture_accepts_current_publication_paths_as_well_as_historical_paths(self):
        evidence = json.loads((ROOT/render.PUBLICATION_METADATA).read_text())
        migrations = json.loads((ROOT/'docs/path-migrations.json').read_text())
        for asset in render.publication_assets(evidence):
            asset['path'] = migrations.get(asset['path'], asset['path'])
        with tempfile.TemporaryDirectory(prefix='swh-current-path-fixture-') as directory:
            work = Path(directory)/'work'; work.mkdir()
            destination = Path(directory)/'published'
            self.fixture(work, destination, evidence=evidence)
            self.assertTrue((work/'capture.log').is_file())

    @contextlib.contextmanager
    def codecs(self, destination, encoder_failure=False):
        def read(path):
            path=Path(path)
            if path.name=='raw.wav': return 48000,self.audio
            if path.name=='mp3-decoded.wav': return 48000,self.audio[:,:2]
            return 48000,self.np.zeros((48000,2), dtype=self.np.float32)
        def write(path, rate, samples):
            Path(path).write_bytes(('staged '+Path(path).name).encode())
        def command(argv, **kwargs):
            if encoder_failure: raise subprocess.CalledProcessError(1, argv)
            Path(argv[-1]).write_bytes(('codec '+Path(argv[-1]).name).encode())
            return subprocess.CompletedProcess(argv,0)
        with contextlib.ExitStack() as stack:
            stack.enter_context(mock.patch.object(render,'ROOT',destination))
            stack.enter_context(mock.patch.object(render,'verify_capture_binding',return_value={'capture_harness_sha256':'fixture'}))
            stack.enter_context(mock.patch.object(render,'expected_schedule',return_value=None))
            stack.enter_context(mock.patch.object(self.wavfile,'read',side_effect=read))
            stack.enter_context(mock.patch.object(self.wavfile,'write',side_effect=write))
            stack.enter_context(mock.patch.object(render.subprocess,'run',side_effect=command))
            stack.enter_context(contextlib.redirect_stdout(__import__('io').StringIO()))
            yield

    def assert_published_unchanged(self, destination, before):
        self.assertEqual({str(p.relative_to(destination)):p.read_bytes() for p in destination.rglob('*') if p.is_file()},before)

    def test_encoder_failure_preserves_every_prior_published_byte(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory); w=root/'work'; w.mkdir(); dest=root/'published'
            before=self.fixture(w,dest)
            with self.codecs(dest,encoder_failure=True):
                with self.assertRaises(subprocess.CalledProcessError): render.finish(w)
            self.assert_published_unchanged(dest,before)
            self.assertFalse(list(w.glob('finish-stage-*')))

    def test_late_final_e_failure_preserves_every_prior_published_byte(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory); w=root/'work'; w.mkdir(); dest=root/'published'
            before=self.fixture(w,dest,late_failure=True)
            with self.codecs(dest):
                with self.assertRaises(AssertionError): render.finish(w)
            self.assert_published_unchanged(dest,before)
            self.assertFalse(list(w.glob('finish-stage-*')))

    def test_success_publishes_complete_matching_audio_and_evidence(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory); w=root/'work'; w.mkdir(); dest=root/'published'
            before=self.fixture(w,dest)
            with self.codecs(dest): render.finish(w)
            self.assertTrue(all((dest/name).read_bytes()!=old for name,old in before.items()))
            metadata=json.loads((dest/'tracks/same-way-home/samples/same-way-home-120-bars.json').read_text())
            assets=[metadata['capture'],metadata['mp3'],*metadata['excerpts'],metadata['audit']['event_trace'],metadata['nix_runtime_closure']]
            for item in assets:
                self.assertEqual(hashlib.sha256((dest/item['path']).read_bytes()).hexdigest(),item['sha256'])
            self.assertEqual(set(before),{str(p.relative_to(dest)) for p in dest.rglob('*') if p.is_file()})
            self.assertFalse(list(w.glob('finish-stage-*')))


    def stage_bundle(self, stage, tag):
        names = ['renders/full.wav', 'renders/full.mp3', 'renders/one.wav',
                 'renders/two.wav', 'renders/three.wav', 'samples/events.tsv', 'samples/runtime.json']
        assets=[]
        for name in names:
            p=stage/name; p.parent.mkdir(parents=True,exist_ok=True)
            p.write_bytes((tag+':'+name).encode())
            assets.append({'path':name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
        metadata={'capture':assets[0], 'mp3':assets[1], 'excerpts':assets[2:5],
                  'audit':{'event_trace':assets[5]}, 'nix_runtime_closure':assets[6]}
        (stage/render.PUBLICATION_METADATA).parent.mkdir(parents=True, exist_ok=True)
        (stage/render.PUBLICATION_METADATA).write_text(json.dumps(metadata))
        return metadata

    def test_publication_error_rolls_back_complete_prior_set(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory); old=root/'old'; new=root/'new'; dest=root/'published'
            self.stage_bundle(old,'old'); self.stage_bundle(new,'new')
            render.publish_outputs(old,dest)
            before={str(p.relative_to(dest)):p.read_bytes() for p in dest.rglob('*') if p.is_file()}
            real_replace=os.replace
            count=0
            def fail_third(source,target):
                nonlocal count
                count+=1
                if count==3: raise OSError('injected publication failure')
                return real_replace(source,target)
            with mock.patch.object(render.os,'replace',side_effect=fail_third):
                with self.assertRaisesRegex(OSError,'injected'): render.publish_outputs(new,dest)
            self.assert_published_unchanged(dest,before)

    def test_concurrent_publishers_serialize_and_leave_matching_complete_set(self):
        with tempfile.TemporaryDirectory() as directory:
            root=Path(directory); first=root/'first'; second=root/'second'; dest=root/'published'
            self.stage_bundle(first,'first'); expected=self.stage_bundle(second,'second')
            entered=threading.Event(); release=threading.Event(); second_write=threading.Event()
            order=[]; errors=[]; real_replace=os.replace
            def observed_replace(source,target):
                name=threading.current_thread().name
                if name=='first' and not entered.is_set():
                    entered.set()
                    if not release.wait(3): raise RuntimeError('publication test timed out')
                if name=='second': second_write.set()
                order.append(name)
                return real_replace(source,target)
            def publish(stage):
                try: render.publish_outputs(stage,dest)
                except BaseException as error: errors.append(error)
            a=threading.Thread(target=publish,args=(first,),name='first')
            b=threading.Thread(target=publish,args=(second,),name='second')
            with mock.patch.object(render.os,'replace',side_effect=observed_replace):
                try:
                    a.start(); self.assertTrue(entered.wait(3)); b.start()
                    self.assertFalse(second_write.wait(.1),'second writer entered the locked publication')
                finally:
                    release.set(); a.join(5)
                    if b.ident is not None: b.join(5)
            self.assertFalse(a.is_alive() or b.is_alive())
            self.assertEqual(errors,[])
            self.assertEqual(order,['first']*8+['second']*8)
            self.assertEqual(json.loads((dest/render.PUBLICATION_METADATA).read_text()),expected)
            for item in render.publication_assets(expected):
                self.assertEqual(hashlib.sha256((dest/item['path']).read_bytes()).hexdigest(),item['sha256'])


if __name__ == '__main__':
    unittest.main()
