from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

KOK = Path(__file__).resolve().parent / "fonts"
KAYNAK = KOK / "kaynak"
AGIRLIK = {400: "Regular", 500: "Medium", 600: "SemiBold", 700: "Bold"}
ORNEKLER = [("SourceSans3[wght].ttf", "Iznik Sans Static", "IznikSansStatic", stil, {"wght": w}, sinif, False) for stil, w, sinif in (("Regular", 450, 400), ("Medium", 500, 500), ("SemiBold", 600, 600), ("Bold", 700, 700))]
ORNEKLER.append(("SourceSans3-Italic[wght].ttf", "Iznik Sans Static", "IznikSansStatic", "Italic", {"wght": 450}, 400, True))
for _dosya, _aile, _ps, _sabit in (
        ("Commissioner[FLAR,VOLM,slnt,wght].ttf", "Commissioner Static", "CommissionerStatic", {"FLAR": 0, "VOLM": 0, "slnt": 0}),
        ("SchibstedGrotesk[wght].ttf", "Schibsted Grotesk Static", "SchibstedGroteskStatic", {})):
    for _w, _stil in AGIRLIK.items():
        ORNEKLER.append((_dosya, _aile, _ps, _stil, {**_sabit, "wght": _w}, _w, False))
KOPYALAR = [f"FiraSans-{stil}.ttf" for stil in ("Regular", "Medium", "SemiBold", "Bold", "Italic")]


def adlandir(f, aile, ps, stil, agirlik, italik=False):
    ad = f["name"]
    for kayit in list(ad.names):
        if kayit.nameID in (1, 2, 3, 4, 6, 16, 17, 21, 22, 25):
            ad.removeNames(nameID=kayit.nameID)
    temel = stil in ("Regular", "Bold", "Italic")
    ad.setName(aile if temel else f"{aile} {stil}", 1, 3, 1, 0x409)
    ad.setName(stil if temel else "Regular", 2, 3, 1, 0x409)
    if not temel:
        ad.setName(aile, 16, 3, 1, 0x409)
        ad.setName(stil, 17, 3, 1, 0x409)
    ad.setName(f"{aile} {stil}", 4, 3, 1, 0x409)
    ad.setName(f"{ps}-{stil}", 6, 3, 1, 0x409)
    ad.setName(f"{ps}-{stil};static instance", 3, 3, 1, 0x409)
    f["OS/2"].usWeightClass = agirlik
    bit = 0b100000 if stil == "Bold" else 0b1 if italik else 0b1000000
    f["OS/2"].fsSelection = (f["OS/2"].fsSelection & ~0b1100001) | bit
    f["head"].macStyle = 1 if stil == "Bold" else 2 if italik else 0


def hazirla():
    cikti = []
    for dosya, aile, ps, stil, konum, sinif, italik in ORNEKLER:
        hedef = KOK / f"{ps}-{stil}.ttf"
        if not hedef.exists():
            vf = TTFont(KAYNAK / dosya)
            eksen = {a.axisTag for a in vf["fvar"].axes}
            st = instancer.instantiateVariableFont(vf, {k: v for k, v in konum.items() if k in eksen}, updateFontNames=False)
            adlandir(st, aile, ps, stil, sinif, italik)
            st.save(hedef)
        cikti.append(hedef)
    for ad in KOPYALAR:
        hedef = KOK / ad
        if not hedef.exists():
            hedef.write_bytes((KAYNAK / ad).read_bytes())
        cikti.append(hedef)
    return cikti


if __name__ == "__main__":
    for p in hazirla():
        print(p.name)
