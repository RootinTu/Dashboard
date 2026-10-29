
import numpy as np
from PIL import Image
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
sub = ref[210:330, 690:800]
m = sub > 45
ys,xs = np.where(m)
print("border bbox", 690+xs.min(), 210+ys.min(), 690+xs.max(), 210+ys.max())
m2 = sub > 150
ys,xs = np.where(m2)
print("white bbox ", 690+xs.min(), 210+ys.min(), 690+xs.max(), 210+ys.max())
# 边框灰度剖线: 行取中
y = 260
row = ref[y, 690:800]
print("row260", [(690+i,int(v)) for i,v in enumerate(row) if v>25])
col = ref[210:330, 742]
print("col742", [(210+i,int(v)) for i,v in enumerate(col) if v>25])
