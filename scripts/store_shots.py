#!/usr/bin/env python3
"""Composes the 8 Google Play screenshots (1080x1920) per language from raw
720x1280 game frames captured with scripts/capture.sh.

usage: store_shots.py <frames_dir> <out_dir>
  <frames_dir>/<lang>_<shot>/fNNNNNNNN.png  (see SHOTS for the capture each needs)
  writes <out_dir>/<lang>/01.jpg .. 08.jpg (Play accepts JPEG; ~6× smaller than PNG here)

Captures (every lang in LANGS):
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

LANGS = ["tr", "en", "es", "pt", "id", "hi", "de", "ja", "fr", "it", "ru", "ko", "zh", "vi", "th"]
# Hindi/Thai need complex shaping, which Inter lacks → Noto fonts for those captions.
FONTS = {
    "hi": "/usr/share/fonts/truetype/noto/NotoSansDevanagari-Bold.ttf",
    "th": "/usr/share/fonts/truetype/noto/NotoSansThai-Bold.ttf",
    "ja": "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    "ko": "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
    "zh": "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
}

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
    "es": {"hold": "Mantén: infla. Suelta: encoge.", "squeeze": "¡Cuélate por huecos estrechos!", "coins": "¡Coge monedas, evita pinchos!",
           "mover": "Pinchos móviles: espera y pasa", "updraft": "Encoge y sube con el viento", "daily": "Un pozo nuevo y un regalo al día",
           "skins": "22 globos, 3 temas", "levels": "~2.000 niveles, un dedo"},
    "pt": {"hold": "Segure: enche. Solte: murcha.", "squeeze": "Passe pelas frestas!", "coins": "Pegue moedas, fuja dos espinhos!",
           "mover": "Espinhos móveis: espere e passe", "updraft": "Murche e suba com o vento", "daily": "Um poço novo e presente por dia",
           "skins": "22 balões, 3 temas", "levels": "~2.000 fases, um dedo"},
    "id": {"hold": "Tahan: kembang. Lepas: kempis.", "squeeze": "Selip lewat celah sempit!", "coins": "Ambil koin, hindari duri!",
           "mover": "Duri geser: tunggu, lalu lewat", "updraft": "Kecilkan, terbang bersama angin", "daily": "Sumur & hadiah baru tiap hari",
           "skins": "22 balon, 3 tema", "levels": "~2.000 level, satu jari"},
    "hi": {"hold": "दबाओ: फुलाओ। छोड़ो: पिचकाओ।", "squeeze": "तंग रास्तों से निकलो!", "coins": "सिक्के लो, काँटों से बचो!",
           "mover": "सरकते काँटे: रुको, फिर निकलो", "updraft": "छोटे बनो, हवा ऊपर ले जाएगी", "daily": "रोज़ नया कुआँ और तोहफ़ा",
           "skins": "22 गुब्बारे, 3 थीम", "levels": "~2,000 स्तर, एक उंगली"},
    "de": {"hold": "Halten: aufblasen. Loslassen: schrumpfen.", "squeeze": "Quetsch dich durch Lücken!", "coins": "Münzen schnappen, Stacheln meiden!",
           "mover": "Gleitstacheln: warten, dann los", "updraft": "Schrumpfen und im Aufwind steigen", "daily": "Täglich neuer Schacht und Geschenk",
           "skins": "22 Ballons, 3 Themen", "levels": "~2.000 Level, ein Finger"},
    "ja": {"hold": "長押しでふくらむ、離すとしぼむ", "squeeze": "狭いすき間をすり抜けろ！", "coins": "コインを取って、トゲをよけろ！",
           "mover": "動くトゲ：待ってから進め", "updraft": "しぼんで上昇気流に乗ろう", "daily": "毎日新しいデイリーとギフト",
           "skins": "バルーン22種、テーマ3種", "levels": "約2,000ステージ、指一本"},
    "fr": {"hold": "Maintiens : gonfle. Lâche : dégonfle.", "squeeze": "Faufile-toi dans les passages !", "coins": "Prends les pièces, évite les pics !",
           "mover": "Pics mobiles : attends, puis passe", "updraft": "Dégonfle et laisse-toi porter", "daily": "Un puits et un cadeau chaque jour",
           "skins": "22 ballons, 3 thèmes", "levels": "~2 000 niveaux, un doigt"},
    "it": {"hold": "Tieni: gonfia. Lascia: sgonfia.", "squeeze": "Infilati nei passaggi stretti!", "coins": "Prendi monete, evita le spine!",
           "mover": "Spine mobili: aspetta e passa", "updraft": "Sgonfiati e sali col vento", "daily": "Ogni giorno un pozzo e un regalo",
           "skins": "22 palloncini, 3 temi", "levels": "~2.000 livelli, un dito"},
    "ru": {"hold": "Держи — надувай. Отпусти — сдувай.", "squeeze": "Протиснись в узкие щели!", "coins": "Лови монеты, избегай шипов!",
           "mover": "Ползущие шипы: жди и проходи", "updraft": "Сдуйся и лети с потоком вверх", "daily": "Каждый день — колодец и подарок",
           "skins": "22 шарика, 3 темы", "levels": "~2000 уровней, один палец"},
    "ko": {"hold": "누르면 부풀고, 떼면 줄어요", "squeeze": "좁은 틈을 빠져나가요!", "coins": "코인 먹고, 가시는 피하고!",
           "mover": "움직이는 가시: 기다렸다 통과", "updraft": "작아져서 바람 타고 위로", "daily": "매일 새 우물과 선물",
           "skins": "풍선 22종, 테마 3종", "levels": "약 2,000 레벨, 손가락 하나"},
    "zh": {"hold": "按住充气，松开放气", "squeeze": "挤过狭窄的缝隙！", "coins": "吃金币，躲尖刺！",
           "mover": "滑动尖刺：等一等再走", "updraft": "缩小身体，乘风而上", "daily": "每天新竖井和礼物",
           "skins": "22 款气球，3 种主题", "levels": "近 2000 关，一根手指"},
    "vi": {"hold": "Giữ: phồng. Thả: xẹp.", "squeeze": "Lách qua khe hẹp!", "coins": "Nhặt xu, né gai!",
           "mover": "Gai trượt: chờ rồi đi", "updraft": "Thu nhỏ, cưỡi gió bay lên", "daily": "Giếng mới và quà mỗi ngày",
           "skins": "22 bóng, 3 chủ đề", "levels": "~2.000 màn, một ngón tay"},
    "th": {"hold": "กดค้างให้พอง ปล่อยให้แฟบ", "squeeze": "ลอดช่องแคบให้ได้!", "coins": "เก็บเหรียญ หลบหนาม!",
           "mover": "หนามเลื่อน: รอแล้วค่อยผ่าน", "updraft": "หดตัวแล้วลอยตามลม", "daily": "บ่อใหม่และของขวัญทุกวัน",
           "skins": "ลูกโป่ง 22 แบบ 3 ธีม", "levels": "เกือบ 2,000 ด่าน นิ้วเดียว"},
}


def caption_font(text: str, lang: str) -> ImageFont.FreeTypeFont:
    path = FONTS.get(lang, FONT)
    idx = {"ja": 0, "ko": 1, "zh": 2}.get(lang, 0) if path.endswith(".ttc") else 0
    size = 66
    while size > 40:
        f = ImageFont.truetype(path, size, index=idx)
        if f.getlength(text) <= W - 120:
            return f
        size -= 2
    return ImageFont.truetype(path, size, index=idx)


def draw_thai(d: ImageDraw.ImageDraw, text: str, thai: ImageFont.FreeTypeFont, fill) -> None:
    """Noto Sans Thai has no Latin digits/punctuation: draw script runs, Latin in Inter."""
    latin = ImageFont.truetype(FONT, int(thai.size * 0.92))
    runs = []
    for ch in text:
        is_thai = "\u0e00" <= ch <= "\u0e7f" or ch == " "
        font = thai if is_thai else latin
        if runs and runs[-1][1] is font:
            runs[-1][0] += ch
        else:
            runs.append([ch, font])
    total = sum(f.getlength(t) for t, f in runs)
    x = W / 2 - total / 2
    for t, f in runs:
        d.text((x, 180), t, font=f, fill=fill, anchor="lm")
        x += f.getlength(t)


def compose(frame_path: str, style: str, text: str, lang: str = "en") -> Image.Image:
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
    f = caption_font(text, lang)
    if lang == "th":
        draw_thai(d, text, f, INK[style])
    else:
        d.text((W / 2, 180), text, font=f, fill=INK[style], anchor="mm")
    return img


def main() -> None:
    frames, out = sys.argv[1], sys.argv[2]
    only = sys.argv[3:]                       # optional language filter
    for lang, caps in CAPTIONS.items():
        if only and lang not in only:
            continue
        os.makedirs(os.path.join(out, lang), exist_ok=True)
        for i, (cap, idx, style, key) in enumerate(SHOTS, 1):
            src = os.path.join(frames, f"{lang}_{cap}", f"f{idx:08d}.png")
            compose(src, style, caps[key], lang).save(os.path.join(out, lang, f"{i:02d}.jpg"), quality=92, optimize=True, subsampling=0)
            print("ok", lang, i, caps[key])


if __name__ == "__main__":
    main()
