import sys
from PIL import Image, ImageDraw
# The closed phone with the rainbow on its outer screen and a plus, on one of the phone's icon shapes: a circle with a square corner.
C = ["#eb0000", "#ff6800", "#f5c000", "#18c418", "#00b4fb"]
K, Q, S = 688, 3, 0.485
im = Image.composite(Image.new("RGB", (K, K), "#0a0a0e"), Image.new("RGB", (K, K), "#2c2c36"), Image.linear_gradient("L").resize((K, K))).convert("RGBA")
b = Image.new("RGBA", (K * Q, K * Q)); d = ImageDraw.Draw(b)
def at(x0, y0, x1, y1): return tuple(v * Q for v in (196 + (x0 - 195) * S, 26 + (y0 - 118) * S, 196 + (x1 - 195) * S, 26 + (y1 - 118) * S))
def part(x0, y0, x1, y1, r, c): d.rounded_rectangle(at(x0, y0, x1, y1), r * S * Q, fill=c)
part(637, 118, 739, 400, 50, "#8f8872"); part(637, 118, 722, 400, 42, "#b3ab93")  # antenna
part(215, 308, 768, 520, 70, "#b3ab93"); part(215, 305, 768, 500, 70, "#d3cab0")  # hinge
for x in (322, 651): d.rectangle(at(x, 305, x + 4, 400), fill="#a39b83")
part(195, 398, 780, 1430, 190, "#a89f88"); part(195, 392, 780, 1412, 190, "#ece5d1"); part(195, 392, 780, 800, 90, "#ece5d1")
part(250, 418, 712, 1232, 72, "#8d8570"); part(254, 424, 708, 1226, 68, "#1a1416")  # glass
for i, y in enumerate((708, 741, 774, 806, 839)):
    for x in (256, 637): d.rectangle(at(x, y - 10, x + 69, y + 10), fill=C[i])
part(331, 648, 631, 1010, 8, "#000000")
for i in range(5): d.rectangle(at(352, 672 + i * 65, 610, 718 + i * 65), fill=C[i])
im.alpha_composite(b.resize((K, K), Image.LANCZOS))
d = ImageDraw.Draw(im)
for g, c in ((14, "#16161c"), (0, "#ffffff")):
    for w, h in ((72, 24), (24, 72)): d.rectangle((486 - w - g, 486 - h - g, 485 + w + g, 485 + h + g), fill=c)
mask = Image.new("L", (K * 2, K * 2)); m = ImageDraw.Draw(mask)
m.ellipse((0, 0, 2 * K - 1, 2 * K - 1), fill=255); m.rectangle((K, K, 2 * K, 2 * K), fill=255)
im.putalpha(mask.resize((K, K), Image.LANCZOS))
for s in (86, 108, 128, 172): im.resize((s, s), Image.LANCZOS).save("%s/%d.png" % (sys.argv[1], s))
if len(sys.argv) > 2: im.save(sys.argv[2])
