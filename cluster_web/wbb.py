
import numpy as np
from PIL import Image
shot = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("L")).astype(int)
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def bbox(img, x0,x1,y0,y1, thr):
    m = img[y0:y1, x0:x1] > thr
    ys, xs = np.where(m)
    if not len(xs): return None
    return (x0+xs.min(), y0+ys.min(), x0+xs.max(), y0+ys.max())
for name, img in (("ref", ref), ("mine", shot)):
    print(name, "d3", bbox(img, 210, 360, 85, 175, 150))
for name, img in (("ref", ref), ("mine", shot)):
    print(name, "d1", bbox(img, 20, 130, 85, 175, 60))
