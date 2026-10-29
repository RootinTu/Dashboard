from PIL import Image
base=r"C:\Users\xx004\Documents\flutter\cluster_web"
im=Image.open(base+r"\st_fast.png").convert("RGB")
crops=[(240,80,520,235),(470,60,800,160)]
outs=[]
for box in crops:
    c=im.crop(box); s=3
    outs.append(c.resize((c.width*s,c.height*s),Image.NEAREST))
W=max(o.width for o in outs); H=sum(o.height for o in outs)+8
out=Image.new("RGB",(W,H),(255,255,0)); y=0
for o in outs: out.paste(o,(0,y)); y+=o.height+8
out.save(base+r"\zzoom.png"); print(out.size)