
import numpy as np
from PIL import Image
ref = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
print("d3 all rows 92..200, white>150, x window 220..335")
for y in range(92,200):
    xs=np.where(ref[y,220:335]>150)[0]
    if len(xs):
        # runs
        runs=[]; s=xs[0]; p=xs[0]
        for v in xs[1:]:
            if v!=p+1: runs.append((220+s,220+p)); s=v
            p=v
        runs.append((220+s,220+p))
        print(y, runs)
