#!/usr/bin/env python3
"""Google Play feature graphic (1024x500) for every store language.
Base art: media/store/feature_tr.png (balloon + title, drawn in code earlier);
only the tagline under the title is replaced and auto-fitted so it never clips.

usage: feature_graphic.py [out_dir]   (default media/store) → feature_<lang>.png
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
BASE = os.path.join(ROOT, "media", "store", "feature_tr.png")
BG = (243, 233, 211)
TEAL = (30, 110, 120)
X0, X1 = 526, 1004            # tagline column (left edge of the title → right margin)
TOP, BOTTOM = 292, 360        # area that held the Turkish tagline

FONT = "/usr/share/fonts/opentype/inter/InterDisplay-Bold.otf"
FONTS = {
    "hi": ("/usr/share/fonts/truetype/noto/NotoSansDevanagari-Bold.ttf", 0),
    "th": ("/usr/share/fonts/truetype/noto/NotoSansThai-Bold.ttf", 0),
    "ja": ("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 0),
    "ko": ("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 1),
    "zh": ("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc", 2),
}
TAGLINES = {
    "tr": "Şişir. Sön. Sıkış.", "en": "Inflate. Shrink. Squeeze.", "es": "Infla. Encoge. Cuélate.",
    "pt": "Encha. Murche. Passe.", "id": "Kembang. Kempis. Selip.", "hi": "फुलाओ। पिचकाओ। निकलो।",
    "de": "Aufblasen. Schrumpfen. Durch!", "ja": "ふくらむ。しぼむ。すり抜ける。", "fr": "Gonfle. Dégonfle. Faufile-toi.",
    "it": "Gonfia. Sgonfia. Infilati.", "ru": "Надуй. Сдуй. Протиснись.", "ko": "부풀고, 줄이고, 빠져나가!",
    "zh": "充气。放气。挤过去。", "vi": "Phồng. Xẹp. Lách qua.", "th": "พอง แฟบ ลอดผ่าน",
}


def fitted(text: str, lang: str) -> ImageFont.FreeTypeFont:
    path, idx = FONTS.get(lang, (FONT, 0))
    size = 52
    while size > 24:
        f = ImageFont.truetype(path, size, index=idx)
        if f.getlength(text) <= X1 - X0:
            return f
        size -= 1
    return ImageFont.truetype(path, size, index=idx)


def main() -> None:
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "media", "store")
    base = Image.open(BASE).convert("RGB")
    for lang, text in TAGLINES.items():
        img = base.copy()
        d = ImageDraw.Draw(img)
        d.rectangle((X0 - 6, TOP - 8, 1024, BOTTOM + 14), fill=BG)
        f = fitted(text, lang)
        d.text((X0, (TOP + BOTTOM) / 2 + 2), text, font=f, fill=TEAL, anchor="lm")
        bbox = d.textbbox((X0, (TOP + BOTTOM) / 2 + 2), text, font=f, anchor="lm")
        assert bbox[2] <= 1024 - 12, (lang, bbox)
        img.save(os.path.join(out, f"feature_{lang}.png"), optimize=True)
        print("ok", lang, f.size)


if __name__ == "__main__":
    main()
