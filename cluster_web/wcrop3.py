
from PIL import Image
shot = Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("RGB")
ref  = Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("RGB")
box = (690, 220, 800, 320)
S = 5
w=(box[2]-box[0])*S; h=(box[3]-box[1])*S
c = Image.new("RGB",(w*2+6,h),(255,255,0))
c.paste(ref.crop(box).resize((w,h), Image.NEAREST),(0,0))
c.paste(shot.crop(box).resize((w,h), Image.NEAREST),(w+6,0))
c.save(r"C:\Users\xx004\Documents\flutter\cluster_web\z_T.png")
print(c.size)
