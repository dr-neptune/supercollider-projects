"""Bounded Surge listening capture. Run from repository root with the project Python.

Evidence lives under the ignored render directory, away from shared /tmp.
Usage: python open-room-capture.py WORK_DIR [mix|loading|emergency|reload] [SKETCH]
"""
from pathlib import Path
import json, os, shutil, signal, socket, subprocess, sys, tempfile, time

ROOT = Path(__file__).resolve().parents[3]
WORK = Path(sys.argv[1]).resolve()
SKETCH = Path(sys.argv[3]).resolve() if len(sys.argv) > 3 else ROOT / 'tracks/lattice-bloom/sketches/open-room-drums.scd'


def port():
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.bind(('127.0.0.1', 0))
        return sock.getsockname()[1]


def send(target, address):
    data = address.encode() + b'\0'
    data += b'\0' * (-len(data) % 4)
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
        sock.sendto(data + b',\0\0\0', ('127.0.0.1', target))


def terminate(proc):
    if proc.poll() is None:
        os.killpg(proc.pid, signal.SIGTERM)
        try:
            proc.wait(timeout=3)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait(timeout=3)


def run(name):
    directory = WORK / name
    directory.mkdir(parents=True, exist_ok=False)
    for sub in ['vst-tmp', 'data', 'config', 'cache']:
        (directory / sub).mkdir(mode=0o700)
    runtime = Path(tempfile.mkdtemp(prefix='lb37-', dir='/dev/shm'))
    language, server = port(), port()
    env = os.environ.copy()
    settings = dict(
        PIPEWIRE_RUNTIME_DIR=str(runtime),
        PIPEWIRE_REMOTE='pipewire-0',
        PIPEWIRE_PROPS='{ jack.default-as-system = true node.always-process = true }',
        QT_QPA_PLATFORM='offscreen',
        XDG_DATA_HOME=str(directory / 'data'),
        XDG_CONFIG_HOME=str(directory / 'config'),
        XDG_CACHE_HOME=str(directory / 'cache'),
        LB_VST_TMP_DIR=str(directory / 'vst-tmp'),
        LB_SOUNDS=str((ROOT / 'result-lb-surge-chord-sounds').resolve()),
        LB_TRACE=str(ROOT / 'tracks/lattice-bloom/docs/slow-chord-flawed-science-trace.tsv'),
        LB_RAW_PATH=str(directory / 'raw.wav'),
        LB_SERVER_PORT=str(server),
        LB_SURGE_MODE='mix',
    )
    if name == 'reload':
        settings['LB_SURGE_EXIT'] = '0'
    env.update(settings)
    command = [str(ROOT / 'bin/sclang'), '-u', str(language), '-D',
               str(SKETCH)]
    (directory / 'command.json').write_text(json.dumps(dict(
        argv=command, server_port=server, language_port=language,
        environment=settings), indent=2) + '\n')
    procs, result = [], {}
    try:
        with (directory / 'pipewire.log').open('w') as audio_log, \
                (directory / 'language.log').open('w') as log:
            audio = subprocess.Popen(['/run/current-system/sw/bin/pipewire'],
                env=env, stdout=audio_log, stderr=subprocess.STDOUT, start_new_session=True)
            procs.append(audio)
            deadline = time.monotonic() + 8
            while not (runtime / 'pipewire-0').exists():
                if audio.poll() is not None or time.monotonic() > deadline:
                    raise RuntimeError('Private audio did not start')
                time.sleep(.05)
            proc = subprocess.Popen(command, cwd=ROOT, env=env, stdout=log,
                stderr=subprocess.STDOUT, start_new_session=True)
            procs.append(proc)
            deadline, acted, reloaded = time.monotonic() + 100, False, False
            while time.monotonic() < deadline:
                text = (directory / 'language.log').read_text(errors='replace')
                if 'ERROR:' in text or 'FAILURE IN SERVER' in text:
                    raise RuntimeError(text[-5000:])
                if name == 'loading' and not acted and 'LB_SURGE_LOADING' in text:
                    send(language, '/lbSurge/stop')
                    acted = True
                if name in ['emergency', 'reload'] and not acted and 'LB_SURGE_PLAY_START' in text:
                    time.sleep(1.45)
                    send(language, '/lbSurge/' + name)
                    acted = True
                if name == 'reload' and text.count('LB_SURGE_PLAY_START') >= 2 and not reloaded:
                    time.sleep(1.45)
                    send(language, '/lbSurge/emergency')
                    reloaded = True
                if reloaded and text.count('LB_SURGE_CLEANED') >= 2:
                    result = dict(reload=True, cleaned=True)
                    break
                if proc.poll() is not None:
                    result = dict(exit_code=proc.returncode,
                        ready=text.count('LB_SURGE_PRESET_READY'),
                        cleaned='LB_SURGE_CLEANED' in text,
                        events=text.count('LB_SURGE_EVENT'))
                    break
                time.sleep(.05)
            else:
                raise TimeoutError('Capture/check exceeded its deadline')
    except Exception as error:
        result = dict(error=str(error))
    finally:
        send(server, '/quit')
        for proc in reversed(procs):
            terminate(proc)
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
            sock.bind(('127.0.0.1', server))
        shutil.rmtree(runtime)
        result.update(name=name, owned_server_port_released=True, private_audio_runtime_removed=True)
        (directory / 'run-result.json').write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps(result), flush=True)
    if 'error' in result:
        raise SystemExit(1)


if __name__ == '__main__':
    run(sys.argv[2] if len(sys.argv) > 2 else 'mix')
