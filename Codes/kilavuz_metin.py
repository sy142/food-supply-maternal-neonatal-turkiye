import glob
import os
import sys

import pymupdf

TSA = r"C:\Users\Salim\Desktop\makaleler\TUIK TSA 2008-2025"
HEDEF = os.path.join("R_Data ve Python Data", "kilavuz")
DOSYALAR = {
    "2008_tr": r"Sağlık_2008\turkce\2008_degisskenacciiklamasii.pdf",
    "2008_en": r"Sağlık_2008\english\2008_variable_explanations.pdf",
    "2010_tr": r"Sağlık_2010\turkce\2010degisskenacciiklamasii.pdf",
    "2010_en": r"Sağlık_2010\english\2010_variable_explanations.pdf",
    "2012_tr": r"Sağlık_2012\turkce\2012_degiskenaciiklamasii.pdf",
    "2012_en": r"Sağlık_2012\english\2012_variable_explanations.pdf",
    "2014_tr": r"Sağlık_2014\turkce\2014_deggisskenaciiklamasii.pdf",
    "2014_en": r"Sağlık_2014\english\2014_variable_explanations.pdf",
    "2016_tr": r"Sağlık_2016\turkce\2016_deggisskenacciiklamasii.pdf",
    "2016_en": r"Sağlık_2016\english\2016_variable_explanations.pdf",
    "2019_tr": r"Sağlık_2019\turkce\4a-tsa_2019_deggisskenlistesi.pdf",
    "2019_en": r"Sağlık_2019\english\his_2019_variable-list.pdf",
    "2022_tr": r"Sağlık_2022\turkiye-saglik-arastirmasi.pdf",
    "2022_en": r"Sağlık_2022\turkiye-saglik-arastirmasi_en.pdf",
    "2025_tr": r"Sağlık_2025\turkiye-saglik-arastirmasi_Türkçe.pdf",
    "2025_en": r"Sağlık_2025\turkiye-saglik-arastirmasi_en.pdf",
}

DOSYALAR["2025_tr"] = [os.path.relpath(f, TSA) for f in glob.glob(os.path.join(TSA, "Sa*2025", "turkiye-saglik-arastirmasi_T*.pdf"))][0]
os.makedirs(HEDEF, exist_ok=True)
for anahtar, yol in DOSYALAR.items():
    o = os.path.join(HEDEF, f"kilavuz_{anahtar}.txt")
    if os.path.exists(o) and "--yeniden" not in sys.argv:
        continue
    d = pymupdf.open(os.path.join(TSA, yol))
    with open(o, "w", encoding="utf-8") as fh:
        for i, p in enumerate(d):
            fh.write(f"\n=== SAYFA {i + 1} ===\n")
            fh.write(p.get_text())
    print(o, len(d))
