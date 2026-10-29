
import sys
from PIL import Image, ImageChops
import numpy as np

shot = Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("RGB")
ref  = Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("RGB")
print("shot size", shot.size, "ref size", ref.size)
if shot.size != (800,390):
    shot = shot.crop((0,0,min(800,shot.size[0]),min(390,shot.size[1])))
a = np.asarray(shot).astype(np.int16)
b = np.asarray(ref).astype(np.int16)
d = np.abs(a-b).mean(axis=2)
print("global", round(float(d.mean()),2))

H,W = 390,800
cells=[]
for y in range(0,H,20):
    for x in range(0,W,20):
        cells.append((float(d[y:y+20,x:x+20].mean()), x, y))
cells.sort(reverse=True)
for v,x,y in cells[:12]:
    print(f"({x},{y}) {v:.1f}")

out = Image.new("RGB",(800, 390*2+4),(255,255,0))
out.paste(ref,(0,0)); out.paste(shot,(0,394))
out.save(r"C:\Users\xx004\Documents\flutter\cluster_web\cmp.png")
