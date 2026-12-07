import os
import re
import sys
from pathlib import Path

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.text as mtext
from matplotlib.patches import FancyBboxPatch, Rectangle, Polygon, Circle
from matplotlib.path import Path as MPath
from matplotlib.ticker import FixedLocator, NullFormatter, NullLocator, FuncFormatter, MaxNLocator
from matplotlib.transforms import Affine2D
import matplotlib.transforms as mtransforms
from matplotlib.textpath import TextPath
from matplotlib.font_manager import FontProperties

sys.path.insert(0, str(Path(__file__).resolve().parent))
import figur_stili as fs

KOK = fs.KOK
if os.environ.get("FIGUR_VERI"):
    SON = Path(os.environ["FIGUR_VERI"]) / "Results"
    EK = SON / "Supplementary"
    FV = Path(os.environ["FIGUR_VERI"]) / "figur_verileri"
else:
    SON = KOK / "Results"
    EK = SON / "Supplementary"
    FV = KOK / "R_Data ve Python Data" / "figur_verileri"
E = fs.ETIKET
W_CM = 17.4
TASMA, SERBEST, CIZGILER, ISARETLER, KANCALAR, DISKLER, KILAVUZLAR, P_ETIKETLERI = [], [], [], [], [], [], [], []
DISK_ENGEL = {}
SERIT_EN = 0.12
DISK_R = 0.13
DISK_UZAKLIK = 0.45
DISK_ARA = 0.06
KISA_PARCA = 0.45
ISARET_KENAR = 0.04
ISARET_BOSLUK = 0.02
SINAMA = os.environ.get("FIGUR_SINAMA", "")
OZET = {}
MODEL = {
    "M1": ("DES", "OBF", "birincil", "H1"), "M2": ("SFE", "OBF", "birincil", "H1"), "M3": ("OBF", "HDP", "birincil", "H2"),
    "M4": ("DES", "HDP", "birincil", "H3"), "M5": ("SFE", "HDP", "birincil", "H3"), "M6": ("SFE", "HDP", "ikincil", "H3"),
    "M7": ("ASP", "NEO", "birincil", "H4"), "M8": ("FV", "NEO", "birincil", "H4"), "M9": ("ASP", "PTB", "birincil", "H4"), "M10": ("FV", "PTB", "birincil", "H4"),
    "M11": ("ASP", "NEO", "ikincil", "H4"), "M12": ("FV", "NEO", "ikincil", "H4"), "M13": ("ASP", "PTB", "ikincil", "H4"), "M14": ("FV", "PTB", "ikincil", "H4"),
    "M15": ("ASP", "ANE", "keşifsel", "H5"), "M16": ("ANE", "MH", "keşifsel", "H5"), "M17": ("ANE", "PTB", "keşifsel", "H5"),
    "M18": ("OBF", "HDP", "kopru", "H6"),
    "M19": ("DES", "PRO", "negatif", "NK"), "M20": ("ASP", "PRO", "negatif", "NK"), "NK3": ("SFE", "PRO", "negatif", "NK"),
    "NK4": ("FV", "PRO", "negatif", "NK"), "NK5": ("OBF", "PRO", "negatif", "NK"),
}
ZSIRA = ["M19", "NK3", "M20", "NK4", "NK5", "M6", "M5", "M4", "M8", "M7", "M10", "M9", "M15", "M16", "M17", "M18", "M3", "M2", "M1"]


BASAMAK_YARI, KAMA_YARI = 0.16, 0.17
BASAMAK = MPath([(-BASAMAK_YARI, -0.5), (BASAMAK_YARI, -0.5), (BASAMAK_YARI, 0.5), (0.0, 0.5), (0.0, 0.0), (-BASAMAK_YARI, 0.0), (-BASAMAK_YARI, -0.5)], closed=True)


KAMA = MPath([(-KAMA_YARI, -0.5), (KAMA_YARI, -0.5), (KAMA_YARI, 0.5), (-KAMA_YARI, -0.5)], closed=True)
PT_CM = 2.54 / 72
KULVAR_ISARET = {"bp": ("|", 6.0, 0.0), "DU": (BASAMAK, 6.0, 2 * BASAMAK_YARI), "DT": (KAMA, 6.0, 2 * KAMA_YARI), "DP": ("o", 4.4, 1.0)}
KULVAR_KENAR = {"bp": 1.3, True: 0.45, False: 0.7}
R_ANA = (4.2 + 0.4) / 2 * PT_CM
R_UCGEN = (3.0 + 0.5) / 2 * PT_CM
UCGEN_GEVSEK = 0.85
R_TERS = (3.0 + 0.7) / 2 * PT_CM
R_HOLM = (0.707 * 2.6 + 0.2) * PT_CM
KAY_GENIS = 0.125
BAG_CIZGI = (0, (1.2, 1.3))
ETIKET_UST = 0.10
HOLM_ARA = 0.09
PATLAYICI = 1.02
AILE_SIRA = ["birincil", "ikincil", "keşifsel", "negatif"]
AILE_A = {"birincil": ("birincil", "o", 4.4), "ikincil": ("ikincil", "s", 3.6), "keşifsel": ("keşifsel", "D", 3.3), "negatif": ("negatif", "v", 4.0), "negatif ek": ("negatif", "v", 4.0)}
P_ETIKETLI = ("M3", "M20", "NK3", "M8")


def kulvar_bicimi(tur, renk_, dolu=None):
    bicim, ms, _ = KULVAR_ISARET[tur]
    if tur == "bp":
        return dict(marker=bicim, ms=ms, mec=renk_, mew=KULVAR_KENAR["bp"], solid_capstyle="butt")
    return dict(marker=bicim, ms=ms, mfc=renk_ if dolu else "white", mec=renk_, mew=KULVAR_KENAR[bool(dolu)])


def kulvar_yari(tur, dolu=None):
    _, ms, en = KULVAR_ISARET[tur]
    mew = KULVAR_KENAR["bp" if tur == "bp" else bool(dolu)]
    if tur == "bp":
        return mew / 2 * PT_CM, ms / 2 * PT_CM
    return (ms * en / 2 + mew / 2) * PT_CM, (ms / 2 + mew / 2) * PT_CM




def oku(p):
    return pd.read_csv(p, encoding="utf-8-sig")


def renk(k):
    return fs.S["seri"][k]


def seri_oku():
    return oku(SON / "seriler.csv")


def yil_araligi(d, k):
    x = d.loc[d[k].notna(), "yil"]
    return fs.aralik(int(x.min()), int(x.max()), 0)


def dogru(v):
    if v is None or (isinstance(v, float) and v != v):
        return None
    if isinstance(v, (bool, np.bool_)):
        return bool(v)
    t = str(v).strip().upper()
    return True if t == "TRUE" else False if t == "FALSE" else None


def tuval(yuk_cm):
    fig = plt.figure(figsize=(fs.GEN_TAM, yuk_cm * fs.CM))
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, W_CM)
    ax.set_ylim(0, yuk_cm)
    ax.axis("off")
    ax.set_autoscale_on(False)
    fig.canvas.draw()
    return fig, ax


def yazi(ax, x, y, t, sinir=None, serbest=True, **kw):
    kw.setdefault("fontsize", fs.YAZI)
    kw.setdefault("color", fs.S["murekkep"])
    kw.setdefault("zorder", 9)
    tx = ax.text(x, y, t, **kw)
    if sinir is not None:
        TASMA.append((tx, sinir))
    if serbest:
        SERBEST.append(tx)
    return tx


def genislik(ax, t, **kw):
    kw.setdefault("fontsize", fs.YAZI)
    fig = ax.figure
    tx = fig.text(0, 0, t, **kw)
    bb = tx.get_window_extent(fig.canvas.get_renderer())
    tx.remove()
    return bb.width / fig.dpi * 2.54


def cizgi_kaydet(ax, x, y, yari=0.02, tr=None):
    CIZGILER.append((tr or ax.transData, np.asarray(x, float), np.asarray(y, float), yari))


def en_yakin(K, P):
    return float(np.min(np.hypot(K[:, None, 0] - P[None, :, 0], K[:, None, 1] - P[None, :, 1])))


def isarete_degiyor(K, M):
    return bool(np.any(np.hypot(K[:, None, 0] - M[None, :, 0], K[:, None, 1] - M[None, :, 1]) < M[None, :, 2]))


def parca_kutu_keser(P, x0, y0, x1, y1):
    a = P[:-1]
    d = P[1:] - a
    t0 = np.zeros(len(a))
    t1 = np.ones(len(a))
    ok = np.ones(len(a), bool)
    for p_, q_ in ((-d[:, 0], a[:, 0] - x0), (d[:, 0], x1 - a[:, 0]), (-d[:, 1], a[:, 1] - y0), (d[:, 1], y1 - a[:, 1])):
        par = np.abs(p_) < 1e-12
        ok &= ~(par & (q_ < 0))
        with np.errstate(divide="ignore", invalid="ignore"):
            r = q_ / p_
        t0 = np.where((p_ < 0) & ~par, np.maximum(t0, r), t0)
        t1 = np.where((p_ > 0) & ~par, np.minimum(t1, r), t1)
    return bool(np.any(ok & (t0 <= t1)))


def kapsam(fig):
    r = fig.canvas.get_renderer()
    kutular = []
    for ax in fig.axes:
        if ax.axison:
            kutular.append(ax.get_window_extent(r))
            for eksen in (ax.xaxis, ax.yaxis):
                bb = eksen.get_tightbbox(r)
                if bb is not None:
                    kutular.append(bb)
        for a in list(ax.texts) + list(ax.patches) + list(ax.lines) + list(ax.collections) + list(ax.images):
            if not a.get_visible():
                continue
            if isinstance(a, mtext.Text) and not a.get_text().strip():
                continue
            bb = a.get_tightbbox(r)
            if bb is not None and np.all(np.isfinite(bb.extents)) and (bb.width > 0 or bb.height > 0):
                kutular.append(bb)
    for tx in fig.texts:
        if tx.get_text().strip():
            kutular.append(tx.get_window_extent(r))
    k = 2.54 / fig.dpi
    e = np.array([b.extents for b in kutular])
    return e[:, 0].min() * k, e[:, 1].min() * k, e[:, 2].max() * k, e[:, 3].max() * k


def kelime_sayisi(fig):
    kelime, simge = 0, 0
    for tx in fig.findobj(mtext.Text):
        t = tx.get_text()
        if not t.strip() or not tx.get_visible():
            continue
        if re.fullmatch(r"\(\$\\mathbf\{[a-z]\}\$\)", t):
            continue
        t = re.sub(r"\$\\math(it|bf)\{(.*?)\}\$", r"\2", t)
        for w in t.split():
            if re.search(r"[A-Za-zβ]", w):
                simge += 1
                kelime += 0 if re.fullmatch(r"(M|H|NK)\d+([–-]M?\d+)?", w) else 1
    return kelime, simge


def denetim(fig, ad, kelime_ust=None):
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    k = 2.54 / fig.dpi
    W, H = fig.get_size_inches() * 2.54
    hatalar = []
    for tx, (x0, y0, x1, y1) in TASMA:
        bb = tx.get_window_extent(r)
        (a0, b0), (a1, b1) = tx.axes.transData.inverted().transform([[bb.x0, bb.y0], [bb.x1, bb.y1]])
        if a0 < x0 - 0.01 or a1 > x1 + 0.01 or b0 < y0 - 0.01 or b1 > y1 + 0.01:
            hatalar.append(f"kutudan taşan yazı: {tx.get_text()}")
    for tx in fig.findobj(mtext.Text):
        if tx.get_text().strip() and tx.get_visible() and tx.get_fontsize() < fs.EN_KUCUK_YAZI - 1e-6:
            hatalar.append(f"küçük yazı ({tx.get_fontsize()} pt): {tx.get_text()}")
    for tx in SERBEST:
        if not tx.get_text().strip():
            continue
        bb = tx.get_window_extent(r)
        x0, y0, x1, y1 = bb.x0 * k + 0.015, bb.y0 * k + 0.015, bb.x1 * k - 0.015, bb.y1 * k - 0.015
        for ctr, cx, cy, yari in CIZGILER:
            P = ctr.transform(np.c_[cx, cy]) * k
            P = P[np.all(np.isfinite(P), axis=1)]
            if len(P) > 1 and parca_kutu_keser(P, x0 - yari, y0 - yari, x1 + yari, y1 + yari):
                hatalar.append(f"yazının üstünden çizgi geçiyor: {tx.get_text()}")
                break
    for i, (xa, ya, wa, ha, ada, alt_a, ust_a) in enumerate(ISARETLER):
        if ya - ha < alt_a + ISARET_KENAR - 1e-6 or ya + ha > ust_a - ISARET_KENAR + 1e-6:
            hatalar.append(f"kulvar işareti kulvar kenarına {ISARET_KENAR} cm'den yakın: {ada}")
        for xb, yb, wb, hb, adb, _, _ in ISARETLER[i + 1:]:
            if abs(xa - xb) < wa + wb + ISARET_BOSLUK - 1e-6 and abs(ya - yb) < ha + hb + ISARET_BOSLUK - 1e-6:
                hatalar.append(f"kulvar işaretleri arasında {ISARET_BOSLUK} cm boşluk yok: {ada} ile {adb}")
    for i, (ca, ada, kendi) in enumerate(DISKLER):
        for cb, adb, _ in DISKLER[i + 1:]:
            if np.hypot(*(ca - cb)) < 2 * DISK_R + DISK_ARA - 1e-6:
                hatalar.append(f"beklenen işaret daireleri birbirine değiyor: {ada} ile {adb}")
        for ad_e, (P, yari, kutu) in DISK_ENGEL.items():
            if ad_e == kendi:
                continue
            if P is not None and en_yakin(ca[None, :], P) < DISK_R + yari + 0.04:
                hatalar.append(f"beklenen işaret dairesi komşu yola değiyor: {ada} ile {ad_e}")
            if kutu is not None:
                dx_ = max(kutu[0] - ca[0], 0.0, ca[0] - kutu[2])
                dy_ = max(kutu[1] - ca[1], 0.0, ca[1] - kutu[3])
                if np.hypot(dx_, dy_) < DISK_R + 0.05:
                    hatalar.append(f"beklenen işaret dairesi çipe değiyor: {ada} ile {ad_e}")
    for K, engeller, ada in KANCALAR:
        for P, yari in engeller:
            if en_yakin(K, P) < yari + 0.02:
                hatalar.append(f"yol işareti komşu yola değiyor: {ada}")
                break
    for K, M, ada in KILAVUZLAR:
        if len(M) and isarete_degiyor(K, M):
            hatalar.append(f"kılavuz çizgisi başka serinin işaretine değiyor: {ada}")
    x0, y0, x1, y1 = kapsam(fig)
    pay = fs.KENAR_PAYI - 0.012
    if x0 < pay or y0 < pay or x1 > W - pay or y1 > H - pay:
        hatalar.append(f"kenar payı {fs.KENAR_PAYI} cm altında: sol {x0:.2f}, alt {y0:.2f}, sağ {W - x1:.2f}, üst {H - y1:.2f}")
    n, simge = kelime_sayisi(fig)
    OZET[ad] = {"kelime": n, "kod_dahil": simge, "kenar": tuple(round(float(v), 2) for v in (x0, y0, W - x1, H - y1))}
    if kelime_ust is not None and n > kelime_ust:
        fs.UYARILAR.append(f"{ad}: {n} kelime (hedef en çok {kelime_ust})")
    for liste in (TASMA, SERBEST, CIZGILER, ISARETLER, KANCALAR, DISKLER, KILAVUZLAR):
        liste.clear()
    DISK_ENGEL.clear()
    if hatalar:
        if fs.KATI:
            raise RuntimeError(f"{ad}: " + "; ".join(hatalar))
        fs.UYARILAR.extend(f"{ad}: {h}" for h in hatalar)


def bez(P, n=70):
    P = np.asarray(P, float)
    t = np.linspace(0, 1, n)[:, None]
    return ((1 - t) ** 3) * P[0] + 3 * ((1 - t) ** 2) * t * P[1] + 3 * (1 - t) * t ** 2 * P[2] + t ** 3 * P[3]


def s_egri(a, b, k=0.5, n=70):
    a = np.asarray(a, float)
    b = np.asarray(b, float)
    dx = b[0] - a[0]
    return bez([a, (a[0] + k * dx, a[1]), (b[0] - k * dx, b[1]), b], n)


def duz(a, b, adim=0.04):
    a = np.asarray(a, float)
    b = np.asarray(b, float)
    n = max(2, int(np.ceil(np.hypot(*(b - a)) / adim)) + 1)
    return a + (b - a) * np.linspace(0, 1, n)[:, None]


def tekil(P):
    P = np.asarray(P, float)
    return P[np.r_[True, np.hypot(*np.diff(P, axis=0).T) > 1e-9]]


def birlestir(*parcalar):
    return tekil(np.vstack([np.asarray(p, float) for p in parcalar]))


def boy(P):
    return np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])


def nokta(P, s):
    L = boy(P)
    if s < 0:
        s = L[-1] + s
    s = float(np.clip(s, 0, L[-1]))
    i = int(np.clip(np.searchsorted(L, s) - 1, 0, len(P) - 2))
    d = P[i + 1] - P[i]
    u = np.hypot(*d)
    return P[i] + (s - L[i]) / u * d, d / u


def x_nokta(P, x):
    i = int(np.clip(np.argmax(P[:, 0] >= x), 1, len(P) - 1))
    a, b = P[i - 1], P[i]
    f = (x - a[0]) / (b[0] - a[0]) if b[0] != a[0] else 0.0
    return a + f * (b - a)


def kirp(P, s0, s1):
    L = boy(P)
    s0 = max(0.0, s0)
    s1 = min(L[-1], s1)
    ic = (L > s0 + 1e-9) & (L < s1 - 1e-9)
    return tekil(np.vstack([nokta(P, s0 + 1e-12)[0], P[ic], nokta(P, s1)[0]]))


def ofset(P, d):
    t = np.gradient(P, axis=0)
    t = t / np.hypot(t[:, 0], t[:, 1])[:, None]
    return P + d * np.c_[-t[:, 1], t[:, 0]]


def kose(pts, yaricap, adim=0.02):
    pts = [np.asarray(p, float) for p in pts]
    out = [pts[0][None, :]]
    onceki = pts[0]
    for i in range(1, len(pts) - 1):
        B = pts[i]
        r = yaricap[i - 1]
        u = (pts[i - 1] - B) / np.hypot(*(pts[i - 1] - B))
        v = (pts[i + 1] - B) / np.hypot(*(pts[i + 1] - B))
        a, c, m = B + u * r, B + v * r, B + (u + v) * r
        out.append(duz(onceki, a))
        a0 = np.arctan2(a[1] - m[1], a[0] - m[0])
        a1 = np.arctan2(c[1] - m[1], c[0] - m[0])
        da = (a1 - a0 + np.pi) % (2 * np.pi) - np.pi
        th = a0 + da * np.linspace(0, 1, max(8, int(abs(da) * r / adim)))
        out.append(m + r * np.c_[np.cos(th), np.sin(th)])
        onceki = c
    out.append(duz(onceki, pts[-1]))
    return tekil(np.vstack(out))


def kesisimler(A, B):
    a0, b0 = A[:-1], B[:-1]
    da = A[1:] - a0
    db = B[1:] - b0
    payda = da[:, None, 0] * db[None, :, 1] - da[:, None, 1] * db[None, :, 0]
    w = b0[None, :, :] - a0[:, None, :]
    with np.errstate(divide="ignore", invalid="ignore"):
        t = (w[..., 0] * db[None, :, 1] - w[..., 1] * db[None, :, 0]) / payda
        u = (w[..., 0] * da[:, None, 1] - w[..., 1] * da[:, None, 0]) / payda
    m = (np.abs(payda) > 1e-14) & (t >= 0) & (t < 1) & (u >= 0) & (u < 1)
    LA = boy(A)
    out = []
    for i, j in zip(*np.nonzero(m)):
        ua = da[i] / np.hypot(*da[i])
        ub = db[j] / np.hypot(*db[j])
        out.append((LA[i] + t[i, j] * np.hypot(*da[i]), float(ua[0] * ub[1] - ua[1] * ub[0]), float(ua @ ub)))
    return out


def bosluklar(P, ustler, pay=0.03):
    out = []
    for Pu, yari in ustler:
        for s, sn, cs in kesisimler(P, Pu):
            sa = max(abs(sn), 0.5)
            g = (yari + pay) / sa
            out.append((s - g, s + g, cs / (sa if sn >= 0 else -sa)))
    return out


def araliklar(s0, s1, kesik):
    out = [(s0, s1, 0.0, 0.0)]
    for k in sorted(kesik, key=lambda v: (v[0], v[1])):
        a, b = k[0], k[1]
        e = k[2] if len(k) > 2 else 0.0
        yeni = []
        for x, y, kx, ky in out:
            if b <= x or a >= y:
                yeni.append((x, y, kx, ky))
                continue
            if a > x:
                yeni.append((x, a, kx, e))
            if b < y:
                yeni.append((b, y, e, ky))
        out = yeni
    return [v for v in out if v[1] - v[0] > 0.03]


def serit(ax, P, gen, c0, c1, xa, xb, alfa, z, a=None, b=None, ka=0.0, kb=0.0):
    h = gen / 2
    if a is None:
        sol, sag = ofset(P, h), ofset(P, -h)
    else:
        Lp = boy(P)[-1]
        sol = ofset(kirp(P, float(np.clip(a + h * ka, 0, Lp)), float(np.clip(b + h * kb, 0, Lp))), h)
        sag = ofset(kirp(P, float(np.clip(a - h * ka, 0, Lp)), float(np.clip(b - h * kb, 0, Lp))), -h)
    poly = np.vstack([sol, sag[::-1]])
    x0, x1, y0, y1 = poly[:, 0].min(), poly[:, 0].max(), poly[:, 1].min(), poly[:, 1].max()
    t = np.clip((np.linspace(x0, x1, 96) - xa) / (xb - xa), 0, 1)[:, None]
    img = fs.ucs_rgb((1 - t) * fs.ucs(c0) + t * fs.ucs(c1))[None, :, :]
    im = ax.imshow(img, extent=(x0, x1, y0, y1), aspect="auto", origin="lower", interpolation="bilinear", alpha=alfa, zorder=z)
    im.set_clip_path(MPath(np.vstack([poly, poly[:1]]), closed=True), transform=ax.transData)
    return im


def ok_ucu(ax, P, boy_=0.2, en=0.16, renk_=None, z=4, bos=False):
    uc = P[-1]
    taban, d = nokta(P, -boy_)
    d = (uc - taban) / np.hypot(*(uc - taban))
    n = np.array([-d[1], d[0]])
    ax.add_patch(Polygon([uc, taban + n * en / 2, taban - n * en / 2], closed=True, facecolor="white" if bos else renk_, edgecolor=renk_ if bos else "none", lw=0.6 if bos else 0, joinstyle="miter", zorder=z))


def yol_ciz(ax, P, sinif, c0=None, c1=None, gen=0.0, govde="serit", alfa=0.55, lw=fs.OMURGA, renk_=None, uc="ok", kesik=(), z=3.0, ok_boy=0.2, ok_en=0.16):
    s = fs.S
    renk_ = renk_ or s["murekkep"]
    Lp = boy(P)[-1]
    son = Lp - (ok_boy * 0.9 if uc == "ok" else 0.09 if uc == "kare" else 0.0)
    son_serit = Lp - (ok_boy if uc == "ok" else 0.09 if uc == "kare" else 0.0)
    for a, b, ka, kb in araliklar(0.0, son, kesik):
        Q = kirp(P, a, b)
        if gen and govde in ("serit", "acik"):
            uc_b = b > son - 1e-9
            bs = min(b, son_serit)
            if bs - a > 0.03:
                serit(ax, P, gen, c0, c1, P[0, 0], P[-1, 0], alfa if govde == "serit" else 0.62 * alfa, z, a, bs, ka, 0.0 if uc_b else kb)
        if govde == "acik":
            for yan in (gen / 2, -gen / 2):
                R = ofset(Q, yan)
                ax.plot(R[:, 0], R[:, 1], color=fs.rampa_adim("notr", 5), lw=0.45, zorder=z + 0.05)
        if sinif == "kopru":
            merdiven(ax, Q, renk_, z + 0.1)
        else:
            kisa = sinif == "negatif" and b - a < KISA_PARCA
            ax.plot(Q[:, 0], Q[:, 1], color=renk_, lw=lw, ls="-" if kisa else fs.CIZGI_TIPI[sinif], zorder=z + 0.1)
        cizgi_kaydet(ax, Q[:, 0], Q[:, 1], max(gen / 2, 0.02))
    if uc == "ok":
        ok_ucu(ax, P, ok_boy, ok_en, renk_, z + 0.2)
    elif uc == "kare":
        c, d = nokta(P, -0.09)
        ax.add_patch(Rectangle((c[0] - 0.075, c[1] - 0.075), 0.15, 0.15, facecolor="white", edgecolor=renk_, lw=0.7, zorder=z + 0.2))


def merdiven(ax, Q, renk_, z, yari=0.045, adim=0.11, lw=0.6):
    for yan in (yari, -yari):
        R = ofset(Q, yan)
        ax.plot(R[:, 0], R[:, 1], color=renk_, lw=lw, solid_capstyle="butt", zorder=z)
    Lq = boy(Q)[-1]
    if Lq < adim:
        return
    parca = []
    for s_ in np.arange(adim / 2, Lq - adim / 4, adim):
        c, d = nokta(Q, float(s_))
        n = np.array([-d[1], d[0]])
        parca += [c + n * yari, c - n * yari, (np.nan, np.nan)]
    A = np.array(parca, float)
    ax.plot(A[:, 0], A[:, 1], color=renk_, lw=0.5, solid_capstyle="butt", zorder=z)


def sevronlar(ax, P, n, ok_boy, z, kol_=0.105, engeller=(), ad=""):
    for i in range(n):
        tepe, d = nokta(P, -(ok_boy + 0.1 + 0.115 * i))
        nrm = np.array([-d[1], d[0]])
        geri = tepe - d * 0.81 * kol_
        kol = np.array([geri + nrm * kol_, tepe, geri - nrm * kol_])
        ax.plot(kol[:, 0], kol[:, 1], color=fs.S["murekkep"], lw=0.95, solid_capstyle="butt", solid_joinstyle="miter", zorder=z + 0.01)
        if engeller:
            KANCALAR.append((sik(kol, 0.02), list(engeller), f"{ad} şevronu"))


def ters_ucu(ax, P, z, yari=0.0, engeller=(), ad="", renk_=None):
    ink = renk_ or fs.S["murekkep"]
    en = max(0.11, 2 * yari + 0.03)
    uc = nokta(P, 0.03)[0]
    taban = nokta(P, 0.03 + 1.2 * en)[0]
    d = (taban - uc) / np.hypot(*(taban - uc))
    n = np.array([-d[1], d[0]])
    K = np.array([uc, taban + n * en / 2, taban - n * en / 2, uc])
    ax.add_patch(Polygon(K[:3], closed=True, facecolor="white", edgecolor=ink, lw=0.6, joinstyle="miter", zorder=z))
    if engeller:
        KANCALAR.append((sik(K, 0.03), list(engeller), ad))


def isaret_diski(ax, c, isaret, z=7, uzun=0.0, yon=(0.0, 1.0), ad=None):
    ink = fs.S["murekkep"]
    r = DISK_R
    c = np.asarray(c, float)
    if ad:
        DISKLER.append((c, f"{ad} dairesi", ad))
    if uzun > 0:
        u = np.asarray(yon, float) / np.hypot(*yon)
        th0 = np.arctan2(u[1], u[0])
        t = np.linspace(-np.pi / 2, np.pi / 2, 16)
        bir = c + u * uzun / 2 + r * np.c_[np.cos(th0 + t), np.sin(th0 + t)]
        iki = c - u * uzun / 2 + r * np.c_[np.cos(th0 + np.pi + t), np.sin(th0 + np.pi + t)]
        ax.add_patch(Polygon(np.vstack([bir, iki]), closed=True, facecolor="white", edgecolor=ink, lw=0.5, zorder=z))
    else:
        ax.add_patch(Circle(c, r, facecolor="white", edgecolor=ink, lw=0.5, zorder=z))
    ax.plot([c[0] - 0.07, c[0] + 0.07], [c[1], c[1]], color=ink, lw=0.85, zorder=z + 0.1)
    if isaret == "+":
        ax.plot([c[0], c[0]], [c[1] - 0.07, c[1] + 0.07], color=ink, lw=0.85, zorder=z + 0.1)


def p_yaz(p):
    return "<" + fs.sayi(0.001, 3) if p < 0.001 else fs.sayi(p, 3)


GENISLIK_ONBELLEK = {}
ETIKET_ALT = 0.01
ETIKET_PAY = 0.015
ETIKET_ARA = 0.07
ETIKET_KAYMA = tuple(v for i in range(9) for v in ((0.01 * i, -0.01 * i) if i else (0.0,)))


def etiket_kurali(p, holm):
    if not ETIKET_ALT <= p < ETIKET_UST:
        return None
    return p, (float(holm) if pd.notna(holm) else None)


def parca_olcusu(ax, t, agirlik):
    if (t, agirlik) not in GENISLIK_ONBELLEK:
        b = TextPath((0, 0), t, size=fs.YAZI_KUCUK, prop=FontProperties(family=plt.rcParams["font.family"], weight=agirlik)).get_extents()
        GENISLIK_ONBELLEK[(t, agirlik)] = (genislik(ax, t, fontsize=fs.YAZI_KUCUK, fontweight=agirlik), b.y0 * PT_CM, b.y1 * PT_CM)
    return GENISLIK_ONBELLEK[(t, agirlik)]


def etiket_parcalari(kural, renk_):
    p, holm = kural
    parcalar = [(p_yaz(p), renk_, "semibold")]
    if holm is not None:
        parcalar.append((f"· {E['figur3']['holm']} {p_yaz(holm)}", fs.S["ikincil"], "normal"))
    return parcalar


def kutu_kesisir(a, b):
    return a[0] < b[2] and a[2] > b[0] and a[1] < b[3] and a[3] > b[1]


def engel_kutusu(e):
    xo, yo, rx, ry = e
    return (xo - abs(rx), yo - ry, xo + abs(rx), yo + ry)


def kutu_engeli(k):
    return ((k[0] + k[2]) / 2, (k[1] + k[3]) / 2, (k[2] - k[0]) / 2, (k[3] - k[1]) / 2)


def etiket_adaylari(ax, x, yc, parcalar, engel, sinir, panel, bant, cizgiler, bitisik=(), r0=R_ANA):
    olc = [parca_olcusu(ax, t, a) for t, _, a in parcalar]
    w = sum(o[0] for o in olc) + ETIKET_ARA * (len(olc) - 1)
    alt, ust = min(o[1] for o in olc), max(o[2] for o in olc)
    h = ust - alt
    kutular = [engel_kutusu(e) for e in engel]
    tum_kutular = kutular + [engel_kutusu(e) for e in bitisik]
    sari = (x - r0 - 0.06, x + r0 + 0.06)
    uzak = [b for b in kutular if b[2] <= sari[0] or b[0] >= sari[1]]
    sarili = [b for b in kutular if not (b[2] <= sari[0] or b[0] >= sari[1]) and not (b[0] >= x - r0 and b[2] <= x + r0)]
    ky0, ky1 = bant[0] + 0.02, bant[1] - 0.02
    for dy in ETIKET_KAYMA:
        y0, y1 = yc + dy - h / 2 - ETIKET_PAY, yc + dy + h / 2 + ETIKET_PAY
        if y0 < bant[0] or y1 > bant[1]:
            continue
        for yon in (1, -1):
            for k in range(120):
                yakin = x + yon * (r0 + 0.06 + 0.04 * k)
                kutu = (yakin - ETIKET_PAY, y0, yakin + w + ETIKET_PAY, y1) if yon == 1 else (yakin - w - ETIKET_PAY, y0, yakin + ETIKET_PAY, y1)
                if kutu[0] < sinir[0] or kutu[2] > sinir[1]:
                    break
                k0, k1 = (x + r0, kutu[0]) if yon == 1 else (kutu[2], x - r0)
                if k1 > k0 and (any(kutu_kesisir((k0, ky0, k1, ky1), b) for b in uzak) or any(kutu_kesisir((k0, y0 + ETIKET_PAY, k1, y1 - ETIKET_PAY), b) for b in sarili)):
                    break
                if any(kutu_kesisir(kutu, b) for b in tum_kutular):
                    continue
                a0, a1 = (x + r0, kutu[0]) if yon == 1 else (kutu[2], x - r0)
                kesen_agir = any(agir for c, agir in cizgiler if kutu[0] < c < kutu[2])
                arada_agir = any(agir for c, agir in cizgiler if a0 < c < a1)
                kesik = sum(not agir and (kutu[0] < c < kutu[2] or a0 < c < a1) for c, agir in cizgiler)
                disari = kutu[0] < panel[0] or kutu[2] > panel[1]
                skor = (arada_agir, dy != 0.0, kesen_agir, disari, round(abs(dy), 3), k, kesik, yon == -1)
                yield skor, kutu, (kutu[0] + ETIKET_PAY, (y0 + y1) / 2 - (alt + ust) / 2)


def esik_bicimi(e):
    return dict(color=fs.rampa_adim("notr", 6) if e == 0.05 else fs.rampa_adim("notr", 4), lw=0.45, ls="-" if e == 0.05 else (0, (2.2, 1.6)))


def etiket_ciz(ax, parcalar, kutu, taban, panel, ad, x, yc, esik_cizgileri=()):
    sol, sag = max(kutu[0], panel[0]), min(kutu[2], panel[1])
    if sag > sol:
        ax.add_patch(Rectangle((sol, kutu[1]), sag - sol, kutu[3] - kutu[1], facecolor=fs.S["kagit"], edgecolor="none", zorder=5.85))
    for xe, bicim_e in esik_cizgileri:
        if kutu[0] < xe < kutu[2]:
            ax.plot([xe] * 2, [kutu[1], kutu[3]], zorder=5.87, **bicim_e)
    xt, yt = taban
    for t, renk_, agirlik in parcalar:
        yazi(ax, xt, yt, t, ha="left", va="baseline", fontsize=fs.YAZI_KUCUK, fontweight=agirlik, color=renk_, zorder=5.9)
        xt += GENISLIK_ONBELLEK[(t, agirlik)][0] + ETIKET_ARA
    P_ETIKETLERI.append((ad, " ".join(t for t, _, _ in parcalar), round(kutu[0] - x, 3), round((kutu[1] + kutu[3]) / 2 - yc, 3)))


def anket_glifi(ax, x, y, renk_, z=10, r=0.055):
    ax.add_patch(Circle((x, y), r, facecolor=renk_, edgecolor=renk_, lw=0.6, zorder=z))
    ax.add_patch(Circle((x + 0.17, y), r, facecolor="white", edgecolor=renk_, lw=0.6, zorder=z))


def cip(ax, x, y, h_metin, m_metin=None, glif=None, z=9.0, hiza="center", yuk=0.34):
    s = fs.S
    ink = s["murekkep"]
    ic = 0.085
    wh = (genislik(ax, h_metin, fontsize=fs.YAZI_KUCUK, fontweight="bold") + 2 * ic) if h_metin else 0.0
    wm = (genislik(ax, m_metin, fontsize=fs.YAZI_KUCUK, fontweight="semibold") + 2 * ic) if m_metin else 0.0
    wg = 0.3 if glif else 0.0
    w = wh + wm + wg
    x0 = x - w / 2 if hiza == "center" else x
    kutu = dict(boxstyle="round,pad=0,rounding_size=0.09")
    ax.add_patch(FancyBboxPatch((x0, y - yuk / 2), w, yuk, facecolor="white", edgecolor=ink, lw=0.5, zorder=z, **kutu))
    if h_metin:
        bas = FancyBboxPatch((x0, y - yuk / 2), w, yuk, facecolor=ink, edgecolor=ink, lw=0.5, zorder=z + 0.01, **kutu)
        ax.add_patch(bas)
        if w - wh > 1e-6:
            bas.set_clip_path(Rectangle((x0 - 0.05, y - yuk), wh + 0.05, 2 * yuk, transform=ax.transData))
        yazi(ax, x0 + wh / 2, y - 0.005, h_metin, serbest=False, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK, fontweight="bold", color="white", zorder=z + 0.02)
    if m_metin:
        yazi(ax, x0 + wh + wm / 2, y - 0.005, m_metin, serbest=False, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK, fontweight="semibold", zorder=z + 0.02)
    if glif:
        anket_glifi(ax, x0 + wh + wm + 0.04, y, glif, z + 0.02)
    return x0, y - yuk / 2, x0 + w, y + yuk / 2


def glif_daire(ax, cx, y, d, r, z):
    s = fs.S
    ink = s["murekkep"]
    if d is None:
        ax.plot([cx - r * 0.85, cx + r * 0.85], [y, y], color=ink, lw=0.85, solid_capstyle="butt", zorder=z)
    elif d == "na":
        ax.add_patch(Circle((cx, y), 0.62 * r, facecolor="white", edgecolor=s["ikincil"], lw=0.6, zorder=z))
    elif d == "konum":
        a = 0.8 * r
        ax.add_patch(FancyBboxPatch((cx - a, y - a), 2 * a, 2 * a, boxstyle=f"round,pad=0,rounding_size={0.3 * a}", facecolor=fs.rampa_adim("notr", 2), edgecolor=fs.rampa_adim("notr", 5), lw=0.5, zorder=z))
    elif d:
        ax.plot([cx - 0.95 * r, cx - 0.3 * r, cx + 0.95 * r], [y + 0.05 * r, y - 0.75 * r, y + 0.95 * r], color=ink, lw=1.0, solid_capstyle="round", solid_joinstyle="miter", zorder=z)
    else:
        for e in (1, -1):
            ax.plot([cx - 0.72 * r, cx + 0.72 * r], [y - e * 0.72 * r, y + e * 0.72 * r], color=ink, lw=0.9, solid_capstyle="round", zorder=z)


def glif_cerceve(ax, x, y, w, h, k4, z):
    s = fs.S
    ax.add_patch(FancyBboxPatch((x - w / 2, y - h / 2), w, h, boxstyle=f"round,pad=0,rounding_size={h / 2}", facecolor="white", edgecolor=s["murekkep"] if k4 else s["ikincil"],
                                lw=0.7 if k4 else 0.6, linestyle="-" if k4 else (0, (1.3, 1.3)), zorder=z))


def karar_glifi(ax, x, y, durumlar, k4, r=0.062, ara=0.165, bos=0.11, z=8.0):
    if k4 is not None:
        glif_cerceve(ax, x, y, 2 * ara + 2 * r + bos, 2 * r + bos, k4, z)
    for i, d in enumerate(durumlar):
        glif_daire(ax, x + (i - 1) * ara, y, d, r, z + 0.1)


def duzen1():
    Y = {"DES": 9.22, "SFE": 7.62, "ASP": 6.02, "FV": 4.38, "OBF": 8.42, "ANE": 5.56, "HDP": 9.22, "MH": 7.62, "PTB": 6.02, "NEO": 4.38}
    dx = {"maruziyet": (0.95, 4.30), "ara": (6.80, 10.00), "sonuc": (12.80, 16.90)}
    kutu = {k: (*dx[fs.SERI_AILE[k]], y, 0.78) for k, y in Y.items()}
    kutu["PRO"] = (12.80, 16.90, 2.78, 0.78)
    kutu["GDP"] = (7.70, 8.78, 3.17, 0.42)
    return dict(kutu=kutu, bas=0.98, r=0.2, pa=0.16, pa_nk=0.16, stil="tam", halka=0.06, tepsi=0.11,
                kulvar={"maruziyet": (0.30, 4.46), "ara": (6.45, 10.45), "sonuc": (12.60, 17.10)}, kulvar_y=(3.64, 12.70), serit=(0.30, 17.10, 2.22, 3.50),
                ust=(10.10, 9.74, 9.42), x_ust=(4.95, 5.2, 5.45, 11.6), x_m3=11.3, x_h6=11.6,
                demet=(4.80, 4.58, 4.36, 4.14), x_demet=(6.2, 10.55, 10.85),
                oluk=(0.48, 0.585, 0.69, 0.795), nk_y=(2.42, 2.525, 2.63, 2.735, 2.84), nk_x=0.93, x_nk5=10.42, nk5=(0.45, 0.86), nk5_y=6.9,
                nk_cik=1.6, nk_in=0.21, nk_yazi=0.72, x_yelpaze=12.05, ptb=(0.0, -1.7, 1.7), obf=(1.0, -1.0), ane=(1.5, -1.5), tsa=(6.95, 8.15, 7.30, 0.36))


def duzen3():
    dy = 0.62
    Y = {"DES": 9.40, "SFE": 7.40, "ASP": 5.40, "FV": 3.40, "OBF": 8.35, "ANE": 5.25, "HDP": 9.40, "MH": 7.40, "PTB": 5.40, "NEO": 3.40}
    dx = {"maruziyet": (0.98, 2.08), "ara": (4.72, 5.82), "sonuc": (9.05, 10.15)}
    kutu = {k: (*dx[fs.SERI_AILE[k]], y + dy, 1.44) for k, y in Y.items()}
    kutu["PRO"] = (9.05, 10.15, 2.24, 0.98)
    kutu["GDP"] = (4.73, 5.81, 2.58, 0.42)
    fv = Y["FV"] + dy
    return dict(kutu=kutu, bas=1.1, r=0.2, pa=0.32, pa_nk=0.16, stil="kod", halka=0.06, tepsi=0.11,
                kulvar={"maruziyet": (0.30, 2.28), "ara": (4.52, 6.02), "sonuc": (8.85, 10.50)}, kulvar_y=(3.00, 11.30), serit=(0.30, 10.50, 1.60, 2.88),
                ust=(11.00, 10.68, 10.36), x_ust=(2.95, 3.3, 3.65, 7.6), x_m3=7.3, x_h6=6.95,
                demet=(fv + 0.80, fv + 0.48, fv + 0.16, fv - 0.16), x_demet=(4.0, 7.05, 7.4),
                oluk=(0.48, 0.585, 0.69, 0.795), nk_y=(1.84, 1.945, 2.05, 2.155, 2.26), nk_x=0.93, x_nk5=6.26, nk5=(0.30, 0.80), nk5_y=7.0,
                nk_cik=0.86, nk_in=0.2, nk_yazi=0.4, x_yelpaze=8.2, ptb=(-0.4, -1.4, 1.4), obf=(0.5, -0.5), ane=(0.75, -0.75), tsa=(4.58, 5.70, 7.42, 0.34))


def port(L, k, taraf, dy=0.0):
    x0, x1, cy, h = L["kutu"][k]
    g = halka_payi(L, k)
    x0, x1, h = x0 - g, x1 + g, h + 2 * g
    r = min(L["r"] + g, h / 2)
    fazla = abs(dy) - (h / 2 - r)
    ic = r - np.sqrt(max(r * r - fazla * fazla, 0.0)) if fazla > 0 else 0.0
    return np.array([x1 - ic if taraf == "r" else x0 + ic, cy + dy])


def geometri(L):
    p = lambda k, t, dy=0.0: port(L, k, t, dy)
    K = L["kutu"]
    pa = L["pa"]
    G = {}
    xu4, xu5, xu6, xd = L["x_ust"]
    y4, y5, y6 = L["ust"]
    G["M1"] = s_egri(p("DES", "r", -0.75 * pa), p("OBF", "l", L["obf"][0] * pa))
    G["M2"] = s_egri(p("SFE", "r", -pa), p("OBF", "l", L["obf"][1] * pa))
    G["M4"] = birlestir(s_egri(p("DES", "r", 0.9 * pa), (xu4, y4)), duz((xu4, y4), (xd, y4)), s_egri((xd, y4), p("HDP", "l", 2 * pa)))
    G["M5"] = birlestir(s_egri(p("SFE", "r", 1.4 * pa), (xu5, y5)), duz((xu5, y5), (xd, y5)), s_egri((xd, y5), p("HDP", "l", pa)))
    G["M6"] = birlestir(s_egri(p("SFE", "r", 0.4 * pa), (xu6, y6)), duz((xu6, y6), (xd, y6)), s_egri((xd, y6), p("HDP", "l", 0.0)))
    ox = (K["OBF"][0] + K["OBF"][1]) / 2
    G["M6_bag"] = duz((ox, K["OBF"][2] + K["OBF"][3] / 2 + halka_payi(L, "OBF")), (ox, y6))
    b = p("HDP", "l", -pa)
    G["M3"] = birlestir(s_egri(p("OBF", "r", 1.25 * pa), (L["x_m3"], b[1])), duz((L["x_m3"], b[1]), b))
    tx0, tx1, ty_, _ = L["tsa"]
    a = np.array([tx1, ty_])
    G["M18"] = birlestir(duz(a, (L["x_h6"], a[1])), s_egri((L["x_h6"], a[1]), p("HDP", "l", -2 * pa)))
    d9, d7, d10, d8 = L["demet"]
    xb1, x9, x10 = L["x_demet"]
    in9 = s_egri(p("ASP", "r", 0.0), (xb1, d9))
    k9, k10, k17 = L["ptb"]
    u9, u10 = p("PTB", "l", k9 * pa), p("PTB", "l", k10 * pa)
    G["M9"] = birlestir(in9, duz((xb1, d9), (x9, d9)), s_egri((x9, d9), u9, 0.55))
    in7 = ofset(in9, -(d9 - d7))
    G["M7"] = birlestir(in7, duz(in7[-1], p("NEO", "l", d7 - K["NEO"][2])))
    G["M10"] = birlestir(duz(p("FV", "r", d10 - K["FV"][2]), (x10, d10)), s_egri((x10, d10), u10, 0.55))
    G["M8"] = duz(p("FV", "r", d8 - K["FV"][2]), p("NEO", "l", d8 - K["NEO"][2]))
    G["M15"] = s_egri(p("ASP", "r", 1.5 * pa), p("ANE", "l", 1.25 * pa))
    G["M16"] = s_egri(p("ANE", "r", L["ane"][0] * pa), p("MH", "l", 0.0))
    G["M17"] = s_egri(p("ANE", "r", L["ane"][1] * pa), p("PTB", "l", k17 * pa))
    pn = L["pa_nk"]
    yc = L["nk_y"][0] + L["nk_x"] - L["oluk"][0]
    for kod, k, xo, yo, i in zip(("M19", "NK3", "M20", "NK4"), ("DES", "SFE", "ASP", "FV"), L["oluk"], L["nk_y"], (-2, -1, 0, 1)):
        x0, x1, cy, h = K[k]
        a = np.array([x0 + L["nk_cik"], cy - h / 2])
        yr = a[1] - L["nk_in"]
        G[kod] = birlestir(kose([a, (a[0], yr), (xo, yr), (xo, yo), (L["x_yelpaze"], yo)], [0.09, 0.1, yc - yo]), s_egri((L["x_yelpaze"], yo), p("PRO", "l", i * pn)))
        G[kod + "_yazi"] = np.array([x0 + L["nk_yazi"], yr])
    xk, hs = L["nk5"]
    a = np.array([K["OBF"][1] - xk, K["OBF"][2] - K["OBF"][3] / 2 - halka_payi(L, "OBF")])
    x5, y5 = L["x_nk5"], L["nk_y"][4]
    b = (x5, a[1] - hs)
    G["NK5"] = birlestir(bez([a, (a[0], a[1] - 0.55 * hs), (x5, b[1] + 0.55 * hs), b]), kose([b, (x5, y5), (L["x_yelpaze"], y5)], [0.14]), s_egri((L["x_yelpaze"], y5), p("PRO", "l", 2 * pn)))
    G["NK5_yazi"] = np.array([x5, L["nk5_y"]])
    gx = (K["GDP"][0] + K["GDP"][1]) / 2
    G["GDP_bag"] = duz((gx, K["GDP"][2] + K["GDP"][3] / 2), (gx, d8 - 0.1))
    G["kelepce"] = (gx, d8 - 0.1, d9 + 0.1)
    return G


def kulvarlar(ax, L, soluk=0.0):
    s = fs.S
    y0, y1 = L["kulvar_y"]
    for aile, (x0, x1) in L["kulvar"].items():
        c = fs.ara_renk(s["aile_acik"][aile], "#FFFFFF", soluk) if soluk else s["aile_acik"][aile]
        ax.add_patch(FancyBboxPatch((x0, y0), x1 - x0, y1 - y0, boxstyle="round,pad=0,rounding_size=0.25", facecolor=c, edgecolor="none", zorder=0.5))
    x0, x1, y0, y1 = L["serit"]
    c = fs.ara_renk(s["aile_acik"]["notr"], "#FFFFFF", soluk) if soluk else s["aile_acik"]["notr"]
    ax.add_patch(FancyBboxPatch((x0, y0), x1 - x0, y1 - y0, boxstyle="round,pad=0,rounding_size=0.25", facecolor=c, edgecolor="none", zorder=0.5))


def dugum_ciz(ax, L, k, z=6.0):
    s = fs.S
    x0, x1, cy, h = L["kutu"][k]
    c = s["seri"][k]
    ust = fs.ustu(c)
    kenar = fs.kilif_rengi(k) if fs.kilifli(k) else c
    r = min(L["r"], h / 2)
    bic = dict(boxstyle=f"round,pad=0,rounding_size={r}")
    g = halka_payi(L, k)
    if g:
        ax.add_patch(FancyBboxPatch((x0 - g, cy - h / 2 - g), x1 - x0 + 2 * g, h + 2 * g, boxstyle=f"round,pad=0,rounding_size={r + g}", facecolor="white", edgecolor=kenar, lw=0.6, zorder=z - 0.1))
    kisa = k in ("GDP", "TFR") or L["stil"] == "kod"
    if kisa:
        ax.add_patch(FancyBboxPatch((x0, cy - h / 2), x1 - x0, h, facecolor=c, edgecolor=kenar, lw=0.6, zorder=z, **bic))
        if h > 0.6:
            ax.plot([(x0 + x1) / 2], [cy + 0.17], marker=fs.ISARET[k], ms=fs.ISARET_BOY, color=ust, mec=ust, mew=0.9 if fs.ISARET[k] == "x" else 0, zorder=z + 0.2)
            yazi(ax, (x0 + x1) / 2, cy - 0.17, k, serbest=False, ha="center", va="center_baseline", fontsize=fs.YAZI_KOD, fontweight="bold", color=ust, zorder=z + 0.2)
        else:
            ax.plot([x0 + 0.2], [cy], marker=fs.ISARET[k], ms=fs.ISARET_BOY, color=ust, mec=ust, mew=0.9 if fs.ISARET[k] == "x" else 0, zorder=z + 0.2)
            yazi(ax, x0 + 0.38, cy - 0.005, k, serbest=False, ha="left", va="center_baseline", fontsize=fs.YAZI_KOD, fontweight="bold", color=ust, zorder=z + 0.2)
        return
    bas = L["bas"]
    ax.add_patch(FancyBboxPatch((x0, cy - h / 2), x1 - x0, h, facecolor="white", edgecolor=kenar, lw=0.6, zorder=z, **bic))
    kafa = FancyBboxPatch((x0, cy - h / 2), x1 - x0, h, facecolor=c, edgecolor=kenar, lw=0.6, zorder=z + 0.1, **bic)
    ax.add_patch(kafa)
    kafa.set_clip_path(Rectangle((x0 - 0.05, cy - h), bas + 0.05, 2 * h, transform=ax.transData))
    ax.plot([x0 + 0.2], [cy], marker=fs.ISARET[k], ms=fs.ISARET_BOY, color=ust, mec=ust, mew=0.9 if fs.ISARET[k] == "x" else 0, zorder=z + 0.2)
    yazi(ax, x0 + 0.38, cy - 0.005, k, serbest=False, ha="left", va="center_baseline", fontsize=fs.YAZI_KOD, fontweight="bold", color=ust, zorder=z + 0.2)
    satirlar = E["kavram2"][k]
    sn = (x0 + bas, cy - h / 2, x1, cy + h / 2)
    for i, st in enumerate(satirlar):
        yy = cy + (len(satirlar) - 1) * 0.145 - i * 0.29
        yazi(ax, x0 + bas + 0.11, yy - 0.005, st, sn, serbest=False, ha="left", va="center_baseline", fontsize=fs.YAZI, zorder=z + 0.2)


def tsa_dugumu(ax, L, z=6.0):
    s = fs.S
    x0, x1, cy, h = L["tsa"]
    c = s["seri"]["OBF"]
    ax.add_patch(FancyBboxPatch((x0, cy - h / 2), x1 - x0, h, boxstyle=f"round,pad=0,rounding_size={h / 2}", facecolor=fs.acik_ton(c, 0.86, "#FFFFFF"), edgecolor=c, lw=0.8, zorder=z))
    t = E["figur1"]["kaynak"]["tsa"][0]
    yazi(ax, (x0 + x1) / 2, cy - 0.005, t, (x0, cy - h / 2, x1, cy + h / 2), serbest=False, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK, fontweight="bold", color=fs.koyu("OBF"), zorder=z + 0.1)


def yol_ozellikleri(kod):
    s = fs.S
    kay, hed, sinif, _ = MODEL[kod]
    return sinif, s["aile"][fs.SERI_AILE[kay]], s["aile"][fs.SERI_AILE[hed]]


def kesikleri_hesapla(G, yari, cizilen):
    out = {}
    for i, kod in enumerate(ZSIRA):
        if kod not in cizilen:
            continue
        out[kod] = bosluklar(G[kod], [(G[u], yari[u]) for u in ZSIRA[i + 1:] if u in cizilen])
    return out


def nk_ve_baglar(ax, L, G, kesik, z=2.0):
    s = fs.S
    nt = s["aile"]["notr"]
    for kod in ("M19", "NK3", "M20", "NK4", "NK5"):
        c = G[kod + "_yazi"]
        w = genislik(ax, kod, fontsize=fs.YAZI_KUCUK)
        sc = yakin_s(G[kod], c)
        yari = (0.19 if kod == "NK5" else w / 2 + 0.07)
        yol_ciz(ax, G[kod], "negatif", lw=0.8, renk_=nt, kesik=list(kesik.get(kod, ())) + [(sc - yari, sc + yari)], z=z, ok_boy=0.15, ok_en=0.11)
        yazi(ax, c[0], c[1] - 0.005, kod, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
    gx, y0, y1 = G["kelepce"]
    B = G["GDP_bag"]
    ax.plot(B[:, 0], B[:, 1], color=s["ikincil"], lw=0.8, ls=fs.CIZGI_TIPI["ikincil"], zorder=z)
    cizgi_kaydet(ax, B[:, 0], B[:, 1])
    ax.add_patch(FancyBboxPatch((gx - 0.07, y0), 0.14, y1 - y0, boxstyle="round,pad=0,rounding_size=0.07", facecolor="none", edgecolor=s["ikincil"], lw=0.8, zorder=5.5))


def figure1(klasor=None, ad="Figure1"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    H = 13.0
    fig, ax = tuval(H)
    L = duzen1()
    K = L["kutu"]
    F = E["figur1"]
    d = seri_oku()
    tsa = oku(SON / "tsa_yasa_standardize.csv")
    ty = oku(SON / "toda_yamamoto.csv")
    for m, isr in ty.drop_duplicates("model").set_index("model")["beklenen"].items():
        if m in E["beklenen"] and isr != E["beklenen"][m]:
            raise RuntimeError(f"{m}: beklenen işaret veriyle uyuşmuyor")
    kulvarlar(ax, L)
    y0k, y1k = L["kulvar_y"]
    y_kapak = 11.27
    for aile, (x0, x1) in L["kulvar"].items():
        kapak = FancyBboxPatch((x0, y0k), x1 - x0, y1k - y0k, boxstyle="round,pad=0,rounding_size=0.25", facecolor=fs.ara_renk(s["aile_acik"][aile], s["aile"][aile], 0.16), edgecolor="none", zorder=0.6)
        ax.add_patch(kapak)
        kapak.set_clip_path(Rectangle((x0, y_kapak), x1 - x0, 2.0, transform=ax.transData))

    def kaynak(kx, ky, anahtar, glif=None, **bic):
        a, b = F["kaynak"][anahtar]
        yazi(ax, kx, ky, a, ha="left", va="baseline", fontsize=fs.YAZI, fontweight="semibold")
        if glif:
            anket_glifi(ax, kx + genislik(ax, a, fontsize=fs.YAZI, fontweight="semibold") + 0.17, ky + 0.09, glif)
        yazi(ax, kx, ky - 0.31, b.format(**bic), ha="left", va="baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])

    xm, xa, xs = 0.97, 6.67, 12.82
    r1, r2 = 12.30, 11.68
    kaynak(xm, (r1 + r2) / 2, "fao", y=yil_araligi(d, "DES"))
    kaynak(xa, r1, "ncd_who", y1=yil_araligi(d, "OBF"), y2=yil_araligi(d, "ANE"))
    kaynak(xa, r2, "tsa", y=fs.aralik(int(tsa["dalga"].min()), int(tsa["dalga"].max()), 0), n=tsa["dalga"].nunique())
    kaynak(xs, r1, "gbd", y=yil_araligi(d, "HDP"))
    kaynak(xs, r2, "wpp", y=yil_araligi(d, "LB"))
    a, b = F["kaynak"]["wdi"]
    xw = K["GDP"][0] - 0.22
    yazi(ax, xw, K["GDP"][2] + 0.05, a, ha="right", va="baseline", fontsize=fs.YAZI, fontweight="semibold")
    yazi(ax, xw, K["GDP"][2] - 0.24, b.format(y=yil_araligi(d, "GDP")), ha="right", va="baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
    yazi(ax, xs, K["PRO"][2] + K["PRO"][3] / 2 + 0.075, F["kaynak"]["gbd"][0], ha="left", va="baseline", fontsize=fs.YAZI, fontweight="semibold")
    y_uyum = 10.99
    for aile, x in (("maruziyet", xm), ("ara", L["kulvar"]["ara"][0] + 0.12), ("sonuc", xs)):
        x_ = x - 0.02
        for t in np.atleast_1d(F["uyum"][aile]):
            w = genislik(ax, t, fontsize=fs.YAZI_KUCUK) + 0.26
            ax.add_patch(FancyBboxPatch((x_, y_uyum - 0.17), w, 0.34, boxstyle="round,pad=0,rounding_size=0.17", facecolor="white", edgecolor=s["aile"][aile], lw=0.6, zorder=2))
            yazi(ax, x_ + w / 2, y_uyum - 0.005, t, (x_, y_uyum - 0.17, x_ + w, y_uyum + 0.17), serbest=False, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK)
            x_ += w + 0.1
        if x_ - 0.1 > L["kulvar"][aile][1] - 0.05:
            raise RuntimeError(f"Figure 1 (b): {aile} adımları kulvara sığmıyor ({x_ - 0.1:.2f} > {L['kulvar'][aile][1] - 0.05:.2f})")
    xl, xr = L["kulvar"]["maruziyet"][0], L["kulvar"]["sonuc"][1]
    ax.add_patch(FancyBboxPatch((xl, 10.45), xr - xl, 0.27, boxstyle="round,pad=0,rounding_size=0.135", facecolor=fs.rampa_adim("notr", 2), edgecolor="none", alpha=0.85, zorder=1.2))
    yazi(ax, (L["kulvar"]["ara"][0] + L["kulvar"]["ara"][1]) / 2, 10.585, F["uyum"]["donusum"], serbest=False, ha="center", va="center", fontsize=fs.YAZI_KUCUK)

    G = geometri(L)
    tepsi(ax, L)
    cizilen = set(ZSIRA)
    yari = {k: SERIT_EN / 2 for k in ZSIRA}
    yari.update({k: 0.016 for k in ("M6", "M19", "NK3", "M20", "NK4", "NK5")})
    kesik = kesikleri_hesapla(G, yari, cizilen)
    nk_ve_baglar(ax, L, G, kesik)
    for i, kod in enumerate(ZSIRA):
        DISK_ENGEL[kod] = (G[kod], yari[kod], None)
        sinif, c0, c1 = yol_ozellikleri(kod)
        if sinif == "negatif":
            continue
        z = 3.0 + 0.1 * i
        if kod == "M6":
            yol_ciz(ax, G[kod], "ikincil", kesik=kesik[kod], z=z, ok_boy=0.16, ok_en=0.12)
        else:
            yol_ciz(ax, G[kod], sinif, c0, c1, gen=SERIT_EN, kesik=kesik[kod], z=z, ok_boy=0.19, ok_en=0.145)
    B = G["M6_bag"]
    ax.plot(B[:, 0], B[:, 1], color=ink, lw=fs.OMURGA, ls=fs.CIZGI_TIPI["ikincil"], zorder=3.4)
    ax.add_patch(Circle(B[-1], 0.045, facecolor=ink, edgecolor="none", zorder=5.6))
    cizgi_kaydet(ax, B[:, 0], B[:, 1])

    bek = E["beklenen"]
    ortak_inis = ("M4", "M5", "M6")
    for m in [k for k in ZSIRA if k in bek]:
        if m in ortak_inis:
            isaret_diski(ax, x_nokta(G[m], L["x_ust"][3] - DISK_UZAKLIK), bek[m], ad=m)
            continue
        for k in range(9):
            c = nokta(G[m], -(DISK_UZAKLIK + 0.05 * k))[0]
            if all(np.hypot(*(c - cb)) >= 2 * DISK_R + DISK_ARA for cb, _, _ in DISKLER) and all(
                    en_yakin(c[None, :], P) >= DISK_R + yr_ + 0.04 for ad_e, (P, yr_, _) in DISK_ENGEL.items() if ad_e != m and P is not None):
                break
        else:
            raise RuntimeError(f"Figure 1: {m} işaret dairesi yerleşmiyor")
        isaret_diski(ax, c, bek[m], ad=m)
    cx = {"M1": 5.62, "M2": 5.62, "M3": 11.32, "M4": 9.45, "M5": 7.55, "M15": 5.5, "M16": 11.35, "M17": 11.0, "M9": 7.45, "M7": 9.3, "M10": 4.98, "M8": 6.08}
    for m, x in cx.items():
        c = x_nokta(G[m], x)
        DISK_ENGEL[f"{m} çipi"] = (None, 0.0, cip(ax, c[0], c[1], MODEL[m][3], m))
    c = x_nokta(G["M6"], 9.75)
    DISK_ENGEL["M6 çipi"] = (None, 0.0, cip(ax, c[0], c[1], None, "M6"))
    c = x_nokta(G["M18"], 9.12)
    DISK_ENGEL["M18 çipi"] = (None, 0.0, cip(ax, c[0], c[1], "H6", "M18"))
    tx0, tx1, ty_, th_ = L["tsa"]
    DISK_ENGEL["TSA düğümü"] = (None, 0.0, (tx0, ty_ - th_ / 2, tx1, ty_ + th_ / 2))
    tsa_dugumu(ax, L)
    gx, ky0, ky1 = G["kelepce"]
    yazi(ax, gx + 0.16, (ky0 + y0k) / 2 + 0.005, F["cip"]["M11M14"], ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK, fontweight="semibold")
    for k in K:
        dugum_ciz(ax, L, k)

    y_an = 1.93
    son = sinif_anahtari(ax, 0.42, y_an, ("birincil", "ikincil", "keşifsel", "kopru", "negatif"), F["yol"], kosul=F["yol"]["kosul"])
    if son > W_CM - 0.3:
        raise RuntimeError("Figure 1: çizgi anahtarı sağ kenara taşıyor")

    yr = 1.17
    gen_r = [max(genislik(ax, st, fontsize=fs.YAZI) for st in satirlar) for satirlar in F["ray"]]
    duraklar = [1.12 + gen_r[0] / 2]
    for g0, g1 in zip(gen_r[:-1], gen_r[1:]):
        duraklar.append(duraklar[-1] + (g0 + g1) / 2 + 0.17)
    x_ok = duraklar[-1] + gen_r[-1] / 2 + 0.28
    ray = fs.gecis(fs.rampa_adim("notr", 3), fs.rampa_adim("notr", 6), 64)[None, :, :]
    ax.imshow(ray, extent=(duraklar[0], x_ok - 0.15, yr - 0.035, yr + 0.035), aspect="auto", origin="lower", interpolation="bilinear", zorder=2)
    ok_ucu(ax, np.array([[x_ok - 0.3, yr], [x_ok, yr]]), 0.2, 0.16, fs.rampa_adim("notr", 6), 3)
    for x, satirlar in zip(duraklar, F["ray"]):
        ax.add_patch(Circle((x, yr), 0.12, facecolor="white", edgecolor=ink, lw=0.9, zorder=4))
        ax.add_patch(Circle((x, yr), 0.045, facecolor=ink, edgecolor="none", zorder=4.1))
        for i, st in enumerate(satirlar):
            yazi(ax, x, yr - 0.50 - 0.3 * i, st, ha="center", va="baseline", fontsize=fs.YAZI)
    kr = F["karar"]
    r_g, bos_g = 0.12, 0.22
    etiketler = [np.atleast_1d(kr[a]) for a in ("k1", "k2", "k3")]
    gen_e = [max(genislik(ax, st.format(p=fs.it("p")), fontsize=fs.YAZI) for st in e) for e in etiketler]
    ara_g = max((gen_e[0] + gen_e[1]) / 2, (gen_e[1] + gen_e[2]) / 2) + 0.2
    gen_g = 2 * ara_g + 2 * r_g + bos_g
    xg = x_ok + 0.3 + max(gen_g / 2, ara_g + gen_e[0] / 2)
    karar_glifi(ax, xg, yr, ["konum"] * 3, True, r=r_g, ara=ara_g, bos=bos_g, z=3.0)
    for i, e in enumerate(etiketler):
        for j, st in enumerate(e):
            yazi(ax, xg + (i - 1) * ara_g, yr - 0.50 - 0.3 * j, st.format(p=fs.it("p")), ha="center", va="baseline", fontsize=fs.YAZI)
    xd = xg + gen_g / 2
    ax.plot([xd, xd + 0.28], [yr, yr], color=s["ikincil"], lw=0.5, zorder=3.0)
    cizgi_kaydet(ax, [xd, xd + 0.28], [yr, yr], 0.01)
    yazi(ax, xd + 0.36, yr - 0.005, kr["tani"], ha="left", va="center_baseline", fontsize=fs.YAZI)
    if xd + 0.36 + genislik(ax, kr["tani"], fontsize=fs.YAZI) > W_CM - 0.3:
        raise RuntimeError("Figure 1 (d): tanı etiketi sağ kenara taşıyor")
    for harf, yy in (("a", r1), ("b", y_uyum - 0.09), ("c", 9.95), ("d", yr - 0.09)):
        yazi(ax, 0.335, yy, fs.panel_metni(harf), ha="left", va="baseline", fontsize=fs.YAZI_PANEL)
    ax.set_xlim(0, W_CM)
    ax.set_ylim(0, H)
    denetim(fig, ad, kelime_ust=120)
    return fs.kaydet(fig, ad, klasor)


def kirilma_oku():
    b = oku(SON / "butunlesme_dereceleri.csv")
    out = {}
    for _, r in b.iterrows():
        k = str(r["bp_kirilmalar"]) if pd.notna(r["bp_kirilmalar"]) else ""
        out[r["seri"]] = [int(v) for v in k.split(";") if v.strip().isdigit()]
    return out


def kural_terimleri():
    b = oku(SON / "model_belirlemeleri.csv")
    out = {}
    for _, r in b.iterrows():
        if r.get("senaryo") != "ana" or r.get("durum") != "kestirildi" or r.get("aile") not in ("birincil", "ikincil") or pd.isna(r.get("kirilma_terimleri")):
            continue
        x, y = [v.strip() for v in str(r["yon"]).split("→")]
        terimler = re.findall(r"(DU|DT|DP)(\d{4})\(([^)]*)\)", str(r["kirilma_terimleri"]))
        if {(t, yl) for t, yl, _ in terimler} != set(re.findall(r"(DU|DT|DP)(\d{4})", str(r["belirleyici_S1"]))):
            raise RuntimeError(f"{r['model']}: kırılma terimleri ile S1 belirleyicileri uyuşmuyor")
        for tur, yl, neden in terimler:
            a = (x if neden.startswith("FBS") else y, tur, int(yl))
            out[a] = out.get(a, False) or r["aile"] == "birincil"
    return out


def log_isaretler(alt, ust):
    out = []
    for us in range(int(np.floor(np.log10(alt))), int(np.ceil(np.log10(ust))) + 1):
        out += [m * 10.0 ** us for m in (1, 2, 3, 5)]
    return [v for v in out if alt <= v <= ust]


def veri_cizgisi(ax, x, y, k, z=3.0, lw=fs.CIZGI, renk_=None, kayit=True):
    c = renk_ or renk(k)
    ax.plot(x, y, color="white", lw=fs.CIZGI_KILIF if not fs.kilifli(k) else fs.CIZGI_KILIF + 0.6, zorder=z, solid_capstyle="round")
    if fs.kilifli(k):
        ax.plot(x, y, color=fs.kilif_rengi(k), lw=lw + 0.7, zorder=z + 0.05, solid_capstyle="round")
    ax.plot(x, y, color=c, lw=lw, zorder=z + 0.1, solid_capstyle="round")
    if kayit:
        cizgi_kaydet(ax, x, y, 0.03)


def bant(ax, x, alt, ust, c, z=1.5):
    ax.fill_between(x, alt, ust, color=c, alpha=fs.BANT_ALFA, lw=0, zorder=z)
    for v in (alt, ust):
        ax.plot(x, v, color=c, lw=fs.BANT_KENAR, alpha=0.75, zorder=z + 0.1)


def uc_isareti(ax, x, y, k, z=5.0, ms=fs.ISARET_BOY):
    kenar = fs.kilif_rengi(k) if fs.kilifli(k) else "white"
    ax.plot([x], [y], marker=fs.ISARET[k], ms=ms + 0.6, color=renk(k), mec=kenar, mew=0.45, zorder=z, clip_on=False)


def uc_etiketleri(ax, ogeler, pw, ph, engel=(), bosluk=0.15):
    s = fs.S
    tr = ax.transData
    inv = ax.transAxes.inverted()
    cm = lambda x, y: inv.transform(tr.transform((x, y))) * (pw, ph)
    uc = [cm(o["x"], o["y"]) for o in ogeler]
    sira = np.argsort([u[1] for u in uc])
    ys = np.array([uc[i][1] for i in sira], float)
    for _ in range(300):
        degisti = False
        for i in range(1, len(ys)):
            if ys[i] - ys[i - 1] < 0.30 - 1e-6:
                f = (0.30 - (ys[i] - ys[i - 1])) / 2
                ys[i] += f
                ys[i - 1] -= f
                degisti = True
        if not degisti:
            break
    dikmeler = [(cm(x, a), cm(x, b)) for x, a, b in engel]
    for j, i in enumerate(sira):
        o = ogeler[i]
        kayik = abs(ys[j] - uc[i][1]) > 0.03
        x_yazi = uc[i][0] + bosluk + (0.17 if kayik else 0.0)
        w = genislik(ax, o["ad"], fontsize=fs.YAZI_KUCUK, fontweight="semibold")
        for p0, p1 in dikmeler:
            if x_yazi - 0.03 < p0[0] < x_yazi + w + 0.03 and min(p0[1], p1[1]) - 0.03 < ys[j] + 0.13 and max(p0[1], p1[1]) + 0.03 > ys[j] - 0.13:
                raise RuntimeError(f"uç etiketi başka bir işarete değiyor: {o['ad']}")
        if kayik:
            gx, gy = [(uc[i][0] + 0.1) / pw, (x_yazi - 0.03) / pw], [uc[i][1] / ph, ys[j] / ph]
            ax.plot(gx, gy, transform=ax.transAxes, color=s["ikincil"], lw=0.3, clip_on=False, zorder=2)
            cizgi_kaydet(ax, gx, gy, 0.01, tr=ax.transAxes)
        tx = ax.text(x_yazi / pw, (ys[j] - 0.01) / ph, o["ad"], transform=ax.transAxes, fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=o.get("renk", s["murekkep"]), ha="left", va="center_baseline", clip_on=False, zorder=6)
        SERBEST.append(tx)


def kulvar_anahtari(ar, cizilen, xm, y):
    s = fs.S
    K = E["figur"]["kulvar"]
    nt = s["seri"]["GDP"]
    tur_dolgu, tur_kenar = fs.rampa_adim("notr", 3), fs.rampa_adim("notr", 4)
    ogeler = []
    if "bp" in cizilen:
        ogeler.append((kulvar_bicimi("bp", nt), K["bp"], 0.0))
    terimler = [c for c in cizilen if c != "bp"]
    turler = [t for t in ("DU", "DT", "DP") if any(c[0] == t for c in terimler)]
    if turler:
        ogeler.append((None, K["s1"], 0.0))
        for t in turler:
            ogeler.append((dict(kulvar_bicimi(t, tur_kenar, True), mfc=tur_dolgu), K[t], 0.0))
        for i, dolu in enumerate(sorted({c[1] for c in terimler}, reverse=True)):
            ogeler.append((kulvar_bicimi(turler[0], nt, dolu), K["birincil" if dolu else "ikincil"], 0.25 if i == 0 else 0.0))
    gen = [genislik(ar, t, fontsize=fs.YAZI_KUCUK) for _, t, _ in ogeler]
    toplam = sum(g + ek + (0.2 if b else 0.0) for (b, _, ek), g in zip(ogeler, gen)) + 0.3 * (len(ogeler) - 1)
    x = xm - toplam / 2
    for (b, t, ek), g in zip(ogeler, gen):
        x += ek
        if b:
            ar.plot([x + 0.06], [y], ls="none", zorder=3, **b)
            x += 0.2
        yazi(ar, x, y - 0.005, t, ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=s["murekkep"] if b else s["ikincil"])
        x += g + (0.3 if b else 0.14)
    if x - 0.3 > W_CM - 0.3 or xm - toplam / 2 < 0.3:
        raise RuntimeError("Figure 2: kulvar anahtarı kenara taşıyor")


def figure2(klasor=None, ad="Figure2"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    T = E["figur"]
    OY = E["olay_yili"]
    d = seri_oku()
    bp = kirilma_oku()
    kk = kural_terimleri()
    yil = d["yil"].values
    ilk, son = int(yil.min()), int(yil.max())
    cak = oku(EK / "fbs_cakisma_yillari.csv")
    oran = oku(EK / "fbs_birlestirme_oranlari.csv").set_index("seri")["r"]
    sinir = int(cak["yil"].min())
    tk = oku(SON / "tsa_kalibre_yasa_standardize.csv")
    to = oku(SON / "tsa_yasa_standardize.csv")
    tsa = tk.merge(to, on="dalga").sort_values("dalga")
    son_b = int(max(tsa["dalga"].max(), son))
    dv = d.set_index("yil")
    H, OLCEK = 15.1, 0.1125
    X0 = ilk - 0.7
    YT, YB = 13.85, 3.15
    sol = {"a": 1.30, "b": 6.62, "c": 12.17}
    pw = {"a": (son + 0.7 - X0) * OLCEK, "b": (son_b + 0.7 - X0) * OLCEK, "c": (son + 0.7 - X0) * OLCEK}
    bit = {"a": son, "b": son_b, "c": son}
    bos_ust, bos_ad = 0.12, 0.40
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    ar = fig.add_axes([0, 0, 1, 1])
    ar.set_xlim(0, W_CM)
    ar.set_ylim(0, H)
    ar.axis("off")
    ar.set_autoscale_on(False)
    on_yil = {h: [v for v in range(ilk, bit[h] + 1) if v % 10 == 0] for h in sol}
    cizilen = set()
    eksenler = []

    def panel(h, y0, yuk, etiketli):
        ax = fig.add_axes([sol[h] / W_CM, y0 / H, pw[h] / W_CM, yuk / H])
        ax.set_xlim(X0, bit[h] + 0.7)
        ax.spines["bottom"].set_bounds(ilk, bit[h])
        ax.xaxis.set_major_locator(FixedLocator(on_yil[h]))
        ax.xaxis.set_minor_locator(FixedLocator([v for v in range(ilk, bit[h] + 1) if v % 10]))
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v, p: str(int(v))) if etiketli else NullFormatter())
        for v in on_yil[h]:
            ax.axvline(v, color="white", lw=0.5, zorder=0.6)
        eksenler.append(ax)
        return ax

    def kulvar(h, y0, etiketli, satirlar):
        yu = y0 - (0.46 if etiketli else bos_ust)
        cizilen.update(kulvar_ciz(ar, sol[h], pw[h], X0, OLCEK, yu, satirlar, bp, kk, on_yil[h]))
        return yu - KULVAR_SAT * len(satirlar)

    def ad_yaz(h, y_ust, metin, harf=None, ray=False):
        yy = y_ust + (0.68 if ray else 0.13)
        yazi(ar, sol[h], yy, metin, ha="left", va="baseline", fontsize=fs.YAZI)
        if harf:
            yazi(ar, sol[h] - 0.82, yy, fs.panel_metni(harf), ha="left", va="baseline", fontsize=fs.YAZI_PANEL)

    def kilavuz(ax, olaylar, acik_yer=None):
        tr = ax.get_xaxis_transform()
        for o in olaylar:
            if o["tur"] == "bant":
                a, b = o["yil"]
                ax.axvspan(a - 0.5, b + 0.5, facecolor=fs.rampa_adim("notr", 3), alpha=0.32, edgecolor="none", zorder=0.8)
                continue
            parca = [(0.0, 1.0)]
            if acik_yer and acik_yer[0] < o["yil"] < acik_yer[1]:
                parca = [(0.0, acik_yer[2]), (acik_yer[3], 1.0)]
            for a, b in parca:
                ax.plot([o["yil"]] * 2, [a, b], transform=tr, color=fs.rampa_adim("notr", 5), lw=0.55, zorder=0.9)
                cizgi_kaydet(ax, [o["yil"]] * 2, [a, b], 0.01, tr=tr)

    ser_a = ("DES", "SFE", "ASP", "FV")
    kod_a = {"DES": "lnDES", "SFE": "SFE", "ASP": "lnASP", "FV": "lnFV"}
    birim = {"DES": T["kcal"], "SFE": T["yuzde"], "ASP": T["gun_gram"], "FV": T["gun_gram"]}
    olay_a = [dict(tur="nokta", yil=int(OY["kriz"]), ad=T["olay_kriz"], sol=True), dict(tur="nokta", yil=sinir, ad=T["olay_fbs"], sol=False)]
    olay_c = [dict(tur="nokta", yil=int(OY["sdp"]), ad=T["olay_sdp_kisa"], sol=True), dict(tur="bant", yil=tuple(OY["covid"]), ad=T["olay_covid"], sol=True)]
    eski, yeni = {}, {}
    for k in ser_a:
        yeni[k] = dv.loc[sinir:, k]
        eski[k] = pd.concat([dv.loc[:sinir - 1, k], cak[cak["seri"] == k].set_index("yil")["eski"] * oran[k]])
    acik = max(np.log(max(eski[k].max(), yeni[k].max()) / min(eski[k].min(), yeni[k].min())) for k in ser_a) * 1.18
    ara_a = bos_ust + KULVAR_SAT + 0.12 + bos_ad
    yuk_a = (YT - YB - 3 * ara_a) / 4
    for i, k in enumerate(ser_a):
        y0 = YT - yuk_a - i * (yuk_a + ara_a)
        son_p = i == len(ser_a) - 1
        ax = panel("a", y0, yuk_a, son_p)
        ax.axvspan(X0, sinir, facecolor=fs.ara_renk(s["kagit"], fs.rampa_adim("notr", 3), 0.3), edgecolor="none", zorder=0.3)
        gen_e = genislik(ar, T["eski_yontem"], fontsize=fs.YAZI_KUCUK) / OLCEK
        orta = np.sqrt(max(eski[k].max(), yeni[k].max()) * min(eski[k].min(), yeni[k].min()))
        sinir_a = (orta * np.exp(-acik / 2), orta * np.exp(acik / 2))
        isr_a = guzel_isaretler(*sinir_a)
        f_et = float(np.log(np.sqrt(isr_a[-1] * isr_a[-2]) / sinir_a[0]) / acik) if len(isr_a) > 1 else 0.9
        kilavuz(ax, olay_a, (X0 + 0.9 - 0.5, X0 + 0.9 + gen_e + 0.5, f_et - 0.2 / yuk_a, f_et + 0.2 / yuk_a) if i == 0 else None)
        acik_ton = fs.ara_renk(fs.yazi_rengi(k) if fs.kilifli(k) else renk(k), s["kagit"], 0.3)
        ax.plot(eski[k].index, eski[k].values, color=acik_ton, lw=0.9, ls=fs.CIZGI_TIPI["eski"], zorder=2.1)
        cizgi_kaydet(ax, eski[k].index.values, eski[k].values, 0.02)
        veri_cizgisi(ax, yeni[k].index.values, yeni[k].values, k, z=3.0)
        ax.plot(yeni[k].index.values[:-1], yeni[k].values[:-1], ls="none", marker="o", ms=2.5, color=renk(k), mec=fs.kilif_rengi(k) if fs.kilifli(k) else "none", mew=0.35 if fs.kilifli(k) else 0, zorder=3.3)
        uc_isareti(ax, yeni[k].index.values[-1], yeni[k].values[-1], k)
        ax.set_yscale("log")
        ax.set_ylim(*sinir_a)
        ax.yaxis.set_major_locator(FixedLocator(isr_a))
        ax.yaxis.set_minor_locator(NullLocator())
        ax.yaxis.set_major_formatter(fs.bicimleyici(0))
        v_son = float(yeni[k].values[-1])
        tx = ax.text(1.0 + 0.2 / pw["a"], v_son, fs.sayi(v_son, 0 if v_son >= 100 else 1), transform=ax.get_yaxis_transform(), fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.koyu(k), ha="left", va="center_baseline", clip_on=False)
        SERBEST.append(tx)
        if i == 0:
            tx = ax.text(X0 + 0.9, f_et, T["eski_yontem"], transform=ax.get_xaxis_transform(), fontsize=fs.YAZI_KUCUK, color=s["ikincil"], ha="left", va="center_baseline", zorder=6)
            SERBEST.append(tx)
            yl0, yl1 = ax.get_ylim()
            c0 = yl0 * np.exp(0.12 * acik)
            xo = X0 + 1.3
            ax.plot([xo, xo], [c0, c0 * 1.1], color=ink, lw=0.9, solid_capstyle="butt", zorder=6)
            for v in (c0, c0 * 1.1):
                ax.plot([xo - 0.35, xo + 0.35], [v, v], color=ink, lw=0.6, zorder=6)
            tx = ax.text(xo + 1.0, c0 * 1.1 ** 0.5, T["olcek"], fontsize=fs.YAZI_KUCUK, color=ink, ha="left", va="center_baseline", zorder=6)
            SERBEST.append(tx)
        ad_yaz("a", y0 + yuk_a, T["a_ad"].format(k=k, b=birim[k]), "a" if i == 0 else None, ray=i == 0)
        kulvar("a", y0, son_p, [(k, kod_a[k])])

    co = renk("OBF")
    kal, kal_a, kal_u = 100 * tsa["obez_std_kal"].values, 100 * tsa["alt"].values, 100 * tsa["ust"].values
    oz = 100 * tsa["obez_std"].values
    oz_a, oz_u = oz - 196 * tsa["se"].values, oz + 196 * tsa["se"].values
    dalga = tsa["dalga"].values
    an = d[["yil", "ANE"]].dropna()
    b_alt, b_ust = np.floor(min(oz_a.min(), d["OBF_alt"].min()) - 1.6), np.ceil(max(d["OBF_ust"].max(), kal_u.max()) + 1.2)
    n_alt, n_ust = np.floor(an["ANE"].min() - 1.0), np.ceil(an["ANE"].max() + 1.0)
    ara_b = bos_ust + KULVAR_SAT + 0.12 + bos_ad
    birim_cm = (YT - YB - ara_b) / ((b_ust - b_alt) + (n_ust - n_alt))
    yuk_b, yuk_n = birim_cm * (b_ust - b_alt), birim_cm * (n_ust - n_alt)
    y0b = YT - yuk_b
    ax = panel("b", y0b, yuk_b, False)
    bant(ax, yil, d["OBF_alt"], d["OBF_ust"], co)
    veri_cizgisi(ax, yil, d["OBF"].values, "OBF")
    uc_isareti(ax, yil[-1], d["OBF"].values[-1], "OBF")
    ax.set_ylim(b_alt, b_ust)
    bosluk = 0.07 / birim_cm
    for x_, a_, b_ in zip(dalga, oz_u, kal_a):
        if b_ - a_ > 3 * bosluk:
            ax.plot([x_, x_], [a_ + bosluk, b_ - bosluk], color=fs.rampa_adim("notr", 4), lw=0.55, ls=(0, (0.9, 1.7)), zorder=3.4)
    ax.errorbar(dalga, kal, yerr=[kal - kal_a, kal_u - kal], fmt="o", ms=fs.ISARET_BOY, color=co, mec="white", mew=0.45, elinewidth=0.8, capsize=1.6, capthick=0.7, zorder=5, clip_on=False)
    ax.errorbar(dalga, oz, yerr=[oz - oz_a, oz_u - oz], fmt="o", ms=fs.ISARET_BOY - 0.4, mfc="white", color=co, mec=co, mew=0.75, elinewidth=0.8, capsize=1.6, capthick=0.7, zorder=5, clip_on=False)
    for x_, a_, b_, c_, e_ in zip(dalga, oz_a, oz_u, kal_a, kal_u):
        cizgi_kaydet(ax, [x_, x_], [a_, b_], 0.03)
        cizgi_kaydet(ax, [x_, x_], [c_, e_], 0.03)
    for v0, t in ((kal[0], T["tsa_kal"]), (oz[0], T["tsa_oz"])):
        tx = ax.text(dalga[0] - 0.28 / OLCEK, v0, t, ha="right", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=ink, zorder=6)
        SERBEST.append(tx)
    ax.yaxis.set_major_locator(FixedLocator(np.arange(5 * np.ceil(b_alt / 5), b_ust + 0.1, 5)))
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    uc_etiketleri(ax, [dict(x=yil[-1], y=d["OBF"].values[-1], ad=fs.sayi(float(d["OBF"].values[-1]), 1), k="OBF", renk=fs.koyu("OBF"))], pw["b"], yuk_b, [(x_, a_, b_) for x_, a_, b_ in zip(dalga, oz_a, kal_u) if x_ > son])
    ad_yaz("b", YT, T["obez_kadin"], "b", ray=True)
    kulvar("b", y0b, False, [("OBF", "lgOBF")])
    ax = panel("b", YB, yuk_n, True)
    veri_cizgisi(ax, an["yil"].values, an["ANE"].values, "ANE")
    uc_isareti(ax, an["yil"].values[-1], an["ANE"].values[-1], "ANE")
    ax.set_ylim(n_alt, n_ust)
    uc_etiketleri(ax, [dict(x=an["yil"].values[-1], y=an["ANE"].values[-1], ad=fs.sayi(float(an["ANE"].values[-1]), 1), k="ANE", renk=fs.koyu("ANE"))], pw["b"], yuk_n)
    ax.yaxis.set_major_locator(FixedLocator(np.arange(2 * np.ceil((n_alt + 0.5) / 2), n_ust - 0.4, 2)))
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    ad_yaz("b", YB + yuk_n, T["anemi"])
    kulvar("b", YB, True, [("ANE", "lgANE")])

    ara_c = bos_ust + 2 * KULVAR_SAT + 0.12 + bos_ad
    yuk_c = (YT - YB - ara_c) / 2
    for h, y0, ks, dis, yad, ust_p in (("c", YT - yuk_c, ("HDP", "MH"), None, T["vaka"], True), ("d", YB, ("NEO", "PTB"), "NMR", T["olum"], False)):
        ax = panel("c", y0, yuk_c, not ust_p)
        uclar = []
        acik_c = None
        alt, ust = np.inf, -np.inf
        for k in ks:
            bant(ax, yil, d[f"{k}_alt"], d[f"{k}_ust"], renk(k))
            veri_cizgisi(ax, yil, d[k].values, k)
            uc_isareti(ax, yil[-1], d[k].values[-1], k)
            for v in (f"{k}_alt", f"{k}_ust"):
                cizgi_kaydet(ax, yil, d[v].values, 0.01)
            uclar.append(dict(x=yil[-1], y=d[k].values[-1], ad=k, k=k))
            alt, ust = min(alt, d[f"{k}_alt"].min()), max(ust, d[f"{k}_ust"].max())
        if dis and "NEO28" in d.columns and d["NEO28"].notna().any():
            x28 = d[["yil", "NEO28"]].dropna()
            ax.plot(x28["yil"], x28["NEO28"], color=fs.ara_renk(renk("NEO"), s["kagit"], 0.2), lw=0.75, zorder=2.75)
            cizgi_kaydet(ax, x28["yil"].values, x28["NEO28"].values, 0.01)
            uclar.append(dict(x=x28["yil"].values[-1], y=x28["NEO28"].values[-1], ad="NEO28", k="NEO", renk=fs.koyu("NEO")))
            alt, ust = min(alt, x28["NEO28"].min()), max(ust, x28["NEO28"].max())
        ax.set_yscale("log")
        if not dis:
            ax.set_ylim(alt / 1.07, ust * 1.07)
        else:
            x = d[["yil", dis]].dropna()
            nt = s["seri"]["GDP"]
            ax.plot(x["yil"], x[dis], color=nt, lw=0.9, ls=fs.CIZGI_TIPI["dis"], zorder=2.7)
            cizgi_kaydet(ax, x["yil"].values, x[dis].values, 0.02)
            alt, ust = min(alt, x[dis].min()), max(ust, x[dis].max())
            ax.set_ylim(alt / 1.07, ust * 1.07)
            metin = T["nmr_tek"]
            xs_ = float(OY["covid"][0]) - 1.2 - genislik(ax, metin, fontsize=fs.YAZI_KUCUK) / OLCEK
            m = d["yil"] >= xs_ - 0.34 / OLCEK - 1
            tepe = max(float(d.loc[m, dis].max()), max(float(d.loc[m, f"{k}_ust"].max()) for k in ks))
            y_cm = cm_nokta(ax, [xs_], [tepe])[0][1] - y0 + 0.24
            for v in log_isaretler(*ax.get_ylim()):
                t_cm = cm_nokta(ax, [xs_], [v])[0][1] - y0
                if abs(y_cm - t_cm) < 0.14:
                    y_cm = t_cm + 0.19
            acik_c = (xs_ - 0.34 / OLCEK - 0.7, xs_ - 0.1 / OLCEK + 0.7, (y_cm - 0.14) / yuk_c, (y_cm + 0.14) / yuk_c)
            ax.plot([xs_ - 0.34 / OLCEK, xs_ - 0.1 / OLCEK], [y_cm / yuk_c] * 2, transform=ax.get_xaxis_transform(), color=nt, lw=0.9, ls=fs.CIZGI_TIPI["dis"], zorder=6)
            tx = ax.text(xs_, (y_cm - 0.005) / yuk_c, metin, transform=ax.get_xaxis_transform(), fontsize=fs.YAZI_KUCUK, color=ink, ha="left", va="center_baseline", zorder=6)
            SERBEST.append(tx)
        kilavuz(ax, olay_c, acik_c)
        yl0, yl1 = ax.get_ylim()
        ax.yaxis.set_major_locator(FixedLocator(log_isaretler(yl0, yl1)))
        ax.yaxis.set_minor_locator(NullLocator())
        ax.yaxis.set_major_formatter(fs.bicimleyici(0))
        uc_etiketleri(ax, uclar, pw["c"], yuk_c)
        ad_yaz("c", y0 + yuk_c, yad, h, ray=ust_p)
        kulvar("c", y0, not ust_p, [(k, "ln" + k) for k in ks])

    ry0, ry1 = YT + 0.14, YT + 0.46
    rc = (ry0 + ry1) / 2
    ray_pay = 0.1
    for h, olaylar in (("a", olay_a), ("c", olay_c)):
        xc = lambda v: sol[h] + (v - X0) * OLCEK
        uc0, uc1 = sol[h], sol[h] + pw[h]
        dolu = []
        for o in olaylar:
            if o["tur"] == "bant":
                a, b = o["yil"]
                xs, xe = xc(a - 0.5), xc(b + 0.5)
                ar.add_patch(Rectangle((xs, ry0), xe - xs, ry1 - ry0, facecolor=fs.rampa_adim("notr", 5), edgecolor="none", zorder=2))
            else:
                xs = xe = xc(o["yil"])
                ar.plot([xs, xs], [YT, ry0], color=fs.rampa_adim("notr", 5), lw=0.55, zorder=0.9)
                ar.plot([xs], [rc], marker="D", ms=3.4, color=fs.rampa_adim("notr", 6), mec="none", zorder=2)
                xs, xe = xs - 0.07, xe + 0.07
            w = genislik(ar, o["ad"], fontsize=fs.YAZI_KUCUK)
            x_yazi = xs - 0.09 if o["sol"] else xe + 0.09
            dolu += [(xs, xe), (x_yazi - w, x_yazi) if o["sol"] else (x_yazi, x_yazi + w)]
            yazi(ar, x_yazi, rc - 0.008, o["ad"], serbest=False, ha="right" if o["sol"] else "left", va="center_baseline", fontsize=fs.YAZI_KUCUK, zorder=3)
        dolu.sort()
        for (a0, a1), (b0, b1) in zip(dolu[:-1], dolu[1:]):
            if b0 - a1 < 0.06:
                raise RuntimeError(f"Figure 2: olay rayında öğeler birbirine değiyor ({h})")
        uc0, uc1 = min(uc0, dolu[0][0] - ray_pay), max(uc1, max(v[1] for v in dolu) + ray_pay)
        if uc0 < fs.KENAR_PAYI or uc1 > W_CM - fs.KENAR_PAYI:
            raise RuntimeError(f"Figure 2: olay rayı kenar payına taşıyor ({h})")
        ar.add_patch(Rectangle((uc0, ry0), uc1 - uc0, ry1 - ry0, facecolor=s["aile_acik"]["notr"], edgecolor="none", zorder=1))
    kulvar_anahtari(ar, cizilen, W_CM / 2, 0.47)
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def sinama_uygula(ty, hs, ar):
    ty, hs, ar = ty.copy(), hs.copy(), ar.copy()
    ty["B"] = 999
    ileri = ~ty["ters"]
    birincil = [k for k, v in MODEL.items() if v[2] == "birincil"]
    olcut = ["k1_ty", "k2_ardl", "k3_negatif_kontrol", "k4_tanilar"]
    if SINAMA == "desteklendi":
        hs["sinif_uygulanabilir_kosullar"] = "desteklendi"
        hs[olcut] = True
        ty.loc[ileri, "bootstrap_p"] = 0.004
    elif SINAMA == "kismen":
        hs["sinif_uygulanabilir_kosullar"] = "kısmen"
        hs[olcut] = [False, True, True, True]
        ty.loc[ileri, "bootstrap_p"] = 0.03
    elif SINAMA == "ters":
        ty.loc[~ileri, "bootstrap_p"] = 0.02
    elif SINAMA == "karma":
        for i, m in enumerate(birincil):
            hs.loc[m, "sinif_uygulanabilir_kosullar"] = ("desteklendi", "kısmen", "desteklenmedi")[i % 3]
            ty.loc[ileri & (ty["model"] == m), "bootstrap_p"] = (0.004, 0.03, 0.08, 0.4)[i % 4]
            if i % 2 == 0:
                ty.loc[~ileri & (ty["model"] == m), "bootstrap_p"] = 0.02
    else:
        raise RuntimeError(f"bilinmeyen sınama kipi: {SINAMA}")
    if SINAMA != "ters":
        for m in ("M4", "M5"):
            if m in ar.index and pd.notna(ar.loc[m, "beta_LR"]):
                ar.loc[m, "esbutunlesme"] = True
    ty["mc_se"] = np.sqrt(ty["bootstrap_p"] * (1 - ty["bootstrap_p"]) / 999)
    ty["holm_p"] = np.where(ty["holm_p"].notna(), np.minimum(1.0, ty["bootstrap_p"] * 9), np.nan)
    return ty, hs, ar


def figure3(klasor=None, ad="Figure3"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    F1, F3 = E["figur1"], E["figur3"]
    ty = oku(SON / "toda_yamamoto.csv")
    ty = ty[ty["senaryo"] == "ana"].copy()
    ty["ters"] = ty["ters"].map(dogru)
    hs = oku(SON / "hipotez_siniflamasi.csv").set_index("model")
    ar = oku(SON / "ardl.csv")
    ar = ar[ar["senaryo"] == "ana"].set_index("model")
    po = oku(SON / "h6_panel.csv").iloc[0]
    if SINAMA:
        ty, hs, ar = sinama_uygula(ty, hs, ar)
    B = int(ty["B"].max())
    pmin = 1.0 / (B + 1)
    esikler = [e for e in (0.05, 0.01) if e > pmin + 1e-12]
    s1 = ty[ty["belirleme"] == "S1"]
    ileri = s1[~s1["ters"]].set_index("model")
    geri = s1[s1["ters"]].set_index("model")
    for m, r in ileri.iterrows():
        kod = m[:2] if m.startswith("M6") else m
        a, b = [E["kisa"][v.strip()] for v in r["yon"].split("→")]
        if kod in MODEL and not m.startswith("M6") and (a, b) != MODEL[kod][:2]:
            raise RuntimeError(f"{m}: yön veriyle uyuşmuyor ({a} → {b})")
    siniflar = {}
    for m in [k for k, v in MODEL.items() if v[2] == "birincil"]:
        if m not in hs.index:
            raise RuntimeError(f"{m}: hipotez_siniflamasi.csv içinde yok")
        sn = hs.loc[m, "sinif_uygulanabilir_kosullar"]
        if sn not in ("desteklendi", "kısmen", "desteklenmedi"):
            raise RuntimeError(f"{m}: bilinmeyen sınıf '{sn}'")
        siniflar[m] = sn
    kestirilen = lambda m: m in ileri.index or any(str(i).startswith(m) and m == "M6" for i in ileri.index)
    yedek = {m for m, r in ileri.iterrows() if str(r.get("d_max_kurali", "")).startswith("S3")}

    H = 11.6
    fig, ax = tuval(H)
    silik = s["sonuc_sinif"]["desteklenmedi"]
    anahtar = {}
    yk1, yk2, yk3 = 1.20, 0.84, 0.48
    ara_o = 0.26
    kr = F1["karar"]

    def etiket(x, y, metin, renk_=None):
        yazi(ax, x, y - 0.005, metin, ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=renk_ or ink)
        return x + genislik(ax, metin, fontsize=fs.YAZI_KUCUK) + ara_o

    x0 = 10.72
    nk_s1 = s1[(~s1["ters"]) & s1["aile"].isin(["negatif", "negatif ek"])]
    nk_yok = len(nk_s1) > 0 and not any(dogru(v) for v in nk_s1["tani_ok"])
    aileler, halka_var = p_sacilim(ax, s1, 1.62, 2.22, 8.48)
    xa = 0.42
    for a in [a for a in AILE_SIRA if a in aileler]:
        _, isr, ms = AILE_A[a]
        ax.plot([xa + 0.07], [yk1], marker=isr, ms=ms, color=aile_renk(a), mec="white", mew=0.4, ls="none", zorder=5)
        xa = etiket(xa + 0.22, yk1, F1["yol"][a])
    son_a1 = xa - ara_o
    son_a = 0.42
    if halka_var:
        ax.plot([0.49], [yk2], marker="o", ms=AILE_A["birincil"][2], color=aile_renk("birincil"), mec="white", mew=0.4, ls="none", zorder=5)
        ax.add_patch(Circle((0.49, yk2), halka_yaricap("birincil"), facecolor="none", edgecolor=s["ikincil"], lw=0.45, zorder=5.1))
        son_a = etiket(0.71, yk2, F3["patlayici"].format(k=fs.sayi(PATLAYICI, 2))) - ara_o

    gruplar = [["M1", "M2", "M3", "M4", "M5", "M7", "M8", "M9", "M10"], ["M6", "M11", "M12", "M13", "M14"], ["M15", "M16", "M17"], ["M18"], ["M19", "M20", "NK3", "NK4", "NK5"]]
    sat, ara = 0.37, 0.13
    x_kod, x_i1, x_i2, x_dur = x0 + 1.03, x0 + 1.24, x0 + 1.58, x0 + 1.86
    xp0 = x0 + 2.14
    xg = W_CM - 0.3 - 0.29
    y_ust = 10.56
    gri = fs.rampa_adim("notr", 5)
    gri_bag = fs.rampa_adim("notr", 4)
    kay = 0.1
    bek = E["beklenen"]
    esb = [m for m in ar.index if dogru(ar.loc[m, "esbutunlesme"]) and pd.notna(ar.loc[m, "beta_LR"])]

    def anlamli(v):
        return max(0, min(3, 1 - int(np.floor(np.log10(abs(v)))))) if v else 1

    beta_deger = {m: float(ar.loc[m, "beta_LR"]) for m in esb}
    if pd.notna(po["beta"]):
        beta_deger["M18"] = float(po["beta"])
    beta_yazi = {m: E["figur"]["beta"].format(b=fs.it("β"), v=fs.sayi(v, anlamli(v))) for m, v in beta_deger.items()}
    xb1 = xg - 0.42
    yigin = [("✓", kr["saglandi"]), ("✗", kr["saglanmadi"]), ("–", kr["uygulanamaz"])] + ([("na", F3["nk_yok"])] if nk_yok else []) + [("baslik", kr["tani"]), ("gecti", kr["gecti"]), ("gecmedi", kr["gecmedi"])]
    ib = [t_ for t_, _ in yigin].index("baslik")
    if beta_yazi:
        yigin.append(("isaret", F3["beklenen"]))
    yigin_w = 0.42 + max(genislik(ax, t, fontsize=fs.YAZI_KUCUK) for _, t in yigin)
    if beta_yazi:
        gen_b = max(genislik(ax, t, fontsize=fs.YAZI_KUCUK) for t in beta_yazi.values())
        xp1 = xb1 - gen_b - 0.1 - 2 * DISK_R - 0.18
    else:
        xp1 = xg - 0.5
    xp1 = min(xp1, W_CM - 0.3 - yigin_w - 0.25)
    if max(son_a, son_a1) > x0 - 0.15:
        raise RuntimeError("Figure 3: (a) anahtarı (b) anahtarına taşıyor")
    if xp1 - xp0 < 2.0:
        raise RuntimeError(f"Figure 3: p ekseni çok dar ({xp1 - xp0:.2f} cm)")
    cizilen_p = [float(po["p_wild"])]
    for m in ileri.index:
        q = ty[(ty["model"] == m) & (~ty["ters"])]
        cizilen_p += [float(v) for v in q["bootstrap_p"]] + [float(v) for v in q["holm_p"].dropna()]
        cizilen_p.append(max(pmin, float(ileri.loc[m, "bootstrap_p"]) - 1.96 * float(ileri.loc[m, "mc_se"])))
        if m in geri.index:
            cizilen_p.append(float(geri.loc[m, "bootstrap_p"]))
    taban = 10.0 ** -int(np.floor(np.log10(B + 1) + 1e-9))
    p_alt = max(10.0 ** np.floor(np.log10(max(min(cizilen_p), pmin)) + 1e-9), taban)
    p_alt = min(p_alt, 0.01)
    onluk = int(round(-np.log10(p_alt)))
    px = lambda p: xp0 + (xp1 - xp0) * np.log10(np.clip(p, p_alt, 1.0)) / np.log10(p_alt)
    ara_cizgi = [10.0 ** -us for us in range(0, onluk + 1)] + [v * 10.0 ** -us for us in range(0, onluk) for v in (0.5, 0.2) if v * 10.0 ** -us > p_alt and v * 10.0 ** -us not in esikler]
    esik_cizgileri = [(px(e), esik_bicimi(e)) for e in esikler if e >= p_alt]
    x05 = px(0.05) if 0.05 in esikler and 0.05 >= p_alt else None

    def yan_hatasi(kutular_):
        if x05 is None:
            return False
        return any(k[2] > x05 if xa < x05 else k[0] < x05 for k, xa in kutular_)

    y = y_ust
    onceki_h = None
    tum_engel = [((xp0 + xp1) / 2, y_ust + 0.3, (xp1 - xp0) / 2 + 0.2, 0.3)]
    tum_isaret, tum_etiket = [], []
    panel = (xp0 - 0.1, xp1 + 0.1)
    y_yigin = y_ust - sat * len(gruplar[0]) - ara - 0.12
    yigin_y = [y_yigin - 0.15 - 0.3 * i - (0.08 if i >= ib else 0.0) - (0.08 if tur == "isaret" else 0.0) for i, (tur, _) in enumerate(yigin)]
    yigin_bant = (min(yigin_y) - 0.15, max(yigin_y) + 0.15)
    xy = W_CM - 0.3 - yigin_w

    def sag_sinir(m, yc):
        sag = W_CM - 0.3
        if m in siniflar:
            sag = min(sag, xg - (0.15 + 0.055 + 0.055) - 0.12)
        if m in beta_yazi:
            sag = min(sag, xb1 - genislik(ax, beta_yazi[m], fontsize=fs.YAZI_KUCUK) - 0.1 - 2 * DISK_R - 0.12)
        if yc - sat / 2 < yigin_bant[1] and yc + sat / 2 > yigin_bant[0]:
            sag = min(sag, xy - 0.12)
        return sag

    for gi, grup in enumerate(gruplar):
        yb = y - sat * len(grup)
        ax.add_patch(Rectangle((xp0 - 0.1, yb), xp1 - xp0 + 0.2, y - yb, facecolor=s["kagit"], edgecolor="none", zorder=1))
        for v in ara_cizgi:
            ax.plot([px(v)] * 2, [yb, y], color="white", lw=0.6 if v in (1.0, 0.1, 0.01, 0.001, 0.0001) else 0.45, zorder=1.1)
        for xe, bicim_e in esik_cizgileri:
            ax.plot([xe] * 2, [yb, y], zorder=1.2, **bicim_e)
        for j, m in enumerate(grup):
            yc = y - sat * (j + 0.5)
            kay_, hed, sinif, hip = MODEL[m]
            if j:
                ax.plot([xp0 - 0.1, xp1 + 0.1], [yc + sat / 2] * 2, color="white", lw=0.5, zorder=1.05)
            if hip != onceki_h:
                cip(ax, x0, yc, F3["nk"] if hip == "NK" else hip, None, hiza="left", z=6, yuk=0.3)
            onceki_h = hip
            nt = sinif == "negatif"
            yazi(ax, x_kod, yc - 0.005, m, ha="right", va="center_baseline", fontsize=fs.YAZI, fontweight="bold", color=s["ikincil"] if nt else ink)
            for xx, kk_ in ((x_i1, kay_), (x_i2, hed)):
                kenar = fs.kilif_rengi(kk_) if fs.kilifli(kk_) else renk(kk_)
                ax.plot([xx], [yc], marker=fs.ISARET[kk_], ms=fs.ISARET_BOY - 0.3, color=renk(kk_), mec=kenar, mew=0.8 if fs.ISARET[kk_] == "x" else 0.4, zorder=5)
            ok_ucu(ax, np.array([[x_i1 + 0.1, yc], [x_i2 - 0.11, yc]]), 0.08, 0.08, s["soluk"], 5)
            if m in beta_yazi:
                yazi(ax, xb1, yc - 0.005, beta_yazi[m], ha="right", va="center_baseline", fontsize=fs.YAZI_KUCUK)
                isaret_diski(ax, (xb1 - genislik(ax, beta_yazi[m], fontsize=fs.YAZI_KUCUK) - 0.1 - DISK_R, yc), bek[m], z=6)
            if m == "M18":
                ax.plot([px(float(po["p_wild"]))], [yc], marker="o", ms=4.2, color=renk(kay_), mec="white", mew=0.4, zorder=6)
                tum_isaret.append((m, (px(float(po["p_wild"])), yc, R_ANA, R_ANA)))
                continue
            satirlar_m = [i for i in ileri.index if i == m or (m == "M6" and str(i).startswith("M6"))]
            if not satirlar_m:
                ax.add_patch(Rectangle((x_dur - 0.075, yc - 0.075), 0.15, 0.15, facecolor="white", edgecolor=silik, lw=0.7, zorder=5))
                continue
            if any(mm in yedek for mm in satirlar_m):
                ax.plot([x_dur, x_dur], [yc - 0.075, yc + 0.075], color=ink, lw=1.7, solid_capstyle="butt", zorder=5)
                anahtar["yedek"] = True
            for mm in satirlar_m:
                r = ileri.loc[mm]
                p = float(r["bootstrap_p"])
                xp_ = px(p)
                c = s["seri"]["GDP"] if nt else renk(kay_)
                kenar = fs.kilif_rengi(kay_) if (fs.kilifli(kay_) and not nt) else "white"
                engel = [(xp_, yc, R_ANA, R_ANA)]
                mc_cubuk = []
                lo, hi = max(pmin, p - 1.96 * float(r["mc_se"])), min(1.0, p + 1.96 * float(r["mc_se"]))
                if max(px(lo) - xp_, xp_ - px(hi)) > R_ANA + 0.02:
                    ax.plot([px(lo), px(hi)], [yc, yc], color=c, lw=0.9, marker="|", ms=3.2, mew=0.8, zorder=5.2, solid_capstyle="butt")
                    engel.append(((px(lo) + px(hi)) / 2, yc, (px(lo) - px(hi)) / 2 + 0.03, 0.06))
                    mc_cubuk = [engel[-1]]
                    anahtar["mc"] = True
                ust_olanlar = list(engel)
                if mm in geri.index:
                    xr = px(float(geri.loc[mm, "bootstrap_p"]))
                    k_ = KAY_GENIS if any(abs(xr - xo) < ro + R_TERS + 0.01 for xo, _, ro, _ in ust_olanlar) else kay
                    ax.plot([xr], [yc - k_], marker="o", ms=3.0, mfc="white", mec=c, mew=0.7, zorder=5.4)
                    engel.append((xr, yc - k_, R_TERS, R_TERS))
                elmas = None
                if pd.notna(r.get("holm_p")):
                    xh = px(float(r["holm_p"]))
                    k_ = KAY_GENIS if any(abs(xh - xo) < ro + R_HOLM + 0.01 for xo, _, ro, _ in ust_olanlar) else kay
                    ax.plot([xh], [yc + k_], marker="D", ms=2.8, color=ink, mec="white", mew=0.4, zorder=5.5)
                    engel.append((xh, yc + k_, R_HOLM, R_HOLM))
                    elmas = (xh, yc + k_)
                ucgenler = []
                for bel, bicim in (("S0", "v"), ("S2", "^")):
                    q = ty[(ty["model"] == mm) & (ty["belirleme"] == bel) & (~ty["ters"])]
                    if len(q):
                        ucgenler.append((bel, bicim, px(float(q["bootstrap_p"].iloc[0]))))

                def ucgen_yerlestir(etiketler):
                    kutular_ = [(xa + ra, k[1], k[2], k[3]) if k[0] > xa else (k[0], k[1], xa - ra, k[3]) for k, xa, ra in etiketler]
                    kutu_dolu = [kutu_engeli(k) for k in kutular_]
                    isaret_dolu = list(engel[1:])
                    dolu = list(engel) + kutu_dolu
                    secimler = []
                    for _, _, xv in ucgenler:
                        secim = None
                        for dy in (0.0, -kay, kay, -KAY_GENIS, KAY_GENIS):
                            if any(abs(xv - xo) < R_UCGEN + abs(rx) + 0.01 and abs(yc + dy - yo) < R_UCGEN + ry + 0.005 for xo, yo, rx, ry in dolu):
                                continue
                            if dy == 0.0 and any(kutu_kesisir((min(xp_, xv), yc - 0.01, max(xp_, xv), yc + 0.01), k) for k in kutular_):
                                continue
                            secim = dy
                            break
                        if secim is None:
                            for dy in (-kay, kay, -KAY_GENIS, KAY_GENIS):
                                if abs(xv - xp_) < R_ANA + R_UCGEN and abs(dy) < R_ANA + 0.03:
                                    continue
                                if any(abs(xv - xo) < UCGEN_GEVSEK * R_UCGEN + abs(rx) and abs(yc + dy - yo) < UCGEN_GEVSEK * R_UCGEN + ry for xo, yo, rx, ry in isaret_dolu):
                                    continue
                                if any(abs(xv - xo) < R_UCGEN + abs(rx) and abs(yc + dy - yo) < R_UCGEN + ry for xo, yo, rx, ry in kutu_dolu):
                                    continue
                                secim = dy
                                break
                        secimler.append(secim)
                        dolu.append((xv, yc + (secim or 0.0), R_UCGEN, R_UCGEN))
                        isaret_dolu.append(dolu[-1])
                    return secimler

                ucgen_taban = ucgen_yerlestir([])

                def kopukluk(etiketler):
                    sim = ucgen_yerlestir(etiketler)
                    if any(sv is None and tv is not None for sv, tv in zip(sim, ucgen_taban)):
                        return None
                    if any(sv is None and any(kutu_kesisir(k, engel_kutusu((xv, yc, R_UCGEN, R_UCGEN))) for k, _, _ in etiketler) for sv, (_, _, xv) in zip(sim, ucgenler)):
                        return None
                    return sum((sv or 0.0) != (tv or 0.0) for sv, tv in zip(sim, ucgen_taban))

                kural = etiket_kurali(p, r.get("holm_p"))
                yerlesen_etiket = []
                if kural is not None:
                    renk_p = s["ikincil"] if nt else fs.koyu(kay_)
                    bant = (yc - sat / 2 + 0.01, yc + sat / 2 - 0.01)
                    sinir_ = (x_dur + 0.12, sag_sinir(m, yc))
                    cizgiler_ = [(px(e), e == 0.05) for e in esikler if e >= p_alt]
                    engeller_ = [e for e in engel[1:] if e not in mc_cubuk] + tum_engel
                    secenek = []
                    yanli = lambda v: v[0][0]
                    parcalar = etiket_parcalari(kural, renk_p)
                    for skor, kutu, taban_ in etiket_adaylari(ax, xp_, yc, parcalar, engeller_, sinir_, panel, bant, cizgiler_, mc_cubuk):
                        kop = kopukluk([(kutu, xp_, R_ANA)])
                        if kop is not None:
                            secenek.append(((yan_hatasi([(kutu, xp_)]), 0) + skor[:4] + (kop,) + skor[4:], [(parcalar, kutu, taban_, xp_, R_ANA)]))
                    if all(yanli(v) for v in secenek) and kural[1] is not None and elmas is not None:
                        p_parca = etiket_parcalari((kural[0], None), renk_p)
                        h_parca = [(p_yaz(kural[1]), ink, "normal")]
                        for skor, kutu, taban_ in sorted(etiket_adaylari(ax, xp_, yc, p_parca, engeller_, sinir_, panel, bant, cizgiler_, mc_cubuk), key=lambda v: (yan_hatasi([(v[1], xp_)]), v[0])):
                            ek_engel = [e for e in engeller_ if e[:2] != elmas] + [engel[0]] + mc_cubuk + [kutu_engeli(kutu)]
                            bulundu = False
                            for skor2, kutu2, taban2 in sorted(etiket_adaylari(ax, elmas[0], elmas[1], h_parca, ek_engel, sinir_, panel, bant, cizgiler_, r0=R_HOLM), key=lambda v: v[0]):
                                kop = kopukluk([(kutu, xp_, R_ANA), (kutu2, elmas[0], R_HOLM)])
                                if kop is not None:
                                    secenek.append(((yan_hatasi([(kutu, xp_)]), 1) + skor[:4] + (kop,) + skor[4:] + skor2, [(p_parca, kutu, taban_, xp_, R_ANA), (h_parca, kutu2, taban2, elmas[0], R_HOLM)]))
                                    bulundu = True
                                    break
                            if bulundu:
                                break
                    if all(yanli(v) for v in secenek) and kural[1] is not None:
                        p_parca = etiket_parcalari((kural[0], None), renk_p)
                        h_parca = [(f"{E['figur3']['holm']} {p_yaz(kural[1])}", s["ikincil"], "normal")]
                        for skor, kutu, taban_ in sorted(etiket_adaylari(ax, xp_, yc, p_parca, engeller_, sinir_, panel, bant, cizgiler_, mc_cubuk), key=lambda v: (yan_hatasi([(v[1], xp_)]), v[0])):
                            if yan_hatasi([(kutu, xp_)]):
                                break
                            ek_engel = engeller_ + mc_cubuk + [kutu_engeli(kutu)]
                            bulundu = False
                            for skor2, kutu2, taban2 in sorted(etiket_adaylari(ax, xp_, yc, h_parca, ek_engel, sinir_, panel, bant, cizgiler_, mc_cubuk, r0=R_ANA + HOLM_ARA), key=lambda v: v[0]):
                                if (kutu2[0] > xp_) == (kutu[0] > xp_):
                                    continue
                                kop = kopukluk([(kutu, xp_, R_ANA), (kutu2, xp_, R_ANA)])
                                if kop is not None:
                                    secenek.append(((False, 2) + skor[:4] + (kop,) + skor[4:] + skor2, [(p_parca, kutu, taban_, xp_, R_ANA), (h_parca, kutu2, taban2, xp_, R_ANA)]))
                                    bulundu = True
                                    break
                            if bulundu:
                                break
                    if all(yanli(v) for v in secenek) and kural[1] is not None:
                        p_parca = etiket_parcalari((kural[0], None), renk_p)
                        h_parca = [(f"{E['figur3']['holm']} {p_yaz(kural[1])}", s["ikincil"], "normal")]
                        for skor, kutu, taban_ in sorted(etiket_adaylari(ax, xp_, yc, p_parca, engeller_, sinir_, panel, bant, cizgiler_, mc_cubuk), key=lambda v: (yan_hatasi([(v[1], xp_)]), v[0]))[:40]:
                            pk = kutu_engeli(kutu)
                            ek_engel = engeller_ + [engel[0]] + mc_cubuk + [pk]
                            bulundu = False
                            for skor2, kutu2, taban2 in sorted(etiket_adaylari(ax, pk[0], pk[1], h_parca, [], sinir_, panel, bant, cizgiler_, ek_engel, pk[2] - ETIKET_PAY), key=lambda v: v[0]):
                                kop = kopukluk([(kutu, xp_, R_ANA), (kutu2, pk[0], pk[2])])
                                if kop is not None:
                                    secenek.append(((yan_hatasi([(kutu, xp_)]), 3) + skor[:4] + (kop,) + skor[4:] + skor2, [(p_parca, kutu, taban_, xp_, R_ANA), (h_parca, kutu2, taban2, pk[0], pk[2])]))
                                    bulundu = True
                                    break
                            if bulundu:
                                break
                    if not secenek:
                        raise RuntimeError(f"Figure 3: {mm} için {'p ve Holm' if kural[1] is not None else 'p'} etiketi satır bandına yerleşmiyor")
                    yerlesen_etiket = min(secenek, key=lambda v: v[0])[1]
                    for parca_, kutu, taban_, xa, _ in yerlesen_etiket:
                        etiket_ciz(ax, parca_, kutu, taban_, panel, mm, xa, yc, esik_cizgileri)
                        tum_etiket.append((mm, kutu, bant))
                yerler = ucgen_yerlestir([(kutu, xa, ra) for _, kutu, _, xa, ra in yerlesen_etiket])
                for (bel, bicim, xv), dy in zip(ucgenler, yerler):
                    dy = dy or 0.0
                    if dy == 0.0 and abs(xv - xp_) > R_ANA + R_UCGEN:
                        yon_ = np.sign(xv - xp_)
                        ax.plot([xp_ + yon_ * R_ANA, xv - yon_ * R_UCGEN], [yc, yc], color=gri_bag, lw=0.55, ls=BAG_CIZGI, zorder=5.0)
                    ax.plot([xv], [yc + dy], marker=bicim, ms=3.0, color=gri, mec="white", mew=0.5, zorder=5.3)
                    engel.append((xv, yc + dy, R_UCGEN, R_UCGEN))
                    anahtar[bel] = True
                ax.plot([xp_], [yc], marker="o", ms=4.2, color=c, mec=kenar, mew=0.4, zorder=6)
                tum_isaret.extend((mm, (xo, yo, abs(rx), ry)) for xo, yo, rx, ry in engel)
                tum_engel.extend((xo, yo, abs(rx), ry) for xo, yo, rx, ry in engel)
                tum_engel.extend(kutu_engeli(kutu) for _, kutu, _, _, _ in yerlesen_etiket)
            if m in siniflar:
                h_ = hs.loc[m]
                karar_glifi(ax, xg, yc, [dogru(h_["k1_ty"]), dogru(h_["k2_ardl"]), "na" if nk_yok else dogru(h_["k3_negatif_kontrol"])], dogru(h_["k4_tanilar"]), r=0.055, ara=0.15)
        if gi == 0:
            yerlesen = []
            adaylar = [(1.0, fs.sayi(1, 0))] + [(e, fs.sayi(e, 2)) for e in esikler] + [(0.5, fs.sayi(0.5, 1)), (0.2, fs.sayi(0.2, 1)), (p_alt, fs.sayi(p_alt, max(2, onluk)))]
            adaylar += [(10.0 ** -us, fs.sayi(10.0 ** -us, max(1, us))) for us in range(1, onluk)]
            for v, t in adaylar:
                if v < p_alt - 1e-12 or any(abs(v - vo) < 1e-12 for vo, _ in yerlesen):
                    continue
                w = genislik(ax, t, fontsize=fs.YAZI_KUCUK)
                if any(abs(px(v) - px(vo)) < (w + wo) / 2 + 0.03 for vo, wo in yerlesen):
                    continue
                yerlesen.append((v, w))
                ax.plot([px(v)] * 2, [y, y + 0.05], color=s["ikincil"], lw=0.5, zorder=2)
                yazi(ax, px(v), y + 0.1, t, ha="center", va="baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
            for v in ara_cizgi:
                if not any(abs(v - vo) < 1e-12 for vo, _ in yerlesen):
                    ax.plot([px(v)] * 2, [y, y + 0.035], color=s["ikincil"], lw=0.4, zorder=2)
            yazi(ax, (xp0 + xp1) / 2, y + 0.43, F3["p"].format(p=fs.it("p")), ha="center", va="baseline", fontsize=fs.YAZI)
            for harf, xh in (("a", 0.40), ("b", x0)):
                yazi(ax, xh, y + 0.43, fs.panel_metni(harf), ha="left", va="baseline", fontsize=fs.YAZI_PANEL)
        y = yb - ara
    for i, (tur, t) in enumerate(yigin):
        yy = y_yigin - 0.15 - 0.3 * i - (0.08 if i >= ib else 0.0) - (0.08 if tur == "isaret" else 0.0)
        gx_ = xy + 0.16
        if tur in ("✓", "✗", "–"):
            glif_daire(ax, gx_, yy, {"✓": True, "✗": False, "–": None}[tur], 0.062, 5)
        elif tur == "na":
            glif_daire(ax, gx_, yy, "na", 0.062, 5)
        elif tur in ("gecti", "gecmedi"):
            glif_cerceve(ax, gx_, yy, 0.30, 0.2, tur == "gecti", 5)
        elif tur == "isaret":
            isaret_diski(ax, (gx_, yy), "+", z=5)
        etiket(xy + (0.0 if tur == "baslik" else 0.42), yy, t, s["ikincil"] if tur == "baslik" else None)
    if y_yigin - 0.15 - 0.3 * (len(yigin) - 1) - 0.16 - 0.15 < y_ust - sat * sum(len(g) for g in gruplar[:3]) - 2 * ara:
        raise RuntimeError("Figure 3: ölçüt anahtarı H5 bloğunun altına taşıyor")
    konum = " · ".join(kr[k].format(p=fs.it("p")) for k in ("k1", "k2", "k3_tek"))
    xr = W_CM - 0.3 - 0.03
    xt = xr - genislik(ax, konum, fontsize=fs.YAZI_KUCUK)
    karar_glifi(ax, xt - 0.4, yk1, ["konum"] * 3, True, r=0.055, ara=0.15)
    yazi(ax, xt, yk1 - 0.005, konum, ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK)
    if xt - 0.4 - 0.15 - 0.055 - 0.055 < son_a1 + 0.3:
        raise RuntimeError("Figure 3: karar glifi anahtarı çizgi anahtarına değiyor")
    xk = x0 + 0.02
    for t, bicim in ((F3["ileri"], dict(marker="o", ms=4.2, color=ink, mec="white", mew=0.4)), (F3["ters"], dict(marker="o", ms=3.0, mfc="white", mec=ink, mew=0.7)),
                     (F3["holm"], dict(marker="D", ms=2.6, color=ink, mec="white", mew=0.4))):
        ax.plot([xk + 0.07], [yk2], zorder=5, **bicim)
        xk = etiket(xk + 0.22, yk2, t) + 0.04
    if anahtar.get("mc"):
        ax.plot([xk, xk + 0.42], [yk2, yk2], color=ink, lw=0.9, marker="|", ms=3.2, mew=0.8, zorder=5)
        ax.plot([xk + 0.21], [yk2], marker="o", ms=4.2, color=ink, mec="white", mew=0.4, zorder=5.1)
        etiket(xk + 0.54, yk2, F3["mc"])
    xk = x0 + 0.02
    for anh, t, bicim in (("S0", F3["s0"], "v"), ("S2", F3["s2"], "^")):
        if not anahtar.get(anh):
            continue
        ax.plot([xk - 0.02, xk + 0.13], [yk3, yk3], color=gri_bag, lw=0.55, ls=BAG_CIZGI, zorder=5)
        ax.plot([xk + 0.2], [yk3], marker=bicim, ms=3.0, color=gri, mec="white", mew=0.5, zorder=5.05)
        xk = etiket(xk + 0.33, yk3, t) + 0.04
    if anahtar.get("yedek"):
        ax.plot([xk + 0.04, xk + 0.04], [yk3 - 0.075, yk3 + 0.075], color=ink, lw=1.7, solid_capstyle="butt", zorder=5)
        xk = etiket(xk + 0.16, yk3, F3["s3"]) + 0.04
    sorunlar = []
    for i, (mm, kutu, bant) in enumerate(tum_etiket):
        if kutu[1] < bant[0] - 1e-9 or kutu[3] > bant[1] + 1e-9:
            sorunlar.append(f"{mm} etiketi satır bandının dışında")
        sorunlar += [f"{mm} etiketi {m2} işaretine değiyor" for m2, e in tum_isaret if kutu_kesisir(kutu, engel_kutusu(e))]
        sorunlar += [f"{mm} ve {m2} etiketleri çakışıyor" for m2, k2, _ in tum_etiket[i + 1:] if kutu_kesisir(kutu, k2)]
    if sorunlar:
        raise RuntimeError("Figure 3 etiket denetimi: " + "; ".join(sorunlar))
    ax.set_xlim(0, W_CM)
    ax.set_ylim(0, H)
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def aile_renk(a):
    r = fs.S["rampalar"]
    return {"birincil": r["sonuc"][5], "ikincil": r["sonuc"][3], "keşifsel": r["ara"][3], "negatif": r["notr"][3]}[AILE_A[a][0]]


def halka_yaricap(a):
    return AILE_A[a][2] / 2 * PT_CM + 0.05


def p_sacilim(ax, s1, xa0, ya0, w):
    s = fs.S
    ink = s["murekkep"]
    F3 = E["figur3"]
    d = s1.copy()
    bilinmeyen = sorted(set(d["aile"]) - set(AILE_A))
    if bilinmeyen:
        raise RuntimeError(f"Figure 3 (a): bilinmeyen aile {bilinmeyen}")
    tum = np.r_[d["asimptotik_p"].astype(float).values, d["bootstrap_p"].astype(float).values]
    p_alt = min(0.01, 10.0 ** np.floor(np.log10(np.nanmin(tum)) + 1e-9))
    onluk = int(round(-np.log10(p_alt)))
    xa1, ya1 = xa0 + w, ya0 + w
    px_ = lambda p: xa0 + w * np.log10(np.clip(p, p_alt, 1.0)) / np.log10(p_alt)
    py_ = lambda p: ya0 + w * np.log10(np.clip(p, p_alt, 1.0)) / np.log10(p_alt)
    ax.add_patch(Rectangle((xa0, ya0), w, w, facecolor=s["kagit"], edgecolor="none", zorder=1))
    ax.add_patch(Rectangle((px_(0.05), ya0), xa1 - px_(0.05), py_(0.05) - ya0, facecolor=s["aile_acik"]["notr"], edgecolor="none", zorder=1.05))
    ana = [10.0 ** -u for u in range(0, onluk + 1)]
    ara_ = [v * 10.0 ** -u for u in range(0, onluk) for v in (0.5, 0.2) if v * 10.0 ** -u > p_alt]
    for v in ana + ara_:
        lw_ = 0.6 if v in ana else 0.45
        ax.plot([px_(v)] * 2, [ya0, ya1], color="white", lw=lw_, zorder=1.1)
        ax.plot([xa0, xa1], [py_(v)] * 2, color="white", lw=lw_, zorder=1.1)
    b5 = esik_bicimi(0.05)
    ax.plot([px_(0.05)] * 2, [ya0, ya1], zorder=1.2, **b5)
    ax.plot([xa0, xa1], [py_(0.05)] * 2, zorder=1.2, **b5)
    cizgi_kaydet(ax, [px_(0.05)] * 2, [ya0, ya1], 0.01)
    cizgi_kaydet(ax, [xa0, xa1], [py_(0.05)] * 2, 0.01)
    ax.plot([xa0, xa1], [ya0, ya1], color=s["soluk"], lw=0.55, ls=(0, (3.0, 2.0)), zorder=1.3)
    cizgi_kaydet(ax, [xa0, xa1], [ya0, ya1], 0.01)
    yazi(ax, xa1 - 0.62, ya1 - 0.22, F3["esitlik"], ha="right", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
    etiketler_ = [(1.0, 0), (0.5, 1), (0.2, 1), (0.1, 1), (0.05, 2), (0.01, 2)] + [(10.0 ** -u, u) for u in range(3, onluk + 1)]
    for v, nd in etiketler_:
        if v < p_alt - 1e-12:
            continue
        t = fs.sayi(v, nd)
        ax.plot([px_(v)] * 2, [ya0 - 0.06, ya0], color=s["ikincil"], lw=0.5, zorder=2)
        yazi(ax, px_(v), ya0 - 0.11, t, ha="center", va="top", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
        ax.plot([xa0 - 0.06, xa0], [py_(v)] * 2, color=s["ikincil"], lw=0.5, zorder=2)
        yazi(ax, xa0 - 0.11, py_(v), t, ha="right", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=s["ikincil"])
    for v in ara_ + ana:
        ax.plot([px_(v)] * 2, [ya0 - 0.035, ya0], color=s["ikincil"], lw=0.4, zorder=2)
        ax.plot([xa0 - 0.035, xa0], [py_(v)] * 2, color=s["ikincil"], lw=0.4, zorder=2)
    yazi(ax, xa0 + w / 2, ya0 - 0.62, F3["p_asimptotik"].format(p=fs.it("p")), ha="center", va="baseline", fontsize=fs.YAZI)
    yazi(ax, xa0 - 0.82, ya0 + w / 2, F3["p"].format(p=fs.it("p")), ha="center", va="center", rotation=90, fontsize=fs.YAZI)
    noktalar = []
    sira = {"negatif": 0, "keşifsel": 1, "ikincil": 2, "birincil": 3}
    d["_sira"] = [sira[AILE_A[a][0]] + (0.5 if not dogru(t) else 0.0) for a, t in zip(d["aile"], d["ters"])]
    halka_var = False
    for _, r in d.sort_values("_sira").iterrows():
        a = r["aile"]
        _, isr, ms = AILE_A[a]
        c = aile_renk(a)
        x_, y_ = px_(float(r["asimptotik_p"])), py_(float(r["bootstrap_p"]))
        ters = bool(dogru(r["ters"]))
        z = 4.0 + sira[AILE_A[a][0]] * 0.2 + (0.0 if ters else 0.1)
        if ters:
            ax.plot([x_], [y_], marker=isr, ms=ms - 0.4, mfc="white", mec=c, mew=0.8, ls="none", zorder=z)
        else:
            ax.plot([x_], [y_], marker=isr, ms=ms, color=c, mec="white", mew=0.4, ls="none", zorder=z)
        rr = ms / 2 * PT_CM
        if pd.notna(r.get("dgp_kok")) and float(r["dgp_kok"]) > PATLAYICI:
            ax.add_patch(Circle((x_, y_), halka_yaricap(a), facecolor="none", edgecolor=s["ikincil"], lw=0.45, zorder=z - 0.05))
            rr = halka_yaricap(a)
            halka_var = True
        noktalar.append((r["model"], ters, x_, y_, rr, a))
    cizgiler_ = [np.array([[px_(0.05), ya0], [px_(0.05), ya1]]), np.array([[xa0, py_(0.05)], [xa1, py_(0.05)]]), np.array([[xa0, ya0], [xa1, ya1]])]
    yerlesen = [(xa1 - 0.62 - genislik(ax, F3["esitlik"], fontsize=fs.YAZI_KUCUK), ya1 - 0.33, xa1 - 0.62, ya1 - 0.11)]
    for m in P_ETIKETLI:
        q = [n for n in noktalar if n[0] == m and not n[1]]
        if not q:
            continue
        _, _, x_, y_, rr, a = q[0]
        tw, th = genislik(ax, m, fontsize=fs.YAZI_KUCUK, fontweight="semibold"), 0.2
        secim = None
        for aci in (0, 180, 45, 135, 315, 225, 90, 270, 20, 160, 340, 200):
            for uz in (0.06, 0.12, 0.2):
                ux, uy = np.cos(np.radians(aci)), np.sin(np.radians(aci))
                cx_ = x_ + ux * (rr + uz + tw / 2 * abs(ux))
                cy_ = y_ + uy * (rr + uz + th / 2 * abs(uy))
                k = (cx_ - tw / 2, cy_ - th / 2, cx_ + tw / 2, cy_ + th / 2)
                if k[0] < xa0 + 0.03 or k[2] > xa1 - 0.03 or k[1] < ya0 + 0.03 or k[3] > ya1 - 0.03:
                    continue
                if any(max(k[0] - nx, 0.0, nx - k[2]) ** 2 + max(k[1] - ny, 0.0, ny - k[3]) ** 2 < (nr + 0.025) ** 2 for _, _, nx, ny, nr, _ in noktalar):
                    continue
                if any(not (k[2] + 0.03 < e[0] or e[2] + 0.03 < k[0] or k[3] + 0.02 < e[1] or e[3] + 0.02 < k[1]) for e in yerlesen):
                    continue
                if any(parca_kutu_keser(P, k[0] - 0.03, k[1] - 0.03, k[2] + 0.03, k[3] + 0.03) for P in cizgiler_):
                    continue
                secim = k
                break
            if secim:
                break
        if secim is None:
            raise RuntimeError(f"Figure 3 (a): {m} etiketi yerleşmiyor")
        yerlesen.append(secim)
        yazi(ax, (secim[0] + secim[2]) / 2, (secim[1] + secim[3]) / 2 - 0.005, m, ha="center", va="center_baseline", fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.ara_renk(aile_renk(a), ink, 0.35), zorder=9)
    return {AILE_A[a][0] for a in d["aile"]}, halka_var


def eksen_cm(fig, x, y, w, h, H, **kw):
    return fig.add_axes([x / W_CM, y / H, w / W_CM, h / H], **kw)


def lojit(p):
    p = np.clip(np.asarray(p, float), 1e-6, 100 - 1e-6)
    return np.log(p / (100 - p))


def ters_lojit(v):
    return 100 / (1 + np.exp(-np.asarray(v, float)))


def cm_nokta(ax, x, y):
    return ax.transData.transform(np.c_[np.asarray(x, float), np.asarray(y, float)]) * 2.54 / ax.figure.dpi


def cm_donusum(fig):
    return Affine2D().scale(1 / 2.54) + fig.dpi_scale_trans


def sik(P, adim=0.04):
    P = np.asarray(P, float)
    out = [P[:1]]
    for a, b in zip(P[:-1], P[1:]):
        n = max(1, int(np.ceil(np.hypot(*(b - a)) / adim)))
        out.append(a + (b - a) * np.linspace(0, 1, n + 1)[1:, None])
    return np.vstack(out)


YONLER = [(0, 0.0), (90, 0.0), (270, 0.0), (45, 0.0), (315, 0.0), (180, 0.0), (90, 0.3), (90, -0.3), (270, 0.3), (270, -0.3), (90, 0.45), (90, -0.45), (270, 0.45), (270, -0.45), (135, 0.0), (225, 0.0)]
YONLER_GENIS = YONLER + [(a, 0.0) for a in range(15, 360, 15) if a % 45]


def uc_adaylari(ax, engel, capa, w, h, yol_engel=None, yonler=YONLER, pay=0.045, ceza=0.45, eksen_disi=False, halka=None, aday_sayisi=16, uzakliklar=(0.13, 0.17, 0.22, 0.28, 0.36, 0.46, 0.58, 0.72, 0.9, 1.1, 1.35, 1.65)):
    fig = ax.figure
    bb = ax.get_position()
    Wc, Hc = fig.get_size_inches() * 2.54
    s0, t0, s1, t1 = bb.x0 * Wc + 0.04, bb.y0 * Hc + 0.04, bb.x1 * Wc - 0.04, bb.y1 * Hc - 0.04
    capa = np.asarray(capa, float)
    out = []
    for u in uzakliklar:
        for sira, (aci, kay) in enumerate(yonler):
            c_, s_ = np.cos(np.radians(aci)), np.sin(np.radians(aci))
            cx = capa[0] + u * c_ + (np.sign(c_) * w / 2 if abs(c_) > 0.3 else kay * w)
            cy = capa[1] + u * s_ + (np.sign(s_) * h / 2 if abs(s_) > 0.3 else 0.0)
            k = (cx - w / 2 - pay, cy - h / 2 - pay, cx + w / 2 + pay, cy + h / 2 + pay)
            if k[0] < s0 or k[1] < t0 or k[2] > s1 or k[3] > t1:
                continue
            if np.any((engel[:, 0] > k[0]) & (engel[:, 0] < k[2]) & (engel[:, 1] > k[1]) & (engel[:, 1] < k[3])):
                continue
            n0 = np.array([np.clip(capa[0], cx - w / 2, cx + w / 2), np.clip(capa[1], cy - h / 2, cy + h / 2)])
            d = float(np.hypot(*(n0 - capa)))
            if eksen_disi and d > 0.24:
                aci_ = np.degrees(np.arctan2(*(n0 - capa)[::-1])) % 90
                if min(aci_, 90 - aci_) < 15:
                    continue
            bedel = d + 0.002 * sira
            if d > 0.24 and yol_engel is not None and len(yol_engel):
                G = capa + (n0 - capa) * np.linspace(0.2 / d, 1, max(2, int(d / 0.02)))[:, None]
                if en_yakin(G, yol_engel) < 0.035:
                    bedel += ceza
                if halka is not None and len(halka) and isarete_degiyor(G, halka):
                    bedel += 50.0
            out.append((bedel, float(cx), float(cy), k, np.array([capa, n0]) if d > 0.24 else None))
    if not out:
        raise RuntimeError("etiket için boş yer bulunamadı")
    return sorted(out, key=lambda v: v[0])[:aday_sayisi]


def kesisir(A, B):
    def yon(p, q, r):
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0])
    d1, d2 = yon(B[0], B[1], A[0]), yon(B[0], B[1], A[1])
    d3, d4 = yon(A[0], A[1], B[0]), yon(A[0], A[1], B[1])
    return d1 * d2 < 0 and d3 * d4 < 0


def uclari_coz(listeler):
    sira = sorted(range(len(listeler)), key=lambda i: -listeler[i][0][0])
    kalan = [sum(listeler[j][0][0] for j in sira[i:]) for i in range(len(sira) + 1)]
    en_iyi = [np.inf, None]

    def catisir(a, b):
        if a[3][0] < b[3][2] and a[3][2] > b[3][0] and a[3][1] < b[3][3] and a[3][3] > b[3][1]:
            return True
        for p, q in ((a, b), (b, a)):
            if p[4] is not None and parca_kutu_keser(p[4], *q[3]):
                return True
        if a[4] is not None and b[4] is not None and kesisir(a[4], b[4]):
            return True
        return False

    def in_(i, secim, toplam):
        if toplam + kalan[i] >= en_iyi[0]:
            return
        if i == len(sira):
            en_iyi[0], en_iyi[1] = toplam, dict(secim)
            return
        j = sira[i]
        for aday in listeler[j]:
            if toplam + aday[0] + kalan[i + 1] >= en_iyi[0]:
                break
            if any(catisir(aday, q) for q in secim.values()):
                continue
            secim[j] = aday
            in_(i + 1, secim, toplam + aday[0])
            del secim[j]

    in_(0, {}, 0.0)
    if en_iyi[1] is None:
        raise RuntimeError("etiketler birbirine değmeden yerleşmiyor")
    return [(en_iyi[1][j][1], en_iyi[1][j][2]) for j in range(len(listeler))]


def uc_yazisi(ax, cx, cy, w, h, metin, renk_, capa, bosluk=0.1, halka=None):
    tr = cm_donusum(ax.figure)
    tx = ax.text(cx, cy - 0.005, metin, transform=tr, fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=renk_, ha="center", va="center_baseline", clip_on=False, zorder=7)
    SERBEST.append(tx)
    kx = float(np.clip(capa[0], cx - w / 2, cx + w / 2))
    ky = float(np.clip(capa[1], cy - h / 2, cy + h / 2))
    v = np.array([capa[0] - kx, capa[1] - ky])
    d = float(np.hypot(*v))
    if d > 0.24:
        v = v / d
        gx, gy = [kx + 0.02 * v[0], capa[0] - bosluk * v[0]], [ky + 0.02 * v[1], capa[1] - bosluk * v[1]]
        ax.plot(gx, gy, transform=tr, color=fs.S["ikincil"], lw=0.4, clip_on=False, zorder=2.5, solid_capstyle="round")
        cizgi_kaydet(ax, gx, gy, 0.01, tr=tr)
        if halka is not None:
            KILAVUZLAR.append((sik(np.c_[gx, gy], 0.02), np.asarray(halka, float).reshape(-1, 3), f"{metin} kılavuzu"))
    return d


def log_ust(ust, pay=1.04):
    us = np.floor(np.log10(ust))
    for m in (1, 2, 3, 5, 10):
        if m * 10.0 ** us >= ust:
            return m * 10.0 ** us * pay
    return ust * pay


def y_sinir_oturt(ax, v0, v1, alt_pay, ust_pay, nbins=5):
    a, u = v0 - alt_pay * (v1 - v0), v1 + ust_pay * (v1 - v0)
    t = MaxNLocator(nbins=nbins, steps=[1, 2, 2.5, 5, 10]).tick_values(a, u)
    adim = float(t[1] - t[0])
    taban = np.floor(a / adim + 1e-9) * adim
    if a - taban < 0.3 * adim:
        a = taban - 0.04 * adim
    ax.set_ylim(a, u)


def figure4(klasor=None, ad="Figure4"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    T = E["figur"]
    ko = oku(FV / "kohort_kal.csv")
    pa = oku(FV / "panel.csv")
    po = oku(FV / "panel_ozet.csv").iloc[0]
    av = oku(FV / "panel_av.csv")
    th = oku(FV / "tsa_kal_hucre.csv")
    yh = oku(EK / "yasa_ozgu_hdp_dogum_basina.csv")
    H = 14.6
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    trc = cm_donusum(fig)
    x0, sag = 1.30, W_CM - 0.34
    nt = fs.rampa_adim("notr", 6)

    def ad_yaz(x, y_ust, metin, harf):
        yy = (y_ust + 0.13) / H
        fig.text(x / W_CM, yy, metin, fontsize=fs.YAZI, ha="left", va="baseline", color=ink)
        fig.text((x - 0.82) / W_CM, yy, fs.panel_metni(harf), fontsize=fs.YAZI_PANEL, ha="left", va="baseline", color=ink)

    ko = ko[ko["p_kal"].notna()]
    kohortlar = sorted(ko["kohort"].unique())
    adim = int(np.diff(kohortlar).min())
    tonlar = dict(zip(kohortlar, fs.rampa_cizgi("ara", len(kohortlar))))
    sut = 5
    sat = int(np.ceil(len(kohortlar) / sut))
    bos_x, bos_y, ph_a = 0.2, 0.26, 2.0
    pw_a = (sag - x0 - bos_x * (sut - 1)) / sut
    ya_ust = H - 0.73
    y_alt = 100 * ko["p_kal"].min() * 0.6
    y_ust = float(ters_lojit(lojit(100 * ko["p_kal_ust"].max()) + 0.85))
    isr = [v for v in (1, 5, 20, 50) if y_alt <= v <= y_ust]
    yas0, yas1 = 15, 50
    for i, k in enumerate(kohortlar):
        r, c_ = divmod(i, sut)
        ax = eksen_cm(fig, x0 + c_ * (pw_a + bos_x), ya_ust - ph_a - r * (ph_a + bos_y), pw_a, ph_a, H)
        ax.set_yscale("function", functions=(lojit, ters_lojit))
        ax.set_ylim(y_alt, y_ust)
        ax.set_xlim(yas0 - 1.7, yas1 + 1.3)
        for j in kohortlar:
            if j != k:
                g = ko[ko["kohort"] == j].sort_values("yas_ort")
                ax.plot(g["yas_ort"], 100 * g["p_kal"], color=fs.acik_ton(tonlar[j], 0.7), lw=0.6, zorder=1.5, solid_capstyle="round")
        x = ko[ko["kohort"] == k].sort_values("yas_ort")
        c = tonlar[k]
        ya_, p_, a_, u_ = x["yas_ort"].values, 100 * x["p_kal"].values, 100 * x["p_kal_alt"].values, 100 * x["p_kal_ust"].values
        ax.vlines(ya_, np.maximum(a_, y_alt), u_, color=c, lw=0.6, zorder=2.5)
        for v_, lo_, hi_ in zip(ya_, a_, u_):
            cizgi_kaydet(ax, [v_, v_], [max(lo_, y_alt), hi_], 0.01)
        if (a_ < y_alt).any():
            ax.plot(ya_[a_ < y_alt], np.zeros(int((a_ < y_alt).sum())), transform=ax.get_xaxis_transform(), ls="none", marker=7, ms=3.4, color=c, mew=0, zorder=6, clip_on=False)
        ax.plot(ya_, p_, color="white", lw=2.3, zorder=3, solid_capstyle="round")
        ax.plot(ya_, p_, color=c, lw=1.2, zorder=3.1, solid_capstyle="round")
        ax.plot(ya_, p_, ls="none", marker="o", ms=2.9, color=c, mec="white", mew=0.35, zorder=3.2)
        cizgi_kaydet(ax, ya_, p_, 0.03)
        ax.yaxis.set_major_locator(FixedLocator(isr))
        ax.yaxis.set_minor_locator(NullLocator())
        ax.yaxis.set_major_formatter(fs.bicimleyici(0) if c_ == 0 else NullFormatter())
        ax.xaxis.set_major_locator(FixedLocator([v for v in range(yas0, yas1 + 1) if v % 10 == 0]))
        ax.xaxis.set_minor_locator(FixedLocator([v for v in range(yas0, yas1 + 1) if v % 10 == 5]))
        ax.xaxis.set_major_formatter(fs.bicimleyici(0) if r == sat - 1 else NullFormatter())
        ax.spines["bottom"].set_bounds(yas0, yas1)
        tx = ax.text(0.07, 0.87, fs.aralik(int(k), int(k) + adim - 1, 0), transform=ax.transAxes, fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.yazi_tonu_bul(c), ha="left", va="center_baseline", zorder=6)
        SERBEST.append(tx)
        if r == sat - 1 and c_ == sut // 2:
            ax.set_xlabel(T["yas"])
    ad_yaz(x0, ya_ust, T["kal_obez"], "a")

    yb_ust = ya_ust - sat * ph_a - (sat - 1) * bos_y - 1.5
    yb0 = 1.12
    ph_b = yb_ust - yb0
    xc0 = 11.76
    pw_b, pw_c = 8.95, sag - xc0
    ax = eksen_cm(fig, x0, yb0, pw_b, ph_b, H)
    yaslar = sorted(pa["yas"].unique())
    yton = dict(zip(yaslar, fs.yas_rampa(len(yaslar))))
    yhs = yh.set_index(["yil", "yas"])
    ths = th.assign(yas=th["yas_grup"].str.replace(fs.ENDASH, "-")).set_index(["dalga", "yas"])
    izler = {}
    for yas in yaslar:
        x = pa[pa["yas"] == yas].sort_values("dalga")
        dl = [int(v) for v in x["dalga"]]
        izler[yas] = dict(
            px=100 * x["p_kal"].values, py=x["h_ort"].values,
            lo=np.array([yhs.loc[(v, yas), "h_alt"] for v in dl]), hi=np.array([yhs.loc[(v, yas), "h_ust"] for v in dl]),
            pa=np.array([100 * ths.loc[(v, yas), "p_kal_alt"] for v in dl]), pu=np.array([100 * ths.loc[(v, yas), "p_kal_ust"] for v in dl]))
    uclu = (0, -1)
    xa_ = min(min(v["px"].min(), v["pa"][list(uclu)].min()) for v in izler.values())
    xu_ = max(max(v["px"].max(), v["pu"][list(uclu)].max()) for v in izler.values())
    yal_ = min(min(v["py"].min(), v["lo"][list(uclu)].min()) for v in izler.values())
    yus_ = max(max(v["py"].max(), v["hi"][list(uclu)].max()) for v in izler.values())
    ax.set_xscale("function", functions=(lojit, ters_lojit))
    ax.set_yscale("log")
    xl0, xl1 = float(ters_lojit(lojit(xa_) - 0.14)), float(ters_lojit(lojit(xu_) + 0.14))
    ax.set_xlim(xl0, xl1)
    ax.set_ylim(yal_ / 1.1, yus_ * 1.1)
    ok_boy, ok_en = 0.16, 0.12
    fig.canvas.draw()
    for i, yas in enumerate(yaslar):
        v, c = izler[yas], yton[yas]
        zi = 3 + 0.1 * i
        for j in uclu:
            ax.plot([v["px"][j]] * 2, [v["lo"][j], v["hi"][j]], color=c, lw=0.5, alpha=0.55, zorder=2.0, solid_capstyle="butt")
            ax.plot([v["pa"][j], v["pu"][j]], [v["py"][j]] * 2, color=c, lw=0.5, alpha=0.55, zorder=2.0, solid_capstyle="butt")
            cizgi_kaydet(ax, [v["px"][j]] * 2, [v["lo"][j], v["hi"][j]], 0.01)
            cizgi_kaydet(ax, [v["pa"][j], v["pu"][j]], [v["py"][j]] * 2, 0.01)
        P = cm_nokta(ax, v["px"], v["py"])
        d = (P[-1] - P[-2]) / np.hypot(*(P[-1] - P[-2]))
        Q = np.vstack([P[:-1], P[-1] - d * (ok_boy - 0.03)])
        ax.plot(Q[:, 0], Q[:, 1], transform=trc, color="white", lw=2.85, zorder=zi, solid_capstyle="round")
        ax.plot(Q[:, 0], Q[:, 1], transform=trc, color=c, lw=1.05, zorder=zi + 0.02, solid_capstyle="round")
        ax.plot(v["px"][1:-1], v["py"][1:-1], ls="none", marker="o", ms=1.8, color=c, mec="white", mew=0.25, zorder=zi + 0.04)
        ax.plot(v["px"][:1], v["py"][:1], ls="none", marker="o", ms=3.4, mfc="white", mec=c, mew=0.9, zorder=zi + 0.05)
        cizgi_kaydet(ax, v["px"], v["py"], 0.03)
    isx = [v for v in (1, 2, 5, 10, 20, 30, 40, 50, 60, 70, 80) if xl0 <= v <= xl1]
    ax.xaxis.set_major_locator(FixedLocator(isx))
    ax.xaxis.set_minor_locator(NullLocator())
    ax.xaxis.set_major_formatter(fs.bicimleyici(0))
    yl0, yl1 = ax.get_ylim()
    ax.yaxis.set_major_locator(FixedLocator(log_isaretler(yl0, yl1)))
    ax.yaxis.set_minor_locator(NullLocator())
    ax.yaxis.set_major_formatter(fs.bicimleyici(0))
    ax.grid(True, axis="x")
    ax.set_xlabel(T["kal_obez"])
    fig.canvas.draw()
    parca, govde, uclar, isaret_m = {}, {}, {}, {}
    for i, yas in enumerate(yaslar):
        v = izler[yas]
        P = cm_nokta(ax, v["px"], v["py"])
        isaret_m[yas] = np.c_[P[:1], [(3.4 / 2 + 0.45) * PT_CM + 0.04]]
        ok = ok_cm(ax, P[-2], P[-1], yton[yas], boy_=ok_boy, en=ok_en, z=3 + 0.1 * i + 0.06, ileri=0.0)
        e = [sik(P), sik(np.vstack([ok, ok[:1]]), 0.02)]
        for dx_, dy_ in ((0.09, 0), (-0.09, 0), (0, 0.09), (0, -0.09), (0.065, 0.065), (-0.065, 0.065), (0.065, -0.065), (-0.065, -0.065)):
            e.append(P + (dx_, dy_))
        govde[yas] = np.vstack(e)
        for j in uclu:
            e.append(sik(cm_nokta(ax, [v["px"][j]] * 2, [v["lo"][j], v["hi"][j]])))
            e.append(sik(cm_nokta(ax, [v["pa"][j], v["pu"][j]], [v["py"][j]] * 2)))
        parca[yas] = np.vstack(e)
        uclar[yas] = tuple(P[-1])
    engel = np.vstack(list(parca.values()))
    ogeler = []
    for yas in yaslar:
        metin = yas.replace("-", fs.ENDASH)
        w = genislik(ax, metin, fontsize=fs.YAZI_KUCUK, fontweight="semibold")
        yabanci = np.vstack([isaret_m[j] for j in yaslar if j != yas])
        ogeler.append((metin, w, uclar[yas], fs.yazi_tonu_bul(yton[yas]), uc_adaylari(ax, engel, uclar[yas], w, 0.24, np.vstack([v for j, v in govde.items() if j != yas]), yonler=YONLER_GENIS, pay=0.065, eksen_disi=True, halka=yabanci, aday_sayisi=40, uzakliklar=(0.13, 0.17, 0.22, 0.28, 0.36, 0.46, 0.58, 0.72, 0.9, 1.1, 1.35, 1.65, 1.95, 2.3)), yabanci))
    for (metin, w, capa, c, _, yabanci), (cx, cy) in zip(ogeler, uclari_coz([o[4] for o in ogeler])):
        uc_yazisi(ax, cx, cy, w, 0.24, metin, c, capa, bosluk=0.16, halka=yabanci)
    d0, d1 = str(int(pa["dalga"].min())), str(int(pa["dalga"].max()))
    kx, ky = x0 + 0.28, yb_ust - 0.36
    w0 = genislik(ax, d0, fontsize=fs.YAZI_KUCUK)
    a_, b_ = kx + w0 + 0.22, kx + w0 + 0.22 + 0.72
    SERBEST.append(ax.text(kx, ky - 0.005, d0, transform=trc, fontsize=fs.YAZI_KUCUK, color=s["ikincil"], ha="left", va="center_baseline", zorder=7))
    ax.plot([a_, b_], [ky, ky], transform=trc, color=nt, lw=1.05, zorder=7, solid_capstyle="butt")
    ax.plot([a_], [ky], transform=trc, ls="none", marker="o", ms=3.4, mfc="white", mec=nt, mew=0.9, zorder=7.1)
    ok_cm(ax, (a_, ky), (b_ + ok_boy * 0.55, ky), nt, boy_=ok_boy, en=ok_en, z=7.1, ileri=0.0)
    SERBEST.append(ax.text(b_ + 0.26, ky - 0.005, d1, transform=trc, fontsize=fs.YAZI_KUCUK, color=s["ikincil"], ha="left", va="center_baseline", zorder=7))
    ad_yaz(x0, yb_ust, T["hdp_hucre"], "b")

    ax = eksen_cm(fig, xc0, yb0, pw_c, ph_b, H)
    wmax, wmin = float(av["w"].max()), float(av["w"].min())
    alan_ust = 60.0
    avs = av.sort_values("w", ascending=False)
    ax.scatter(avs["x"], avs["y"], s=alan_ust * avs["w"] / wmax, marker="o", c=[yton[v] for v in avs["yas"]], edgecolor="white", linewidth=0.2, zorder=3)
    b, b0, b1 = float(po["beta"]), float(po["ga_alt"]), float(po["ga_ust"])
    xm = max(abs(av["x"].min()), abs(av["x"].max())) * 1.1
    xm = max(xm, max(v for v in MaxNLocator(nbins=5, steps=[1, 2, 2.5, 5, 10]).tick_values(-xm, xm) if v <= xm) + 0.08 * xm)
    xx = np.array([-xm, 0.0, xm])
    k_alt, k_ust = np.minimum(b0 * xx, b1 * xx), np.maximum(b0 * xx, b1 * xx)
    ax.fill_between(xx, k_alt, k_ust, color=fs.rampa_adim("notr", 2), lw=0, zorder=1.2)
    ax.axhline(0, color="white", lw=0.8, zorder=1.3)
    ax.axvline(0, color="white", lw=0.8, zorder=1.3)
    for e_ in (b0, b1):
        ax.plot(xx, e_ * xx, color=fs.rampa_adim("notr", 4), lw=0.5, zorder=1.4)
    ax.plot(xx, b * xx, color=ink, lw=1.2, zorder=2.5)
    cizgi_kaydet(ax, xx, b * xx, 0.03)
    ax.set_xlim(-xm, xm)
    alt_, ust_ = min(av["y"].min(), k_alt.min()), max(av["y"].max(), k_ust.max())
    ax.set_ylim(alt_ - 0.06 * (ust_ - alt_), ust_ + 0.09 * (ust_ - alt_))
    xr = xc0 + pw_c - 0.22
    bt = [T["beta"].format(b=fs.it("β"), v=fs.sayi(b, 3)), T["ga"].format(a=fs.aralik(b0, b1, 3))]
    b_kutu = []
    for k_, t in enumerate(bt):
        yy = yb_ust - 0.32 - 0.3 * k_
        SERBEST.append(ax.text(xr, yy - 0.005, t, transform=trc, fontsize=fs.YAZI_KUCUK, color=ink, ha="right", va="center_baseline", zorder=7))
        b_kutu.append((xr - genislik(ax, t, fontsize=fs.YAZI_KUCUK) - 0.08, yy - 0.15, xr + 0.08, yy + 0.15))
    art = (av["y"] - b * av["x"]).abs()
    u = av.loc[art.idxmax()]
    yari = np.sqrt(alan_ust * u["w"] / wmax) / 2
    metin_u = f"{u['yas'].replace('-', fs.ENDASH)}, {int(u['dalga'])}"
    wu = genislik(ax, metin_u, fontsize=fs.YAZI_KUCUK)
    pu = cm_nokta(ax, [u["x"]], [u["y"]])[0]
    sol_u = pu[0] + (yari + 3.5) * PT_CM
    sagda = not any(sol_u < k[2] and sol_u + wu > k[0] and pu[1] - 0.15 < k[3] and pu[1] + 0.15 > k[1] for k in b_kutu)
    tx = ax.annotate(metin_u, (u["x"], u["y"]), xytext=((yari + 3.5) * (1 if sagda else -1), 0), textcoords="offset points", fontsize=fs.YAZI_KUCUK, color=ink, ha="left" if sagda else "right", va="center_baseline", zorder=6)
    SERBEST.append(tx)
    fs.eksen_bicimle(ax.xaxis, 5)
    fs.eksen_bicimle(ax.yaxis, 6)
    ax.grid(True, axis="x")
    ax.set_xlabel(T["art_obez"])
    cap = lambda w_: np.sqrt(alan_ust * w_ / wmax) / 72 * 2.54
    ky = yb_ust - 1.05
    t1, t0 = fs.sayi(wmax, 0), fs.sayi(wmin, 0)
    g1, g0 = genislik(ax, t1, fontsize=fs.YAZI_KUCUK), genislik(ax, t0, fontsize=fs.YAZI_KUCUK)
    x_b = xc0 + pw_c - 0.22 - g1 - 0.09 - cap(wmax) / 2
    x_t0 = x_b - cap(wmax) / 2 - 0.2
    x_k = x_t0 - g0 - 0.08 - cap(wmin) / 2
    x_w = x_k - cap(wmin) / 2 - 0.16
    ax.scatter([x_k, x_b], [ky, ky], s=[alan_ust * wmin / wmax, alan_ust], transform=trc, marker="o", color=nt, edgecolor="white", linewidth=0.2, zorder=7, clip_on=False)
    for xt, t, ha in ((xc0 + pw_c - 0.22, t1, "right"), (x_t0, t0, "right"), (x_w, T["agirlik"], "right")):
        SERBEST.append(ax.text(xt, ky - 0.005, t, transform=trc, fontsize=fs.YAZI_KUCUK, color=s["ikincil"], ha=ha, va="center_baseline", zorder=7))
    ad_yaz(xc0, yb_ust, T["art_hdp"], "c")
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def figure_s_sev(klasor=None, ad="FigureS1"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    T = E["figur"]
    d = seri_oku()
    H = 9.0
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    x_sol, ara_s, ph = 1.30, 1.5, 3.2
    pw = (W_CM - 0.34 - x_sol - ara_s) / 2
    xs_ = (x_sol, x_sol + pw + ara_s)
    ys_ = (H - 0.73 - ph, 0.75)
    nt = s["seri"]["GDP"]
    ilk, son = int(d["yil"].min()), int(d["yil"].max())
    pay = 4.4
    paneller = (
        ("a", "OBF", "OBF", "OBF_alt", "OBF_ust", T["obez_kadin_s1"], "OBF"),
        ("b", "ANE", "ANE", None, None, T["anemi"], "ANE"),
        ("c", None, "SEV_BMI", "lower_SEV_BMI", "upper_SEV_BMI", T["sev_bmi"], "OBF"),
        ("d", None, "SEV_FE", "lower_SEV_FE", "upper_SEV_FE", T["sev_fe"], "ANE"))
    for n, (harf, seri, sutun, alt_s, ust_s, baslik, bant_k) in enumerate(paneller):
        r, c_ = divmod(n, 2)
        ax = eksen_cm(fig, xs_[c_], ys_[r], pw, ph, H)
        x = d[["yil", sutun]].dropna()
        yl, v = x["yil"].values.astype(int), x[sutun].values
        v0, v1 = float(v.min()), float(v.max())
        c = renk(seri) if seri else nt
        if alt_s:
            b = d[["yil", alt_s, ust_s]].dropna()
            bant(ax, b["yil"], b[alt_s], b[ust_s], renk(bant_k))
            v0, v1 = float(b[alt_s].min()), float(b[ust_s].max())
        if seri:
            veri_cizgisi(ax, yl, v, seri)
            uc_isareti(ax, yl[-1], v[-1], seri)
            if harf == "a" and "OBF2049" in d.columns and d["OBF2049"].notna().any():
                x49 = d[["yil", "OBF2049"]].dropna()
                y49, v49 = x49["yil"].values.astype(int), x49["OBF2049"].values
                ax.plot(y49, v49, color=fs.koyu("OBF"), lw=1.0, ls=fs.CIZGI_TIPI["ikincil"], zorder=3.2)
                cizgi_kaydet(ax, y49, v49, 0.02)
                v0, v1 = min(v0, float(v49.min())), max(v1, float(v49.max()))
                ek_uc = [(y49[0], v49[0], y49[-1], v49[-1])]
        else:
            ax.plot(yl, v, color=nt, lw=0.9, ls=fs.CIZGI_TIPI["dis"], zorder=3)
            ax.plot(yl[-1:], v[-1:], ls="none", marker="o", ms=3.0, color=nt, mec="white", mew=0.4, zorder=5)
            cizgi_kaydet(ax, yl, v, 0.02)
        y_sinir_oturt(ax, v0, v1, 0.1, 0.12)
        ax.set_xlim(ilk - pay, son + pay)
        ax.spines["bottom"].set_bounds(yl[0], yl[-1])
        if harf == "a" and "OBF2049" in d.columns and d["OBF2049"].notna().any():
            (gx0, gx1), (gy0, gy1) = ax.get_xlim(), ax.get_ylim()
            dx_, dy_ = (gx1 - gx0) / pw, (gy1 - gy0) / ph
            ub = d[["yil", ust_s]].dropna()
            w1 = genislik(ax, T["yas_20arti"], fontsize=fs.YAZI_KUCUK) * dx_
            xa = float(yl[0]) + 0.3
            m1 = (ub["yil"] >= xa - 1) & (ub["yil"] <= xa + w1 + 1)
            w2 = genislik(ax, T["yas_2049"], fontsize=fs.YAZI_KUCUK) * dx_
            xc49 = float(y49[int(np.argmax(v49))])
            m2 = (y49 >= xc49 - w2 / 2 - 1) & (y49 <= xc49 + w2 / 2 + 1)
            for xt_, yt_, ty_, ha_, va_ in ((xa, float(ub.loc[m1, ust_s].max()) + 0.1 * dy_, T["yas_20arti"], "left", "bottom"), (xc49, float(v49[m2].min()) - 0.1 * dy_, T["yas_2049"], "center", "top")):
                tx = ax.text(xt_, yt_, ty_, fontsize=fs.YAZI_KUCUK, color=fs.koyu("OBF"), ha=ha_, va=va_, zorder=6)
                SERBEST.append(tx)
                TASMA.append((tx, (gx0, gy0, gx1, gy1)))
        on_yil = [y_ for y_ in range(yl[0], yl[-1] + 1) if y_ % 10 == 0]
        ax.xaxis.set_major_locator(FixedLocator(on_yil))
        ax.xaxis.set_minor_locator(FixedLocator([y_ for y_ in range(yl[0], yl[-1] + 1) if y_ not in on_yil]))
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v_, p_: str(int(v_))))
        for y_ in on_yil:
            ax.axvline(y_, color="white", lw=0.5, zorder=0.6)
        fs.eksen_bicimle(ax.yaxis, 5)
        kt = fs.koyu(seri) if seri else nt
        uclar_ = [(yl[0] - 1.0, v[0], "right"), (yl[-1] + 1.3, v[-1], "left")]
        if harf == "a" and "OBF2049" in d.columns and d["OBF2049"].notna().any():
            uclar_ += [(y49[0] - 1.0, v49[0], "right"), (y49[-1] + 1.3, v49[-1], "left")]
        for xt, vt, ha in uclar_:
            tx = ax.text(xt, vt, fs.sayi(vt, 1), fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=kt, ha=ha, va="center_baseline", zorder=6)
            SERBEST.append(tx)
        yy = (ys_[r] + ph + 0.13) / H
        fig.text(xs_[c_] / W_CM, yy, baslik, fontsize=fs.YAZI, ha="left", va="baseline", color=ink)
        fig.text((xs_[c_] - 0.82) / W_CM, yy, fs.panel_metni(harf), fontsize=fs.YAZI_PANEL, ha="left", va="baseline", color=ink)
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def figure_s_yas(klasor=None, ad="FigureS2"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    T = E["figur"]
    d = oku(EK / "yasa_ozgu_hdp_dogum_basina.csv")
    yaslar = sorted(d["yas"].unique())
    ton = dict(zip(yaslar, fs.yas_rampa(len(yaslar))))
    H = 6.2
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    x0, bos = 1.30, 0.22
    pw = (W_CM - 0.34 - x0 - bos * (len(yaslar) - 1)) / len(yaslar)
    y0 = 0.75
    ph = H - 0.73 - 0.44 - y0
    alt, ust = d["h_alt"].min(), d["h_ust"].max()
    y_a, y_u = alt / 1.1, log_ust(ust)
    yl0, yl1 = int(d["yil"].min()), int(d["yil"].max())
    on_yil = [v for v in range(yl0, yl1 + 1) if v % 10 == 0]
    yazili = set(on_yil[::2])
    for i, yas in enumerate(yaslar):
        ax = eksen_cm(fig, x0 + i * (pw + bos), y0, pw, ph, H)
        x = d[d["yas"] == yas].sort_values("yil")
        for diger in yaslar:
            if diger != yas:
                g = d[d["yas"] == diger].sort_values("yil")
                ax.plot(g["yil"], g["h"], color=fs.acik_ton(ton[diger], 0.7), lw=0.5, zorder=1.4)
        bant(ax, x["yil"], x["h_alt"], x["h_ust"], ton[yas], z=2)
        ax.plot(x["yil"], x["h"], color="white", lw=2.4, zorder=2.9)
        ax.plot(x["yil"], x["h"], color=ton[yas], lw=1.4, zorder=3)
        ax.set_yscale("log")
        ax.set_ylim(y_a, y_u)
        ax.yaxis.set_major_locator(FixedLocator(log_isaretler(y_a, y_u)))
        ax.yaxis.set_minor_locator(NullLocator())
        ax.yaxis.set_major_formatter(fs.bicimleyici(0) if i == 0 else NullFormatter())
        ax.set_xlim(yl0 - 1.4, yl1 + 1.4)
        ax.spines["bottom"].set_bounds(yl0, yl1)
        ax.xaxis.set_major_locator(FixedLocator(on_yil))
        ax.xaxis.set_minor_locator(NullLocator())
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v, p: str(int(v)) if int(v) in yazili else ""))
        for v in on_yil:
            ax.axvline(v, color="white", lw=0.5, zorder=0.6)
        ax.text(0.0, 1.035, yas.replace("-", fs.ENDASH), transform=ax.transAxes, fontsize=fs.YAZI_KUCUK, fontweight="semibold", color=fs.yazi_tonu_bul(ton[yas], s["zemin"]), ha="left", va="bottom")
    fig.text(x0 / W_CM, (y0 + ph + 0.44 + 0.13) / H, T["hdp_yas"], fontsize=fs.YAZI, ha="left", va="baseline", color=ink)
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def figure_s_bitis(klasor=None, ad="FigureS3"):
    fs.stil_uygula()
    s = fs.S
    ink = s["murekkep"]
    T = E["figur_s3"]
    d = oku(FV / "bitis_yili.csv")
    d["ters"] = d["ters"].map(dogru).fillna(False).astype(bool)
    d["bitis"] = d["bitis"].astype(int)
    H = 11.1
    fig = plt.figure(figsize=(fs.GEN_TAM, H * fs.CM))
    x_sol, ph, ara_y = 1.5, 3.55, 1.05
    pw = W_CM - 0.45 - x_sol
    ys_ = (H - 1.1 - ph, H - 1.1 - 2 * ph - ara_y)
    yillar = list(range(int(d["bitis"].min()), int(d["bitis"].max()) + 1))
    seriler = [("M3", False, "o", renk("OBF"), 4.6, 1.1, T["ileri"]),
               ("M3", True, "s", fs.ara_renk(renk("OBF"), ink, 0.25), 3.5, 0.6, T["ters"]),
               ("NK5", False, "v", s["rampalar"]["notr"][4], 4.0, 0.6, T["nk5"])]
    tum = d.loc[d["oran"].notna(), "oran"].astype(float)
    v0, v1 = min(float(tum.min()), 1.0), max(float(tum.max()), 1.0)
    kest_var = False
    dolu_var = bos_var = False
    for n, harf in enumerate(("a", "b")):
        ax = eksen_cm(fig, x_sol, ys_[n], pw, ph, H)
        q = d[d["belirleme"] == harf]
        y_alt = min(0.0, v0) - 0.12
        ax.set_ylim(y_alt, max(1.0, v1) + 0.12)
        ax.set_xlim(yillar[0] - 0.55, yillar[-1] + 0.55)
        ax.xaxis.set_major_locator(FixedLocator(yillar))
        ax.xaxis.set_minor_locator(NullLocator())
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v_, p_: str(int(v_))))
        for y_ in yillar:
            ax.axvline(y_, color="white", lw=0.5, zorder=0.6)
        ax.yaxis.set_major_locator(FixedLocator([v_ for v_ in np.arange(0.0, max(1.0, v1) + 0.01, 0.5)]))
        ax.yaxis.set_major_formatter(fs.bicimleyici(1))
        ax.axhline(1.0, zorder=1.5, **esik_bicimi(0.05))
        cizgi_kaydet(ax, [yillar[0] - 0.55, yillar[-1] + 0.55], [1.0, 1.0], 0.01)
        noktalar = []
        for j, (model, ters, isr, c, ms, lw_, _) in enumerate(seriler):
            r = q[(q["model"] == model) & (q["ters"] == ters)].set_index("bitis").reindex(yillar)
            yv = r["oran"].astype(float).values
            ax.plot(yillar, yv, color=c, lw=lw_, zorder=3 + 0.2 * (2 - j))
            ok = ~np.isnan(yv)
            for a_, b_ in zip(np.flatnonzero(ok)[:-1], np.flatnonzero(ok)[1:]):
                if b_ == a_ + 1:
                    cizgi_kaydet(ax, [yillar[a_], yillar[b_]], [yv[a_], yv[b_]], 0.01)
            for k, y_ in enumerate(yillar):
                if ok[k]:
                    dolu = dogru(r["tani_ok"].iloc[k]) is True
                    if dolu:
                        dolu_var = True
                        ax.plot([y_], [yv[k]], marker=isr, ms=ms, color=c, mec="white", mew=0.4, ls="none", zorder=4 + 0.2 * (2 - j))
                    else:
                        bos_var = True
                        ax.plot([y_], [yv[k]], marker=isr, ms=ms - 0.3, mfc="white", mec=c, mew=0.85, ls="none", zorder=4 + 0.2 * (2 - j))
                    noktalar.append((y_, yv[k]))
                elif not (model != "M3" and ters):
                    ax.plot([y_ + (j - 1) * 0.14], [0.06], marker="x", ms=3.2, mew=0.9, color=c, ls="none", transform=mtransforms.blended_transform_factory(ax.transData, ax.transAxes), zorder=4)
                    kest_var = True
        if harf == "a":
            r = q[(q["model"] == "M3") & (~q["ters"])].set_index("bitis").reindex(yillar)
            for k, y_ in enumerate(yillar):
                if pd.isna(r["oran"].iloc[k]):
                    continue
                ham = str(r["kirilma_terimleri"].iloc[k]).strip() if pd.notna(r["kirilma_terimleri"].iloc[k]) else ""
                terim = T["kirilmasiz"] if ham.lower() in ("", "none", "nan") else terim_kisa(ham)
                metin = f"{fs.it('p')} = {int(r['p'].iloc[k])}" + "\n" + terim
                tx = ax.text(y_, 1.0 + 0.1 / ph, metin, transform=mtransforms.blended_transform_factory(ax.transData, ax.transAxes), fontsize=fs.YAZI_KUCUK, color=fs.koyu("OBF"), ha="center", va="bottom", linespacing=1.05, zorder=6, clip_on=False)
                SERBEST.append(tx)
        yy = (ys_[n] + ph + 0.14) / H
        fig.text((x_sol - 0.62) / W_CM, yy, fs.panel_metni(harf), fontsize=fs.YAZI_PANEL, ha="left", va="baseline", color=ink)
    fig.text(0.42 / W_CM, (ys_[1] + (ys_[0] + ph)) / 2 / H, T["y"], rotation=90, fontsize=fs.YAZI, ha="center", va="center", color=ink)
    fig.text((x_sol + pw / 2) / W_CM, (ys_[1] - 0.72) / H, T["x"], fontsize=fs.YAZI, ha="center", va="baseline", color=ink)
    ya = 0.52
    ax0 = fig.add_axes([0, 0, 1, 1 / H * 0.94], zorder=-1)
    ax0.set_xlim(0, W_CM)
    ax0.set_ylim(0, 0.94)
    ax0.axis("off")
    xk = x_sol
    for model, ters, isr, c, ms, lw_, t in seriler:
        ax0.plot([xk, xk + 0.42], [ya, ya], color=c, lw=lw_, zorder=3)
        if dolu_var:
            ax0.plot([xk + 0.21], [ya], marker=isr, ms=ms, color=c, mec="white", mew=0.4, ls="none", zorder=4)
        else:
            ax0.plot([xk + 0.21], [ya], marker=isr, ms=ms - 0.3, mfc="white", mec=c, mew=0.85, ls="none", zorder=4)
        xk = xk + 0.55
        tx = ax0.text(xk, ya - 0.005, t, fontsize=fs.YAZI_KUCUK, ha="left", va="center_baseline", color=ink)
        xk += genislik(ax0, t, fontsize=fs.YAZI_KUCUK) + 0.3
    gri = s["ikincil"]
    if dolu_var:
        ax0.plot([xk + 0.07], [ya], marker="o", ms=4.0, color=gri, mec="white", mew=0.4, ls="none")
        xk += 0.22
        ax0.text(xk, ya - 0.005, T["tani_gecti"], fontsize=fs.YAZI_KUCUK, ha="left", va="center_baseline", color=ink)
        xk += genislik(ax0, T["tani_gecti"], fontsize=fs.YAZI_KUCUK) + 0.3
    if bos_var:
        ax0.plot([xk + 0.07], [ya], marker="o", ms=3.7, mfc="white", mec=gri, mew=0.85, ls="none")
        xk += 0.22
        ax0.text(xk, ya - 0.005, T["tani_gecmedi"], fontsize=fs.YAZI_KUCUK, ha="left", va="center_baseline", color=ink)
        xk += genislik(ax0, T["tani_gecmedi"], fontsize=fs.YAZI_KUCUK) + 0.3
    if kest_var:
        ax0.plot([xk + 0.07], [ya], marker="x", ms=3.2, mew=0.9, color=gri, ls="none")
        ax0.text(xk + 0.22, ya - 0.005, T["kestirilemedi"], fontsize=fs.YAZI_KUCUK, ha="left", va="center_baseline", color=ink)
        xk += 0.22 + genislik(ax0, T["kestirilemedi"], fontsize=fs.YAZI_KUCUK)
    if xk > W_CM - 0.3:
        raise RuntimeError(f"Figure S3: anahtar sağ kenara taşıyor ({xk:.2f} cm)")
    denetim(fig, ad)
    return fs.kaydet(fig, ad, klasor)


def terim_kisa(t):
    parca = [p.strip() for p in re.split(r"[;,+ ]+", str(t)) if p.strip()]
    return ", ".join(parca) if parca else str(t)


def yakin_s(P, q):
    return float(boy(P)[int(np.argmin(np.hypot(P[:, 0] - q[0], P[:, 1] - q[1])))])


def halka_payi(L, k):
    return L["halka"] if fs.SERI_AILE.get(k) == "ara" else 0.0


def tepsi(ax, L, z=0.9):
    s = fs.S
    g = L["tepsi"]
    x0, x1, yp, hp = L["kutu"]["PTB"]
    _, _, yn, hn = L["kutu"]["NEO"]
    alt, ust = min(yp - hp / 2, yn - hn / 2) - g, max(yp + hp / 2, yn + hn / 2) + g
    c = s["seri"]["NEO"]
    ax.add_patch(FancyBboxPatch((x0 - g, alt), x1 - x0 + 2 * g, ust - alt, boxstyle=f"round,pad=0,rounding_size={L['r'] + g}", facecolor=fs.acik_ton(fs.ton(c, 90), 0.4, "#FFFFFF"), edgecolor=c, lw=0.6, zorder=z))


def sinif_anahtari(ax, x, y, siniflar, metinler, serit_goster=True, uz=0.62, ara=0.34, kosul=None):
    s = fs.S
    ink = s["murekkep"]
    for sinif in siniflar:
        Q = duz((x, y), (x + uz, y))
        if serit_goster and sinif in ("birincil", "keşifsel", "kopru"):
            serit(ax, Q, SERIT_EN, s["aile"]["maruziyet"], s["aile"]["sonuc"], x, x + uz, 0.55, 3)
        if sinif == "kopru":
            merdiven(ax, Q, ink, 3.1)
        else:
            ax.plot(Q[:, 0], Q[:, 1], color=s["aile"]["notr"] if sinif == "negatif" else ink, lw=0.8 if sinif == "negatif" else fs.OMURGA, ls=fs.CIZGI_TIPI[sinif], zorder=3.1)
        yazi(ax, x + uz + 0.1, y - 0.005, metinler[sinif], ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK)
        x += uz + 0.1 + genislik(ax, metinler[sinif], fontsize=fs.YAZI_KUCUK) + ara
    if kosul:
        ax.add_patch(FancyBboxPatch((x, y - 0.13), 0.14, 0.26, boxstyle="round,pad=0,rounding_size=0.07", facecolor="none", edgecolor=s["ikincil"], lw=0.8, zorder=3.1))
        ax.plot([x + 0.14, x + 0.52], [y, y], color=s["ikincil"], lw=0.8, ls=fs.CIZGI_TIPI["ikincil"], zorder=3)
        yazi(ax, x + 0.62, y - 0.005, kosul, ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK)
        x += 0.62 + genislik(ax, kosul, fontsize=fs.YAZI_KUCUK) + ara
    return x - ara


KULVAR_SAT = 0.94
KULVAR_ALT = (KULVAR_SAT - 0.04) / 3


def guzel_isaretler(alt, ust, en_cok=4):
    aralik_ = np.log(ust / alt)
    secilen = []
    for m in (1, 2, 5, 3, 4, 1.5, 2.5, 6, 8, 1.2):
        for us in range(int(np.floor(np.log10(alt))) - 1, int(np.ceil(np.log10(ust))) + 1):
            v = m * 10.0 ** us
            if alt * 1.04 <= v <= ust / 1.04 and all(abs(np.log(v / u)) >= 0.22 * aralik_ for u in secilen) and len(secilen) < en_cok:
                secilen.append(v)
    return sorted(secilen)


def kulvar_ciz(ar, x_sol, pw, x0_yil, olcek, y_ust, satirlar, bp, kk, on_yillar):
    s = fs.S
    cizilen = set()
    xc = lambda v: x_sol + (v - x0_yil) * olcek
    for i, (k, kod) in enumerate(satirlar):
        yu = y_ust - KULVAR_SAT * i
        ar.add_patch(Rectangle((x_sol, yu - KULVAR_SAT + 0.02), pw, KULVAR_SAT - 0.04, facecolor=s["kagit"], edgecolor="none", zorder=0.4))
        for v in on_yillar:
            ar.plot([xc(v)] * 2, [yu - KULVAR_SAT + 0.02, yu - 0.02], color="white", lw=0.5, zorder=0.5)
        ck = fs.koyu(k)
        yazi(ar, x_sol + pw + 0.1, yu - KULVAR_SAT / 2 - 0.005, k, ha="left", va="center_baseline", fontsize=fs.YAZI_KUCUK, color=ck)
        alt_k, ust_k = yu - KULVAR_SAT + 0.02, yu - 0.02
        y1, y2, y3 = (ust_k - KULVAR_ALT * (j + 0.5) for j in range(3))
        for yl in sorted(bp.get(kod, [])):
            ar.plot([xc(yl)], [y1], ls="none", zorder=3, **kulvar_bicimi("bp", ck))
            ISARETLER.append((xc(yl), y1, *kulvar_yari("bp"), f"{kod} BP{yl}", alt_k, ust_k))
            cizilen.add("bp")
        for (ser, tur, yl), birincil in sorted(kk.items()):
            if ser != kod:
                continue
            yy = y3 if tur == "DP" else y2
            ar.plot([xc(yl)], [yy], ls="none", zorder=3, **kulvar_bicimi(tur, ck, bool(birincil)))
            ISARETLER.append((xc(yl), yy, *kulvar_yari(tur, bool(birincil)), f"{kod} {tur}{yl}", alt_k, ust_k))
            cizilen.add((tur, bool(birincil)))
    return cizilen


def ok_cm(ax, a, b, renk_, boy_=0.19, en=0.14, z=6.0, ileri=0.55):
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = (b - a) / np.hypot(*(b - a))
    n = np.array([-d[1], d[0]])
    uc = b + d * boy_ * ileri
    taban = uc - d * boy_
    koseler = np.array([uc, taban + n * en / 2, taban - n * en / 2])
    ax.add_patch(Polygon(koseler, closed=True, transform=cm_donusum(ax.figure), facecolor=renk_, edgecolor="white", lw=0.4, joinstyle="miter", clip_on=False, zorder=z))
    return koseler


if __name__ == "__main__":
    f = {"1": figure1, "2": figure2, "3": figure3, "4": figure4, "S1": figure_s_sev, "S2": figure_s_yas, "S3": figure_s_bitis}
    hangi = ["3"] if SINAMA else (sys.argv[1:] or list(f))
    for h in hangi:
        ad = f"Figure{h}" + (f"_sinama_{SINAMA}" if SINAMA else "")
        if os.environ.get("FIGUR_CIKTI"):
            klasor = Path(os.environ["FIGUR_CIKTI"]) / ("sinama" if SINAMA else "")
        else:
            klasor = KOK / "Figures" / ("sinama" if SINAMA else "Supplementary" if h.startswith("S") else "")
        f[h](klasor=klasor, ad=ad)
        print("yazıldı:", ad, OZET.get(ad, ""))
    for u in fs.UYARILAR:
        print("UYARI:", u)
