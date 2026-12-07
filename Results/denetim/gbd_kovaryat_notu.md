# GBD döngüsellik notu: maternal ve neonatal modellerde kovaryatlar

Hazırlanma ve erişim tarihi: 06.12.2026. Bütün URL'lere bu tarihte erişildi. 7. bölüm 07.12.2026'da eklendi (D1 Bölüm 3; K1–K5'ten K2'ye ve G1'e o gün yeniden erişildi).
Ana kaynak GBD 2023'tür, çünkü klasördeki `gbd_seri_ozeti.csv` serilerin 1990–2023 yıllarını kapsadığını gösteriyor. GBD 2021 yalnız karşılaştırma için eklendi.

## 0. Kaynaklar ve sayfa gösterimi

| Kod | Makale | Ek | URL |
|---|---|---|---|
| K1 | GBD 2023 Causes of Death Collaborators. *Lancet* 2025;406(10513):1811–72. doi:10.1016/S0140-6736(25)01917-8 | Supplementary appendix 1, yöntem eki (742 PDF sayfası) | https://ars.els-cdn.com/content/image/1-s2.0-S0140673625019178-mmc1.pdf |
| K2 | GBD 2023 Disease and Injury and Risk Factor Collaborators. *Lancet* 2025;406(10513):1873–922. doi:10.1016/S0140-6736(25)01637-X | Supplementary appendix 1, ölümcül olmayan sonuçların yöntem eki (1286 PDF sayfası) | https://ars.els-cdn.com/content/image/1-s2.0-S014067362501637X-mmc1.pdf |
| K3 | Aynı makale (K2) | Supplementary appendix 2, risk faktörü yöntem eki (488 PDF sayfası) | https://ars.els-cdn.com/content/image/1-s2.0-S014067362501637X-mmc2.pdf |
| K4 | GBD 2021 Causes of Death Collaborators. *Lancet* 2024;403(10440):2100–32. doi:10.1016/S0140-6736(24)00367-2 | Supplementary appendix, yöntem eki (754 PDF sayfası; 19.04.2024'te düzeltilmiş sürüm) | https://ars.els-cdn.com/content/image/1-s2.0-S0140673624003672-mmc1.pdf |
| K5 | GBD 2021 Diseases and Injuries Collaborators. *Lancet* 2024;403(10440):2133–61. doi:10.1016/S0140-6736(24)00757-8 | Appendix 1, yöntem eki (1477 PDF sayfası) | https://ars.els-cdn.com/content/image/1-s2.0-S0140673624007578-mmc1.pdf |

- Bu dosyalar makalelerin Elsevier'deki "Supplementary materials" PDF'leridir. Her birinin ilk sayfasında "Supplement to: GBD 20xx ... Collaborators" yazıyor.
- **PDF s.**, PDF görüntüleyicideki sayfa sırasıdır. **Basılı s.**, sayfanın altındaki numaradır. K1, K2 ve K3'te basılı numara PDF sayfasından 1 eksiktir. K1'in 9. bölümündeki nedene özgü sayfalarda basılı numara yoktur. K4'te de basılı numara 1 eksiktir. K5'te iki numara aynıdır.
- Tablolardaki kovaryat adları ekteki İngilizce adlarıyla verildi.
- Kısaltmalar:
  - L1, L2 ve L3: CODEm kovaryat düzeyleri.
  - **+** ve **−**: ekte önceden belirtilen etki yönü.
  - SEV: summary exposure value.
  - HDoP: maternal hipertansif bozukluklar (hypertensive disorders of pregnancy).
  - MMR: maternal ölüm oranı (maternal mortality ratio).

---

## 1. Kısa yanıt: aranan kovaryatlar hangi modelde var? (GBD 2023)

Bu bölüm yalnız modele doğrudan giren kovaryatları gösterir. Dolaylı yollar 6. bölümdedir.

| Aranan kovaryat | (a) Genel maternal ölüm, CODEm | (a) Maternal kanama ölümü, ST-GPR | (a) HDoP ölümü, ST-GPR | (b) Neonatal bozukluklar ve preterm doğum ölümü, CODEm | (c) Maternal kanama insidansı, DisMod-MR 2.1 | (c) HDoP insidansı, DisMod-MR 2.1 |
|---|---|---|---|---|---|---|
| FAO gıda arzı (kcal, protein, yağ, meyve, sebze, diyet) | Hayır | Hayır | Hayır | Hayır | Hayır | Hayır |
| Ortalama BKİ ya da obezite | **Evet**: "Age- and sex-specific SEV for high body-mass index (BMI)", L2, + | Hayır | Hayır (GBD 2021'de **Evet**) | Hayır | Hayır | **Evet**: "Age-standardised SEV for high body-mass index", β = 2,0 |
| Anemi ya da hemoglobin | Hayır | Hayır | Hayır | Hayır | Hayır | Hayır |
| Kadın eğitimi | **Evet**: "Maternal education (years per capita)", L1, − | **Evet**: "Maternal education", − | Hayır | **Evet**: en az 6 ve en az 12 yıl anne eğitimi, L3, − (son modelde kullanıldı) | Hayır | Hayır |
| LDI (kişi başı gelir) | **Evet**: "LDI (log-transformed)", L3, − (global modelde seçildi, data-rich modelde seçilmedi) | Hayır | Hayır | Havuzda var (L3) ama 8 modelin hiçbirinde kullanılmadı ("--") | Hayır | Hayır |
| SDI | **Evet**: L3, − (global modelde seçildi, data-rich modelde seçilmedi) | Hayır | Hayır | **Evet**: L3, − (kullanıldı) | **Evet**: β = −0,4 | Hayır |
| TFR ya da yaşa özgü doğurganlık (ASFR) | **Evet**: ASFR ve log TFR, L1, + | Hayır | Hayır | TFR havuzda var (L3, +) ama kullanılmadı | Kovaryat değil. Oran ASFR ile çarpılarak hıza çevriliyor (mekanik) | Aynı |
| Sağlık personeli yardımıyla doğum (SBA) | **Evet**: L1, − | **Evet**: − | Hayır | **Evet**: L3 | **Evet**: β = −0,7 | Hayır |
| Doğum öncesi bakım (ANC1, ANC4) | **Evet**: ikisi de L2, − | Hayır | **Evet**: ANC1 ve ANC4, − | **Evet**: L3 | Hayır | **Evet**: ANC4, β ≈ 0 |
| Sağlık kuruluşunda doğum (IFD) | **Evet**: L1, − | **Evet**: − | Hayır | **Evet**: L3 | Kovaryat değil. Hastane verisinin canlı doğum başına çevrilmesinde kullanılıyor | Aynı |
| HAQ endeksi | **Evet**: L2, − | **Evet**: − | **Evet**: − | **Evet**: L3 | Hayır | Hayır |
| UHC endeksi | Hayır | Hayır | Hayır | Hayır | Hayır | Hayır |

Bu tablonun kaynakları 2. bölümden 4. bölüme kadar, model model verilmiştir.

**Önemli düzeltme:** Maternal alt nedenlerin ölüm modelleri CODEm değildir. Hem GBD 2023'te hem GBD 2021'de yalnız genel maternal ölüm CODEm ile kestirildi. Kanama ve HDoP dahil alt nedenler MMR üzerinden ST-GPR ile kestirildi. Sonra bu alt neden payları CODEm'in verdiği toplam maternal ölüme ölçeklendi (K1, PDF s. 584–587).

---

## 2. (a) Maternal ölüm modelleri

### 2.1 GBD 2023: genel maternal ölüm (CODEm)

Kaynak: K1, 9. bölüm, "Maternal disorders", "Modelling strategy – Overall maternal mortality", "Table 1: Covariates tested for inclusion in CODEm models of overall maternal mortality", PDF s. 584–585 (basılı numara yok).

- Kestirim 10–54 yaşla sınırlı. İki model var: data-rich model ve bütün ülkeler için global model.
- **L1:** "Age-specific fertility rate" (+), "Total fertility rate (log-transformed)" (+), "Maternal education (years per capita)" (−), "In-facility delivery (proportion)" (−), "Skilled birth attendance (proportion)" (−), "Neonatal mortality ratio (log-transformed)" (+), "Age-specific HIV mortality in females 10–54 (log-transformed)" (+), "COVID-19 age-standardised death rate" (yalnız data-rich modelde).
- **L2:** "Antenatal care 1-visit coverage" (−), "Antenatal care 4-visits coverage" (−), "Age-standardised wasting (weight-for-height) SEV" (+), "Age-standardised stunting (height-for-age) SEV" (+), "Healthcare Access and Quality Index" (−), "Age- and sex-specific SEV for high body-mass index (BMI)" (+), "Age- and sex-specific SEV for high blood pressure (SBP)" (+), "Underweight women of reproductive age" (+).
- **L3:** "Socio-demographic Index" (−), "Mortality shock (cumulative rate in last 10 years)" (+), "LDI (log-transformed)" (−).
- **Son modele girenler (PDF s. 585):**
  - Global modelde 16 kovaryat seçildi. Seçilmeyen ikisi SEV for high SBP ve mortality shock.
  - Data-rich modelde 14 kovaryat seçildi. Seçilmeyenler SEV for high SBP, mortality shock, underweight women, SDI ve log LDI.
  - Buna göre SEV for high BMI iki modelde de seçildi.
- Appendix Table S10'da (CODEm modellerinde kullanılan kovaryatlar ve çekiliş sayıları, PDF s. 125–218) maternal neden satırı bulunamadı. Metin taraması yapıldı. Bu yüzden maternal CODEm için kovaryat başına çekiliş sayısı **doğrulanamadı**.

### 2.2 GBD 2023: alt neden ölümleri, kanama ve HDoP (ST-GPR)

Kaynak: K1, "Subcause-specific maternal mortality", "Table 2: Covariates used in generation of ensemble stage 1 predictions of subcause-specific maternal mortality ST-GPR models", PDF s. 585–586. Tablo, satır gruplaması doğru okunsun diye sayfa görüntüsünden de kontrol edildi.

| Alt neden | Ülke düzeyi kovaryatlar (yön) |
|---|---|
| Maternal haemorrhage | In-facility delivery (−); Skilled birth attendance (−); Age- and sex-specific SEV for unsafe sanitation (+); Neonatal mortality ratio, log (+); Maternal education (−); HAQ Index (−) |
| Maternal hypertensive disorders | Age- and sex-specific SEV for high fasting plasma glucose (+); Age- and sex-specific SEV for high blood pressure (+); Neonatal mortality ratio, log (+); ANC1 (−); ANC4 (−); HAQ Index (−) |

- Ölçekleme (PDF s. 587): ST-GPR alt neden sonuçları birbirine göre ölçeklenip pay hâline getiriliyor. Bu paylar, CODEm'in verdiği toplam maternal ölümle çarpılıyor. Sonra CoDCorrect uygulanıyor.
- Bu adım yüzünden 2.1'deki kovaryatlar da alt neden ölümlerine dolaylı olarak giriyor. Buna SEV for high BMI de dahildir.
- Ekte bir sınırlılık yazıyor: pandemi yılları yalnız data-rich CODEm modelinde COVID kovaryatıyla yakalanıyor (PDF s. 587).

### 2.3 GBD 2021 ile farklar

Kaynak: K4, "Maternal disorders", Table 1 ve Table 2, PDF s. 590–592 (basılı s. 589–591). Tablolar sayfa görüntüsünden kontrol edildi.

- **Genel maternal CODEm:** Kovaryat listesi GBD 2023 ile aynı. İki fark var: GBD 2021'de COVID kovaryatı yok, L3'te ise "Hospital beds (per 1,000 population)" (−) var. SEV for high BMI L2'de ve yönü +.
- **Kanama ST-GPR:** Kovaryatlar GBD 2023 ile aynı: IFD, SBA, SEV unsafe sanitation, log NMR, maternal education, HAQ.
- **HDoP ST-GPR:** SEV for high FPG (+), **"Age- and sex-specific SEV for high body-mass index (BMI)" (+)**, SEV for high SBP (+), log NMR (+), hospital beds (−), ANC1 (−), ANC4 (−), HAQ (−).
  - GBD 2023'te bu listeden **SEV for high BMI ve hastane yatağı çıkarılmış**.
- GBD 2021'de SEV for high BMI "Other maternal deaths" ve "Indirect maternal deaths" ST-GPR modellerinde de vardı (PDF s. 592).

---

## 3. (b) Neonatal bozukluklar ve neonatal preterm doğum ölüm modelleri (CODEm)

### 3.1 GBD 2023: aday kovaryat havuzu

Kaynak: K1, 9. bölüm, "Neonatal disorders", "Table 1. Covariates used in neonatal disorders mortality modelling", PDF s. 606 (basılı numara yok). Ekte bu havuzun bütün neonatal nedenlerde kullanıldığı yazıyor.

- **L1:** "Maternal care and immunisation" (−), "All risk factors SEV scalar for neonatal disorders" (+).
- **L2:** Yaşa standardize SEV for household air pollution, short gestation, low birthweight, smoking ve ambient particulate matter. Hepsinin yönü +.
- **L3:** ANC1 (−), ANC4 (−), IFD (−), "Lag-distributed income per capita" (−), SBA (−), "Total fertility rate" (+), SDI (−), HAQ (−), "Proportion of the population with at least 6 years of education, maternal" (−), "... at least 12 years of education, maternal" (−).
- "Livebirths 35+ (proportion)" tabloda ANC1 ile aynı hücreye yazılmış. Appendix Table S10'da bu kovaryat yok. Kullanılıp kullanılmadığı **doğrulanamadı**.

### 3.2 GBD 2023: son ensemble'da kullanılan kovaryatlar

Kaynak: K1, "Appendix Table S10: CODEm covariates used, level of covariate, and expected direction of covariate by cause, sex, and age", PDF s. 133–134.

- "--" işareti, kovaryatın anlamsız ya da beklenen yönün tersi çıktığı için kullanılmadığını gösterir. Sayı ise son ensemble'da o kovaryatı içeren çekiliş sayısıdır (K1, Section 4.1.8, PDF s. 41).
- Bütün modellerin yaş aralığı 0–6 gün ile 2–4 yaş arasıdır.

| Kovaryat | Neonatal bozukluklar K-DR | K-Global | E-DR | E-Global | Preterm doğum K-DR | K-Global | E-DR | E-Global |
|---|---|---|---|---|---|---|---|---|
| Maternal care and immunization (L1) | 803 | 472 | 472 | 531 | 1000 | 471 | 781 | 902 |
| Log-transformed SEV scalar: Neonatal (L1) | 736 | 642 | 722 | 745 | 684 | 931 | 965 | 837 |
| SEV household air pollution (L2) | 529 | 511 | 332 | 332 | 503 | 493 | 83 | 756 |
| SEV smoking (L2) | 730 | 511 | 0 | 446 | 161 | 493 | 35 | 756 |
| SEV ambient PM (L2) | 899 | -- | 332 | -- | 503 | 367 | 572 | 735 |
| SEV low birth weight (L2) | -- | -- | -- | -- | -- | -- | -- | -- |
| SEV short gestation (L2) | -- | -- | -- | -- | -- | -- | -- | -- |
| ANC1 (L3) | 130 | 432 | 123 | 95 | 2 | 210 | 187 | 27 |
| ANC4 (L3) | 95 | 199 | 164 | 170 | 101 | 261 | 123 | 13 |
| In-facility delivery (L3) | 726 | 344 | 639 | 328 | 589 | 17 | 503 | 0 |
| Skilled birth attendance (L3) | 321 | 164 | 96 | 198 | 94 | 5 | 492 | 9 |
| SDI (L3) | 364 | 127 | 457 | 341 | 325 | 435 | 442 | 153 |
| HAQ (L3) | 140 | 731 | 599 | 619 | 726 | 956 | 682 | 796 |
| ≥6 yıl anne eğitimi (L3) | 237 | 313 | 40 | 39 | 153 | 272 | 360 | 179 |
| ≥12 yıl anne eğitimi (L3) | 920 | 647 | 492 | 525 | 604 | 662 | 585 | 498 |
| LDI (I$ per capita) (L3) | -- | -- | -- | -- | -- | -- | -- | -- |
| Total Fertility Rate (L3) | -- | -- | -- | -- | -- | -- | -- | -- |

K: kız, E: erkek, DR: data-rich modeli.

- **Hiçbir neonatal modelde FAO gıda arzı, BKİ, obezite, anemi ya da hemoglobin kovaryatı yok.**
- LDI, TFR, SEV for low birth weight ve SEV for short gestation listelenmiş ama 8 modelin hiçbirinde kullanılmamış.
- "Maternal care and immunisation" bileşik kovaryatının tanımı bu eklerde bulunamadı, **doğrulanamadı**. GHDx'e bakılmadı.
- "SEV scalar: Neonatal" hangi risk faktörlerinden oluşuyor? Bu da **doğrulanamadı**.

### 3.3 GBD 2021 ile farklar

Kaynak: K4, "Neonatal disorders", Table 1, PDF s. 614 (basılı s. 613). Tablo sayfa görüntüsünden kontrol edildi.

- **L1:** Maternal care and immunisation (−); SEV for ambient PM, household air pollution, short gestation, low birthweight ve smoking (hepsi +).
- **L2:** ≥12 ve ≥6 yıl anne eğitimi (−), "Livebirths 35+ (proportion)" (+), SDI (−), HAQ (−).
- **L3:** ANC1, ANC4, IFD, LDI, SBA (hepsi −) ve TFR (+).
- GBD 2021 tablosunda SEV scalar satırı yok. Buna karşılık K1'deki Appendix Table S11 (GBD 2021 ile GBD 2023'ü karşılaştıran tablo, PDF s. 226–227) "Log-transformed SEV scalar: Neonatal" için 2021 sütunlarında işaret gösteriyor. Tablonun sütunları metinden güvenilir biçimde ayrıştırılamadı, **doğrulanamadı**.
- **FAO, BKİ ve anemi GBD 2021'de de yok.**

---

## 4. (c) İnsidans modelleri: maternal kanama ve HDoP (DisMod-MR 2.1)

### 4.1 GBD 2023

Kaynak: K2, "Maternal disorders", "Modelling incidence ratios" ve "Table 2: Covariate coefficients from DisMod models for incidence ratio of maternal disorders", PDF s. 873–874 (basılı s. 872–873). Tablo sayfa görüntüsünden kontrol edildi.

| Model | Kovaryat | Beta (95% UI) | exp(β) |
|---|---|---|---|
| Maternal haemorrhage | Skilled birth attendance proportion | −0,7 (−0,9 ile −0,4) | 0,5 (0,4–0,7) |
| | Socio-demographic Index | −0,4 (−0,5 ile −0,3) | 0,7 (0,6–0,7) |
| | MMR due to maternal haemorrhage | 1,0 (0,1 ile 2,0) | 2,7 (1,1–7,0) |
| Maternal hypertensive disorders | Antenatal care (4 visits) coverage proportion | −9,4e-5 (−2,7e-4 ile −3,7e-6) | 1,0 (1,0–1,0) |
| | Age-standardised SEV for high blood pressure | 2,0 (2,0 ile 2,0) | 7,4 (7,4–7,4) |
| | **Age-standardised SEV for high body-mass index** | **2,0 (2,0 ile 2,0)** | **7,4 (7,4–7,4)** |
| Severe pre-eclampsia | ANC4 | −1,0e-2 (−2,8e-2 ile −3,5e-4) | 1,0 |
| | MMR due to maternal hypertensive disorders | 1,0 (0,0 ile 2,0) | 2,7 (1,0–7,2) |
| | **Age-standardised SEV for high body-mass index** | 2,0 (1,9 ile 2,0) | 7,2 (6,8–7,4) |
| Eclampsia | ANC4 | −2,0 (−2,0 ile −2,0) | 0,1 (0,1–0,1) |
| | MMR due to maternal hypertensive disorders | 1,0 (0,1 ile 2,0) | 2,8 (1,1–7,1) |
| | Age-standardised SEV for high body-mass index | 1,3e-3 (8,0e-5 ile 3,3e-3) | 1,0 (1,0–1,0) |

**Modelin işleyişi (PDF s. 873):**
- Ekte, ülke kovaryatlarının "help drive the magnitude of estimates in areas of sparse or absent data" diye seçildiği yazıyor.
- Birçok modelde o maternal bozukluğun log MMR'si öngörücü kovaryat olarak kullanılmış.
- Bütün modellerin zaman penceresi 5 yıl. Kanama ve HDoP modelleri MinCV = 0,4 ile çalıştırılmış.
- Ekte yaş ya da eğim önseli kullanılmadığı yazıyor.

**Yaşa özgülük:**
- Modeller 10–54 yaş için yaşa özgü kestirim üretiyor. Ama kovaryatlar ülke-yıl düzeyinde ve yaşa standardizedir; yaşa özgü kovaryat yok.
- Yaşa özgü insidans **oranları** (canlı doğum başına) ASFR ile çarpılarak insidans **hızına** çevriliyor (PDF s. 873–874).
- Hastane ve sigorta verileri model girdisi yapılırken önce kişi başı insidansa çevriliyor. Sonra ASFR'ye ve "proportion of deliveries occurring in facilities" oranına bölünerek canlı doğum başına değere dönüştürülüyor (PDF s. 867, basılı s. 866).

**Akış şeması ile tablo arasındaki tutarsızlık (PDF s. 862, basılı s. 861):**
- Şemada HDoP kovaryatları "ANC4, SEV for high BP, SEV for high BMI, MMR for hypertens. disorders" olarak yazılı.
- Katsayı tablosunun HDoP satırında ise MMR yok.
- Hangisinin son model olduğu **doğrulanamadı**.

**Beta değerleri:** SEV for high BMI ve SEV for high BP katsayıları 2,0 (2,0–2,0) olarak raporlanmış, yani belirsizlik aralığının genişliği sıfır. Bu, katsayının bir önsel sınıra dayandığını düşündürebilir. Ancak ekte sınır değeri verilmiyor, **doğrulanamadı**.

**GBD sonuç aracındaki HDoP insidansı:** Bu değerin yalnız genel HDoP modelinden mi geldiği, yoksa eklampsi modelinin eklenmesiyle mi oluştuğu ekte açık değil, **doğrulanamadı**. Ekte genel HDoP, şiddetli pre-eklampsi ve eklampsi için ayrı DisMod modelleri olduğu yazıyor. Şiddetli pre-eklampsi genel HDoP'tan çıkarılıyor (PDF s. 875).

### 4.2 GBD 2021

Kaynak: K5, "Maternal disorders", katsayı tablosu, PDF s. 734 (basılı s. 734). Tablo sayfa görüntüsünden kontrol edildi.

- **Maternal haemorrhage:**
  - SBA: β −0,0024, exp(β) 1,00
  - SDI: β −0,1, exp(β) 0,90
  - MMR due to maternal haemorrhage: β 1,00, exp(β) 2,72
- **Maternal hypertensive disorders:**
  - ANC4: β ≈ 0
  - MMR due to maternal hypertensive disorders: β 1,02, exp(β) 2,77
  - SEV for high blood pressure: β ≈ 0
  - **Age-standardised SEV for high body-mass index: β 2,00 (2,00–2,00), exp(β) 7,38**
- **Eclampsia ve severe pre-eclampsia:** İki modelde de ANC4, MMR HDoP ve SEV for high BMI var (exp(β) sırasıyla 7,36 ve 7,32).
- **Akış şeması ile tablo arasındaki tutarsızlık (K5, PDF s. 720):**
  - Şemada kanama kovaryatları "LN-TFR, SDI, SBA", HDoP kovaryatları ise "ANC4, SBP, LN-TFR" olarak yazılı.
  - Katsayı tablosunda log TFR yok.
  - Hangisinin son model olduğu **doğrulanamadı**.

---

## 5. (d) Risk maruziyet modelleri (kısa not)

### 5.1 High body-mass index (GBD 2023)

Kaynak: K3, "High body-mass index", PDF s. 245–253 (basılı s. 244–252).

- Ortalama BKİ, fazla kilo ve obezite yaygınlığı ST-GPR ile kestiriliyor.
- Ekteki ilk aşama doğrusal model denklemlerinde yalnız **"educ"** terimi var: yaşa standardize eğitim düzeyi, yaş grubu sabitleri ve süper-bölge/bölge/ülke rastgele kesişimleri (PDF s. 249).
- Denenen aday kovaryatlar (PDF s. 249):
  - "ten-year lag-distributed energy per capita"
  - kentsel nüfus oranı
  - SDI
  - LDI
  - kişi başı eğitim yılı
  - tarımda çalışan nüfus oranı
  - enerjiye göre düzeltilmiş ve düzeltilmemiş şeker (gram)
  - araç sayısı
- Seçim, R'deki dredge paketiyle AIC'ye göre yapılmış.
- **Son modelde FAO kaynaklı bir enerji kovaryatı yok.** Denklemlerde yalnız eğitim görünüyor. "Energy per capita" adayının FAO'dan geldiği bu sayfada yazmıyor, **doğrulanamadı**.
- Yüksek BKİ için 26 sonuçlu bağıl risk tablosunun görülen satırlarında maternal ya da neonatal sonuç yok (Table 2, PDF s. 251–253). HDoP insidansında SEV for high BMI bu nedenle risk-sonuç çifti olarak değil, **öngörücü kovaryat** olarak kullanılıyor.

### 5.2 Iron deficiency (GBD 2023)

Kaynak: K3, "Iron deficiency", PDF s. 325–329 (basılı s. 324–328).

- Maruziyet, anemi zarfındaki ortalama hemoglobin değeridir.
- Ortalama Hb ve anemi yaygınlığı ST-GPR ile kestiriliyor. Doğrusal öncelde yalnız 3 kovaryat var: yaşa ve cinsiyete göre medyan Hb, HAQ Index ve beş yaş altı çocuklarda zayıflık (wasting) SEV'i (PDF s. 328). GBD 2021'de 13 kovaryat kullanılıyordu.
- Aynı bilgi K2, "Anaemia impairment" bölümünde de var (PDF s. 147, basılı s. 146).
- **Nedensel paylaştırmada maternal kanama insidansı kullanılıyor** (K3, PDF s. 327). Bu adım toplam anemi zarfını değiştirmiyor; anemiyi nedenlere bölüyor.
- Demir eksikliğinin bağıl riski yalnız maternal sonuçlara atanıyor. Kaynak CHERG raporu (PDF s. 326 ve 329).
- **FAO gıda arzı kovaryatı yok.**

### 5.3 Hedef modellere kovaryat olarak giren diğer maruziyetler (bağlam için)

- **High SBP (K3, PDF s. 297, basılı s. 296):** ST-GPR doğrusal modeli şu kovaryatları kullanıyor:
  - ortalama BKİ
  - SDI
  - HAQ
  - SEV for smoking
  - **SEV for low fruit**
  - **SEV for low vegetables**
  - SEV for low omega-3
  - **SEV for high sodium**
  - kişi başı alkol
- **Diyet maruziyetleri (K3, PDF s. 132–133, basılı s. 131–132):**
  - Girdi verisi FAO Supply Utilization Accounts'tır. Gerektiğinde Food Balance Sheets de kullanılıyor.
  - Çoğu diyet maruziyet modelinde ülke kovaryatı "Energy availability (kcal)"dır.
- **Child growth failure: wasting ve stunting (K3, PDF s. 123, basılı s. 122):** Bütün modellerde SDI ve iyileştirilmiş sanitasyon kullanılıyor. Topluluk (ensemble) önseline şunlar da giriyor:
  - **"total available calories per person per day"**
  - **"age-standardised prevalence of severe anaemia"**
  - HAQ
  - maternal care and immunisation endeksi
  - SEV for unsafe sanitation
- Bu kalori kovaryatının FAO'dan geldiği sayfada açıkça yazmıyor, **doğrulanamadı**.

---

## 6. Özet: Bu kovaryatlar sizin serilerinizle mekanik bir ilişki üretebilir mi?

Analizdeki anemi serisi (ANE) Dünya Bankası WDI `SH.ANM.ALLW.ZS` göstergesinden alınır; bu gösterge DSÖ'nün modellenmiş anemi tahminidir (WHO GHO'daki seriyle aynı kaynak; `gho_anemi_boyutlari.csv` yalnız denetim için okundu), GBD'den değil. Kadın obezitesi serisi (OBF) NCD-RisC 2026'dan alınır (kadın, 20 yaş ve üzeri, yaşa standardize; D1 1.4'te yaşa özgü dosyadan yeniden hesaplanarak doğrulandı); GBD'nin BKİ modelinden değildir.

1. **FAO gıda arzı → üç sonuç serisi.**
   - **Kesin:** GBD 2023 ve GBD 2021'de, hedef modellerin hiçbirinde FAO gıda bilançosuna dayanan doğrudan kovaryat yok. Kcal, protein, yağ, meyve ve sebze kovaryatları bu modellere girmiyor. Bu durum genel maternal CODEm'i, kanama ve HDoP ST-GPR'larını, neonatal ve preterm CODEm'lerini, kanama ve HDoP DisMod'larını kapsıyor. Yani FAO ile sonuç arasındaki bir ilişki doğrudan bir FAO kovaryatından kaynaklanamaz.
   - **Belirsiz:** Çok basamaklı dolaylı yollar var:
     - FAO diyet verisinden SEV for low fruit, low vegetables ve high sodium kestiriliyor. Bunlar SBP maruziyet modeline giriyor. Oradan gelen SEV for high SBP de HDoP insidansının kovaryatıdır.
     - Kişi başı kalori, CGF önceline giriyor. Oradan gelen wasting ve stunting SEV'leri genel maternal CODEm'in kovaryatıdır. Bu, ölçekleme yoluyla kanama ölümüne, oradan MMR kovaryatı yoluyla kanama insidansına ulaşıyor.
     - Bu yolların etki büyüklüğü eklerde yok.

2. **Kadın obezitesi → HDoP insidansı.**
   - **Kesin:** GBD 2023 HDoP insidans modelinde "Age-standardised SEV for high body-mass index" kovaryatı var: β = 2,0, exp(β) = 7,4. Şiddetli pre-eklampside de var: exp(β) = 7,2. GBD 2021'de de aynı (exp(β) = 7,38).
   - **Kesin:** Yaşa ve cinsiyete özgü SEV for high BMI genel maternal ölüm CODEm'inde de var ve iki modelde de seçildi. GBD 2021'de HDoP ölüm ST-GPR'ında da vardı.
   - **Kesin:** Ortalama BKİ, SBP maruziyet modeli üzerinden de SEV for high SBP'ye giriyor.
   - Dolayısıyla GBD'nin HDoP insidansı ile yüksek BKİ arasındaki pozitif ilişkinin bir kısmı, model yapısından gelir.
   - **Belirsiz:** Obezite serisi NCD-RisC'ten geldiği, GBD'nin BKİ modelinden gelmediği için bu bire bir mekanik bir özdeşlik değildir. Yine de aynı yapıyı ölçtüğü için ilişkiyi şişirebilir. Etkinin büyüklüğü, Türkiye için HDoP insidans verisinin ne kadar yoğun olduğuna bağlıdır. Ekte kovaryatların seyrek veri durumunda tahmini yönlendirdiği yazıyor. Türkiye'deki veri yoğunluğu **doğrulanamadı**.

3. **Anemi → kanama insidansı ve neonatal ölümler.**
   - **Kesin:** Hedef modellerin hiçbirinde anemi ya da hemoglobin doğrudan kovaryat değil.
   - **Kesin:** GBD içinde ters yönlü bir bağ var: maternal kanama insidansı, anemi nedensel paylaştırmasının girdisidir. Ancak bu toplam anemi yaygınlığını değil, "kanamaya bağlı anemi" payını üretir.
   - Anemi serisi DSÖ'nün modellenmiş tahmini olduğu (Dünya Bankası WDI üzerinden) ve GBD'den gelmediği için bu ters bağ seriye taşınmaz. DSÖ modelinin kovaryatları burada incelenmedi.
   - **Belirsiz:** GBD'nin ağır anemi yaygınlığı CGF önceline giriyor. Oradan wasting ve stunting SEV'lerine, genel maternal CODEm'e, alt neden ölçeklemesine, kanama MMR'sine ve kanama insidansına uzanan uzun bir dolaylı yol var. Etkisi bilinmiyor.

4. **Neonatal bozukluklara bağlı ölümler.**
   - **Kesin:** GBD 2023'ün 8 neonatal modelinde (neonatal bozukluklar ve preterm doğum, iki cinsiyet, data-rich ve global) FAO, BKİ, obezite ve anemi kovaryatı yok. Kullanılan kovaryatlar şunlar:
     - maternal care and immunisation
     - neonatal SEV skaleri
     - ev içi hava kirliliği, sigara ve ortam PM SEV'leri
     - ANC1 ve ANC4
     - IFD ve SBA
     - SDI ve HAQ
     - anne eğitimi
   - LDI, TFR, düşük doğum ağırlığı SEV'i ve kısa gebelik süresi SEV'i kullanılmadı.
   - **Belirsiz:** Neonatal SEV skalerinin bileşenleri **doğrulanamadı**. Risk ekinde demir eksikliği yalnız maternal sonuçlara, yüksek BKİ ise yalnız yetişkin hastalıklarına bağlanıyor. Bu, BKİ ya da anemi bilgisinin skaler yoluyla girmesini olası göstermiyor. Ama doğrudan doğrulanamadı.

5. **Ortak kovaryatlar ve doğurganlık: model kaynaklı ortak trend.**
   - **Kesin:** Üç seri aynı, zamanla düzgün değişen kalkınma ve sağlık hizmeti kovaryatlarına dayanıyor: eğitim, SDI, SBA, ANC, IFD ve HAQ.
   - **Kesin:** Genel maternal ölüm modeli ile kanama ve HDoP ölüm modelleri "log neonatal mortality ratio" kovaryatını da kullanıyor.
   - **Kesin:** İnsidans hızları, canlı doğum başına oranın ASFR ile çarpılmasıyla elde ediliyor. Bu yüzden kadın nüfusu başına insidans hızı doğurganlık düşüşünü mekanik olarak taşır.
   - Bu yapı GBD serileri arasında ortak trend üretir. Kalkınmayla birlikte hareket eden FAO arzı, obezite ve anemi serileriyle de sahte korelasyona açıktır.
   - **Belirsiz:** Türkiye'de bu etkinin büyüklüğü. Türkiye'nin ölüm nedeni verisi yıldız puanları şöyle: 1980–1999 için 2, 2000–2009 için 3, 2010–2024 için 4 (K1, Appendix Table S5, PDF s. 96). Erken yıllarda kovaryatların payı daha büyük olabilir. Bu bir çıkarımdır; ekler ülkeye özgü kovaryat ağırlığı vermiyor.

### Doğrulanamayanlar (toplu)

- Genel maternal CODEm için kovaryat başına çekiliş sayısı. Table S10'da maternal satırı yok.
- "Maternal care and immunisation" ve "SEV scalar: Neonatal" kovaryatlarının bileşenleri.
- GBD 2023 neonatal havuzundaki "Livebirths 35+" kovaryatının kullanılıp kullanılmadığı.
- HDoP DisMod modelinde MMR kovaryatının yeri. Akış şemasında var, katsayı tablosunda yok.
- GBD 2021 kanama ve HDoP DisMod modellerinde log TFR. Akış şemasında var, tabloda yok.
- SEV for high BMI ve SEV for high BP katsayılarının (2,0) bir önsel sınıra dayanıp dayanmadığı.
- Kcal ve "energy per capita" kovaryatlarının FAO kaynaklı olup olmadığı. Eklerde açıkça yazmıyor.
- GBD sonuç aracındaki "Maternal hypertensive disorders" insidansının hangi DisMod çıktılarının toplamı olduğu.

---

## 7. HDP vaka tanımı ve modellenmiş insidans (D1 Bölüm 3; S16, K33)

Ek kaynak:

| Kod | Belge | URL |
|---|---|---|
| G1 | IHME, "GBD 2020 methods: maternal disorders" (16 PDF sayfası) | https://www.healthdata.org/sites/default/files/files/policy_report/2022/GBD_2020_methods_maternal_disorders.pdf |

GBD 2023 eki (K2) bu turda da açıldı; aşağıdaki GBD 2023 bilgileri K2'den, GBD 2020 bilgileri G1'den.

### 7.1 Vaka tanımı ve alt tipler

- **GBD 2023 (K2, PDF s. 863–864, basılı s. 862–863):** HDoP şunları kapsar:
  - gebelik hipertansiyonu: 20. gebelik haftasından sonra yeni başlayan, birden çok ölçümde >140/90;
  - pre-eklampsi: hipertansiyon ile proteinüri (≥0.3 g/L) ya da uç organ hasarı belirtisi;
  - şiddetli pre-eklampsi: şiddetli hipertansiyon (>160/100) ya da uç organ hasarı (karaciğer, böbrek, merkezi sinir sistemi);
  - eklampsi: hipertansiyon ve nöbet, proteinüri olsun olmasın.
  - Kronik hipertansiyon (20. haftadan önce var olan) dışarıda; üzerine pre-eklampsi eklenirse içeride.
- **GBD 2020 (G1, s. 3):** genel kategori, gebelik öncesi hipertansif olmayan kişide birden çok ölçümde >140/90; alt kategoriler şiddetli pre-eklampsi, eklampsi ve "öteki HDoP" (gebelik hipertansiyonu ve uç organ hasarı olmayan pre-eklampsi).
- **ICD kodları:**
  - GBD 2023 (K2, PDF s. 867): HDoP O11, O13–O16 (ICD-9 642, 642.0–642.2 hariç); şiddetli pre-eklampsi O14.1; eklampsi O15.
  - GBD 2020 (G1, s. 6, Table 2): HDoP O11–O16; aynı alt kodlar. Fark O12 (hipertansiyonsuz gebelik ödemi ve proteinürisi); GBD 2023 listesinde yok.
- **Kaynak verinin uyumlaştırılması (K2, PDF s. 871):** başvuru tanımı toplam HDoP. Yalnız pre-eklampsi ya da yalnız gebelik hipertansiyonu bildiren kaynaklar çapraz geçişle yukarı düzeltiliyor (20 ve 18 eşleşme, bütün yaşlarda aynı katsayı). Kronik hipertansiyonu da sayan kaynaklar için yeterli eşleşme bulunamadığından düzeltme katsayısı kestirilemedi; bu kaynakların nasıl kullanıldığı ekte yazmıyor, **doğrulanamadı**.

### 7.2 İnsidansın ölçüsü: canlı doğum başına modellenmiş olay

- Veri tercihen **insidans oranı** olarak alınıyor: gebelik nasıl sonlanırsa sonlansın, o bozukluğun yeni olgu sayısı / 100,000 canlı doğum (K2, PDF s. 864–865). Pay düşük ve ölü doğumla biten gebelikleri de kapsıyor, payda yalnız canlı doğum.
- Hastane ve sigorta verileri kişi başı insidanstan ASFR'ye ve kurumda doğum payına bölünerek canlı doğum başına çevriliyor (K2, PDF s. 867; G1, s. 5).
- DisMod-MR 2.1 canlı doğum başına oranı yaş-yıl-yer için kestiriyor; oran **ASFR ile çarpılarak** nüfus başına insidans hızına çevriliyor (K2, PDF s. 874; G1, s. 12 ve akış şeması s. 1). Zaman penceresi 5 yıl; HDoP modeli MinCV = 0.4 (K2, PDF s. 873).
- HDoP için birden çok DisMod modeli var: toplam HDoP bir model, şiddetli pre-eklampsi ayrı bir model (toplamdan çıkarılıyor, kalan "öteki HDoP"), eklampsi ayrı bir model (K2, PDF s. 875). Sonuç aracındaki "Maternal hypertensive disorders" insidansının eklampsi modelini ayrıca ekleyip eklemediği ekte yazmıyor, **doğrulanamadı**.
- Seri adı bu yüzden "modeled incident events per 1000 live births" (Table 1, etiketler, altyazılar): gebelik başına risk değil, modellenmiş olay sayısının canlı doğuma oranı.

### 7.3 Kovaryatlar

| Kaynak | Katsayı tablosu | Akış şeması |
|---|---|---|
| GBD 2023 (K2) | ANC4 (β ≈ 0); SEV high blood pressure (β 2.0); SEV high body-mass index (β 2.0) (PDF s. 874) | ANC4, SEV high BP, SEV high BMI, HDoP MMR (PDF s. 862) |
| GBD 2020 (G1) | ANC4 (β ≈ 0); log MMR due to maternal hypertensive disorders (β 1.02); SEV high blood pressure (β ≈ 0); SEV high body-mass index (β 2.00, exp(β) 7.38) (s. 12) | HDoP: ANC4, SBP, ln TFR; şiddetli pre-eklampsi: ln LDI, ln TFR, ANC4; eklampsi: ln TFR, ANC4 (s. 1) |

- İki sürümde de şema ile katsayı tablosu tutarsız: GBD 2023'te MMR yalnız şemada; GBD 2020'de ln TFR ve ln LDI yalnız şemada, yüksek BKİ yalnız tabloda. Son modelin hangisi olduğu ekte yazmıyor; tablo kestirilen katsayıları verdiği için esas alınır.
- Kovaryatların "seyrek ya da hiç veri olmayan yerlerde tahminin büyüklüğünü yönlendirmek" için seçildiği yazıyor (K2, PDF s. 873; G1, s. 11).

### 7.4 M3 için anlamı (döngüsellik)

- GBD'nin HDP insidansı, yaşa standardize yüksek BKİ SEV'ini β = 2.0 ile kovaryat olarak kullanıyor; GBD 2020'de de aynı (exp(β) 7.38). OBF (NCD-RisC) GBD'nin BKİ modelinden gelmiyor ama aynı yapıyı ölçüyor.
- Dolayısıyla M3'te (OBF → HDP) görülecek bir öncelik kısmen GBD'nin model yapısını yansıtabilir. Bu belgelenmiş bir döngüselliktir; büyüklüğü Türkiye'deki HDP veri yoğunluğuna bağlıdır ve **doğrulanamadı**.
- ASFR ile çarpım, canlı doğum başına oranı değil nüfus başına hızı etkiler. Analizde HDP sayısı WPP doğumlarına bölündüğü için seri yaklaşık olarak GBD'nin canlı doğum başına oranı × (GBD doğumu / WPP doğumu) olur (S19).
