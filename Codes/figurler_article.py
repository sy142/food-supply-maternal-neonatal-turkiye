import os
import re
import sys
import textwrap
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle
from matplotlib.ticker import FixedLocator, NullLocator, FuncFormatter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figur_stili as fs
import figurler as F

KOK = fs.KOK
FV = Path(os.environ["FIGUR_VERI"]) / "figur_verileri" / "article" if os.environ.get("FIGUR_VERI") else KOK / "R_Data ve Python Data" / "figur_verileri" / "article"
CIKTI = Path(os.environ["FIGUR_CIKTI"]) / "article" if os.environ.get("FIGUR_CIKTI") else KOK / "Figures" / "article"
EK = fs.ETIKET["article"]
EF = EK["figur"]
W = F.W_CM

GOSTERIM = [("tahil", ["tahil"]), ("mv", ["sebze", "meyve"]), ("bitki", ["nisastali_kok", "baklagil", "kuruyemis", "yagli_tohum"]),
            ("seker", ["seker"]), ("yag", ["bitkisel_yag"]), ("sut", ["sut"]), ("et", ["et"]),
            ("hay", ["sakatat", "hayvansal_yag", "yumurta", "balik"]), ("diger", ["diger"])]
BANT_RENK = {"tahil": "#EBD3A0", "mv": "#DDA800", "bitki": "#B98B4E", "seker": "#F2A93B", "yag": "#E06C0A",
             "sut": "#C7301F", "et": "#8E1226", "hay": "#560A1B", "diger": "#BDBAB7"}
SEBZE_RAMPA = ["#03403F", "#0A6B68", "#2E9C96", "#8CCFC9", "#DDF1EE"]
MEYVE_RAMPA = ["#7A2A05", "#C0510A", "#EE8A2E", "#F8C38A", "#FDEBD6"]
EGT_SEBZE = {1: "#2E9C96", 2: "#1D625F", 3: "#022B2A"}
EGT_MEYVE = {1: "#D57229", 2: "#974715", 3: "#5C1E02"}
EGT_ISARET = {1: "o", 2: "s", 3: "D"}
SEBZE_RENK = "#0A6B68"
MEYVE_RENK = "#C0510A"
SIKLIK = ["her_gun", "h4_6", "h1_3", "h_az", "hic"]
YILLAR = [2014, 2016, 2019, 2022, 2025]
YAS_YIL = [2008, 2014, 2025]
TABAN = 2019
YAS_RENK = {2008: "#C76BAE", 2014: "#8C1470", 2025: "#3D0630"}
YAS_ISARET = {2008: "o", 2014: "s", 2025: "D"}


def oku(ad):
    return pd.read_csv(FV / ad, encoding="utf-8-sig")


def tuval(H):
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    ar = fig.add_axes([0, 0, 1, 1], zorder=20)
    ar.set_xlim(0, W)
    ar.set_ylim(0, H)
    ar.axis("off")
    ar.set_autoscale_on(False)
    ar.patch.set_alpha(0)
    return fig, ar


def baslik(ar, harf, x_harf, x, y, metin):
    F.yazi(ar, x_harf, y, fs.panel_metni(harf), ha="left", va="baseline", fontsize=fs.YAZI_PANEL)
    F.yazi(ar, x, y, metin, ha="left", va="baseline", fontsize=fs.YAZI)


def cm_y(ax, v, y0, h):
    a, b = ax.get_ylim()
    return y0 + (v - a) / (b - a) * h


def cm_x(ax, v, x0, w):
    a, b = ax.get_xlim()
    return x0 + (v - a) / (b - a) * w


def yil_ekseni(ax, yillar, yazili, a, b):
    ax.set_xlim(a, b)
    ax.xaxis.set_major_locator(FixedLocator(yillar))
    ax.xaxis.set_minor_locator(NullLocator())
    ax.xaxis.set_major_formatter(FuncFormatter(lambda v, p: str(int(round(v))) if int(round(v)) in yazili else ""))
    for v in yillar:
        ax.axvline(v, color="white", lw=0.5, zorder=0.6)


def uc_yazilari(ar, ogeler, x_cm, bosluk=0.30):
    ogeler = sorted(ogeler, key=lambda o: o["y"])
    satir = 0.27
    ys = [o["y"] for o in ogeler]
    yuk = [satir * (o["ad"].count("\n") + 1) for o in ogeler]
    for _ in range(400):
        degisti = False
        for i in range(1, len(ys)):
            gerek = (yuk[i] + yuk[i - 1]) / 2 + bosluk - satir
            if ys[i] - ys[i - 1] < gerek - 1e-6:
                f = (gerek - (ys[i] - ys[i - 1])) / 2
                ys[i] += f
                ys[i - 1] -= f
                degisti = True
        if not degisti:
            break
    for o, y in zip(ogeler, ys):
        kayik = abs(y - o["y"]) > 0.03
        x = x_cm + (0.22 if kayik else 0.0)
        if kayik:
            ar.plot([x_cm - 0.08, x - 0.05], [o["y"], y], color=fs.S["ikincil"], lw=0.3, zorder=2)
            F.cizgi_kaydet(ar, [x_cm - 0.08, x - 0.05], [o["y"], y], 0.01)
        F.yazi(ar, x, y, o["ad"], ha="left", va="center", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=o["renk"], linespacing=1.05)


def gosterim_serisi(d):
    out = {}
    for k, uyeler in GOSTERIM:
        out[k] = d[d["grup"].isin(uyeler)].groupby("yil")["kcal"].sum().sort_index()
    return out


def figure_a1(klasor=CIKTI, ad="Figure1"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    H = 10.9
    fig, ar = tuval(H)
    y_ = oku("fig1_bilesim_yillik.csv")
    dg = oku("fig1_degisim.csv").set_index("grup")
    ob = oku("fig1_obezite_fv.csv")
    seri = gosterim_serisi(y_)
    yillar = seri["tahil"].index.values
    toplam = y_[y_["grup"] == "toplam"].set_index("yil")["kcal"].sort_index()
    if not np.allclose(sum(seri[k] for k, _ in GOSTERIM).values, toplam.values, atol=1e-6):
        raise RuntimeError("Figure 1: gösterim grupları toplamı vermiyor")

    xa, wa, ya, ha = 1.25, 7.9, 4.65, 5.2
    ax = F.eksen_cm(fig, xa, ya, wa, ha, H)
    alt = np.zeros(len(yillar))
    for k, _ in GOSTERIM:
        ust = alt + seri[k].values
        ax.fill_between(yillar, alt, ust, color=BANT_RENK[k], lw=0, zorder=1.2)
        ax.plot(yillar, ust, color="white", lw=0.45, zorder=1.3)
        alt = ust
    ax.set_ylim(0, 4400)
    ax.yaxis.set_major_locator(FixedLocator([0, 1000, 2000, 3000, 4000]))
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    yil_ekseni(ax, list(range(1990, 2024)), set(), 1989.4, 2023.6)
    ax.xaxis.set_major_locator(FixedLocator(list(range(1990, 2021, 10))))
    ax.xaxis.set_minor_locator(FixedLocator(list(range(1990, 2024))))
    ax.set_xticklabels([])
    ax.axvline(2010, color=ink, lw=0.55, zorder=1.6)
    F.cizgi_kaydet(ax, [2010, 2010], [0, 4400], 0.01)
    F.yazi(ax, 2010.45, 140, EF["olay_fbs"], ha="left", va="bottom", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
    for yl, hz in ((1990, "left"), (2023, "right")):
        F.yazi(ax, yl, toplam.loc[yl] + 70, fs.sayi(toplam.loc[yl], 0), ha=hz, va="bottom", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=ink)
    baslik(ar, "a", 0.40, xa, ya + ha + 0.35, EF["enerji"])

    xc, yc, hc = xa, 0.87, 2.73
    axc = F.eksen_cm(fig, xc, yc, wa, hc, H)
    o = ob.sort_values("yil")
    c = s["seri"]["OBF"]
    F.bant(axc, o["yil"], o["OBF_alt"], o["OBF_ust"], c, z=1.5)
    F.veri_cizgisi(axc, o["yil"].values, o["OBF"].values, "OBF", renk_=c)
    axc.plot([o["yil"].iloc[-1]], [o["OBF"].iloc[-1]], marker="o", ms=fs.ISARET_BOY + 0.6, color=c, mec="white", mew=0.45, zorder=5, clip_on=False)
    axc.set_ylim(24, 41)
    axc.yaxis.set_major_locator(FixedLocator([25, 30, 35, 40]))
    axc.yaxis.set_major_formatter(fs.bicimleyici(0))
    yil_ekseni(axc, list(range(1990, 2021, 10)), {1990, 2000, 2010, 2020}, 1989.4, 2023.6)
    axc.xaxis.set_minor_locator(FixedLocator(list(range(1990, 2024))))
    F.yazi(ar, cm_x(axc, 2023, xc, wa) + 0.22, cm_y(axc, o["OBF"].iloc[-1], yc, hc), fs.sayi(o["OBF"].iloc[-1], 1), ha="left", va="center", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.yazi_tonu_bul(c, s["zemin"]))
    baslik(ar, "c", 0.40, xc, yc + hc + 0.35, EF["obez"])

    xb, wb, yb, hb = 13.0, 3.9, 0.87, 8.0
    axb = F.eksen_cm(fig, xb, yb, wb, hb, H)
    sira = [k for k, _ in GOSTERIM]
    d1 = {k: dg.loc[uyeler, "d1"].sum() for k, uyeler in GOSTERIM}
    d2 = {k: dg.loc[uyeler, "d2"].sum() for k, uyeler in GOSTERIM}
    x0b = min(min(d1.values()), min(d2.values()))
    x1b = max(max(d1.values()), max(d2.values()))
    a_ = np.floor((x0b - 25) / 100) * 100
    b_ = np.ceil((x1b + 25) / 100) * 100
    axb.set_xlim(a_ - 15, b_ + 15)
    axb.set_ylim(-0.6, len(sira) - 0.4)
    axb.grid(axis="y", visible=False)
    axb.grid(axis="x", color="white", lw=0.5)
    axb.xaxis.set_major_locator(FixedLocator(list(np.arange(a_, b_ + 1, 100))))
    axb.xaxis.set_major_formatter(fs.bicimleyici(0))
    axb.yaxis.set_major_locator(NullLocator())
    axb.axvline(0, color=ink, lw=0.6, zorder=3)
    yuk = 0.30
    for i, k in enumerate(sira):
        c = BANT_RENK[k]
        kenar = fs.ara_renk(c, ink, 0.25) if k in ("tahil", "diger") else c
        axb.add_patch(Rectangle((min(0, d1[k]), i + 0.03), abs(d1[k]), yuk, facecolor="white", edgecolor=kenar, lw=0.8, zorder=2))
        axb.add_patch(Rectangle((min(0, d2[k]), i - 0.03 - yuk), abs(d2[k]), yuk, facecolor=c, edgecolor=kenar, lw=0.5, zorder=2))
        yc_ = cm_y(axb, i, yb, hb)
        ar.add_patch(Rectangle((xb - 0.34, yc_ - 0.11), 0.22, 0.22, facecolor=c, edgecolor=kenar, lw=0.4, zorder=3))
        metin = "\n".join(textwrap.wrap(EF["gosterim"][k], 20))
        F.yazi(ar, xb - 0.45, yc_, metin, ha="right", va="center", fontsize=fs.YAZI_KUCUK, color=ink, linespacing=1.05)
    lx = xb
    for ly, dolgu, ad_ in ((yb + hb + 0.66, "white", EF["d1"]), (yb + hb + 0.30, s["ikincil"], EF["d2"])):
        ar.add_patch(Rectangle((lx, ly - 0.1), 0.36, 0.2, facecolor=dolgu, edgecolor=s["ikincil"], lw=0.7, zorder=3))
        F.yazi(ar, lx + 0.47, ly, ad_, ha="left", va="center", fontsize=fs.YAZI_KUCUK, color=ink)
    baslik(ar, "b", 9.45, 10.3, ya + ha + 0.35, EF["degisim"])
    F.denetim(fig, ad, kelime_ust=45)
    return fs.kaydet(fig, ad, klasor)


def bolunmus_cip(ar, x, y, c1, c2, w=0.36, h=0.22):
    ar.add_patch(Rectangle((x, y - h / 2), w / 2, h, facecolor=c1, edgecolor="none", zorder=3))
    ar.add_patch(Rectangle((x + w / 2, y - h / 2), w / 2, h, facecolor=c2, edgecolor="none", zorder=3))
    ar.add_patch(Rectangle((x, y - h / 2), w, h, facecolor="none", edgecolor=fs.S["ikincil"], lw=0.3, zorder=3.1))


def dagilim_paneli(fig, ar, d, besin, rampa, x0, y0, w, h, H):
    ax = F.eksen_cm(fig, x0, y0, w, h, H)
    ax.grid(axis="y", visible=False)
    ax.grid(axis="x", color="white", lw=0.5)
    ax.set_xlim(0, 100)
    ax.set_ylim(-0.55, len(YILLAR) - 0.45)
    ax.xaxis.set_major_locator(FixedLocator([0, 25, 50, 75, 100]))
    ax.xaxis.set_major_formatter(fs.bicimleyici(0))
    ax.yaxis.set_major_locator(FixedLocator(list(range(len(YILLAR)))))
    ax.set_yticklabels([str(y) for y in reversed(YILLAR)])
    ax.tick_params(axis="y", length=0, pad=3)
    for j, yil in enumerate(YILLAR):
        yy = len(YILLAR) - 1 - j
        x = 0.0
        r = d[(d["besin"] == besin) & (d["dalga"] == yil)].set_index("kat")
        if abs(r["yuzde"].sum() - 100) > 1e-6:
            raise RuntimeError(f"Figure 2: {besin} {yil} toplamı 100 değil")
        for i, k in enumerate(SIKLIK):
            v = float(r.loc[k, "yuzde"])
            ax.add_patch(Rectangle((x, yy - 0.31), v, 0.62, facecolor=rampa[i], edgecolor="white", lw=0.4, zorder=2))
            if k == "her_gun":
                F.yazi(ax, x + v / 2, yy, fs.sayi(v, 1), ha="center", va="center", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color="white", serbest=False)
            x += v
        ax.add_patch(Rectangle((0, yy - 0.31), 100, 0.62, facecolor="none", edgecolor=rampa[2], lw=0.45, zorder=2.2))
    return ax


def egitim_paneli(fig, ar, d, besin, renkler, x0, y0, w, h, H):
    ax = F.eksen_cm(fig, x0, y0, w, h, H)
    ax.set_ylim(0, 80)
    ax.yaxis.set_major_locator(FixedLocator([0, 20, 40, 60, 80]))
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    yil_ekseni(ax, YILLAR, set(YILLAR), 2013.0, 2026.0)
    ogeler = []
    for e, kay in ((1, -0.22), (2, 0.0), (3, 0.22)):
        r = d[(d["besin"] == besin) & (d["egt"] == e)].sort_values("dalga")
        x = r["dalga"].values + kay
        c = renkler[e]
        ax.vlines(x, r["alt"], r["ust"], color=c, lw=0.8, zorder=2.5)
        ax.plot(x, r["yuzde"], color="white", lw=fs.CIZGI_KILIF, zorder=2.6)
        ax.plot(x, r["yuzde"], color=c, lw=1.1, zorder=2.7)
        ax.plot(x, r["yuzde"], ls="none", marker=EGT_ISARET[e], ms=3.4 if e != 3 else 3.0, mfc=c, mec="white", mew=0.4, zorder=3)
        F.cizgi_kaydet(ax, x, r["yuzde"].values, 0.02)
        ogeler.append({"y": cm_y(ax, float(r["yuzde"].iloc[-1]), y0, h), "ad": EF["egitim"][str(e)], "renk": fs.yazi_tonu_bul(c, fs.S["zemin"])})
    uc_yazilari(ar, ogeler, cm_x(ax, 2025.6, x0, w), bosluk=0.30)
    return ax


def figure_a2(klasor=CIKTI, ad="Figure2"):
    fs.stil_uygula()
    s = fs.S
    H = 11.8
    fig, ar = tuval(H)
    d = oku("fig2_dagilim.csv")
    e = oku("fig2_egitim.csv")
    wt, ht, yt = 6.8, 3.85, 6.75
    xs = (1.45, 10.1)
    dagilim_paneli(fig, ar, d, "sebze", SEBZE_RAMPA, xs[0], yt, wt, ht, H)
    dagilim_paneli(fig, ar, d, "meyve", MEYVE_RAMPA, xs[1], yt, wt, ht, H)
    baslik(ar, "a", xs[0] - 1.05, xs[0], yt + ht + 0.35, EF["sebze_dagilim"])
    baslik(ar, "b", xs[1] - 1.05, xs[1], yt + ht + 0.35, EF["meyve_dagilim"])
    ly = 5.72
    parcalar = []
    for i, k in enumerate(SIKLIK):
        parcalar.append((i, EF["siklik"][k], F.genislik(ar, EF["siklik"][k], fontsize=fs.YAZI_KUCUK)))
    toplam = sum(0.36 + 0.12 + g for _, _, g in parcalar) + 0.45 * (len(parcalar) - 1)
    x = (W - toplam) / 2
    for i, t, g in parcalar:
        bolunmus_cip(ar, x, ly, SEBZE_RAMPA[i], MEYVE_RAMPA[i])
        F.yazi(ar, x + 0.48, ly, t, ha="left", va="center", fontsize=fs.YAZI_KUCUK, color=s["murekkep"])
        x += 0.36 + 0.12 + g + 0.45
    wb, hb, yb = 4.8, 3.65, 0.85
    egitim_paneli(fig, ar, e, "sebze", EGT_SEBZE, xs[0], yb, wb, hb, H)
    egitim_paneli(fig, ar, e, "meyve", EGT_MEYVE, xs[1], yb, wb, hb, H)
    baslik(ar, "c", xs[0] - 1.05, xs[0], yb + hb + 0.35, EF["sebze_gunluk"])
    baslik(ar, "d", xs[1] - 1.05, xs[1], yb + hb + 0.35, EF["meyve_gunluk"])
    F.denetim(fig, ad, kelime_ust=50)
    return fs.kaydet(fig, ad, klasor)


def figure_a3(klasor=CIKTI, ad="Figure3"):
    fs.stil_uygula()
    s = fs.S
    H = 11.9
    fig, ar = tuval(H)
    az = oku("fig3_arz.csv").set_index("yil")
    g = oku("fig3_gunluk_std.csv")
    do = oku("fig3_dogum_obezite.csv").sort_values("dalga")
    dt = oku("fig3_dogum_tuketim.csv")
    yo = oku("fig3_yas_ozgu.csv")
    xa, wa, y0, h = 1.3, 4.45, 6.13, 4.6
    ax = F.eksen_cm(fig, xa, y0, wa, h, H)
    ax.set_ylim(48, 146)
    ax.yaxis.set_major_locator(FixedLocator([60, 80, 100, 120, 140]))
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    yil_ekseni(ax, YILLAR, set(YILLAR), 2013.0, 2026.0)
    ax.axhline(100, color=s["ikincil"], lw=0.6, ls=(0, (3, 2)), zorder=1.4)
    F.cizgi_kaydet(ax, [2013, 2026], [100, 100], 0.01)
    ogeler = []
    for besin, c, ad_ in (("sebze", SEBZE_RENK, EF["sebze_arz"]), ("meyve", MEYVE_RENK, EF["meyve_arz"])):
        arz_e = 100 * az[besin] / az.loc[TABAN, besin]
        son = float(arz_e.iloc[-1])
        ax.plot(arz_e.index, arz_e.values, color="white", lw=fs.CIZGI_KILIF, zorder=2.2)
        ax.plot(arz_e.index, arz_e.values, color=c, lw=1.1, ls=(0, (3.2, 1.4)), zorder=2.3)
        F.cizgi_kaydet(ax, arz_e.index.values, arz_e.values, 0.02)
        ax.plot([2024.2, 2025.45], [son] * 2, color=fs.S["ikincil"], lw=0.3, ls=(0, (1.5, 1.5)), zorder=2)
        F.cizgi_kaydet(ax, [2024.2, 2025.45], [son] * 2, 0.01)
        ogeler.append({"y": cm_y(ax, son, y0, h), "ad": ad_, "renk": fs.yazi_tonu_bul(c, s["zemin"])})
    for besin, c, isr, ad_ in (("sebze", SEBZE_RENK, "o", EF["sebze_her_gun"]), ("meyve", MEYVE_RENK, "^", EF["meyve_her_gun"])):
        r = g[g["besin"] == besin].sort_values("dalga")
        e_ = 100 * r["yuzde"].values / float(r.loc[r["dalga"] == TABAN, "yuzde"].iloc[0])
        ax.plot(r["dalga"], e_, color="white", lw=fs.CIZGI_KILIF, zorder=2.6)
        ax.plot(r["dalga"], e_, color=c, lw=1.2, zorder=2.7)
        ax.plot(r["dalga"], e_, ls="none", marker=isr, ms=3.6, mfc=c, mec="white", mew=0.4, zorder=3)
        F.cizgi_kaydet(ax, r["dalga"].values, e_, 0.02)
        ogeler.append({"y": cm_y(ax, float(e_[-1]), y0, h), "ad": "\n".join(textwrap.wrap(ad_, 19)), "renk": fs.yazi_tonu_bul(c, s["zemin"])})
    uc_yazilari(ar, ogeler, cm_x(ax, 2025.6, xa, wa), bosluk=0.40)
    baslik(ar, "a", xa - 0.9, xa, y0 + h + 0.35, EF["endeks"])

    xb, wb = 9.2, 5.7
    axb = F.eksen_cm(fig, xb, y0, wb, h, H)
    axb.set_ylim(0, 70)
    axb.yaxis.set_major_locator(FixedLocator([0, 10, 20, 30, 40, 50, 60, 70]))
    axb.yaxis.set_major_formatter(fs.bicimleyici(0))
    dalgalar = [2008, 2010, 2012] + YILLAR
    yil_ekseni(axb, dalgalar, set(dalgalar), 2006.9, 2026.3)
    c = s["seri"]["OBF"]
    xo = do["dalga"].values - 0.4
    axb.vlines(xo, do["kal_alt"], do["kal_ust"], color=c, lw=0.8, zorder=2.5)
    axb.plot(xo, do["kal"], color="white", lw=fs.CIZGI_KILIF, zorder=2.6)
    axb.plot(xo, do["kal"], color=c, lw=1.2, zorder=2.7)
    axb.plot(xo, do["kal"], ls="none", marker="s", ms=3.4, mfc=c, mec="white", mew=0.4, zorder=3)
    F.cizgi_kaydet(axb, xo, do["kal"].values, 0.02)
    ogeler = [{"y": cm_y(axb, float(do["kal"].iloc[-1]), y0, h), "ad": EF["obez_kal"], "renk": fs.yazi_tonu_bul(c, s["zemin"])}]
    for besin, c2, isr, ad_, kay in (("sebze", SEBZE_RENK, "o", EF["sebze_her_gun"], 0.0), ("meyve", MEYVE_RENK, "^", EF["meyve_her_gun"], 0.4)):
        r = dt[dt["besin"] == besin].sort_values("dalga")
        xr = r["dalga"].values + kay
        axb.vlines(xr, r["alt"], r["ust"], color=c2, lw=0.8, zorder=2.5)
        axb.plot(xr, r["yuzde"], color="white", lw=fs.CIZGI_KILIF, zorder=2.6)
        axb.plot(xr, r["yuzde"], color=c2, lw=1.2, zorder=2.7)
        axb.plot(xr, r["yuzde"], ls="none", marker=isr, ms=3.6, mfc=c2, mec="white", mew=0.4, zorder=3)
        F.cizgi_kaydet(axb, xr, r["yuzde"].values, 0.02)
        ogeler.append({"y": cm_y(axb, float(r["yuzde"].iloc[-1]), y0, h), "ad": "\n".join(textwrap.wrap(ad_, 19)), "renk": fs.yazi_tonu_bul(c2, s["zemin"])})
    uc_yazilari(ar, ogeler, cm_x(axb, 2025.95, xb, wb), bosluk=0.40)
    baslik(ar, "b", xb - 0.9, xb, y0 + h + 0.35, EF["dogum"])

    gruplar = yo[yo["dalga"] == YAS_YIL[0]]["yas_grup"].tolist()
    xc, y0c, hc = xa, 1.23, 3.6
    wc = xb + wb - xc
    axc = F.eksen_cm(fig, xc, y0c, wc, hc, H)
    axc.set_xlim(-0.5, len(gruplar) - 0.5)
    axc.xaxis.set_major_locator(FixedLocator(list(range(len(gruplar)))))
    axc.xaxis.set_minor_locator(NullLocator())
    axc.xaxis.set_major_formatter(FuncFormatter(lambda v, p: gruplar[int(round(v))] if 0 <= int(round(v)) < len(gruplar) else ""))
    for i in range(len(gruplar)):
        axc.axvline(i, color="white", lw=0.5, zorder=0.6)
    axc.set_ylim(0, 70)
    axc.yaxis.set_major_locator(FixedLocator([0, 10, 20, 30, 40, 50, 60, 70]))
    axc.yaxis.set_major_formatter(fs.bicimleyici(0))
    for yil, kay in zip(YAS_YIL, (-0.2, 0.0, 0.2)):
        r = yo[yo["dalga"] == yil].set_index("yas_grup").loc[gruplar]
        xr = np.arange(len(gruplar)) + kay
        c3 = YAS_RENK[yil]
        axc.vlines(xr, r["alt"], r["ust"], color=c3, lw=0.8, zorder=2.5)
        axc.plot(xr, r["yuzde"], color="white", lw=fs.CIZGI_KILIF, zorder=2.6)
        axc.plot(xr, r["yuzde"], color=c3, lw=1.1, zorder=2.7)
        axc.plot(xr, r["yuzde"], ls="none", marker=YAS_ISARET[yil], ms=3.4 if yil != 2025 else 3.0, mfc=c3, mec="white", mew=0.4, zorder=3)
        F.cizgi_kaydet(axc, xr, r["yuzde"].values, 0.02)
    lx = xc + wc + 0.35
    for i, yil in enumerate(YAS_YIL[::-1]):
        c3 = YAS_RENK[yil]
        ly = y0c + hc - 0.3 - i * 0.42
        ar.plot([lx, lx + 0.45], [ly, ly], color=c3, lw=1.1, zorder=3)
        ar.plot([lx + 0.225], [ly], ls="none", marker=YAS_ISARET[yil], ms=3.4 if yil != 2025 else 3.0, mfc=c3, mec="white", mew=0.4, zorder=3.1)
        F.cizgi_kaydet(ar, [lx, lx + 0.45], [ly, ly], 0.02)
        F.yazi(ar, lx + 0.6, ly, str(yil), ha="left", va="center", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.yazi_tonu_bul(c3, s["zemin"]))
    F.yazi(ar, xc + wc / 2, y0c - 0.72, EF["yas_ekseni"], ha="center", va="center", fontsize=fs.YAZI_KUCUK, color=s["murekkep"])
    baslik(ar, "c", xc - 0.9, xc, y0c + hc + 0.35, EF["yas_ozgu_obez"])
    F.denetim(fig, ad, kelime_ust=50)
    return fs.kaydet(fig, ad, klasor)


ALTYAZI = {
    "Figure1": "Figure 1. Dietary energy supply by food group and obesity in women, Türkiye, 1990–2023. (a) Energy supply (kcal/capita/day) by food group, FAO food balance sheets; values before 2010 rescaled to the current methodology; the totals printed at the ends are single-year values for 1990 and 2023. (b) Change in supply between three-year means, 1990–1992 to 2010–2012 (open bars) and 2010–2012 to 2021–2023 (filled bars), as in Table 1; other plant foods, starchy roots, pulses, tree nuts and oil crops; other items, the part of the total not assigned to a group. (c) Age-standardized obesity in women aged 20 years or older (NCD-RisC), with 95% credible interval.",
    "Figure2": "Figure 2. Frequency of eating vegetables or salad and fruit, women aged 15–49 years, Türkiye Health Survey 2014–2025. (a,b) Age-standardized distribution of the five response options; the number in each bar is the percentage eating the food every day (once a day or more). (c,d) Age-standardized percentage eating the food every day by education, from the survey-weighted logistic model, with 95% CI. The main comparison is 2019–2025. Changes in the questions and fieldwork are described in Section 2.4.",
    "Figure3": "Figure 3. Food supply, eating vegetables or salad and fruit every day, and obesity related to births, Türkiye, 2008–2025. (a) Supply of vegetables and of fruit by weight per person (FAO, 2014–2024; dashed lines) and the age-standardized percentage of women aged 15–49 years eating vegetables or salad or fruit every day (solid lines), each as an index with 2019 = 100. (b) Calibrated obesity and the percentages eating vegetables or salad and fruit every day, per 100 live births: age-specific estimates weighted by births to mothers in each five-year age group, assuming that mothers resemble women of the same age in the same survey; 95% CI from the calibration bootstrap for obesity and from the survey design for consumption. (c) Calibrated obesity by five-year age group of women aged 15–49 years in 2008, 2014 and 2025, with 95% CI from the calibration bootstrap. Question and method changes are described in Section 2.4, and consumption is shown from 2014 because the questions of 2008–2012 offered six response options.",
}


def altyazi_md(t):
    t = re.sub(r"^(Figure [0-9]+\.)", r"**\1**", t)
    return re.sub(r"\(([a-d])(?:,([a-d]))?\)", lambda m: "(**" + m.group(1) + "**" + (", **" + m.group(2) + "**" if m.group(2) else "") + ")", t)



if __name__ == "__main__":
    f = {"1": figure_a1, "2": figure_a2, "3": figure_a3}
    hangi = sys.argv[1:] or list(f)
    for h in hangi:
        ad = f"Figure{h}"
        f[h](klasor=CIKTI, ad=ad)
        print("yazıldı:", ad, F.OZET.get(ad, ""))
    if not sys.argv[1:]:
        CIKTI.mkdir(parents=True, exist_ok=True)
        (CIKTI / "figur_altyazilari_article.md").write_text("\n\n".join(altyazi_md(ALTYAZI[k]) for k in ALTYAZI) + "\n", encoding="utf-8")
    for u in fs.UYARILAR:
        print("UYARI:", u)
