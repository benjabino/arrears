#!/bin/bash
# Makes the critic's evidence. usage: GODOT=/path/to/godot tools/look.sh <output folder>   needs xvfb-run, python3 with opencv
set -u
cd "$(dirname "$0")/.."; out="${1:?output folder}"; rm -rf "$out"; mkdir -p "$out"; out="$(cd "$out" && pwd)"; godot="${GODOT:-godot}"; export LP_NUM_THREADS=2
draw() { timeout -s KILL 110 xvfb-run -a -s "-screen 0 1300x700x24" "$godot" --rendering-method gl_compatibility --audio-driver Dummy "$@"; }
cp tools/views.txt "$out/views.txt"
draw --resolution 900x415 -s tools/shots.gd -- "$out/views.txt" "$out/v" > "$out/views.log" 2>&1 &
SHOTDIR="$out" FILM=1 draw --resolution 520x240 --fixed-fps 60 -s tools/bot.gd -- bot sea_wire doors_roof red_climb face_tongue moon_tube names_ramp > "$out/play.log" 2>&1 &
wait
timeout 110 "$godot" --headless --fixed-fps 60 -s tools/bot.gd -- bot > "$out/test.log" 2>&1
python3 - "$out" <<'P'
import cv2,glob,sys,re,numpy as np
o=sys.argv[1]; V=[l.split('|') for l in open(o+'/views.txt').read().split('\n') if l.strip()]
def lab(i,t): cv2.rectangle(i,(0,i.shape[0]-24),(12+10*len(t),i.shape[0]),(0,0,0),-1); cv2.putText(i,t,(6,i.shape[0]-7),0,.55,(255,255,255),1,cv2.LINE_AA); return i
def grid(ims,c):
    h,w=ims[0].shape[:2]
    while len(ims)%c: ims.append(np.zeros((h,w,3),np.uint8))
    return np.vstack([np.hstack(ims[i:i+c]) for i in range(0,len(ims),c)])
g={}
for i,v in enumerate(V):
    im=cv2.imread(f'{o}/v{i:02d}.jpg')
    if im is None: im=np.zeros((415,900,3),np.uint8)
    im=cv2.resize(im,(900,415)); g.setdefault(v[6],[]).append(lab(im,v[7]))
for k,ims in g.items(): cv2.imwrite(f'{o}/{k}.jpg',grid(ims,2),[1,86])
f=sorted(glob.glob(o+'/play_*.jpg')); keep=[]
by={}
for x in f: by.setdefault(re.search(r'play_(.*)_\d+',x).group(1),[]).append(x)
for n,l in by.items():
    for x in [l[int(j)] for j in np.linspace(0,len(l)-1,min(10,len(l)))]: keep.append(lab(cv2.imread(x),n))
if keep: cv2.imwrite(o+'/play.jpg',grid(keep,5),[1,86])
P
{ echo "Map facts"; "$godot" --headless -s tools/facts.gd 2>/dev/null | grep "^  "; echo; echo "Bot test"; grep -E "^  (ok|FAIL|MISS|LOT|race|seized|guard|without|flick|then|keypad|ending|FORE|FORG|script)|BOT" "$out/test.log"; } > "$out/facts.txt"
rm -f "$out"/play_*.jpg "$out"/v[0-9]*.jpg; ls "$out"; tail -1 "$out/facts.txt"
