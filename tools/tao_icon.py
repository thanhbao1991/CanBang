"""Icon app: viên bi cam nằm giữa vòng trắng trên nền xanh.   python tools/tao_icon.py"""
import os
from PIL import Image, ImageDraw, ImageFilter
N, S = 1024, 3
W = N * S
nho = Image.new("RGB", (2, 64))
for y in range(64):
    t = y / 63
    for x in range(2): nho.putpixel((x, y), tuple(round(a + (b - a) * t) for a, b in zip((26, 166, 88), (9, 112, 56))))
nen = nho.resize((W, W), Image.BICUBIC).convert("RGBA")
def tron(anh, cx, cy, r, **k): ImageDraw.Draw(anh).ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], **k)
def lop(cx, cy, r, mau, mo=0):
    l = Image.new("RGBA", (W, W), (0, 0, 0, 0)); tron(l, cx, cy, r, fill=mau)
    return l.resize((N, N)).filter(ImageFilter.GaussianBlur(mo)).resize((W, W)) if mo else l
nen.alpha_composite(lop(512, 512, 372, (255, 255, 255, 46)))
tron(nen, 512, 512, 372, outline=(255, 255, 255, 255), width=34 * S)
d = ImageDraw.Draw(nen)
for a, b in (((150, 512), (262, 512)), ((762, 512), (874, 512)), ((512, 150), (512, 262)), ((512, 762), (512, 874))):
    d.line([a[0] * S, a[1] * S, b[0] * S, b[1] * S], fill=(255, 255, 255, 255), width=34 * S)
nen.alpha_composite(lop(512, 540, 190, (0, 50, 24, 120), 22))
nen.alpha_composite(lop(512, 512, 188, (240, 88, 28, 255)))
nen.alpha_composite(lop(446, 440, 52, (255, 255, 255, 150), 10))
nen.resize((N, N), Image.LANCZOS).convert("RGB").save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "ios", "Sources", "Assets.xcassets", "AppIcon.appiconset", "icon.png"))
