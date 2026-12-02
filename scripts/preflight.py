#!/usr/bin/env python3
"""Pre-launch checklist: run before every Play upload.
Prints PASS / WARN / FAIL per item; exit code 1 if anything FAILs.

usage: python3 scripts/preflight.py [--online]
  --online  also checks that the privacy policy URL answers 200
"""
import glob
import json
import os
import re
import struct
import subprocess
import sys
import urllib.request
import zipfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GAME = os.path.join(ROOT, "game")
AAB = os.path.join(ROOT, "build", "android", "sis-release.aab")
results = []


def report(status: str, item: str, detail: str = "") -> None:
    results.append(status)
    print(f"{status:4}  {item}" + (f"  ({detail})" if detail else ""))


def check_platform_config() -> dict:
    cfg = json.load(open(os.path.join(GAME, "data", "platform.json")))
    test_ids = "3940256099942544" in cfg["admob_app_id"] or cfg.get("test_ads", False)
    report("FAIL" if test_ids else "PASS", "AdMob ids are production ids",
           "Google TEST ids / test_ads=true: no revenue — fill real ids (LAUNCH §1)" if test_ids else "")
    fb = cfg.get("firebase", {})
    report("PASS" if all(fb.get(k) for k in ("app_id", "api_key", "project_id", "sender_id")) else "WARN",
           "Firebase Analytics configured", "" if fb.get("app_id") else "empty → ships without analytics (LAUNCH §2b)")
    return cfg


def check_privacy(cfg: dict, online: bool) -> None:
    url = cfg.get("privacy_url", "")
    if not url.startswith("https://"):
        report("FAIL", "privacy policy URL is https", url)
        return
    if not online:
        report("WARN", "privacy policy URL reachable", "not checked (use --online)")
        return
    try:
        code = urllib.request.urlopen(url, timeout=15).status
        report("PASS" if code == 200 else "FAIL", "privacy policy URL reachable", f"{url} → {code}")
    except Exception as e:
        report("FAIL", "privacy policy URL reachable", f"{url}: {e} — enable GitHub Pages (PROGRESS M7)")


def check_preset() -> None:
    txt = open(os.path.join(GAME, "export_presets.cfg")).read()
    aab = txt[txt.index('name="Android AAB"'):]
    code = int(re.search(r"version/code=(\d+)", aab).group(1))
    name = re.search(r'version/name="([^"]+)"', aab).group(1)
    report("PASS", "version", f"{name} (code {code}) — raise the code for every upload")
    for arch in ("arm64-v8a", "armeabi-v7a"):
        ok = f"architectures/{arch}=true" in aab
        report("PASS" if ok else "FAIL", f"architecture {arch} enabled")


def elf_min_load_align(data: bytes) -> int:
    if data[4] != 2:            # 32-bit: the 16 KB rule does not apply
        return 1 << 20
    phoff = struct.unpack_from("<Q", data, 0x20)[0]
    phent, phnum = struct.unpack_from("<HH", data, 0x36)
    aligns = [struct.unpack_from("<Q", data, phoff + i * phent + 48)[0]
              for i in range(phnum) if struct.unpack_from("<I", data, phoff + i * phent)[0] == 1]
    return min(aligns) if aligns else 1 << 20


def check_aab() -> None:
    if not os.path.exists(AAB):
        report("FAIL", "release AAB built", "run scripts/build_release.sh")
        return
    mb = os.path.getsize(AAB) / 1e6
    report("PASS" if mb < 150 else "FAIL", "AAB size under the 150 MB base limit", f"{mb:.0f} MB")
    with zipfile.ZipFile(AAB) as z:
        names = z.namelist()
        bad = [n for n in names if n.endswith(".so") and elf_min_load_align(z.read(n)) < 16384]
        report("PASS" if not bad else "FAIL", "64-bit native libs 16 KB aligned (Android 15+ rule)", ", ".join(bad))
        signed = any(n.startswith("META-INF/") and n.endswith((".RSA", ".EC", ".DSA")) for n in names)
        report("PASS" if signed else "FAIL", "AAB is signed with the upload key")
        man = z.read("base/manifest/AndroidManifest.xml")
        report("PASS" if b"POST_NOTIFICATIONS" in man else "WARN", "notification permission declared (Android 13+)")
        report("PASS" if b"com.google.android.gms.ads.APPLICATION_ID" in man else "FAIL", "AdMob app id in manifest")


def check_i18n() -> None:
    d = json.load(open(os.path.join(GAME, "data", "i18n.json")))
    langs = d["_langs"]
    missing = [f"{k}:{l}" for k, v in d["strings"].items() for l in langs if not v.get(l)]
    report("PASS" if not missing else "FAIL", f"in-game texts complete ({len(d['strings'])} keys × {len(langs)} languages)",
           ", ".join(missing[:5]))


def check_listing_assets() -> None:
    langs = json.load(open(os.path.join(GAME, "data", "i18n.json")))["_langs"]
    shots = os.path.join(ROOT, "media", "store", "screens")
    for lang in langs:
        n = len(glob.glob(os.path.join(shots, lang, "*.jpg")) + glob.glob(os.path.join(shots, lang, "*.png")))
        feat = os.path.exists(os.path.join(ROOT, "media", "store", f"feature_{lang}.png"))
        status = "PASS" if n >= 2 and feat else ("WARN" if lang not in ("tr", "en") else "FAIL")
        report(status, f"store graphics [{lang}]", f"{n} screenshots, feature graphic {'yes' if feat else 'no'}")
    listing = open(os.path.join(ROOT, "docs", "STORE_LISTING.md")).read()
    long_ok = all(len(m) <= 4000 for m in re.findall(r"\*\*(?:Uzun|Long|Larga|Longa|Panjang|विस्तृत|Lang|詳しい説明):\*\*(.*?)(?=\n## |\n---)", listing, re.S))
    report("PASS" if long_ok else "FAIL", "long descriptions ≤ 4000 characters")


def check_no_secrets() -> None:
    tracked = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True).stdout.split()
    bad = [f for f in tracked if re.search(r"(keystore|\.jks$|google-services\.json|secrets/|\.env$)", f)]
    report("PASS" if not bad else "FAIL", "no keys or secrets tracked by git", ", ".join(bad))


def main() -> None:
    online = "--online" in sys.argv
    cfg = check_platform_config()
    check_privacy(cfg, online)
    check_preset()
    check_aab()
    check_i18n()
    check_listing_assets()
    check_no_secrets()
    print(f"\n{results.count('PASS')} PASS, {results.count('WARN')} WARN, {results.count('FAIL')} FAIL")
    sys.exit(1 if "FAIL" in results else 0)


if __name__ == "__main__":
    main()
