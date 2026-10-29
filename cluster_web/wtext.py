
import numpy as np
from PIL import Image
shot = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("L")).astype(int)
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def bb(img,x0,x1,y0,y1,thr=90):
    m=img[y0:y1,x0:x1]>thr
    ys,xs=np.where(m)
    if not len(xs): return None
    return (x0+xs.min(), y0+ys.min(), x0+xs.max(), y0+ys.max())
for name,(x0,x1,y0,y1) in {"clock":(30,200,8,45),"odo":(430,795,5,45),
                            "avgline":(0,200,185,205),"fw":(350,745,352,385),
                            "rpm":(660,800,120,145)}.items():
    print(name, "ref", bb(ref,x0,x1,y0,y1), "mine", bb(shot,x0,x1,y0,y1))
