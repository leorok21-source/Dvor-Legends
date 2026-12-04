"""Render original offline Russian dialogue into the Android export."""
import concurrent.futures
import json
import pathlib
import subprocess
import sys
import tempfile

root = pathlib.Path(sys.argv[1]) / 'assets/district'
lines = json.loads((root / 'speech.json').read_text())
out = root / 'voices'
out.mkdir(exist_ok=True)
def render(item):
    key, line = item
    fighter = int(key[1:].split('_')[0]) if key.startswith('f') else 0
    pitch = {29:30,30:38,31:23,42:24,43:31,44:32,45:14,46:34}.get(fighter,30+fighter*7%31)
    speed = 148 + fighter*11%33
    voice = 'ru+m'+str(1+fighter%7)
    af = 'highpass=f=68,lowpass=f=6500'
    profiles = {47:(18,132,'ru+m2'),48:(57,196,'ru+m4'),49:(23,151,'ru+m3'),50:(32,147,'ru+m7'),51:(17,139,'ru+m1')}
    if fighter in profiles:pitch,speed,voice=profiles[fighter]
    if fighter==47:af='highpass=f=210,lowpass=f=3600,flanger=delay=2:depth=1'
    if key.startswith('pa'):
        pitch, speed, af = 60, 159, 'highpass=f=540,lowpass=f=2600,aecho=0.8:0.3:90:0.23'
    if key.startswith('call'):
        pitch, speed, af = 36, 166, 'highpass=f=340,lowpass=f=3100'
    if key.startswith('boss'):pitch = 14 if int(key[4:])<4 else 34
    with tempfile.NamedTemporaryFile(suffix='.wav') as raw:
        subprocess.run(['espeak-ng','-v',voice,'-p',str(pitch),'-s',str(speed),'-w',raw.name,line],check=True)
        subprocess.run(['ffmpeg','-nostdin','-loglevel','error','-y','-i',raw.name,'-af',af,'-ac','1','-c:a','libvorbis','-q:a','2',str(out/(key+'.ogg'))],check=True)
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(render,lines.items()))
