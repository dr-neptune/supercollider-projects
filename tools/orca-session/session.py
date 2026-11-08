"""Run a dedicated Orca/SC performance, leaving existing sessions alone."""
import argparse
import os
from pathlib import Path
import signal
import socket
import subprocess
import tempfile
import time


def udp_port():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.bind(('127.0.0.1', 0))
        return sock.getsockname()[1]


def osc_stop(port, address='/lb/stop'):
    data = address.encode() + b'\0'
    data += b'\0' * (-len(data) % 4)
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.sendto(data + b',\0\0\0', ('127.0.0.1', port))


def terminate(process):
    if process.poll() is None:
        os.killpg(process.pid, signal.SIGTERM)
        try:
            process.wait(timeout=3)
        except subprocess.TimeoutExpired:
            os.killpg(process.pid, signal.SIGKILL)
            process.wait(timeout=3)


def main():
    parser = argparse.ArgumentParser(description='Play Lattice Bloom through Orca and SuperCollider')
    parser.add_argument('--project-root', type=Path, required=True)
    parser.add_argument('--bpm', type=float, default=116)
    parser.add_argument('--start-bar', type=int, default=1)
    parser.add_argument('--bars', type=int, default=64)
    parser.add_argument('--once', action='store_true', help='finish after the selected passage')
    parser.add_argument('--private-audio', action='store_true', help='isolated audio runtime for checks')
    parser.add_argument('--record', type=Path, help='record this live performance to a WAV file')
    parser.add_argument('--work-dir', type=Path, help='retain logs in this new directory')
    args = parser.parse_args()
    if not 60 <= args.bpm <= 300 or not 1 <= args.start_bar <= 64 or args.bars < 1:
        parser.error('tempo must be 60–300, starting bar 1–64, and bar count positive')
    root = args.project_root.resolve()
    work = args.work_dir or Path(tempfile.mkdtemp(prefix='lattice-bloom-session-'))
    work.mkdir(parents=True, exist_ok=True)
    ports = set()
    while len(ports) < 3:
        ports.add(udp_port())
    language_port, server_port, orca_port = ports
    env = os.environ.copy()
    env.update(LB_OSC_PORT=str(language_port), LB_SERVER_PORT=str(server_port),
               LB_ORCA_PORT=str(orca_port), LB_BPM=str(args.bpm),
               LB_START_BAR=str(args.start_bar), LB_BAR_COUNT=str(args.bars),
               LB_AUDIT_PATH=str(work / 'clock.tsv'),
               LB_LOOP='0' if args.once else '1', QT_QPA_PLATFORM='offscreen',
               PIPEWIRE_PROPS='{ jack.default-as-system = true }')
    if args.record:
        args.record.parent.mkdir(parents=True, exist_ok=True)
        env['LB_RECORD_PATH'] = str(args.record.resolve())
    processes = []
    logs = []
    ready = False
    try:
        if args.private_audio:
            runtime = work / 'pipewire'
            runtime.mkdir(mode=0o700)
            env.update(PIPEWIRE_RUNTIME_DIR=str(runtime), PIPEWIRE_REMOTE='pipewire-0')
            # A private graph has no hardware sink to pull the JACK client.
            env['PIPEWIRE_PROPS'] = '{ jack.default-as-system = true node.always-process = true }'
            log = (work / 'pipewire.log').open('wb'); logs.append(log)
            process = subprocess.Popen([os.environ['LB_PIPEWIRE_BIN']], env=env,
                                       stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
            processes.append(process)
            for _ in range(100):
                if (runtime / 'pipewire-0').exists():
                    break
                if process.poll() is not None:
                    raise RuntimeError('The private audio service exited; see ' + str(work))
                time.sleep(.05)
            else:
                raise RuntimeError('The private audio service did not become ready')
        language_log = work / 'supercollider.log'
        log = language_log.open('wb'); logs.append(log)
        interpreter = subprocess.Popen([
            os.environ['LB_PW_JACK_BIN'], os.environ['LB_SCLANG_BIN'],
            '-u', str(language_port), '-D', str(root / 'tracks/lattice-bloom/score.scd')
        ], env=env, cwd=root, stdin=subprocess.DEVNULL,
            stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
        processes.append(interpreter)
        print('Starting SuperCollider. Session logs: ' + str(work), flush=True)
        for _ in range(600):
            text = language_log.read_text(errors='replace')
            if 'LB_READY' in text:
                ready = True
                break
            if interpreter.poll() is not None or 'ERROR:' in text:
                raise RuntimeError('SuperCollider could not start; see ' + str(language_log))
            time.sleep(.1)
        if not ready:
            raise RuntimeError('SuperCollider did not become ready; see ' + str(language_log))
        env.update(ORCA_PROJECT_FILE=str(root / 'tracks/lattice-bloom/lattice-bloom.orca'),
                   ORCA_PROJECT_BPM=str(args.bpm), ORCA_PROJECT_OSC_PORT=str(language_port),
                   ORCA_PROJECT_UDP_PORT=str(orca_port),
                   ORCA_PROJECT_FRAME=str((args.start_bar - 1) * 16))
        log = (work / 'orca.log').open('wb'); logs.append(log)
        orca = subprocess.Popen([os.environ['LB_ORCA_BIN'], '--user-data-dir=' + str(work / 'profile')],
                                env=env, cwd=root, stdin=subprocess.DEVNULL,
                                stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
        processes.append(orca)
        print('Lattice Bloom is playing. Space pauses Orca; close its window or press Ctrl+C to stop.', flush=True)
        while orca.poll() is None:
            if interpreter.poll() is not None:
                raise RuntimeError('SuperCollider exited; see ' + str(language_log))
            text = language_log.read_text(errors='replace')
            if 'ERROR:' in text or 'FAILURE IN SERVER' in text:
                raise RuntimeError('SuperCollider reported an error; see ' + str(language_log))
            if 'LB_STOPPED' in text:
                break
            time.sleep(.1)
    except KeyboardInterrupt:
        pass
    finally:
        if ready:
            osc_stop(language_port)
            deadline = time.monotonic() + 7.5
            while time.monotonic() < deadline:
                if 'LB_STOPPED' in language_log.read_text(errors='replace'):
                    break
                time.sleep(.05)
        # The owned server may have booted even if loading failed before READY.
        osc_stop(server_port, '/quit')
        for process in reversed(processes):
            terminate(process)
        for log in logs:
            log.close()


if __name__ == '__main__':
    main()
