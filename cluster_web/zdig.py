from PIL import Image
shot=Image.open(r"C:\Users\xx004\Documents\flutter\cluster_web\shot.png").convert("RGB")
ref=Image.open(r"C:\Users\xx004\Documents\flutter\build\reference_capture\ref_yb2_800x390.png").convert("RGB")
box=(20,85,340,190)
w,h=box[2]-box[0],box[3]-box[1]
s=3
out=Image.new("RGB",(w*s,h*s*2+6),(255,255,0))
out.paste(ref.crop(box).resize((w*s,h*s),Image.NEAREST),(0,0))
out.paste(shot.crop(box).resize((w*s,h*s),Image.NEAREST),(0,h*s+6))
out.save(r"C:\Users\xx004\Documents\flutter\cluster_web\zdigits.png")
print("ok",out.size)