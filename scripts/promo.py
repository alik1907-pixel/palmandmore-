#!/usr/bin/env python3
"""Builds the 30 s vertical promo video (1080x1920, with game audio) per language
from the same captures store_shots.py uses (see its docstring for the commands).

usage: promo.py <frames_dir> <out_dir>   → <out_dir>/promo_<lang>_30s.mp4
"""
import os
import subprocess
import sys
import tempfile

FONT = "/usr/share/fonts/opentype/inter/InterDisplay-Black.otf"
FPS = 30

# (capture suffix, first frame, frame count, caption key); static shots repeat one frame
SEGMENTS = [
    ("l2", 60, 120, "hold"),
    ("l2", 300, 90, "squeeze"),
    ("l13", 200, 120, "coins"),
    ("l51", 90, 140, "mover"),
    ("l57", 100, 150, "updraft"),
    ("l9", 380, 90, "stars"),
    ("home", 3, 60, "daily"),
    ("skins", 3, 60, "skins"),
]
END_FRAMES = 75

CAPTIONS = {
    "tr": {"hold": "Bas: şişir. Bırak: sön.", "squeeze": "Dar kapılardan sıkış!", "coins": "Jetonu kap, dikene değme!",
           "mover": "Kayan dikeni bekle...", "updraft": "Küçül, rüzgâr taşısın", "stars": "Üç yıldızı kap!",
           "daily": "Her gün yeni kuyu", "skins": "22 balon, 3 tema", "end": "ŞİŞ", "end2": "~2.000 bölüm · tek parmak"},
    "en": {"hold": "Hold to inflate. Let go to shrink.", "squeeze": "Squeeze through tight gaps!", "coins": "Grab coins, dodge spikes!",
           "mover": "Wait for the sliding spikes...", "updraft": "Shrink and ride the updraft", "stars": "Go for three stars!",
           "daily": "A new shaft every day", "skins": "22 balloons, 3 themes", "end": "ŞİŞ", "end2": "~2,000 levels · one finger"},
}


def run(cmd: list) -> None:
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def text_filter(tmp: str, name: str, text: str, y: str, size: int, box: bool = True) -> str:
    path = os.path.join(tmp, name + ".txt")
    with open(path, "w") as f:
        f.write(text)
    style = ":box=1:boxcolor=black@0.55:boxborderw=26" if box else ""
    return (f"drawtext=fontfile={FONT}:textfile={path}:expansion=none:fontcolor=white:fontsize={size}:"
            f"x=(w-text_w)/2:y={y}:borderw=0{style}")


def segment(tmp: str, frames: str, lang: str, i: int, seg: tuple, caps: dict) -> str:
    cap, first, count, key = seg
    src = os.path.join(frames, f"{lang}_{cap}")
    out = os.path.join(tmp, f"seg{i:02d}.mp4")
    static = count > 0 and not os.path.exists(os.path.join(src, f"f{first + count - 1:08d}.png"))
    vf = "scale=1080:1920:flags=lanczos," + text_filter(tmp, f"c{i}", caps[key], "1640", 64)
    if static:
        vin = ["-loop", "1", "-framerate", str(FPS), "-i", os.path.join(src, f"f{first:08d}.png")]
        ain = ["-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo"]
    else:
        vin = ["-framerate", str(FPS), "-start_number", str(first), "-i", os.path.join(src, "f%08d.png")]
        ain = ["-ss", f"{first / FPS:.3f}", "-i", os.path.join(src, "f.wav")]
    run(["ffmpeg", "-y", *vin, *ain, "-frames:v", str(count), "-t", f"{count / FPS:.3f}", "-vf", vf,
         "-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", str(FPS), "-c:a", "aac", "-ar", "44100", "-ac", "2", out])
    return out


def end_card(tmp: str, icon: str, caps: dict) -> str:
    out = os.path.join(tmp, "seg99.mp4")
    vf = (f"color=c=0xf3e9d3:s=1080x1920:r={FPS}[bg];[1:v]scale=420:420[ic];[bg][ic]overlay=(W-w)/2:560,"
          + text_filter(tmp, "e1", caps["end"], "1060", 150, False).replace("fontcolor=white", "fontcolor=0x2a2321") + ","
          + text_filter(tmp, "e2", caps["end2"], "1260", 56, False).replace("fontcolor=white", "fontcolor=0x2a2321"))
    run(["ffmpeg", "-y", "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo", "-i", icon, "-filter_complex", vf,
         "-frames:v", str(END_FRAMES), "-t", f"{END_FRAMES / FPS:.3f}", "-c:v", "libx264", "-pix_fmt", "yuv420p",
         "-c:a", "aac", "-ar", "44100", "-ac", "2", out])
    return out


def main() -> None:
    frames, out_dir = sys.argv[1], sys.argv[2]
    icon = os.path.join(os.path.dirname(__file__), "..", "media", "store", "icon_512.png")
    for lang, caps in CAPTIONS.items():
        with tempfile.TemporaryDirectory() as tmp:
            parts = [segment(tmp, frames, lang, i, s, caps) for i, s in enumerate(SEGMENTS)]
            parts.append(end_card(tmp, icon, caps))
            lst = os.path.join(tmp, "list.txt")
            with open(lst, "w") as f:
                f.writelines(f"file '{p}'\n" for p in parts)
            out = os.path.join(out_dir, f"promo_{lang}_30s.mp4")
            run(["ffmpeg", "-y", "-f", "concat", "-safe", "0", "-i", lst, "-c:v", "libx264", "-pix_fmt", "yuv420p",
                 "-crf", "20", "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", out])
            print("ok", out)


if __name__ == "__main__":
    main()
