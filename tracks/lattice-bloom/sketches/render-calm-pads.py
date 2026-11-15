"""KOL-46: freeze and render a matched calmer bowed-pad comparison with common pre-roll."""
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
FFMPEG = '/nix/store/vjxi9938pbj85yzlq71hhas4wyvglp6d-ffmpeg-headless-9.0.2-bin/bin/ffmpeg'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--revision',default='v1')
    args=parser.parse_args()
    if not re.fullmatch(r'v[0-9]+',args.revision): parser.error('choose a version such as v1')
    render = TRACK / 'renders'
    work = render / ('.kol46-calm-bowed-pad-'+args.revision)
    work.mkdir()  # Preserve old attempts instead of replacing their evidence.
    frozen = work / 'source'
    frozen.mkdir()
    paths = [TRACK/'score.scd', TRACK/'bloom.orca',
             TRACK/'docs/bloom-trace.tsv', TRACK/'docs/bowed-pad-growth-trace.tsv',
             TRACK/'docs/bowed-pad-growth-trace.json']
    paths += sorted((TRACK/'parts').glob('*.scd'))
    paths += [TRACK/'sketches'/n for n in ['warm-corridor-glass-voices.scd',
              'warm-corridor-voices.scd', 'calm-bowed-pad-voice.scd',
              'calm-bowed-pad-audition.scd', 'bowed-pad-growth.orca', 'make-bowed-pad-growth.py']]
    paths += [TRACK/'samples'/n for n in ['corridor-glass/glass.wav',
              'warm-corridor/vowel-uw.wav', 'warm-corridor/vowel-aa.wav',
              'ecology-v1/ironface-c3-body-loop.wav', 'ecology-v1/water-step-soft.wav',
              'corridor-glass/credits.json', 'warm-corridor/credits.json', 'ecology-v1/credits.json']]
    inputs = {}
    for path in paths:
        dest = frozen/path.relative_to(TRACK)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, dest)
        inputs[str(path.relative_to(ROOT))] = sha(dest)
    inputs[str(Path(__file__).relative_to(ROOT))] = sha(Path(__file__))
    (work/'inputs.json').write_text(json.dumps(inputs, indent=2)+'\n')
    (work/'revision.txt').write_text(subprocess.check_output(['git','rev-parse','HEAD'],
        cwd=ROOT,text=True)+'Uncommitted isolated listening alternative; accepted song unchanged.\n')
    source_command = ['nix','--extra-experimental-features','nix-command flakes','eval',
        '--impure','--raw','--file','nix/runtime.nix','--argstr','projectRoot',str(ROOT),'source']
    source = subprocess.check_output(source_command,cwd=ROOT,text=True).strip()
    runtime = work/'runtime'
    shutil.copytree(source,runtime);runtime.chmod(0o755);(runtime/'bin').mkdir()
    shutil.copy2(ROOT/'bin/sclang',runtime/'bin/sclang')
    (work/'runtime-source.txt').write_text(source+'\n')
    reference_path=render/'lattice-bloom-full-ecology-v2.wav'
    reference_hash=sha(reference_path)
    commands = {'runtime_source':source_command,'takes':{}}

    def take(variant, solo):
        name=variant+('-pad-solo' if solo else '-mix')
        folder=work/name;folder.mkdir()
        env={k:v for k,v in os.environ.items() if not k.startswith(('LB_','OW_','BTS_','TTA_','SWH_'))}
        env.update(QT_QPA_PLATFORM='offscreen',LB_BOWED_VARIANT=variant,
            LB_BOWED_SOLO='1' if solo else '0',LB_BOWED_SCORE_OSC=str(folder/'score.osc'))
        for key, dirname in [('XDG_CONFIG_HOME','config'),('XDG_DATA_HOME','data'),('XDG_CACHE_HOME','cache')]:
            path=folder/dirname;path.mkdir();env[key]=str(path)
        commands_here=[ [str(runtime/'bin/sclang'),'-D',str(frozen/'sketches/calm-bowed-pad-audition.scd')],
            ['nix','--extra-experimental-features','nix-command flakes','develop','--impure',
             '--file',str(runtime/'nix/runtime.nix'),'--argstr','projectRoot',str(runtime),
             'devShell','-c','scsynth','-N',str(folder/'score.osc'),'_',str(folder/'raw.wav'),
             '48000','WAV','float','-i','0','-o','6','-D','0','-m','262144','-w','2048'] ]
        timings={}
        for phase,cmd in zip(['language','render'],commands_here):
            log=folder/(phase+'.log');before=time.monotonic()
            with log.open('w') as stream:
                subprocess.run(cmd,cwd=ROOT,env=env,stdout=stream,stderr=subprocess.STDOUT,
                    timeout=45 if phase=='language' else 240,check=True)
            timings[phase]=time.monotonic()-before
            text=log.read_text(errors='replace')
            if re.search(r'ERROR:|FAILURE IN SERVER|alloc failed|UGen.*not installed',text):
                raise RuntimeError(f'Inspect {log}')
            if phase=='language' and 'LB_BOWED_EXPORTED' not in text:
                raise RuntimeError(f'Missing export marker: {log}')
        audio,rate=sf.read(folder/'raw.wav',dtype='float32',always_2d=True)
        assert rate==48000 and audio.shape[1]==6 and np.isfinite(audio).all()
        assert abs(len(audio)/rate-57.55)<.003
        assert float(np.max(np.abs(audio[-rate//2:])))<1e-5
        commands['takes'][name]=commands_here
        (folder/'timings.json').write_text(json.dumps(timings,indent=2)+'\n')
        print('RENDERED',name,audio.shape,flush=True)
        return name,audio

    # Each server has its own score, output, buffers and process. No audio daemon.
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        jobs=[pool.submit(take,v,s) for v,s in [('control',True),('candidate',True),
                                             ('control',False),('candidate',False)]]
        recordings=dict(job.result() for job in jobs)
    trim=640000  # Four bars at72BPM, exactly on a64-sample render block.
    cropped={k:v[trim:] for k,v in recordings.items()}
    assert len({len(v) for v in cropped.values()})==1
    # The dry diagnostic is before master saturation. Subtract pad solos to
    # check that lead, floor, bowed replies and water remain the exact control.
    backing_a=cropped['control-mix'][:,2:4]-cropped['control-pad-solo'][:,2:4]
    backing_b=cropped['candidate-mix'][:,2:4]-cropped['candidate-pad-solo'][:,2:4]
    backing_peak=float(np.max(np.abs(backing_a-backing_b)))
    assert backing_peak<2e-6,backing_peak
    accepted,rate=sf.read(reference_path,dtype='float32')
    assert sha(reference_path)==reference_hash
    target_start=round((.35+80*4*60/72)*rate)
    active_frames=1280000  # Eight bars, excluding effect tail.
    target=accepted[target_start:target_start+active_frames]
    target_rms=float(np.sqrt(np.mean(target.astype('float64')**2)))
    active_start=16800
    report={'issue':'KOL-46','passage':{'bars':[81,88],'tempo':72,'common_pre_roll_bars':[77,80],
        'crop_frames':trim,'comparison':'Both are matching offline reconstructions, not exact crops of the prior full performance.'},
        'level_reference':{'path':str(reference_path.relative_to(ROOT)),'sha256':reference_hash,
            'sample_rate':rate,'start_frame':target_start,'frames':active_frames,'active_rms':target_rms},
        'runtime_source':source,'matched_active_rms':target_rms,'non_pad_dry_backing_null_peak':backing_peak,
        'inputs_sha256':inputs,'takes':{},'source_state':'Uncommitted audition; accepted cf02194 score and engines unchanged.'}
    for variant in ['control','candidate']:
        mix=cropped[variant+'-mix'][:,:2]
        raw_rms=float(np.sqrt(np.mean(mix[active_start:active_start+active_frames].astype('float64')**2)))
        gain=target_rms/raw_rms
        for suffix in ['mix','pad-solo']:
            audio=cropped[variant+'-'+suffix][:,:2]*gain
            peak=float(np.max(np.abs(audio)));ending=float(np.max(np.abs(audio[-24000:])))
            assert np.isfinite(audio).all() and .0001<peak<.90 and ending<1e-5
            output=render/f'lattice-bloom-calm-pads-{variant}-{suffix}-{args.revision}.wav'
            if output.exists(): raise FileExistsError(output)
            sf.write(output,audio,48000,subtype='FLOAT')
            mp3=output.with_suffix('.mp3')
            cmd=[FFMPEG,'-v','error','-n','-i',str(output),'-c:a','libmp3lame','-q:a','1',str(mp3)]
            subprocess.run(cmd,check=True,timeout=60)
            report['takes'][variant+'-'+suffix]={'wav':str(output.relative_to(ROOT)),
                'mp3':str(mp3.relative_to(ROOT)),'seconds':len(audio)/48000,'channels':2,
                'sample_rate':48000,'format':'FLOAT','finite':True,'peak':peak,
                'peak_dbfs':float(20*np.log10(peak)),'ending_half_second_peak':ending,
                'whole_mix_gain':gain,'whole_mix_gain_db':float(20*np.log10(gain)),
                'raw_mix_active_rms':raw_rms,'wav_sha256':sha(output),'mp3_sha256':sha(mp3)}
    (work/'commands.json').write_text(json.dumps(commands,indent=2)+'\n')
    (work/'verification.json').write_text(json.dumps(report,indent=2)+'\n')
    print(json.dumps(report,indent=2),flush=True)


if __name__=='__main__':
    main()
