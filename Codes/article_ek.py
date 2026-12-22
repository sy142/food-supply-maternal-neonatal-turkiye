import csv
from pathlib import Path

KOK = Path(__file__).resolve().parent.parent
EK = KOK / "Results" / "Supplementary"
CIKTI = KOK / "Results" / "article" / "Supplementary"
BANT = ["15–19", "20–29", "30–39", "40–49"]
YIL = ["2019", "2022", "2025"]


def oku(yol):
    with open(yol, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def yaz(ad, baslik, satirlar, notlar):
    CIKTI.mkdir(parents=True, exist_ok=True)
    with open(CIKTI / f"{ad}.csv", "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(baslik)
        w.writerows(satirlar)
        csv.writer(f, lineterminator="\n", quoting=csv.QUOTE_ALL).writerows([n] for n in notlar)


def kalibrasyon():
    capa = {(r["capa_yil"], r["bant"]): r for r in oku(EK / "kalibrasyon_capalari.csv")}
    teta = {r["bant"]: float(r["theta"]) for r in oku(EK / "kalibrasyon_katsayilari.csv")}
    satirlar = []
    for b in BANT:
        s = [b]
        for y in ("2013", "2018"):
            r = capa[(y, b)]
            s += [f"{100 * float(r['p_olc']):.1f} ({int(r['n_olc'])})", f"{100 * float(r['p_oz']):.1f}", f"{float(r['fark']):.3f}"]
        satirlar.append(s + [f"{teta[b]:.3f}"])
    alt = ["Measured, % (n)", "Self-reported, %", "Difference (logit)"]
    baslik = ["Age band (years)"] + [f"TDHS {y} {a}" for y in ("2013", "2018") for a in alt] + ["Calibration offset"]
    yaz("TableS3", baslik, satirlar, [
        "Obesity, BMI ≥ 30 kg/m². Measured, women in the TDHS with measured height and weight; self-reported, Türkiye Health Survey 2012 and 2014 combined for TDHS 2013 and Türkiye Health Survey 2019 for TDHS 2018. Difference, logit of measured minus logit of self-reported obesity; calibration offset, mean of the two differences."])


def yazilim():
    with open(EK / "TableS14_yazilim.csv", encoding="utf-8-sig", newline="") as f:
        satirlar = [[h.replace(" (Table S13)", "") for h in r] for r in csv.reader(f)]
    yaz("TableS5", satirlar[0], [r for r in satirlar[1:] if len(r) == 2], [r[0] for r in satirlar[1:] if len(r) == 1])


def fiyat():
    veri = {}
    for r in oku(KOK / "Girdi" / "hicp_eurostat.csv"):
        veri.setdefault(r["item"], {}).setdefault(r["month"][:4], []).append(float(r["index_2015_100"]))
    ort = {k: {y: sum(v[y]) / len(v[y]) for y in YIL} for k, v in veri.items()}
    donem = [("2019", "2022"), ("2022", "2025"), ("2019", "2025")]
    oran = {k: [m[b] / m[a] for a, b in donem] for k, m in ort.items()}
    satirlar = [[k] + [f"{ort[k][y]:.1f}" for y in YIL] + [f"{o:.2f}" for o in oran[k]] + [f"{o / t:.2f}" for o, t in zip(oran[k], oran["All items"])] for k in ort]
    d = [f"{a}–{b}" for a, b in donem]
    baslik = ["Group"] + [f"Mean index, September–December (2015 = 100) {y}" for y in YIL] + [f"Ratio of indices {x}" for x in d] + [f"Ratio relative to all items {x}" for x in d]
    yaz("TableS8", baslik, satirlar, [
        "Harmonized index of consumer prices for Türkiye (Eurostat); vegetables include potatoes and other tubers. Means of the four monthly indices of September–December, the months of fieldwork of the Türkiye Health Survey. Ratio relative to all items, below 1 where the food became cheaper in relation to other goods and services."])


if __name__ == "__main__":
    kalibrasyon()
    yazilim()
    fiyat()
