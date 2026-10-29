
import numpy as np
from PIL import Image
shot = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("L")).astype(int)
ref  = np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
print("row  ref(min,max)   mine(min,max)")
for y in range(97,164,4):
    def e(img):
        xs=np.where(img[y,20:135]>60)[0]
        return (20+xs.min(), 20+xs.max()) if len(xs) else None
    print(y, e(ref), e(shot))
