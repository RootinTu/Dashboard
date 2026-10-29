from PIL import Image
import numpy as np
base=r"C:\Users\xx004\Documents\flutter\cluster_web"
ref=np.asarray(Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("L")).astype(int)
for name in ["shot.png","shot_play.png"]:
    im=Image.open(base+"\\"+name).convert("L")
    a=np.asarray(im.crop((0,0,800,390))).astype(int)
    d=np.abs(a-ref)
    print(name,"global",round(float(d.mean()),2))
    # 底部文字行：找 y 280..390 里亮度>90 的行的分布
    rows=[(y,int((a[y,360:760]>90).sum())) for y in range(300,390)]
    rows=[r for r in rows if r[1]>3]
    print("  bright rows(360..760):", rows[:3], "...", rows[-3:] if rows else None)
    # FW 文本左边缘
    band=a[355:380,360:760]
    ys,xs=np.where(band>90)
    if len(xs): print("  fw-band bbox y", 355+ys.min(), 355+ys.max(), "x", 360+xs.min(), 360+xs.max())
