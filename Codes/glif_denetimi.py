import json
import re
import sys
import unicodedata
from pathlib import Path

from fontTools.ttLib import TTFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figur_stili as fs

KOD = Path(__file__).resolve().parent


def metinler(v):
    if isinstance(v, str):
        yield v
    elif isinstance(v, dict):
        for x in v.values():
            yield from metinler(x)
    elif isinstance(v, list):
        for x in v:
            yield from metinler(x)


def karakterler():
    kume = set()
    for t in metinler(json.loads((KOD / "etiketler.json").read_text(encoding="utf-8"))):
        kume |= set(t)
    kaynak = "".join((KOD / f).read_text(encoding="utf-8") for f in ("figurler.py", "figur_stili.py", "figurler_article.py") if (KOD / f).exists())
    for m in re.finditer(r'"((?:[^"\\]|\\.)*)"', kaynak):
        kume |= set(m.group(1))
    kume |= set("0123456789.,()%=<>|+") | {fs.EKSI, fs.ENDASH}
    return {c for c in kume if ord(c) > 126}


def denetle():
    gerek = karakterler()
    sonuc = {}
    for dosya in fs.S["font_dosya"]:
        f = TTFont(fs.FONT_KLASORU / dosya)
        cmap = f.getBestCmap()
        eksik = sorted(c for c in gerek if ord(c) not in cmap)
        rakam = {f["hmtx"][cmap[ord(c)]][0] for c in "0123456789"}
        sonuc[dosya] = dict(eksik=eksik, tabular=len(rakam) == 1, eksi=0x2212 in cmap, tire=0x2013 in cmap, beta=0x03B2 in cmap)
    return gerek, sonuc


if __name__ == "__main__":
    gerek, sonuc = denetle()
    print("non-ASCII:", " ".join(f"{c}(U+{ord(c):04X} {unicodedata.name(c, '?')})" for c in sorted(gerek)))
    hata = False
    for dosya, r in sonuc.items():
        print(dosya, "| missing:", "".join(r["eksik"]) or "none", "| tabular digits:", r["tabular"], "| U+2212:", r["eksi"], "| U+2013:", r["tire"], "| beta:", r["beta"])
        hata |= bool(r["eksik"]) or not r["tabular"] or not r["eksi"] or not r["tire"]
    if hata:
        raise SystemExit("glif denetimi: eksik var")
    print("glif denetimi: 0 eksik")
