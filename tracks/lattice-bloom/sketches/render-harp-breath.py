"""Freeze and render the isolated eight-bar harp wood-to-breath transformation with a matched control."""
from pathlib import Path
import argparse
import concurrent.futures
import hashlib
import json
import os
import re
import shutil
import subprocess
import time

import numpy as np
import soundfile as sf

ROOT = Path(__file__).resolve().parents[3]
TRACK = ROOT / 'tracks/lattice-bloom'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def resolve_ffmpeg(runtime):
    """Realize the encoder from the same frozen, pinned nixpkgs as the server."""
    expression = ('let project = builtins.getFlake ' + json.dumps('path:'+str(runtime))
        + '; pkgs = import project.inputs.nixpkgs { system = builtins.currentSystem; };'
        + ' in pkgs.ffmpeg-headless.bin')
    command = ['nix','--extra-experimental-features','nix-command flakes','build',
        '--impure','--no-link','--print-out-paths','--expr',expression]
    result = subprocess.check_output(command, cwd=ROOT, text=True).strip().splitlines()
    executable = Path(result[-1])/'bin/ffmpeg'
    if not executable.is_file():
        raise FileNotFoundError(executable)
    return executable, command


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--revision', default='v1')
    args = parser.parse_args()
    if not re.fullmatch(r'v[0-9]+', args.revision):
        parser.error('choose a version such as v1')
    render = TRACK / 'renders'
    work = render / ('.lattice-bloom-harp-breath-' + args.revision)
    work.mkdir()  # Failed diagnostics and previous takes are preserved.
    frozen = work / 'source'
    frozen.mkdir()
    paths = [TRACK/'score.scd', TRACK/'bloom.orca',
             TRACK/'docs/bloom-trace.tsv', TRACK/'docs/bowed-pad-growth-trace.tsv',
             TRACK/'docs/bowed-pad-growth-trace.json', TRACK/'docs/harp-build-trace.tsv',
             TRACK/'docs/harp-build-trace.json', TRACK/'docs/harp-breath-plan.md']
    paths += sorted((TRACK/'parts').glob('*.scd'))
    paths += [TRACK/'sketches'/name for name in [
        'warm-corridor-glass-voices.scd', 'warm-corridor-voices.scd',
        'harp-breath-audition.scd', 'harp-build.orca', 'make-harp-build.py',
        'bowed-pad-growth.orca', 'make-bowed-pad-growth.py', 'render-harp-breath.py']]
    paths += [TRACK/'samples'/name for name in [
        'corridor-glass/glass.wav', 'warm-corridor/vowel-uw.wav', 'warm-corridor/vowel-aa.wav',
        'ecology-v1/ironface-c3-body-loop.wav', 'ecology-v1/water-step-soft.wav',
        'corridor-glass/credits.json', 'warm-corridor/credits.json', 'ecology-v1/credits.json']]
    paths += sorted(path for path in (TRACK/'samples/harp-v1').rglob('*') if path.is_file())
    inputs = {}
    for path in paths:
        dest = frozen / path.relative_to(TRACK)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, dest)
        inputs[str(path.relative_to(ROOT))] = sha(dest)
    (work/'inputs.json').write_text(json.dumps(inputs, indent=2)+'\n')
    (work/'revision.txt').write_text(subprocess.check_output(
        ['git','rev-parse','HEAD'], cwd=ROOT, text=True)
        + 'Uncommitted isolated harp audition; canonical song untouched in this pass.\n')
    source_command = ['nix','--extra-experimental-features','nix-command flakes','eval',
        '--impure','--raw','--file','nix/runtime.nix','--argstr','projectRoot',str(ROOT),'source']
    source = subprocess.check_output(source_command, cwd=ROOT, text=True).strip()
    runtime = work/'runtime'
    shutil.copytree(source, runtime)
    runtime.chmod(0o755)
    (runtime/'bin').mkdir()
    shutil.copy2(ROOT/'bin/sclang', runtime/'bin/sclang')
    (work/'runtime-source.txt').write_text(source+'\n')
    reference_path = render/'lattice-bloom-full-gentle-bloom-v1.wav'
    reference_hash = sha(reference_path)
    ffmpeg, ffmpeg_command = resolve_ffmpeg(runtime)
    commands = {'runtime_source': source_command, 'ffmpeg': ffmpeg_command, 'takes': {}}
    raw_active_start = 16800
    active_frames = 1280000  # Eight bars at72BPM/48kHz.
    trim = 640000  # Four common pre-roll bars.

    def take(variant, solo=False):
        name = variant + ('-harp-solo' if solo else '-mix')
        folder = work/name
        folder.mkdir()
        env = {k:v for k,v in os.environ.items() if not k.startswith(('LB_','OW_','BTS_','TTA_','SWH_'))}
        env.update(QT_QPA_PLATFORM='offscreen', LB_HARP_VARIANT=variant,
            LB_HARP_SOLO='1' if solo else '0', LB_HARP_SCORE_OSC=str(folder/'score.osc'))
        for key, directory in [('XDG_CONFIG_HOME','config'),('XDG_DATA_HOME','data'),('XDG_CACHE_HOME','cache')]:
            path = folder/directory
            path.mkdir()
            env[key] = str(path)
        cmd = [
            [str(runtime/'bin/sclang'),'-D',str(frozen/'sketches/harp-breath-audition.scd')],
            ['nix','--extra-experimental-features','nix-command flakes','develop','--impure',
             '--file',str(runtime/'nix/runtime.nix'),'--argstr','projectRoot',str(runtime),
             'devShell','-c','scsynth','-N',str(folder/'score.osc'),'_',str(folder/'raw.wav'),
             '48000','WAV','float','-i','0','-o','8','-D','0','-m','262144','-w','2048']]
        commands['takes'][name] = cmd
        (work/'commands.json').write_text(json.dumps(commands, indent=2)+'\n')
        timings = {}
        for phase, command in zip(['language','render'], cmd):
            log = folder/(phase+'.log')
            before = time.monotonic()
            with log.open('w') as stream:
                subprocess.run(command, cwd=ROOT, env=env, stdout=stream,
                    stderr=subprocess.STDOUT, timeout=45 if phase=='language' else 600, check=True)
            timings[phase] = time.monotonic()-before
            log_text = log.read_text(errors='replace')
            if re.search(r'ERROR:|FAILURE IN SERVER|alloc failed|UGen.*not installed', log_text):
                raise RuntimeError(f'Inspect {log}')
            if phase=='language' and 'LB_HARP_EXPORTED' not in log_text:
                raise RuntimeError(f'Missing export marker: {log}')
        (folder/'timings.json').write_text(json.dumps(timings, indent=2)+'\n')
        audio, rate = sf.read(folder/'raw.wav', dtype='float32', always_2d=True)
        assert rate==48000 and audio.shape[1]==8 and np.isfinite(audio).all()
        assert abs(len(audio)/rate-(.35+12*4*60/72+17.2))<.003
        assert float(np.max(np.abs(audio[-rate//2:])))<1e-5
        print('RENDERED', name, audio.shape, flush=True)
        return name, audio[trim:]

    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        jobs = [pool.submit(take,v,s) for v,s in [('control',False),('candidate',False),('candidate',True)]]
        recordings = dict(job.result() for job in jobs)
    (work/'commands.json').write_text(json.dumps(commands, indent=2)+'\n')
    assert len({len(audio) for audio in recordings.values()})==1
    assert np.max(np.abs(recordings['control-mix'][:,6:8]))>0.001
    # Both controls include harp now. Remove each diagnostic harp contribution
    # from the pre-saturation dry bus to verify identical non-harp backing.
    # Stay before the final master gate, when its envelope is exactly one.
    backing = {name: audio[:1680000,2:4] - audio[:1680000,6:8]*0.78
               for name,audio in recordings.items() if name.endswith('-mix')}
    backing_null = float(np.max(np.abs(backing['control-mix']-backing['candidate-mix'])))
    assert backing_null<2e-6, backing_null
    harp_null = float(np.max(np.abs(recordings['candidate-mix'][:,6:8]
                                  - recordings['candidate-harp-solo'][:,6:8])))
    assert harp_null<1e-7, harp_null
    # Before any harp/pad edits, both in-context versions must reproduce the
    # same four-bar lead-in. This guards accidental changes to the accepted base.
    control_raw,_ = sf.read(work/'control-mix/raw.wav', start=0, frames=trim, dtype='float32')
    candidate_raw,_ = sf.read(work/'candidate-mix/raw.wav', start=0, frames=trim, dtype='float32')
    pre_roll_null = float(np.max(np.abs(control_raw[:,:6]-candidate_raw[:,:6])))
    assert pre_roll_null<1e-7, pre_roll_null
    accepted, rate = sf.read(reference_path, dtype='float32')
    assert rate==48000 and sha(reference_path)==reference_hash
    target_start = round((.35+76*4*60/72)*rate)
    target = accepted[target_start:target_start+active_frames]
    assert len(target)==active_frames
    target_rms = float(np.sqrt(np.mean(target.astype('float64')**2)))
    report = {'date':'2026-11-14', 'issue':'KOL-47', 'question':'Does the harp turning from wood into breath stay warm and distinctive, with a subtle bloom afterimage?',
        'passage':{'bars':[77,84], 'tempo':72, 'common_pre_roll_bars':[73,76], 'crop_frames':trim,
            'comparison':'Matching offline reconstructions with common pre-roll, not exact full-song crops.'},
        'level_reference':{'path':str(reference_path.relative_to(ROOT)), 'sha256':reference_hash,
            'sample_rate':rate, 'start_frame':target_start, 'frames':active_frames, 'active_rms':target_rms},
        'runtime_source':source, 'inputs_sha256':inputs, 'pre_roll_null_peak':pre_roll_null,
        'harp_full_vs_solo_null_peak':harp_null, 'non_harp_dry_backing_null_peak':backing_null, 'takes':{},
        'scope':'Uncommitted offline sketch. Canonical arrangement unchanged. Musical acceptance pending; no live performance claim.'}
    gains = {}
    for variant in ['control','candidate']:
        audio = recordings[variant+'-mix'][:,:2]
        active = audio[raw_active_start:raw_active_start+active_frames]
        rms = float(np.sqrt(np.mean(active.astype('float64')**2)))
        gains[variant] = target_rms/rms
        for label in [variant+'-mix'] + (['candidate-harp-solo'] if variant=='candidate' else []):
            output_audio = recordings[label][:,:2]*gains[variant]
            peak = float(np.max(np.abs(output_audio)))
            ending = float(np.max(np.abs(output_audio[-24000:])))
            assert np.isfinite(output_audio).all() and .0001<peak<.90 and ending<1e-5
            wav = render/f'lattice-bloom-harp-breath-{label}-{args.revision}.wav'
            if wav.exists():
                raise FileExistsError(wav)
            sf.write(wav, output_audio, 48000, subtype='FLOAT')
            mp3 = wav.with_suffix('.mp3')
            subprocess.run([str(ffmpeg),'-v','error','-n','-i',str(wav),'-c:a','libmp3lame','-q:a','1',str(mp3)],
                check=True, timeout=60)
            report['takes'][label] = {'wav':str(wav.relative_to(ROOT)), 'mp3':str(mp3.relative_to(ROOT)),
                'seconds':len(output_audio)/48000, 'channels':2, 'sample_rate':48000, 'format':'FLOAT',
                'finite':True, 'peak':peak, 'peak_dbfs':float(20*np.log10(peak)),
                'ending_half_second_peak':ending, 'mix_gain':gains[variant],
                'mix_gain_db':float(20*np.log10(gains[variant])), 'raw_mix_active_rms':rms,
                'wav_sha256':sha(wav), 'mp3_sha256':sha(mp3)}
    (work/'verification.json').write_text(json.dumps(report, indent=2)+'\n')
    print(json.dumps({'work':str(work),'takes':report['takes'],
        'pre_roll_null_peak':pre_roll_null,'harp_full_vs_solo_null_peak':harp_null}, indent=2), flush=True)


if __name__=='__main__':
    main()
