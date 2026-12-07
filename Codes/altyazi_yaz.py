import json
import os
import sys
from pathlib import Path

import pandas as pd

KOK = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(KOK / "Codes"))
import figur_stili as fs

if os.environ.get("FIGUR_VERI"):
    SON = Path(os.environ["FIGUR_VERI"]) / "Results"
    FV = Path(os.environ["FIGUR_VERI"]) / "figur_verileri"
else:
    SON = KOK / "Results"
    FV = KOK / "R_Data ve Python Data" / "figur_verileri"
EK = SON / "Supplementary"
CIKTI = Path(os.environ["FIGUR_CIKTI"]) if os.environ.get("FIGUR_CIKTI") else KOK / "Figures"
E = json.loads((KOK / "Codes" / "etiketler.json").read_text(encoding="utf-8"))


def oku(p):
    return pd.read_csv(p, encoding="utf-8-sig")


def dogru(v):
    return str(v).strip().lower() in ("true", "1", "doğru")


def liste(ogeler):
    ogeler = list(ogeler)
    if len(ogeler) <= 1:
        return "".join(ogeler)
    if len(ogeler) == 2:
        return " and ".join(ogeler)
    return ", ".join(ogeler[:-1]) + ", and " + ogeler[-1]


def say(n):
    adlar = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
    return adlar[int(n)] if 0 <= int(n) < 10 else fs.sayi(int(n), 0)


def model_sirasi(m):
    return (0 if m.startswith("M") else 1, int("".join(c for c in m if c.isdigit())))


def model_araligi(adlar):
    adlar = sorted(adlar, key=model_sirasi)
    out, i = [], 0
    while i < len(adlar):
        j = i
        while j + 1 < len(adlar) and adlar[j + 1][:1] == adlar[i][:1] == "M" and model_sirasi(adlar[j + 1])[1] == model_sirasi(adlar[j])[1] + 1:
            j += 1
        if adlar[i].startswith("NK"):
            while j + 1 < len(adlar) and adlar[j + 1].startswith("NK") and model_sirasi(adlar[j + 1])[1] == model_sirasi(adlar[j])[1] + 1:
                j += 1
        out.append(adlar[i] if j == i else (f"{adlar[i]} and {adlar[j]}" if j == i + 1 else f"{adlar[i]}{fs.ENDASH}{adlar[j]}"))
        i = j + 1
    return out


d = oku(SON / "seriler.csv")
ilk, son = int(d["yil"].min()), int(d["yil"].max())
yillar = fs.aralik(ilk, son, 0)
ane_ilk = int(d.loc[d["ANE"].notna(), "yil"].min())
cak = oku(EK / "fbs_cakisma_yillari.csv")
cak_yil = fs.aralik(int(cak["yil"].min()), int(cak["yil"].max()), 0)
fbs_yil = int(cak["yil"].min())
tk = oku(SON / "tsa_kalibre_yasa_standardize.csv")
dalga_n = int(tk["dalga"].nunique())
dalga_yil = fs.aralik(int(tk["dalga"].min()), int(tk["dalga"].max()), 0)
OY = E["olay_yili"]
it_p = "*p*"
it_b = "*β*"

ty = oku(SON / "toda_yamamoto.csv")
ty = ty[ty["senaryo"] == "ana"].copy()
ty["ters"] = ty["ters"].map(dogru)
B = int(ty["B"].max())
pmin = 1.0 / (B + 1)
esikler = [e for e in (0.05, 0.01) if e > pmin + 1e-12]
s1 = ty[ty["belirleme"] == "S1"]
ileri = s1[~s1["ters"]].set_index("model")
geri = s1[s1["ters"]].set_index("model")
hs = oku(SON / "hipotez_siniflamasi.csv").set_index("model")
birincil = list(hs.index)
sinif = hs["sinif_uygulanabilir_kosullar"]
hepsi = ["M1", "M2", "M3", "M4", "M5", "M6", "M7", "M8", "M9", "M10", "M11", "M12", "M13", "M14", "M15", "M16", "M17", "M19", "M20", "NK3", "NK4", "NK5"]
negatif = ["M19", "M20", "NK3", "NK4", "NK5"]
kesifsel = ["M15", "M16", "M17"]
kestirilen = lambda m: any(str(i) == m or (m == "M6" and str(i).startswith("M6")) for i in ileri.index)
kestirilemeyen = [m for m in hepsi if not kestirilen(m)]
yedek = [m for m, r in ileri.iterrows() if str(r["d_max_kurali"]).startswith("S3")]
ileri_p = lambda m: float(ileri.loc[m, "bootstrap_p"])
sevronlu = [m for m in birincil + negatif if m in ileri.index and ileri_p(m) < esikler[0]]
ters_anlamli = [m for m in hepsi if m in geri.index and float(geri.loc[m, "bootstrap_p"]) < 0.05]
etiketli = [m for m in hepsi if m in ileri.index and 0.01 <= ileri_p(m) < 0.10]
holm_etiketli = [m for m in etiketli if pd.notna(ileri.loc[m, "holm_p"])]
sinif_ad = {"desteklendi": "supported", "kısmen": "partly supported", "desteklenmedi": "not supported"}
gruplar_ = {sn: [m for m in birincil if sinif[m] == sn] for sn in sinif_ad}
if len([g for g in gruplar_.values() if g]) == 1:
    sn = next(k for k, g in gruplar_.items() if g)
    sinif_cumle = f"all {say(len(birincil))} primary paths were classified as {sinif_ad[sn]}"
else:
    sinif_cumle = "; ".join(f"{sinif_ad[sn]}, {liste(model_araligi(g))}" for sn, g in gruplar_.items() if g)
nmr = d[["yil", "NEO", "NMR"]].dropna()
neo_ust = nmr.loc[nmr["NEO"] > nmr["NMR"], "yil"].astype(int).tolist()
neo_parca = []
for y in neo_ust:
    if neo_parca and y == neo_parca[-1][1] + 1:
        neo_parca[-1][1] = y
    else:
        neo_parca.append([y, y])
neo_yillar = liste(str(a) if a == b else fs.aralik(a, b, 0) for a, b in neo_parca)
ar = oku(SON / "ardl.csv")
ar = ar[ar["senaryo"] == "ana"].set_index("model")
esb = [m for m in ar.index if dogru(ar.loc[m, "esbutunlesme"]) and pd.notna(ar.loc[m, "beta_LR"])]
ardl_kestirilen = [m for m in ar.index if ar.loc[m, "durum"] == "kestirildi"]
h6 = oku(SON / "h6_panel.csv").iloc[0]
po = oku(FV / "panel_ozet.csv").iloc[0]
pa = oku(FV / "panel.csv")
av = oku(FV / "panel_av.csv")
ko = oku(FV / "kohort_kal.csv")
ko = ko[ko["p_kal"].notna()]
kohortlar = sorted(int(v) for v in ko["kohort"].unique())
adim = min(b - a for a, b in zip(kohortlar, kohortlar[1:]))
kohort_ad = lambda k: fs.aralik(k, k + adim - 1, 0)
panel_dalga = fs.aralik(int(pa["dalga"].min()), int(pa["dalga"].max()), 0)
yas_n = int(pa["yas"].nunique())
panel_dalga_n = int(pa["dalga"].nunique())
yh = oku(EK / "yasa_ozgu_hdp_dogum_basina.csv")
yas_yil = fs.aralik(int(yh["yil"].min()), int(yh["yil"].max()), 0)
yas_gruplari = sorted(yh["yas"].unique())
genc = yh[yh["yas"] == yas_gruplari[0]].set_index("yil").sort_index()
oran5 = {int(t): float(genc.loc[t + 5, "h"] / genc.loc[t, "h"]) for t in genc.index if t + 5 in genc.index}
g0 = min(oran5, key=oran5.get)
g1 = g0 + 5
if oran5[g0] > 0.5:
    raise SystemExit("Altyazı kalıbı: 15–19 yaşta keskin düşüş yok; Figure S2 cümlesini yeniden yaz")
sonra = genc.loc[g1:, "h"]
genc_cumle = (f"In the age group {yas_gruplari[0].replace('-', fs.ENDASH)} years, the GBD estimate of incident events falls from {fs.sayi(float(genc.loc[g0, 'sayi']), 0)} in {g0} to {fs.sayi(float(genc.loc[g1, 'sayi']), 0)} in {g1} "
              f"({fs.sayi(float(genc.loc[g0, 'h']), 0)} and {fs.sayi(float(genc.loc[g1, 'h']), 0)} per 1000 live births) and stays between {fs.sayi(float(sonra.min()), 0)} and {fs.sayi(float(sonra.max()), 0)} afterwards; "
              "this step is a feature of the source estimates.")
h6_dalgalari = sorted(int(v) for v in pa["dalga"].unique())
yh_h6 = yh[yh["yil"].isin(h6_dalgalari)]
yasli = yas_gruplari[-1]
yasli_pay = 100 * float(yh_h6.loc[yh_h6["yas"] == yasli, "dogum"].sum()) / float(yh_h6["dogum"].sum())
if yasli_pay >= 1:
    raise SystemExit("Altyazı kalıbı: en ileri yaş grubunda doğum payı %1'in altında değil; Figure S2 cümlesini yeniden yaz")
yasli_cumle = (f"In the age group {yasli.replace('-', fs.ENDASH)} years, births are few ({fs.sayi(yasli_pay, 1)}% of births in the {say(len(h6_dalgalari))} waves of {fs.aralik(h6_dalgalari[0], h6_dalgalari[-1], 0)}), "
               "so the ratio rests on a very small denominator.")
sev = oku(FV / "sev.csv")
sev_yil = fs.aralik(int(sev["yil"].min()), int(sev["yil"].max()), 0)
KOK_ESIK = 1.02
nk_s1 = ileri.loc[[m for m in negatif if m in ileri.index]]
if len(nk_s1) != len(negatif) or nk_s1["tani_ok"].map(dogru).any():
    raise SystemExit("Altyazı kalıbı: negatif kontrollerin tanı durumu değişti; Figure 3 negatif kontrol cümlesini yeniden yaz")
nk_asim = [m for m in negatif if float(nk_s1.loc[m, "asimptotik_p"]) < 0.05]
if not nk_asim:
    raise SystemExit("Altyazı kalıbı: asimptotik p < 0.05 olan negatif kontrol yok; Figure 3 negatif kontrol cümlesini yeniden yaz")
nk_cumle = (f"Because the negative controls failed the required diagnostics, specificity could not be assessed; that {say(len(nk_asim)) if len(nk_asim) > 1 else 'one'} "
            f"control{'s' if len(nk_asim) > 1 else ''} ({liste(model_araligi(nk_asim))}) had asymptotic {it_p} < 0.05 in the exposure-to-prolapse direction shows that the asymptotic signal cannot be interpreted on its own.")
P_ETIKETLI = ["M3", "M20", "NK3", "M8"]
asim_alti = s1[s1["asimptotik_p"] < 0.05]
asim_ileri = sorted(asim_alti.loc[~asim_alti["ters"], "model"], key=model_sirasi)
if sorted(asim_ileri, key=model_sirasi) != sorted(P_ETIKETLI, key=model_sirasi):
    raise SystemExit("Altyazı kalıbı: asimptotik p < 0.05 olan ileri yön sınamaları etiketli noktalarla (M3, M20, NK3, M8) aynı değil; Figure 3 (a) etiketlerini ve altyazısını yeniden yaz")
boot_alti = s1[s1["bootstrap_p"] < 0.05]
kok_ust = int((s1["dgp_kok"] > KOK_ESIK).sum())
by = oku(FV / "bitis_yili.csv")
by["ters"] = by["ters"].map(dogru)
by_yil = fs.aralik(int(by["bitis"].min()), int(by["bitis"].max()), 0)
by_B = int(by["B"].dropna().max())
by_kest = by[by["oran"].isna() & ~((by["model"] != "M3") & by["ters"])]
by_ust = by[(by["oran"] > 1) & (by["model"] == "M3") & ~by["ters"]]
by_ciz = by[by["oran"].notna() & ~((by["model"] != "M3") & by["ters"])]
by_dolu = bool(by_ciz["tani_ok"].map(dogru).fillna(False).astype(bool).any())
by_bos = bool((~by_ciz["tani_ok"].map(dogru).fillna(False).astype(bool)).any())
m3_ana = s1[(s1["model"] == "M3") & ~s1["ters"]].iloc[0]
by_son = by[(by["belirleme"] == "a") & (by["model"] == "M3") & ~by["ters"] & (by["bitis"] == by["bitis"].max())]
by_ayni = len(by_son) == 1 and abs(float(by_son["MWALD"].iloc[0]) - float(m3_ana["MWALD"])) < 1e-6

kaynak_kis = {
    "FAO": "FAO, Food and Agriculture Organization of the United Nations",
    "FBS": "FBS, food balance sheets",
    "GBD": "GBD, Global Burden of Disease Study",
    "GHO": "GHO, Global Health Observatory",
    "NCD-RisC": "NCD-RisC, NCD Risk Factor Collaboration",
    "TDHS": "TDHS, Türkiye Demographic and Health Survey",
    "THS": "THS, Türkiye Health Survey",
    "UN WPP": "UN WPP, United Nations World Population Prospects",
    "WDI": "WDI, World Development Indicators",
    "WHO": "WHO, World Health Organization",
}
ek_kis = {
    "ARDL": "ARDL, autoregressive distributed lag",
    "BMI": "BMI, body mass index",
    "CI": "CI, confidence interval",
    "H": "H, hypothesis",
    "HTP": "HTP, Health Transformation Program",
    "M": "M, model",
    "NC": "NC, negative control (M19, M20, NK3–NK5)",
    "NMR": "NMR, neonatal mortality rate",
    "SEV": "SEV, summary exposure value",
    "UI": "UI, uncertainty interval",
    "UN IGME": "UN IGME, United Nations Inter-agency Group for Child Mortality Estimation",
    "ANE": "ANE, anemia in women aged 15–49 years",
    "GDP": "GDP, gross domestic product per capita",
    "HDP": "HDP, maternal hypertensive disorders",
    "OBF": "OBF, obesity in women aged 20 years or older",
    "OBF2049": "OBF2049, obesity in women aged 20–49 years",
    "NEO28": "NEO28, deaths due to neonatal disorders at age <28 days",
    "MWALD": "MWALD, modified Wald statistic",
}


def kisaltmalar(*adlar, on=""):
    hepsi_ = {**kaynak_kis, **ek_kis}
    return on + "; ".join(hepsi_[a] for a in sorted(adlar, key=lambda v: v.lower())) + "."


f1 = (
    "**Figure 1.** Study design, hypothesized paths, and decision rule. "
    "(**a**) Data sources with years and observation unit. "
    f"(**b**) Harmonization: FBS methods merged at {fbs_yil}; THS restricted to women aged 15–49 years and calibrated to measured TDHS obesity; outcomes per 1000 live births; levels as natural logarithms and prevalences as logits. "
    "(**c**) Conceptual model with hypothesis and model numbers on the paths and the expected sign in circles. "
    "Line types separate primary (Holm family), secondary, exploratory, cohort-bridge (M18, from the THS), and negative-control paths; the clamp marks conditioning on GDP (M11–M14). "
    "(**d**) Analysis steps and the four conditions of the decision rule, whose results are shown in Figure 3: Holm-adjusted bootstrap " + it_p + " value, ARDL long-run relationship, and negative control (three slots), within the diagnostics frame. "
    + kisaltmalar("ARDL", "FAO", "FBS", "GBD", "GDP", "GHO", "H", "M", "NCD-RisC", "TDHS", "THS", "UN WPP", "WDI", "WHO")
)

f2 = (
    f"**Figure 2.** Annual series for Türkiye, {yillar}. "
    f"(**a**) Food supply on logarithmic axes of equal ratio span (bar, +10%); dashed, old-method FBS values scaled by the {cak_yil} overlap ratio. "
    f"(**b**) Obesity in women: NCD-RisC (20 years or older, age-standardized; band, 95% credible interval) and THS (15–49 years, {say(dalga_n)} waves): filled circles, calibrated to measured TDHS obesity (95% CI, calibration bootstrap); open circles, self-reported (95% CI, survey-weighted). "
    f"Lower panel: anemia (WHO, from {ane_ilk}; no interval). "
    f"(**c**) Maternal and (**d**) neonatal outcomes per 1000 live births (GBD 2023 modeled incident events or deaths over UN WPP live births, not risks per pregnancy; bands, 95% UI). "
    f"NEO and PTB count deaths at all ages due to neonatal disorders and neonatal preterm birth; the thin line NEO28 counts deaths due to neonatal disorders at age <28 days, and the dashed line is the all-cause NMR (UN IGME). NEO lies above the NMR in {neo_yillar}. "
    "Vertical lines and the top rail mark context events, not tested breaks. "
    "Lanes: Bai–Perron break dates and the break terms of specification S1. "
    + kisaltmalar("CI", "FBS", "GBD", "HTP", "NCD-RisC", "NEO28", "NMR", "TDHS", "THS", "UI", "UN IGME", "UN WPP", "WHO", on="Series codes as in Figure 1; ")
)

n_bir = len(birincil)
f3_a = [f"(**a**) Asymptotic χ² {it_p} against bootstrap {it_p} for the {say(len(s1)) if len(s1) < 10 else fs.sayi(len(s1), 0)} Toda–Yamamoto tests of specification S1 (both directions of all models), on reversed logarithmic axes; dashed, line of equality; solid lines, {it_p} = 0.05.",
        "Marker shape and color give the model family; filled markers, hypothesized direction; open markers, reverse direction; rings, explosive bootstrap generating process (largest root > " + fs.sayi(KOK_ESIK, 2) + f"; {kok_ust} tests).",
        f"{say(len(asim_alti)).capitalize() if len(asim_alti) < 10 else fs.sayi(len(asim_alti), 0)} tests had asymptotic {it_p} < 0.05" + (f" but bootstrap {it_p} ≥ 0.05 (shaded area; labeled when in the hypothesized direction); none had bootstrap {it_p} < 0.05." if boot_alti.empty else f" (labeled when in the hypothesized direction); shaded area, asymptotic {it_p} < 0.05 and bootstrap {it_p} ≥ 0.05; bootstrap {it_p} < 0.05 for {liste(sorted(boot_alti['model'], key=model_sirasi))}.")]
f3_b = [f"(**b**) Bootstrap {it_p} by model on a reversed logarithmic axis ({fs.sayi(B, 0)} replications).",
        "Circles give S1 and triangles S0 (no break terms) and S2 (Fourier terms).",
        f"Glyphs on the right give the decision rule of Figure 1 (**d**) for the primary paths; {sinif_cumle}."]
if etiketli:
    f3_b.append(f"Values are written for forward S1 tests with {it_p} between 0.01 and 0.10 ({liste(model_araligi(etiketli))})" + (", with the Holm-adjusted value for primary paths." if holm_etiketli else "."))
if kestirilemeyen:
    f3_b.append(f"Squares, not estimable ({liste(model_araligi(kestirilemeyen))}).")
if yedek:
    f3_b.append(f"Bars mark the fallback rule S3 ({liste(model_araligi(yedek))}).")
f3_b.append(f"For M18, wild cluster bootstrap {it_p} and {it_b} of the panel slope.")
beta_m = esb + (["M18"] if pd.notna(po["beta"]) else [])
beta_v = {**{m: float(ar.loc[m, "beta_LR"]) for m in esb}, **({"M18": float(po["beta"])} if pd.notna(po["beta"]) else {})}
if esb:
    f3_b.append(f"The ARDL bounds test supported a level relationship for {liste(esb)} (bootstrap {it_p} = {liste([fs.sayi(float(ar.loc[m, 'F_boot_p']), 3) for m in esb])}); {it_b} is the long-run coefficient (Table 4).")
else:
    f3_b.append(f"The ARDL bounds test ({liste(model_araligi(ardl_kestirilen))}) did not support a level relationship.")
f3_b.append(nk_cumle)
ters_isaret = [m for m in beta_m if (beta_v[m] < 0) != (E["beklenen"][m] == "−")]
if ters_isaret:
    f3_b.append(f"Circled signs are expected signs; {it_b} has the opposite sign for {liste(ters_isaret)}.")
f3 = ("**Figure 3.** Asymptotic and bootstrap evidence by model. " + " ".join(f3_a) + " " + " ".join(f3_b) + " "
      + kisaltmalar("ARDL", "H", "M", "NC", on="Series codes as in Figure 1; "))

f4 = (
    "**Figure 4.** Cohort bridge from the THS, women aged 15–49 years. "
    f"(**a**) Calibrated obesity by mean age for {len(kohortlar)} synthetic birth cohorts ({kohort_ad(kohortlar[0])} to {kohort_ad(kohortlar[-1])}) across the waves of {dalga_yil}; each panel highlights one cohort (95% CI, calibration bootstrap), and a caret marks an interval extending below the axis. "
    f"(**b**) Calibrated obesity and modeled incident HDP events per 1000 live births (GBD estimates over UN WPP births, not a risk per pregnancy) in {say(yas_n)} five-year age groups and {say(panel_dalga_n)} waves ({panel_dalga}); each line runs from the first wave (open ring) to the last (arrowhead), and crosses give the 95% CI (calibration bootstrap) and GBD 95% UI. "
    f"(**c**) The {int(po['n'])} cells after removal of age-group and wave fixed effects; circle area is proportional to inverse-variance weight. "
    f"The line is the weighted panel slope of M18 ({it_b} = {fs.sayi(float(po['beta']), 3)}), and the wedge is its 95% CI from inversion of the wild cluster bootstrap test with Webb weights ({int(po['G'])} birth-cohort clusters, {fs.sayi(int(po['B']), 0)} replications; {it_p} = {fs.sayi(float(po['p_wild']), 3)}). "
    "The labeled point has the largest residual (see Figure S2). Obesity axes are logit-scaled and the HDP axis logarithmic. "
    + kisaltmalar("CI", "GBD", "HDP", "M", "THS", "UI", "UN WPP")
)

s1_ = (
    f"**Figure S1.** Model series for the intermediate link and GBD summary exposure values, {sev_yil}. "
    "(**a**) Obesity in women aged 20 years or older (OBF; solid line, band 95% credible interval) and aged 20–49 years (OBF2049; dashed line, point estimates), NCD-RisC, age-standardized. "
    f"(**b**) Anemia in women aged 15–49 years (WHO modeled estimate, from {ane_ilk}; no uncertainty interval is available for this series). "
    "(**c**) SEV for high BMI and (**d**) SEV for iron deficiency in women aged 15–49 years (GBD, scale 0–100; dashed line with 95% UI, the band in the tone of OBF and ANE); the SEV series are shown for comparison and do not enter the models. "
    "Numbers give the first and last values of each series. Each panel has its own vertical axis, and the horizontal axis line covers only the years with data. "
    "Sources: NCD-RisC (**a**); WHO (**b**); GBD 2023 (**c**, **d**). "
    + kisaltmalar("ANE", "BMI", "GBD", "NCD-RisC", "OBF", "OBF2049", "SEV", "UI", "WHO")
)

s2_ = (
    f"**Figure S2.** Modeled incident events of maternal hypertensive disorders per 1000 live births by five-year maternal age group, {yas_yil} (GBD 2023; UN WPP 2024 births by age of mother). "
    "Values are ratios of GBD-modeled incident events to UN WPP live births, not risks per pregnancy. "
    f"Each of the {say(len(yas_gruplari))} panels highlights one age group with its GBD 95% UI; the light lines are the other age groups, each in its own tone. The vertical axis is logarithmic and common to all panels; colors as in Figure 4 (**b**) and (**c**). "
    + genc_cumle + " " + yasli_cumle + " "
    + kisaltmalar("GBD", "HDP", "UI", "UN WPP")
)

s3_ = (
    f"**Figure S3.** Toda–Yamamoto test of M3 by end year of the estimation window (start 1990, end {by_yil}). "
    f"The vertical axis gives MWALD divided by the bootstrap 95% critical value of the same window ({fs.sayi(by_B, 0)} replications), so values above 1 correspond to bootstrap {it_p} below about 0.05. "
    f"(**a**) Specification selected anew within each window (unit roots, break terms, lag order {it_p}, and *d*~max~); labels give {it_p} and the break terms of M3 in the hypothesized direction. "
    "(**b**) One specification fixed in all windows: constant and trend, " + it_p + " = 3, *d*~max~ = 2, no break terms. "
    "Circles, M3 in the hypothesized direction; squares, M3 in the reverse direction; triangles, the negative control NK5. "
    + ("Filled markers, diagnostics passed; open markers, not passed" if by_dolu and by_bos else "Open markers: the diagnostics were not passed in any window" if by_bos else "All windows passed the diagnostics")
    + (f"; crosses, not estimable ({liste(sorted({str(int(v)) for v in by_kest['bitis']}))}, panel {liste(sorted(set(by_kest['belirleme'])))})." if len(by_kest) else ".")
    + (f" In (**a**), the {int(by['bitis'].max())} window is the main M3 specification; with separate bootstrap draws its ratio is {fs.sayi(float(by_son['oran'].iloc[0]), 3)} (bootstrap {it_p} = {fs.sayi(float(by_son['bootstrap_p'].iloc[0]), 3)}), against {fs.sayi(float(m3_ana['MWALD']) / float(m3_ana['kritik_95']), 3)} ({it_p} = {fs.sayi(float(m3_ana['bootstrap_p']), 3)}; {fs.sayi(int(m3_ana['B']), 0)} replications) in the main analysis, a difference within Monte Carlo error." if by_ayni else "")
    + " The windows are nested and share the current GBD and NCD-RisC estimates; the scan is descriptive, no multiple-testing correction is applied, and no window is used for inference. "
    + kisaltmalar("M", "MWALD")
)

bas = (
    "# Figure captions\n\n"
    "Captions for Figure 1–4 (`Figures/`) and Figure S1–S3 (`Figures/Supplementary/`), in American English. "
    "Years, counts, and estimates in the captions were read from `Results/` and `R_Data ve Python Data/figur_verileri/` of the same run as the figures.\n\n"
)
metin = bas + "\n\n".join([f1, f2, f3, f4, s1_, s2_, s3_]) + "\n"
CIKTI.mkdir(parents=True, exist_ok=True)
(CIKTI / "figur_altyazilari.md").write_bytes(metin.encode("utf-8"))
for ad_, m_ in (("Figure 1", f1), ("Figure 2", f2), ("Figure 3", f3), ("Figure 4", f4), ("Figure S1", s1_), ("Figure S2", s2_), ("Figure S3", s3_)):
    print(ad_, len(m_.replace("**", "").replace("*", "").split()), "sözcük")
