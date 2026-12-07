import csv
import itertools
import os
import sys
from pathlib import Path

import numpy as np
from colorspacious import cspace_convert
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figur_stili as fs

Image.MAX_IMAGE_PIXELS = None
FIGURLER = Path(os.environ["FIGUR_CIKTI"]) if os.environ.get("FIGUR_CIKTI") else fs.KOK / "Figures"
HEDEF = FIGURLER / "renk_denetimi"
TUM_DUGUMLER = "Figures 1 and 3 (all nodes)"
GRUPLAR = {"Figure 2a": ["DES", "SFE", "ASP", "FV"], "Figure 2b": ["OBF", "ANE"], "Figure 2c": ["HDP", "MH"], "Figure 2d": ["NEO", "PTB", "GDP"],
           "Figure S1": ["OBF", "ANE", "GDP"], TUM_DUGUMLER: list(fs.SERI_AILE)}
KAYNAKLAR = ["DES", "SFE", "ASP", "FV", "OBF", "ANE"]
KOSULLAR = {"normal": None, "deuteranopia": {"name": "sRGB1+CVD", "cvd_type": "deuteranomaly", "severity": 100},
            "protanopia": {"name": "sRGB1+CVD", "cvd_type": "protanomaly", "severity": 100},
            "tritanopia": {"name": "sRGB1+CVD", "cvd_type": "tritanomaly", "severity": 100}}
TUM_FIGURLER = ("Figure1", "Figure2", "Figure3", "Figure4", "FigureS1", "FigureS2", "FigureS3")
ESIK_FARK = 10.0
ESIK_NESNE = 3.0
ESIK_YAZI = 4.5


def simule(rgb, kosul):
    if KOSULLAR[kosul] is None:
        return np.clip(rgb, 0, 1)
    return np.clip(cspace_convert(rgb, KOSULLAR[kosul], "sRGB1"), 0, 1)


def ucs(rgb):
    return cspace_convert(rgb, "sRGB1", "CAM02-UCS")


def gri(rgb):
    return cspace_convert(rgb, "sRGB1", "CIELab")[..., 0]


def fark(a, b, kosul):
    return float(np.linalg.norm(ucs(simule(fs.hex_rgb(a), kosul)) - ucs(simule(fs.hex_rgb(b), kosul))))


def olc(a, b):
    d = {k: fark(a, b, k) for k in KOSULLAR}
    d["greyscale"] = abs(float(gri(fs.hex_rgb(a)) - gri(fs.hex_rgb(b))))
    return d


def ciftler():
    s = fs.S
    satir = []
    for g, ks in GRUPLAR.items():
        for x, y in itertools.combinations(ks, 2):
            yedek = []
            if fs.ISARET[x] != fs.ISARET[y]:
                yedek.append("marker")
            if fs.SERI_AILE[x] != fs.SERI_AILE[y]:
                yedek.append("lane")
            if g == TUM_DUGUMLER and "ara" in (fs.SERI_AILE[x], fs.SERI_AILE[y]) and fs.SERI_AILE[x] != fs.SERI_AILE[y]:
                yedek.append("double outline")
            if g in ("Figure 2a", "Figure 2b", "Figure S1"):
                yedek.append("own panel")
            if "GDP" in (x, y) and g != TUM_DUGUMLER:
                yedek.append("dash")
            satir.append((g, f"{x}–{y}", olc(s["seri"][x], s["seri"][y]), "+".join(yedek) or "none"))
    for x, y in itertools.combinations(KAYNAKLAR, 2):
        yedek = "row position" + ("+lane" if fs.SERI_AILE[x] != fs.SERI_AILE[y] else "")
        satir.append(("Figure 3b value labels (dark source tones)", f"{x}–{y}", olc(fs.koyu(x), fs.koyu(y)), yedek))
    hx = lambda c: c if isinstance(c, str) else fs.rgb_hex(c)
    r = s["rampalar"]
    aile = {"primary": r["sonuc"][5], "secondary": r["sonuc"][3], "exploratory": r["ara"][3], "negative control": r["notr"][3]}
    for x, y in itertools.combinations(aile, 2):
        satir.append(("Figure 3a model families", f"{x}–{y}", olc(hx(aile[x]), hx(aile[y])), "marker shape"))
    satir.append(("Figure S1a obesity series", "OBF–OBF2049", olc(hx(s["seri"]["OBF"]), hx(fs.koyu("OBF"))), "dash+direct label"))
    s3 = {"M3 forward": s["seri"]["OBF"], "M3 reverse": fs.ara_renk(s["seri"]["OBF"], s["murekkep"], 0.25), "NK5": r["notr"][4]}
    for x, y in itertools.combinations(s3, 2):
        satir.append(("Figure S3 series", f"{x}–{y}", olc(hx(s3[x]), hx(s3[y])), "marker shape+line width"))
    return satir


def aileler():
    s = fs.S
    satir = []
    for x, y in itertools.combinations(["maruziyet", "ara", "sonuc", "notr"], 2):
        yedek = "lane position" + ("+double outline" if "ara" in (x, y) else "")
        satir.append(("families", f"{x}–{y}", olc(s["aile"][x], s["aile"][y]), yedek))
    return satir


def rampalar():
    satir = []
    kullanilan = {"ramp ara, steps 3–7 (ribbons)": ([fs.rampa_adim("ara", i) for i in range(3, 8)], "ribbon position"),
                  "ramp sonuc, steps 3–7 (ribbons)": ([fs.rampa_adim("sonuc", i) for i in range(3, 8)], "ribbon position"),
                  "ramp maruziyet, steps 3–7 (ribbons)": ([fs.rampa_adim("maruziyet", i) for i in range(3, 8)], "ribbon position"),
                  "ramp notr, steps 2–6 (guides)": ([fs.rampa_adim("notr", i) for i in range(2, 7)], "guides only"),
                  "Figure 4a cohorts (10 tones)": (fs.rampa_cizgi("ara", 10), "own panel+direct label"),
                  "Figure 4b, 4c, S2 age groups (7 tones)": (fs.yas_rampa(7), "direct label+own panel")}
    for ad, (renkler, yedek) in kullanilan.items():
        renkler = [c if isinstance(c, str) else fs.rgb_hex(c) for c in renkler]
        d = {k: min(fark(a, b, k) for a, b in zip(renkler[:-1], renkler[1:])) for k in KOSULLAR}
        L = [float(gri(fs.hex_rgb(c))) for c in renkler]
        d["greyscale"] = float(np.min(np.abs(np.diff(L))))
        tek = bool(np.all(np.diff(L) < 0) or np.all(np.diff(L) > 0))
        satir.append(("ramp", ad, d, ("monotone lightness+" if tek else "NOT monotone+") + yedek))
    return satir


def kiliflar():
    s = fs.S
    satir = []
    for k, c in s["kilif"].items():
        for diger, cd in s["seri"].items():
            if diger == k:
                continue
            d = olc(c, cd)
            satir.append(("sheath", f"{k} sheath–{diger}", d, "ok" if d["normal"] >= ESIK_FARK else "HATA"))
    return satir


def kontrastlar():
    s = fs.S
    satir = []
    for k, c in s["seri"].items():
        cizim = fs.kilif_rengi(k) if fs.kilifli(k) else c
        satir.append(("object", f"{k} mark", cizim, s["kagit"], fs.kontrast(cizim, s["kagit"]), ESIK_NESNE, "sheath" if fs.kilifli(k) else ""))
        satir.append(("object", f"{k} fill", c, s["kagit"], fs.kontrast(c, s["kagit"]), ESIK_NESNE, "sheathed" if fs.kilifli(k) else ""))
        satir.append(("text", f"{k} code on node", fs.ustu(c), c, fs.kontrast(fs.ustu(c), c), ESIK_YAZI, ""))
        satir.append(("text", f"{k} dark tone", fs.koyu(k), s["kagit"], fs.kontrast(fs.koyu(k), s["kagit"]), ESIK_YAZI, "spines, lane marks, end labels"))
        satir.append(("text", f"{k} dark tone", fs.koyu(k), s["zemin"], fs.kontrast(fs.koyu(k), s["zemin"]), ESIK_YAZI, "lane code"))
    for k, c in s.get("yazi_tonu", {}).items():
        satir.append(("text", f"{k} text tone", c, s["kagit"], fs.kontrast(c, s["kagit"]), ESIK_YAZI, ""))
    for k in s["bos_kenar"]:
        c = fs.bos_kenar(k)
        satir.append(("object", f"{k} hollow marker edge", c, s["kagit"], fs.kontrast(c, s["kagit"]), ESIK_NESNE, ""))
        satir.append(("object", f"{k} hollow marker edge", c, s["zemin"], fs.kontrast(c, s["zemin"]), ESIK_NESNE, ""))
    for ad, renkler, zemin_s2 in (("Figure 4a cohort", fs.rampa_cizgi("ara", 10), False), ("Figure 4b 4c S2 age group", fs.yas_rampa(7), True)):
        for i, c in enumerate(renkler):
            satir.append(("object", f"{ad} line tone {i + 1}", c, s["kagit"], fs.kontrast(c, s["kagit"]), ESIK_NESNE, "ramp line"))
            yt = fs.yazi_tonu_bul(c)
            satir.append(("text", f"{ad} label tone {i + 1}", yt, s["kagit"], fs.kontrast(yt, s["kagit"]), ESIK_YAZI, "ramp label"))
            if zemin_s2:
                yz = fs.yazi_tonu_bul(c, s["zemin"])
                satir.append(("text", f"Figure S2 panel label tone {i + 1}", yz, s["zemin"], fs.kontrast(yz, s["zemin"]), ESIK_YAZI, "ramp label"))
    zeminler = [("paper", s["kagit"]), ("white", s["zemin"])] + [(f"lane {a}", v) for a, v in s["aile_acik"].items()]
    for ad in ("murekkep", "ikincil"):
        for zemin_ad, z in zeminler:
            satir.append(("text", f"{ad} on {zemin_ad}", s[ad], z, fs.kontrast(s[ad], z), ESIK_YAZI, ""))
    for zemin_ad, z in zeminler:
        satir.append(("object", f"soluk on {zemin_ad}", s["soluk"], z, fs.kontrast(s["soluk"], z), ESIK_NESNE, "marks only"))
    return satir


def goruntu_bul(ad):
    for p in (FIGURLER / f"{ad}.png", FIGURLER / "Supplementary" / f"{ad}.png"):
        if p.exists():
            return p
    return None


def goruntu_simule(png, cikti_klasoru, gen=2055):
    im = Image.open(png).convert("RGB")
    im.thumbnail((gen, gen))
    x = np.asarray(im, dtype=float) / 255.0
    cikti_klasoru.mkdir(parents=True, exist_ok=True)
    for kosul in ("deuteranopia", "protanopia", "tritanopia"):
        y = simule(x, kosul)
        Image.fromarray((y * 255).round().astype(np.uint8)).save(cikti_klasoru / f"{png.stem}_{kosul}.png")
    Image.fromarray(np.clip(gri(x) / 100 * 255, 0, 255).round().astype(np.uint8)).save(cikti_klasoru / f"{png.stem}_greyscale.png")


def durum_yaz(d, yedek):
    zayif = min(KOSULLAR, key=lambda k: d[k])
    if d[zayif] >= ESIK_FARK:
        return zayif, "ok"
    return zayif, ("weak, redundant: " + yedek) if yedek != "none" else "WEAK"


def calistir(aday, goruntuler=TUM_FIGURLER):
    HEDEF.mkdir(parents=True, exist_ok=True)
    farklar = ciftler() + aileler() + rampalar()
    kilif = kiliflar()
    kont = kontrastlar()
    with open(HEDEF / "renk_denetimi.csv", "w", encoding="utf-8", newline="") as f:
        yaz = csv.writer(f, lineterminator="\n")
        yaz.writerow(["aday", "tur", "oge", "normal", "deuteranopia", "protanopia", "tritanopia", "greyscale_dL", "yedek_kodlama", "en_zayif", "durum"])
        for g, ad, d, yedek in farklar:
            zayif, durum = durum_yaz(d, yedek)
            yaz.writerow([aday, g, ad] + [f"{d[k]:.1f}" for k in (*KOSULLAR, "greyscale")] + [yedek, zayif, durum])
        for g, ad, d, durum in kilif:
            zayif = min(KOSULLAR, key=lambda k: d[k])
            yaz.writerow([aday, g, ad] + [f"{d[k]:.1f}" for k in (*KOSULLAR, "greyscale")] + ["marker + node position", zayif, durum])
    with open(HEDEF / "kontrast.csv", "w", encoding="utf-8", newline="") as f:
        yaz = csv.writer(f, lineterminator="\n")
        yaz.writerow(["aday", "tur", "oge", "on", "zemin", "kontrast", "esik", "not", "durum"])
        for tur, ad, on, zemin, k, esik, nt in kont:
            yaz.writerow([aday, tur, ad, on, zemin, f"{k:.2f}", esik, nt, "ok" if k >= esik else "LOW"])
    islenen = []
    for ad in goruntuler:
        p = goruntu_bul(ad)
        if p is not None:
            goruntu_simule(p, HEDEF)
            islenen.append(ad)
    return farklar, kont, kilif, islenen


if __name__ == "__main__":
    aday = sys.argv[1] if len(sys.argv) > 1 else fs.SECILEN
    if aday not in fs.ADAYLAR or fs.ADAYLAR[aday] is not fs.S:
        raise SystemExit(f"renk denetimi: '{aday}' adayı figur_stili.py içinde yok; kullanılabilir: {', '.join(fs.ADAYLAR)}")
    farklar, kont, kilif, islenen = calistir(aday)
    print(f"aday {aday} | palet {fs.S['ad']} | font {fs.S['font']}" if "ad" in fs.S else f"aday {aday} | font {fs.S['font']}")
    print(f"{'group':36s} {'pair':38s} normal deuter protan tritan  grey  status")
    sayim = {"ok": 0, "weak, redundant": 0, "WEAK": 0}
    for g, ad, d, yedek in farklar:
        zayif, durum = durum_yaz(d, yedek)
        sayim[durum.split(":")[0]] += 1
        print(f"{g:36s} {ad:38s} {d['normal']:6.1f} {d['deuteranopia']:6.1f} {d['protanopia']:6.1f} {d['tritanopia']:6.1f} {d['greyscale']:5.1f}  {durum}")
    dusuk = [(tur, ad, on, zemin, k, esik, nt) for tur, ad, on, zemin, k, esik, nt in kont if k < esik]
    for tur, ad, on, zemin, k, esik, nt in dusuk:
        print(f"LOW {tur:7s} {ad:28s} {on} on {zemin} {k:5.2f} (< {esik}) {nt}")
    yakin = {}
    for g, ad, d, durum in kilif:
        k = ad.split(" ")[0]
        if k not in yakin or d["normal"] < yakin[k][1]:
            yakin[k] = (ad, d["normal"])
    for ad, v in yakin.values():
        print(f"sheath, nearest identity: {ad} {v:.1f}")
    print(f"pairs: {sayim['ok']} ok, {sayim['weak, redundant']} weak with redundant coding, {sayim['WEAK']} weak without redundancy (threshold {ESIK_FARK} in CAM02-UCS)")
    print(f"contrast rows: {len(kont)}, below threshold: {len(dusuk)}")
    print(f"simulated images ({', '.join(islenen) or 'none'}): {HEDEF}")
    kotu = [ad for g, ad, d, durum in kilif if durum != "ok"]
    if kotu:
        print("HATA sheath:", "; ".join(kotu))
        if fs.KATI:
            raise SystemExit(1)
