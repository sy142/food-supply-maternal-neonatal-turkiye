import hashlib
import json
import sys
from pathlib import Path

arsiv = Path(sys.argv[1])
kok = Path(sys.argv[2])
KORUNAN = ["Results/sayilar.json", "Results/toda_yamamoto.csv", "Results/ardl.csv", "Results/hipotez_siniflamasi.csv",
           "Results/model_belirlemeleri.csv", "Results/Supplementary/duyarlilik_ty.csv", "Results/Supplementary/varsayim_sinamalari.csv"]


def md5(p):
    return hashlib.md5(p.read_bytes()).hexdigest()


def satirlar(p):
    return p.read_text(encoding="utf-8-sig", errors="replace").splitlines()


adaylar = set()
for k in (arsiv, kok):
    for desen in ("Results/*.csv", "Results/Supplementary/*.csv", "Results/sayilar.json", "Figures/figur_altyazilari.md",
                  "Results/article/*.csv", "Results/article/Supplementary/*.csv", "Figures/article/figur_altyazilari_article.md"):
        adaylar.update(str(p.relative_to(k)).replace("\\", "/") for p in k.glob(desen))

hata = 0
aynı_say = 0
cikti = []
for g in sorted(adaylar):
    e, y = arsiv / g, kok / g
    if not e.exists():
        cikti.append(f"YENİ     {g}")
        continue
    if not y.exists():
        cikti.append(f"SİLİNDİ  {g}")
        if g in KORUNAN:
            hata += 1
        continue
    if md5(e) == md5(y):
        aynı_say += 1
        continue
    if g == "Results/sayilar.json":
        je, jy = json.loads(e.read_text(encoding="utf-8")), json.loads(y.read_text(encoding="utf-8"))
        ke, ky = je.pop("article", None), jy.pop("article", None)
        if je != jy:
            hata += 1
            cikti.append(f"HATA     {g}: article dışındaki anahtarlarda fark")
        if ke != ky:
            cikti.append(f"DEĞİŞTİ  {g}: article anahtarı (betimsel ek analiz, korunan sonuç değil)")
        if je == jy and ke == ky:
            aynı_say += 1
        continue
    es, ys = satirlar(e), satirlar(y)
    fark = sum(1 for a, b in zip(es, ys) if a != b) + abs(len(es) - len(ys))
    ilk = next((i for i, (a, b) in enumerate(zip(es, ys)) if a != b), min(len(es), len(ys)))
    etiket = "HATA     " if g in KORUNAN else "DEĞİŞTİ  "
    if g in KORUNAN:
        hata += 1
    cikti.append(f"{etiket}{g}: {fark} satır farklı (ilk fark satır {ilk + 1})")
    if ilk < len(es):
        cikti.append(f"         önce: {es[ilk][:300]}")
    if ilk < len(ys):
        cikti.append(f"         sonra: {ys[ilk][:300]}")

print(f"Yenileme karşılaştırması: {arsiv} → {kok}")
print(f"Karşılaştırılan dosya: {len(adaylar)}; aynı: {aynı_say}; korunan sonuç dosyalarında fark: {hata}")
for s in cikti:
    print(s)
sys.exit(1 if hata else 0)
