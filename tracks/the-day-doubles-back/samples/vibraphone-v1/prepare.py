from pathlib import Path
import hashlib
import json
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from scipy.io import wavfile

folder=Path(__file__).resolve().parent
revision='c1ea7bcc3c7309650ab0da9d15c9cd1fbc4a4c7e'
base=f'https://raw.githubusercontent.com/sgossner/VCSL/{revision}/'
notes=[('C3',60,2),('E3',64,2),('G3',67,1),('B3',71,1),('D4',74,1),('F4',77,1)]

def acquire(item):
    name,midi,rr=item
    filename=f'Vibes_soft_{name}_v1_rr{rr}_Main.wav'
    relative='Idiophones/Struck Idiophones/Vibraphone/Soft Mallets/'+filename
    url=base+urllib.parse.quote(relative)
    path=folder/filename
    if not path.exists():
        path.write_bytes(urllib.request.urlopen(url,timeout=40).read())
    rate,raw=wavfile.read(path)
    x=raw.astype(float)/(2**(8*raw.dtype.itemsize-1))
    nominal=440*2**((midi-69)/12)
    cut=x[round(.08*rate):round(.90*rate),0]
    size=2**19
    magnitude=np.abs(np.fft.rfft(cut*np.hanning(len(cut)),size))
    frequencies=np.fft.rfftfreq(size,1/rate)
    band=np.where((frequencies>nominal*.97)&(frequencies<nominal*1.03))[0]
    index=band[np.argmax(magnitude[band])]
    a,b,c=np.log(magnitude[index-1:index+2])
    correction=.5*(a-c)/(a-2*b+c)
    measured=(index+correction)*rate/size
    assert x.ndim==2 and x.shape[1]==2 and np.isfinite(x).all()
    return dict(file=filename,url=url,upstream_path=relative,midi=midi,measured_hz=float(measured),
                rate=rate,frames=len(raw),seconds=len(raw)/rate,peak=float(np.max(np.abs(x))),
                rms=float(np.sqrt(np.mean(x*x))),sha256=hashlib.sha256(path.read_bytes()).hexdigest())

with ThreadPoolExecutor(max_workers=4) as pool:
    results=list(pool.map(acquire,notes))
(folder/'measurements.json').write_text(json.dumps(results,indent=2)+'\n')
(folder/'map.tsv').write_text(''.join(f"{r['file']}\t{r['midi']}\t{r['measured_hz']:.8f}\n" for r in results))
credits={'library':'Versilian Community Sample Library','publisher':'Versilian Studios LLC',
         'homepage':'https://versilian-studios.com/vcsl/','repository':'https://github.com/sgossner/VCSL',
         'revision':revision,'articulation':'Soft Mallets, velocity v1, Main stereo recordings',
         'license':'CC0-1.0','license_file':'upstream-LICENSE','readme':'upstream-README.md',
         'redistribution':'Raw sample redistribution, modification and commercial music use permitted under CC0.',
         'preparation':'Exact upstream PCM16 stereo WAV bytes. No file-level audio processing. map.tsv contains measured-root tuning.',
         'octave_convention':'Upstream D4 is concert D5 (MIDI 74). Map uses measured concert pitch.',
         'integration':'Candidate V12 native PlayBuf comparison, pending audio and listening checks.',
         'files':results}
(folder/'credits.json').write_text(json.dumps(credits,indent=2)+'\n')
for r in results: print(r['file'],round(r['measured_hz'],3),round(r['peak'],3),round(r['rms'],4),round(r['seconds'],2))
