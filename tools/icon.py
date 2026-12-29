import sys
from PIL import Image, ImageDraw
C = ["#eb0000", "#ff6800", "#f5c000", "#18c418", "#00b4fb"]
im = Image.new("RGBA", (688, 688))
d = ImageDraw.Draw(im)
d.rounded_rectangle((104, 24, 584, 664), 70, "#1c1c22")
d.rectangle((144, 64, 544, 624), fill="#000000")
for i, c in enumerate(C): d.rectangle((144, 330 + i * 26, 544, 330 + i * 26 + 19), fill=c)
for x in (190, 390):  # two block digits
    d.rectangle((x, 130, x + 110, 280), fill="#ffffff"); d.rectangle((x + 34, 164, x + 76, 246), fill="#000000")
d.rectangle((236, 510, 452, 590), outline="#ffffff", width=14); d.line((240, 514, 344, 556, 448, 514), fill="#ffffff", width=14)
for s in (86, 108, 128, 172): im.resize((s, s), Image.LANCZOS).save("%s/%d.png" % (sys.argv[1], s))
