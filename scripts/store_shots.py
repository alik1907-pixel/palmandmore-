#!/usr/bin/env python3
"""Composes the 8 Google Play screenshots (1080x1920) per language from raw
720x1280 game frames captured with scripts/capture.sh.

usage: store_shots.py <frames_dir> <out_dir>
  <frames_dir>/<lang>_<shot>/fNNNNNNNN.png  (see SHOTS for the capture each needs)
  writes <out_dir>/<lang>/01.png .. 08.png

Captures (lang tr|en):
  capture.sh D/<lang>_l2    420 30 lang L autoplay 2 1.0 2 1
  capture.sh D/<lang>_l13   700 30 lang L style gece autoplay 13 1.0 2 1
  capture.sh D/<lang>_l51   360 30 lang L autoplay 51 1.0 2 1
  capture.sh D/<lang>_l57   340 30 lang L style pastel autoplay 57 1.0 2 1
  capture.sh D/<lang>_l9    470 30 lang L style gece autoplay 9 1.0 3 1
  capture.sh D/<lang>_home    4 30 demo lang L shot home
  capture.sh D/<lang>_skins   4 30 demo lang L shot skins2
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = "/usr/share/fonts/opentype/inter/InterDisplay-Black.otf"
W, H = 1080, 1920
SHOT = (120, 360, 840, 1493)              # x, y, w, h of the game screen

BG = {"kagit": (243, 233, 211), "gece": (18, 15, 30), "pastel": (169, 214, 254)}
INK = {"kagit": (42, 35, 33), "gece": (229, 227, 235), "pastel": (44, 40, 74)}

# (capture dir suffix, frame index, style, caption key)
SHOTS = [
    ("l2", 100, "kagit", "hold"),
    ("l2", 345, "kagit", "squeeze"),
    ("l13", 250, "gece", "coins"),
    ("l51", 135, "kagit", "mover"),
    ("l57", 135, "pastel", "updraft"),
    ("home", 3, "kagit", "daily"),
    ("skins", 3, "kagit", "skins"),
    ("l9", 465, "gece", "levels"),
]

CAPTIONS = {
    "tr": {
        "hold": "Bas: şişir. Bırak: sön.",
        "squeeze": "Dar kapılardan sıkış!",
        "coins": "Jetonu kap, dikene değme!",
        "mover": "Kayan diken: bekle ve geç",
        "updraft": "Küçül, rüzgâr seni taşısın",
        "daily": "Her gün yeni kuyu ve hediye",
        "skins": "22 balon, 3 tema",
        "levels": "~2.000 bölüm, tek parmak",
    },
    "en": {
        "hold": "Hold to inflate. Let go to shrink.",
        "squeeze": "Squeeze through tight gaps!",
        "coins": "Grab coins, dodge spikes!",
        "mover": "Sliding spikes: wait, then go",
        "updraft": "Shrink and ride the updraft",
        "daily": "A new daily shaft and gift",
        "skins": "22 balloons, 3 themes",
        "levels": "~2,000 levels, one finger",
    },
}


def caption_font(text: str) -> ImageFont.FreeTypeFont:
    size = 66
    while size > 40:
        f = ImageFont.truetype(FONT, size)
        if f.getlength(text) <= W - 120:
            return f
        size -= 2
    return ImageFont.truetype(FONT, size)


def compose(frame_path: str, style: str, text: str) -> Image.Image:
    img = Image.new("RGB", (W, H), BG[style])
    x, y, w, h = SHOT
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x + 10, y + 18, x + w + 10, y + h + 18), 28, fill=(0, 0, 0, 90))
    img.paste(shadow.filter(ImageFilter.GaussianBlur(14)), (0, 0), shadow.filter(ImageFilter.GaussianBlur(14)))
    shot = Image.open(frame_path).convert("RGB").resize((w, h), Image.LANCZOS)
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, w - 1, h - 1), 28, fill=255)
    img.paste(shot, (x, y), mask)
    d = ImageDraw.Draw(img)
    f = caption_font(text)
    d.text((W / 2, 180), text, font=f, fill=INK[style], anchor="mm")
    return img


def main() -> None:
    frames, out = sys.argv[1], sys.argv[2]
    for lang, caps in CAPTIONS.items():
        os.makedirs(os.path.join(out, lang), exist_ok=True)
        for i, (cap, idx, style, key) in enumerate(SHOTS, 1):
            src = os.path.join(frames, f"{lang}_{cap}", f"f{idx:08d}.png")
            compose(src, style, caps[key]).save(os.path.join(out, lang, f"{i:02d}.png"), optimize=True)
            print("ok", lang, i, caps[key])


if __name__ == "__main__":
    main()
