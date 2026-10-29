
import numpy as np
from PIL import Image
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def bb(x0,x1,y0,y1,thr=90):
    m=ref[y0:y1,x0:x1]>thr
    ys,xs=np.where(m)
    return (x0+xs.min(), y0+ys.min(), x0+xs.max(), y0+ys.max())
print("clock", bb(20,200,8,33))
print("odo  ", bb(400,795,8,33))
print("fw   ", bb(350,560,355,385))
print("rw   ", bb(545,745,355,385))
print("avg  ", bb(0,200,186,205,60))
print("kmh  ", bb(350,430,92,115))
