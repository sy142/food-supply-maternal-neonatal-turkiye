import json
import logging
import os
import sys
import warnings
from pathlib import Path

import numpy as np
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.ticker import FuncFormatter
from colorspacious import cspace_convert

KOK = Path(__file__).resolve().parents[1]
FONT_KLASORU = Path(__file__).resolve().parent / "fonts"
ETIKET = json.loads((Path(__file__).resolve().parent / "etiketler.json").read_text(encoding="utf-8"))
sys.path.insert(0, str(KOK / "Codes"))

CM = 1 / 2.54
GEN_TAM = 17.4 * CM
GEN_METIN = 16.0 * CM
GEN_TEK = 8.5 * CM
YAZI = 7.5
YAZI_KUCUK = 7.0
YAZI_ETIKET = 8.0
YAZI_KOD = 8.0
YAZI_PANEL = 9.0
EN_KUCUK_YAZI = 7.0
CIZGI = 1.45
CIZGI_KILIF = 2.6
CIZGI_INCE = 0.55
OMURGA = 0.9
ISARET_BOY = 4.2
BANT_ALFA = 0.26
BANT_KENAR = 0.35
KENAR_PAYI = 0.3

S = {
    "ad": "Source Sans 3 + İznik",
    "font": "Iznik Sans Static",
    "font_dosya": ["IznikSansStatic-Regular.ttf", "IznikSansStatic-Medium.ttf", "IznikSansStatic-SemiBold.ttf", "IznikSansStatic-Bold.ttf", "IznikSansStatic-Italic.ttf"],
    "murekkep": "#1C1B1F", "ikincil": "#504D55", "soluk": "#75727B", "izgara": "#E9E4DB", "zemin": "#FFFFFF", "kagit": "#FBF7F0",
    "seri": {"DES": "#C7301F", "SFE": "#E06C0A", "ASP": "#8E1226", "FV": "#DDA800",
             "OBF": "#8C1470", "ANE": "#D85C9E",
             "HDP": "#0B3A86", "MH": "#1B88D4", "NEO": "#056B69", "PTB": "#14BBAC",
             "GDP": "#4B4D54", "PRO": "#B1B2B8", "TFR": "#82848C"},
    "aile": {"maruziyet": "#E96B14", "ara": "#BE3A8A", "sonuc": "#0B3A86", "notr": "#6E7078"},
    "aile_acik": {"maruziyet": "#FDEBD8", "ara": "#F8E1EE", "sonuc": "#DCE7F8", "notr": "#EFEDE9"},
    "sonuc_sinif": {"desteklendi": "#1C1B1F", "kısmen": "#504D55", "desteklenmedi": "#6A6770"},
    "rampalar": {"maruziyet": ["#FFF0D9", "#FAD58C", "#F2A93B", "#E06C0A", "#C7301F", "#8E1226", "#560A1B"],
                 "ara": ["#FBE9F2", "#EFBED7", "#DD8BB8", "#C34E96", "#A62979", "#76155D", "#3A0B3D"],
                 "sonuc": ["#EAF3FB", "#B9D8EE", "#7CB4DF", "#1B88D4", "#11549F", "#0E2F70", "#0A1747"],
                 "notr": ["#F4F2EE", "#DEDBD6", "#BDBAB7", "#9A979A", "#77757B", "#55535A", "#2E2D32"]},
    "yazi_tonu": {"SFE": "#BD5000", "FV": "#916905", "ANE": "#B03A7F", "MH": "#0075BF", "PTB": "#008073", "TFR": "#6F7179", "PRO": "#707177"},
    "kilif": {"FV": "#7B5D03", "PTB": "#054842", "PRO": "#66676D"},
    "bos_kenar": {"FV": "#AA8207", "PTB": "#069488"},
    "yas_capa": ["#0E9A8B", "#1F86CF", "#3B4DB8", "#4A1A7A", "#2A0A30"],
    "yas_L": (59.5, 8.5),
}
SECILEN = "D"
ADAYLAR = {"D": S}
KATI = True
UYARILAR = []
AILE_SERI = {"maruziyet": ["DES", "SFE", "ASP", "FV"], "ara": ["OBF", "ANE"], "sonuc": ["HDP", "MH", "NEO", "PTB"], "notr": ["GDP", "PRO", "TFR"]}
SERI_AILE = {k: a for a, v in AILE_SERI.items() for k in v}
ISARET = {"DES": "o", "SFE": "s", "ASP": "D", "FV": "^", "OBF": "o", "ANE": "s", "HDP": "o", "MH": "s", "NEO": "D", "PTB": "^", "GDP": "v", "PRO": "x", "TFR": "P"}
CIZGI_TIPI = {"birincil": "-", "ikincil": (0, (5, 2)), "keşifsel": (0, (1.2, 1.6)), "negatif": (0, (6, 2, 1.2, 2)), "dis": (0, (3.2, 1.6)), "eski": (0, (3.4, 1.5))}


class FontDusmeHatasi(RuntimeError):
    pass


class _FontIzci(logging.Handler):
    def emit(self, kayit):
        m = kayit.getMessage()
        if ("findfont" in m and ("not found" in m or "Generic family" in m or "falling back" in m.lower())) or "does not have a glyph" in m:
            if KATI:
                raise FontDusmeHatasi(m)
            UYARILAR.append(f"{SECILEN}: {m}")


def font_yukle(s=None):
    s = s or S
    for d in s["font_dosya"]:
        yol = FONT_KLASORU / d
        if not yol.exists():
            raise FileNotFoundError(f"Font dosyası yok: {yol}; önce Codes/font_hazirla.py çalıştırılmalı")
        font_manager.fontManager.addfont(str(yol))
    adlar = {f.name for f in font_manager.fontManager.ttflist}
    if s["font"] not in adlar:
        raise FontDusmeHatasi(f"{s['font']} yüklenemedi")
    logging.getLogger("matplotlib.font_manager").setLevel(logging.INFO)
    lg = logging.getLogger("matplotlib")
    if not any(isinstance(h, _FontIzci) for h in lg.handlers):
        lg.addHandler(_FontIzci())
    if KATI:
        warnings.filterwarnings("error", message=".*Glyph.*missing from font.*")
        warnings.filterwarnings("error", message=".*does not have a glyph.*")


def stil_uygula(s=None):
    s = s or S
    font_yukle(s)
    plt.rcdefaults()
    plt.rcParams.update({
        "font.family": s["font"], "font.size": YAZI, "axes.titlesize": YAZI, "axes.labelsize": YAZI,
        "xtick.labelsize": YAZI_KUCUK, "ytick.labelsize": YAZI_KUCUK, "legend.fontsize": YAZI_KUCUK, "legend.title_fontsize": YAZI_KUCUK,
        "axes.unicode_minus": True, "pdf.fonttype": 42, "ps.fonttype": 42, "svg.fonttype": "none",
        "mathtext.fontset": "custom", "mathtext.rm": s["font"], "mathtext.it": s["font"] + ":italic", "mathtext.bf": s["font"] + ":bold", "mathtext.cal": s["font"], "mathtext.tt": s["font"], "mathtext.sf": s["font"], "mathtext.default": "regular",
        "mathtext.fallback": None,
        "axes.edgecolor": s["ikincil"], "axes.labelcolor": s["murekkep"], "text.color": s["murekkep"], "xtick.color": s["ikincil"], "ytick.color": s["ikincil"],
        "axes.linewidth": CIZGI_INCE, "xtick.major.width": CIZGI_INCE, "ytick.major.width": CIZGI_INCE, "xtick.major.size": 2.6, "ytick.major.size": 0,
        "xtick.minor.size": 1.4, "ytick.minor.size": 0, "xtick.minor.width": 0.4, "ytick.minor.width": 0.4, "xtick.major.pad": 2.5, "ytick.major.pad": 2.5,
        "axes.spines.top": False, "axes.spines.right": False, "axes.spines.left": False, "axes.grid": True, "grid.color": s["zemin"], "grid.linewidth": 0.5, "axes.grid.axis": "y",
        "axes.axisbelow": True, "legend.frameon": False, "lines.linewidth": CIZGI, "lines.markersize": ISARET_BOY, "patch.linewidth": CIZGI_INCE,
        "lines.solid_capstyle": "butt", "lines.dash_capstyle": "butt", "lines.solid_joinstyle": "round",
        "figure.dpi": 150, "savefig.dpi": 600, "axes.prop_cycle": matplotlib.cycler(color=[s["murekkep"]]),
        "axes.facecolor": s["kagit"], "figure.facecolor": s["zemin"], "savefig.facecolor": s["zemin"],
    })


EKSI = "−"
ENDASH = "–"


def sayi(x, d=1):
    if x is None:
        return ""
    try:
        if x != x:
            return ""
    except TypeError:
        return str(x)
    r = round(float(x), d)
    s = f"{abs(r):.{d}f}"
    tam, _, ond = s.partition(".")
    if len(tam) >= 5:
        tam = f"{int(tam):,}"
    s = tam + ("." + ond if ond else "")
    return (EKSI + s) if r < 0 else s


def bicimleyici(d=0):
    return FuncFormatter(lambda v, _p: sayi(v, d))


def eksen_bicimle(eksen, nbins=6):
    import math
    from matplotlib.ticker import MaxNLocator
    loc = MaxNLocator(nbins=nbins, steps=[1, 2, 2.5, 5, 10])
    eksen.set_major_locator(loc)
    v0, v1 = eksen.get_view_interval()
    t = loc.tick_values(v0, v1)
    adim = min(abs(b - a) for a, b in zip(t[:-1], t[1:])) if len(t) > 1 else 1.0
    d = max(0, -math.floor(math.log10(adim) + 1e-9)) + (1 if round(adim / 10 ** math.floor(math.log10(adim)), 6) == 2.5 else 0)
    eksen.set_major_formatter(bicimleyici(d))


def aralik(a, b, d=1):
    if a < 0 or b < 0:
        return f"{sayi(a, d)} to {sayi(b, d)}"
    return f"{sayi(a, d)}{ENDASH}{sayi(b, d)}"


def it(metin):
    return "$\\mathit{" + metin + "}$"


def panel_metni(harf):
    return "($\\mathbf{" + harf + "}$)"


def panel_etiketi(ax, harf, x=-0.12, y=1.04):
    return ax.text(x, y, panel_metni(harf), transform=ax.transAxes, fontsize=YAZI_PANEL, va="bottom", ha="left", color=S["murekkep"])


def hex_rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0


def rgb_hex(rgb):
    v = np.clip(np.asarray(rgb, float), 0, 1)
    return "#" + "".join(f"{int(round(c * 255)):02X}" for c in v)


def ucs(h):
    return cspace_convert(hex_rgb(h), "sRGB1", "CAM02-UCS")


def ucs_rgb(j):
    return np.clip(cspace_convert(j, "CAM02-UCS", "sRGB1"), 0, 1)


def ara_renk(c0, c1, t):
    return rgb_hex(ucs_rgb((1 - t) * ucs(c0) + t * ucs(c1)))


def gecis(c0, c1, n=64):
    a, b = ucs(c0), ucs(c1)
    t = np.linspace(0, 1, n)[:, None]
    return ucs_rgb((1 - t) * a + t * b)


def rampa_adim(aile, i):
    return S["rampalar"][aile][i - 1]


def rampa(aile, n, bas=3, son=7):
    dugumler = np.array([ucs(c) for c in S["rampalar"][aile]])
    u = np.linspace(bas - 1, son - 1, n) if n > 1 else np.array([(bas + son) / 2 - 1])
    out = []
    for v in u:
        i = min(int(np.floor(v)), len(dugumler) - 2)
        f = v - i
        out.append(rgb_hex(ucs_rgb((1 - f) * dugumler[i] + f * dugumler[i + 1])))
    return out


def parlaklik(h):
    c = hex_rgb(h)
    c = np.where(c <= 0.03928, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return float(0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2])


def kontrast(a, b):
    la, lb = parlaklik(a), parlaklik(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def ustu(zemin):
    return "#FFFFFF" if kontrast("#FFFFFF", zemin) >= kontrast(S["murekkep"], zemin) else S["murekkep"]


def yazi_rengi(k):
    return S["yazi_tonu"].get(k, S["seri"][k])


def kilifli(k):
    return k in S["kilif"]


def kilif_rengi(k):
    return S["kilif"][k]


def bos_kenar(k):
    return S["bos_kenar"].get(k, S["kilif"].get(k, S["seri"][k]))


def ton(c, J):
    j = ucs(c)
    for f in np.linspace(1, 0, 41):
        rgb = cspace_convert(np.array([J, j[1] * f, j[2] * f]), "CAM02-UCS", "sRGB1")
        if np.all(rgb >= -0.002) and np.all(rgb <= 1.002):
            return rgb_hex(rgb)
    return rgb_hex(cspace_convert(np.array([J, 0.0, 0.0]), "CAM02-UCS", "sRGB1"))


def yazi_tonu_bul(c, zemin=None, esik=4.5):
    zemin = zemin or S["kagit"]
    J = float(ucs(c)[0])
    h = c
    while kontrast(h, zemin) < esik and J > 5:
        J -= 1.0
        h = ton(c, J)
    return h


def rampa_bas(aile, esik=3.0, zemin=None):
    zemin = zemin or S["kagit"]
    for v in np.arange(1.0, 7.0, 0.01):
        if kontrast(rampa(aile, 1, v, v)[0], zemin) >= esik + 0.02:
            return float(round(v, 2))
    return 7.0


def rampa_cizgi(aile, n):
    return rampa(aile, n, rampa_bas(aile), 7)


def capa_rampa(capalar, n):
    dugumler = np.array([ucs(c) for c in capalar])
    out = []
    for v in np.linspace(0, len(dugumler) - 1, n):
        i = min(int(np.floor(v)), len(dugumler) - 2)
        f = v - i
        out.append(rgb_hex(ucs_rgb((1 - f) * dugumler[i] + f * dugumler[i + 1])))
    return out


def acikligi_oturt(j, L):
    alt, ust = 0.0, 100.0
    rgb = ucs_rgb(j)
    for _ in range(40):
        J = (alt + ust) / 2
        for f in np.linspace(1, 0, 41):
            rgb = cspace_convert(np.array([J, j[1] * f, j[2] * f]), "CAM02-UCS", "sRGB1")
            if np.all(rgb >= -0.002) and np.all(rgb <= 1.002):
                break
        rgb = np.clip(rgb, 0, 1)
        if float(cspace_convert(rgb, "sRGB1", "CIELab")[0]) < L:
            alt = J
        else:
            ust = J
    return rgb_hex(rgb)


def esit_adimli_rampa(capalar, n, L0, L1):
    dugumler = np.array([ucs(c) for c in capalar])
    out = []
    for v, L in zip(np.linspace(0, len(dugumler) - 1, n), np.linspace(L0, L1, n)):
        i = min(int(np.floor(v)), len(dugumler) - 2)
        f = v - i
        out.append(acikligi_oturt((1 - f) * dugumler[i] + f * dugumler[i + 1], float(L)))
    return out


_YAS_RAMPA = {}


def yas_rampa(n):
    if n not in _YAS_RAMPA:
        _YAS_RAMPA[n] = esit_adimli_rampa(S["yas_capa"], n, *S["yas_L"]) if n > 1 else [S["yas_capa"][len(S["yas_capa"]) // 2]]
    return list(_YAS_RAMPA[n])


def acik_ton(c, oran=0.7, zemin=None):
    return ara_renk(c, zemin or S["kagit"], oran)


def koyu(k, zemin=None, esik=4.5):
    return yazi_tonu_bul(S["kilif"].get(k, S["yazi_tonu"].get(k, S["seri"][k])), zemin or S["kagit"], esik)


def duz_rgb(kaynak, hedef, **kw):
    from PIL import Image
    Image.MAX_IMAGE_PIXELS = None
    with Image.open(kaynak) as im:
        im.load()
        dpi = im.info.get("dpi")
        if im.mode == "RGBA":
            zemin = Image.new("RGB", im.size, (255, 255, 255))
            zemin.paste(im, mask=im.getchannel("A"))
            im = zemin
        else:
            im = im.convert("RGB")
    if dpi:
        kw.setdefault("dpi", tuple(round(float(v)) for v in dpi))
    im.save(hedef, **kw)


def kaydet(fig, ad, klasor=None):
    klasor = Path(klasor) if klasor else KOK / "Figures"
    klasor.mkdir(parents=True, exist_ok=True)
    yollar = []
    if os.environ.get("FIGUR_TASLAK") == "1":
        for uz in ("png", "pdf"):
            yol = klasor / f"{ad}.{uz}"
            if uz == "png":
                fig.savefig(yol, dpi=300, metadata={"Software": None})
                duz_rgb(yol, yol, format="PNG")
            else:
                fig.savefig(yol, metadata={"Creator": None, "Producer": None, "CreationDate": None})
            yollar.append(yol)
        plt.close(fig)
        return yollar
    for uz in ("png", "pdf", "tiff"):
        yol = klasor / f"{ad}.{uz}"
        if uz == "png":
            fig.savefig(yol, dpi=600, metadata={"Software": None})
            duz_rgb(yol, yol, format="PNG")
        elif uz == "pdf":
            fig.savefig(yol, metadata={"Creator": None, "Producer": None, "CreationDate": None})
        else:
            duz_rgb(klasor / f"{ad}.png", yol, format="TIFF", compression="tiff_lzw")
        yollar.append(yol)
    try:
        import word_dogal
    except ImportError:
        word_dogal = None
    if word_dogal is not None:
        for y in yollar:
            word_dogal.gorsel_temizle(str(y))
    plt.close(fig)
    return yollar
