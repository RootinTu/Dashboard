from PIL import Image
import os
base=r"C:\Users\xx004\Documents\flutter\cluster_web"
names=["st_ref.png","st_fast.png","st_slow.png","st_max.png"]
out=Image.new("RGB",(800,(390+6)*len(names)),(255,255,0))
for i,n in enumerate(names):
    im=Image.open(os.path.join(base,n)).convert("RGB").crop((0,0,800,390))
    out.paste(im,(0,i*396))
out.save(os.path.join(base,"z_states.png"))
print("saved z_states.png", out.size)