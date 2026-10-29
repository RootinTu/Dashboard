
import numpy as np
from PIL import Image
shot = Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("RGB")
ref  = Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("RGB")
if shot.size != (800,390):
    shot = shot.crop((0,0,min(800,shot.size[0]),min(390,shot.size[1])))
a = np.asarray(shot).astype(np.int16); b = np.asarray(ref).astype(np.int16)
d = np.abs(a-b).mean(axis=2)
mask = np.ones_like(d, dtype=bool)
TEXT = [(28,8,130,34),(530,8,775,34),(352,90,425,116),(0,183,205,206),
        (0,204,180,229),(535,55,795,90),(678,124,800,146),(628,150,710,178),
        (360,355,755,380),(0,280,560,312)]
for x0,y0,x1,y1 in TEXT: mask[y0:y1, x0:x1] = False
print("global        ", round(float(d.mean()),2))
print("shapes only   ", round(float(d[mask].mean()),2))
print("text areas    ", round(float(d[~mask].mean()),2))

heat = np.clip(d*2.2,0,255).astype(np.uint8)
hm = Image.fromarray(np.stack([heat, heat//3, heat//3], axis=2))
canvas = Image.new("RGB",(800, 390*3+8),(255,255,0))
canvas.paste(ref,(0,0)); canvas.paste(shot,(0,394)); canvas.paste(hm,(0,788))
canvas.save(r"C:\Users\xx004\Documents\flutter\cluster_web\cmp3.png")
print("saved cmp3.png")
