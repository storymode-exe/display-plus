import sys
from PIL import Image, ImageDraw
# The message icon in the rainbow's stripes with a plus, on one of the phone's icon shapes: a circle with a square corner.
C = ["#eb0000", "#ff6800", "#f5c000", "#18c418", "#00b4fb"]
ENVELOPE = ["###############", "##...........##", "#.#.........#.#", "#..#.......#..#", "#...#.....#...#", "#....#...#....#",
            "#...#.###.#...#", "#..#.......#..#", "#.#.........#.#", "##...........##", "###############"]
K = 688
im = Image.composite(Image.new("RGB", (K, K), "#0a0a0e"), Image.new("RGB", (K, K), "#2c2c36"), Image.linear_gradient("L").resize((K, K)))
d = ImageDraw.Draw(im)
for y, row in enumerate(ENVELOPE):
    for x, c in enumerate(row):
        if c == "#": d.rectangle((94 + x * 30, 222 + y * 30, 123 + x * 30, 251 + y * 30), fill=C[y * 5 // 11])
d.rectangle((534, 92, 567, 193), fill="#ffffff"); d.rectangle((500, 126, 601, 159), fill="#ffffff")
mask = Image.new("L", (K * 2, K * 2)); m = ImageDraw.Draw(mask)
m.ellipse((0, 0, 2 * K - 1, 2 * K - 1), fill=255); m.rectangle((K, 0, 2 * K, K), fill=255)
im.putalpha(mask.resize((K, K), Image.LANCZOS))
for s in (86, 108, 128, 172): im.resize((s, s), Image.LANCZOS).save("%s/%d.png" % (sys.argv[1], s))
