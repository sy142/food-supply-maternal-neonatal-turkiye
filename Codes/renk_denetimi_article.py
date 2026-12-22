import csv
import itertools
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figur_stili as fs
import renk_denetimi as R
import figurler_article as K

HEDEF = K.CIKTI / "renk_denetimi"


def ciftler():
    satir = []
    sira = [k for k, _ in K.GOSTERIM]
    for a, b in zip(sira[:-1], sira[1:]):
        satir.append(("Figure 1a adjacent bands", f"{a}–{b}", R.olc(K.BANT_RENK[a], K.BANT_RENK[b]), "stack order+white separator+chip next to label in 1b"))
    for besin, renkler in (("vegetables", K.EGT_SEBZE), ("fruit", K.EGT_MEYVE)):
        for x, y in itertools.combinations(renkler, 2):
            satir.append((f"Figure 2 education, {besin}", f"{x}–{y}", R.olc(renkler[x], renkler[y]), "marker shape+direct label"))
    seri = {"vegetables": K.SEBZE_RENK, "fruit": K.MEYVE_RENK, "obesity": fs.S["seri"]["OBF"], "FV supply": fs.S["seri"]["FV"]}
    for x, y in itertools.combinations(seri, 2):
        satir.append(("Figure 3 series", f"{x}–{y}", R.olc(seri[x], seri[y]), "marker shape+direct label"))
    satir.append(("Figure 2a–b paired ramps", "vegetable–fruit every day", R.olc(K.SEBZE_RAMPA[0], K.MEYVE_RAMPA[0]), "own panel"))
    for x, y in itertools.combinations(K.YAS_RENK, 2):
        satir.append(("Figure 3c survey years", f"{x}–{y}", R.olc(K.YAS_RENK[x], K.YAS_RENK[y]), "marker shape+legend"))
    return satir


def rampalar():
    satir = []
    for ad, renkler in (("Figure 2a vegetable ramp (5 tones)", K.SEBZE_RAMPA), ("Figure 2b fruit ramp (5 tones)", K.MEYVE_RAMPA),
                        ("Figure 2c education, vegetables", list(K.EGT_SEBZE.values())), ("Figure 2d education, fruit", list(K.EGT_MEYVE.values())),
                        ("Figure 3c survey years", [K.YAS_RENK[y] for y in K.YAS_YIL])):
        d = {k: min(R.fark(a, b, k) for a, b in zip(renkler[:-1], renkler[1:])) for k in R.KOSULLAR}
        L = [float(R.gri(fs.hex_rgb(c))) for c in renkler]
        d["greyscale"] = float(np.min(np.abs(np.diff(L))))
        tek = bool(np.all(np.diff(L) < 0) or np.all(np.diff(L) > 0))
        satir.append(("ramp", ad, d, ("monotone lightness+" if tek else "NOT monotone+") + "category order"))
    return satir


def kontrastlar():
    s = fs.S
    satir = []
    for ad, c in (("2a every day bar", K.SEBZE_RAMPA[0]), ("2b every day bar", K.MEYVE_RAMPA[0])):
        satir.append(("text", f"white value on {ad}", "#FFFFFF", c, fs.kontrast("#FFFFFF", c), R.ESIK_YAZI, ""))
    cizgiler = {**{f"2c education {k}": v for k, v in K.EGT_SEBZE.items()}, **{f"2d education {k}": v for k, v in K.EGT_MEYVE.items()},
                "Figure 3 vegetables": K.SEBZE_RENK, "Figure 3 fruit": K.MEYVE_RENK, "1c/Figure 3 obesity": s["seri"]["OBF"], **{f"3c {y}": c for y, c in K.YAS_RENK.items()}}
    for ad, c in cizgiler.items():
        satir.append(("object", f"{ad} line", c, s["kagit"], fs.kontrast(c, s["kagit"]), R.ESIK_NESNE, ""))
        yt = fs.yazi_tonu_bul(c, s["zemin"])
        satir.append(("text", f"{ad} end label", yt, s["zemin"], fs.kontrast(yt, s["zemin"]), R.ESIK_YAZI, ""))
    for ad, rampa in (("2a", K.SEBZE_RAMPA), ("2b", K.MEYVE_RAMPA)):
        for i, c in enumerate(rampa):
            satir.append(("object", f"{ad} slice {i + 1} on background", c, s["zemin"], fs.kontrast(c, s["zemin"]), 1.0, "bar outlined in a mid tone; slices separated by white lines"))
    for k in K.BANT_RENK:
        satir.append(("object", f"1b chip {k}", K.BANT_RENK[k], s["zemin"], fs.kontrast(K.BANT_RENK[k], s["zemin"]), 1.0, "outlined chip; label in ink"))
    return satir


if __name__ == "__main__":
    HEDEF.mkdir(parents=True, exist_ok=True)
    farklar = ciftler() + rampalar()
    kont = kontrastlar()
    sayim = {"ok": 0, "weak, redundant": 0, "WEAK": 0}
    with open(HEDEF / "renk_denetimi_article.csv", "w", encoding="utf-8", newline="") as f:
        yaz = csv.writer(f, lineterminator="\n")
        yaz.writerow(["tur", "oge", "normal", "deuteranopia", "protanopia", "tritanopia", "greyscale_dL", "yedek_kodlama", "en_zayif", "durum"])
        for g, ad, d, yedek in farklar:
            zayif, durum = R.durum_yaz(d, yedek)
            sayim[durum.split(":")[0]] += 1
            yaz.writerow([g, ad] + [f"{d[k]:.1f}" for k in (*R.KOSULLAR, "greyscale")] + [yedek, zayif, durum])
            print(f"{g:38s} {ad:36s} {d['normal']:6.1f} {d['deuteranopia']:6.1f} {d['protanopia']:6.1f} {d['tritanopia']:6.1f} {d['greyscale']:5.1f}  {durum}")
    with open(HEDEF / "kontrast_article.csv", "w", encoding="utf-8", newline="") as f:
        yaz = csv.writer(f, lineterminator="\n")
        yaz.writerow(["tur", "oge", "on", "zemin", "kontrast", "esik", "not", "durum"])
        for tur, ad, on, zemin, k, esik, nt in kont:
            yaz.writerow([tur, ad, on, zemin, f"{k:.2f}", esik, nt, "ok" if k >= esik else "LOW"])
    dusuk = [r for r in kont if r[4] < r[5]]
    for tur, ad, on, zemin, k, esik, nt in dusuk:
        print(f"LOW {tur:7s} {ad:34s} {on} on {zemin} {k:5.2f} (< {esik}) {nt}")
    islenen = []
    for ad in ("Figure1", "Figure2", "Figure3"):
        p = K.CIKTI / f"{ad}.png"
        if p.exists():
            R.goruntu_simule(p, HEDEF)
            islenen.append(ad)
    print(f"pairs: {sayim['ok']} ok, {sayim['weak, redundant']} weak with redundant coding, {sayim['WEAK']} weak without redundancy (threshold {R.ESIK_FARK} in CAM02-UCS)")
    print(f"contrast rows: {len(kont)}, below threshold: {len(dusuk)}")
    print(f"simulated images ({', '.join(islenen) or 'none'}): {HEDEF}")
    sys.exit(1 if sayim["WEAK"] or dusuk else 0)
