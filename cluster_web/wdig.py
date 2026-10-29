
import numpy as np
from PIL import Image
ref = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def prof(x0,x1,y0,y1,thr):
    rows=[]
    for y in range(y0,y1):
        xs=np.where(ref[y,x0:x1]>thr)[0]
        if len(xs): rows.append((y, x0+xs.min(), x0+xs.max()))
    return rows
for name,(x0,x1,y0,y1,thr) in {"d1":(20,130,90,175,60),"d3":(215,345,88,195,150)}.items():
    rows=prof(x0,x1,y0,y1,thr)
    print(name,"rows",rows[0][0],"..",rows[-1][0])
    for r in rows[::6]: print("  ",r)
