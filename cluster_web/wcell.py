
import numpy as np
from PIL import Image
shot = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("L")).astype(int)
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
def centre(x): return 202.9 - 0.5265*(x-277)
print(" i     x    y   ref  mine")
for i in range(9):
    x = 285 + i*27
    y = int(round(centre(x)))
    r = ref[y-3:y+4, x-6:x+7].mean()
    m = shot[y-3:y+4, x-6:x+7].mean()
    print(f"{i:2d} {x:5d} {y:5d}  {r:5.1f} {m:5.1f}")
