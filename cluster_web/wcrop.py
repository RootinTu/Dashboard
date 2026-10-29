
from PIL import Image
shot = Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("RGB")
ref  = Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("RGB")
box = (20, 80, 350, 200)
S = 3
w = (box[2]-box[0])*S; h=(box[3]-box[1])*S
canvas = Image.new("RGB",(w, h*2+3),(255,255,0))
canvas.paste(ref.crop(box).resize((w,h), Image.NEAREST),(0,0))
canvas.paste(shot.crop(box).resize((w,h), Image.NEAREST),(0,h+3))
canvas.save(r"C:\Users\xx004\Documents\flutter\cluster_web\z_digits.png")
print(canvas.size)
