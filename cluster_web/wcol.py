
import numpy as np
from PIL import Image
shot = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("L")).astype(int)
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def runs(img, x, y0=60, y1=240):
    col = img[y0:y1, x]
    out=[]; cur=None
    for i,v in enumerate(col):
        t = 'W' if v>170 else ('g' if 28<=v<=95 else ('d' if v<15 else 'm'))
        if cur and cur[0]==t: cur[2]=y0+i
        else:
            if cur: out.append(tuple(cur))
            cur=[t, y0+i, y0+i]
    out.append(tuple(cur))
    return [r for r in out if r[0] in ('W','g') and r[2]-r[1]>=1]
for x in (290, 330, 380, 430, 460):
    print("x",x)
    print("  ref ", runs(ref,x))
    print("  mine", runs(shot,x))
