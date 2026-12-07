# Ölçülmüş obezite (BKİ ≥ 30) çapaları: kaynak notu

Erişim tarihi (tüm kaynaklar): 2026-12-06. PDF'ler: `Girdi\indirilen\kalibrasyon\`. Sayılar `kalibrasyon_olculmus.csv` dosyasında; her sayı PDF tablosundan okundu, sayfa görüntüsüyle karşılaştırıldı. TNSA tablolarında satır toplamları (normal + zayıf + fazla kilolu/obez = 100; kilolu + obez = ≥25) tutuyor.

Dolu hücre: 28 (TNSA 23, TBSA 5, STEPS 0). Boş satır: 16.

## TNSA 2008 (TDHS-2008)

- Dosya: `TDHS2008_main_report.pdf`, md5 `e36210f4576214776aba58716668d938`
- URL: https://fs.hacettepe.edu.tr/hips/dosyalar/Ara%C5%9Ft%C4%B1rmalar%20-%20raporlar/2008%20tnsa/ENG/TDHS-2008_Main_Report.pdf
  (eski adres `www.hips.hacettepe.edu.tr/eng/tdhs08/...` artık çalışmıyor)
- Tablo: Table 12.9, PDF s. 209, basılı s. 184.
- Evren (tablo başlığı): "Among ever-married women age 15-49 who had a birth in the five years preceding the survey". 2008'de yalnız evlenmiş kadınlarla görüşüldü; boy-kilo yalnız son 5 yılda doğum yapan annelerde ölçüldü.
- Dışlanan (dipnot 1): "Excludes pregnant women and women with a birth in the preceding 2 months". Aynı sayfa grubundaki Table 12.8'in notunda ise "less than 3 months postpartum" yazıyor; iki tablo arasındaki bu tutarsızlık raporun kendisinden geliyor.
- Yaş: beşer yıllık (15-19 … 45-49) ve Total. 45-49 değeri parantez içinde (41.1; ağırlıklı n = 23; 25-49 ağırlıksız vaka).
- n: ağırlıklı sayı (DHS tablolarındaki "Number of women").
- Bulunamayan: yok. Bu evren tüm kadınları temsil etmiyor.

## TNSA 2013 (TDHS-2013)

- Dosya: `TDHS2013_main_report.pdf`, md5 `eda5d1fb557de99a345e3d470c97acca`
- URL: https://fs.hacettepe.edu.tr/hips/dosyalar/Ara%C5%9Ft%C4%B1rmalar%20-%20raporlar/2013%20tnsa/TDHS_2013_main.report_compressed.pdf
- Ana tablo: Table 11.7, PDF s. 195, basılı s. 170. Evren: "Among women age 15-49". Rapor, bu evrenin medeni durumdan bağımsız olarak tüm kadınları kapsadığını yazıyor (bölüm 11 girişi).
- Ek tablo: Table E.10, PDF s. 283, basılı s. 258. Evren: "Among ever-married women age 15-49 who had a birth in the five years preceding the survey". Rapora göre bu tablo, 2008 ile karşılaştırma için verilmiş. CSV'de ayrı satırlar olarak yer alıyor ve evren sütunuyla ayırt ediliyor. 15-19 değeri parantez içinde (11.9; n = 40), ancak tabloda parantez notu basılmamış.
- Dışlanan (iki tabloda da dipnot 1): "Excludes pregnant women and women with a birth in the preceding 2 months".
- Yaş: 15-19, 20-29, 30-39, 40-49 ve Total.
- Bulunamayan: 20-24, 25-29, 30-34, 35-39, 40-44, 45-49. Rapor beşer yıllık grup yayımlamamış. Bu hücreler ancak TNSA ham verisinden hesaplanabilir; bu çalışmada hesaplanmadı.

## TNSA 2018 (TDHS-2018)

- Dosya: `TDHS2018_FR372.pdf`, md5 `9570f4adde454dd0bc2c983338eb7446`
- URL: https://dhsprogram.com/pubs/pdf/FR372/FR372.pdf
  (aynı rapor HÜNEE'de de var: https://fs.hacettepe.edu.tr/hips/dosyalar/Ara%C5%9Ft%C4%B1rmalar%20-%20raporlar/2018%20TNSA/TDHS2018_mainReport_compressed.pdf)
- Tablo: Table 11.8, PDF s. 171, basılı s. 151. Evren: "Among women age 15-49" (tüm kadınlar).
- Dışlanan (dipnot 1): "Excludes pregnant women and women with a birth in the preceding 2 months".
- Yaş: 15-19, 20-29, 30-39, 40-49 ve Total.
- Bulunamayan: 20-24 … 45-49. Gerekçe 2013 ile aynı.
- Not: Raporun Figure 11.7 trend grafiği (2003 %23, 2008 %24, 2013 %27, 2018 %30) farklı evrenleri yan yana koyuyor. 2003 ve 2008 değerleri yalnız annelere, 2013 ve 2018 değerleri tüm kadınlara ait.

## TBSA 2010

- Dosya: `TBSA2010_Beslenme_Yayini.pdf`, md5 `6fe8b9791b5549ecb40b1f0b5a6311f2`
- URL: Bakanlığın resmî adresi `http://sagem.gov.tr/TBSA_Beslenme_Yayini.pdf` (saglik.gov.tr duyurusunda bağlantı veriliyor) artık açılmıyor. Dosya, bu adresin Internet Archive kopyasından indirildi: https://web.archive.org/web/20170707184722/http://sagem.gov.tr/TBSA_Beslenme_Yayini.pdf
- Künye: Sağlık Bakanlığı Yayın No: 931, Ankara 2014, ISBN 978-975-590-483-2.
- Tablo: Tablo 7.3.3, PDF s. 514, basılı s. 485. Başlık: "Yetişkin (19 yaş ve üzeri) bireylerin beden kütle indeksi sınıflamasına göre dağılımı (%)". Yaş grupları: 19-30, 31-50, 51-64, 65+ ve Toplam 19-64.
- Tabloda ≥30 sütunu yok; yalnız 30.0-39.9 ("Obez") ve ≥40.0 ("Morbid obez") sütunları var. ≥30 değeri bu iki sütunun toplamı:
  - 19-30: 12.6 + 1.2 = 13.8. Rapor metninde aynen geçiyor ("K:%13.8", PDF s. 510, basılı s. 481).
  - 31-50: 36.3 + 5.8 = 42.1. Bu değer hesaplandı, metinde yok. Rapor kadın genelinde aynı toplamayı kullanıyor (35.7 + 5.3 = %41.0). Yuvarlama payı ±0.1.
- Dışlanan: Yetişkin tablosunda belirtilmemiş. Gebe kadınların antropometrisi ayrı bölümde veriliyor.
- n: tablodaki "Sayı". Ağırlıksız olduğu varsayılıyor; tablo için ağırlıklandırma açıkça yazılmamış.
- Bulunamayan:
  - 15-18: BKİ ≥ 30 olarak verilmemiş. 6-18 yaş, WHO 2007 yaşa göre BKİ z-skoruyla değerlendirilmiş: Tablo 7.2.3, PDF s. 501, basılı s. 472, "Şişman" (≥ +2SD) kız %8.2, n = 335. Tanım farklı olduğu için obez_yuzde sütununa yazılmadı.
  - 15-49 toplamı ve beşer yıllık gruplar yayımlanmamış.

## TBSA 2017

- Dosya: `TBSA2017_rapor_ENG.pdf`, md5 `7f69108491a89c473589d89790a86494`
- URL: https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Ingilizce_Yayinlar/TBSA_RAPOR_KITAP_2017_ENG_.pdf
  Bakanlık sitesinde Türkçe tam rapor bulunamadı, İngilizce resmî baskı kullanıldı.
- Destek dosyası: `TBSA2017_Ozet_Bulgular.pdf`, md5 `ff414650ed8e4eaf772e6a6cafa6d59f`
  (https://hsgm.saglik.gov.tr/depo/birimler/saglikli-beslenme-ve-hareketli-hayat-db/Dokumanlar/Kitaplar/TBSA_2017_Ozet_Bulgular.pdf). Yalnız 15+ genel değerleri içeriyor; kadın obez %39.1, Table 2.12 ile aynı. CSV'de kullanılmadı.
- Tablo: Table 2.12, PDF s. 84, basılı s. 63. "≥30 (Obese + morbid obese)" sütunu doğrudan veriliyor, %95 GA ile. Yaş grupları: 15-18, 19-30, 31-50, 51-64, 65-74, 75-84, ≥85 ve ≥15, ≥19, 19-64, ≥65 toplamları.
- Evren: TBSA 2017 örnekleminde (aile hekimi kayıtlarından seçilmiş) 15 yaş ve üzeri kadınlar.
- Dışlanan: Tabloda belirtilmemiş. Gebe ve emzikli kadınların BKİ değerleri ayrı tablolarda (Table 2.17-2.18). Boy ve kilo için beyan kabul edilmemiş, yalnız ölçüm kullanılmış.
- n: ağırlıksız; yüzdeler ağırlıklı ("Weighted percentage and unweighted numbers were given in all tables", PDF s. 31, basılı s. 10).
- Belirsizlik: Yöntem bölümüne göre 15-18 yaş WHO 2007 BKİ z-skoruyla değerlendirildi (Table 1.3, PDF s. 41, basılı s. 20). Table 2.12'nin başlığı ise kg/m² ve 15-18 satırını aynı sütunlarda veriyor. 15-18 satırındaki %6.6'nın hangi sınıflamayla üretildiği belirsiz.
- Bulunamayan: 15-49 toplamı ve beşer yıllık gruplar yayımlanmamış.

## STEPS 2017 (Türkiye Hanehalkı Sağlık Araştırması: BOH Risk Faktörleri Prevalansı 2017)

- Dosya: `STEPS2017_TR.pdf`, md5 `0d729c1616545f61bf08dfc57b10e4a9`
- URL: https://hsgm.saglik.gov.tr/depo/birimler/kronik-hastaliklar-ve-yasli-sagligi-db/Dokumanlar/Raporlar/turkey-risk-factors-tur_STEPS-2017.pdf
- Evren: 15 yaş ve üzeri kadınlar (hanehalkı örneklemi). Dışlanan: gebe kadınlar ("çalışma grubunda (gebe kadınlar hariç)", PDF s. 103, basılı s. 79).
- Bulunan tek kadın değeri 15+ obezite: %35.9 (%95 GA 33.8-38.0). Kaynak: özet tablo, PDF s. 129, basılı s. 105; ayrıca Grafik 39, PDF s. 104, basılı s. 80. Bu değer 15-49'a ait değil, CSV'ye konmadı.
- Bulunamayan: Kadınlarda yaşa göre obezite yüzdesi raporda hiç yok. Yaşa göre yalnız ortalama BKİ veriliyor (Grafik 38; 15-29, 30-44, 45-59, 60-69, 70+). İngilizce sürüm de denetlendi (https://www.ecoi.net/en/file/local/2017564/turkey-risk-factors-eng.pdf), içerik aynı. Projeye kaydedilmedi.

## Ortak uyarılar

- TBSA'daki 19-30 ve 31-50 grupları TNSA gruplarıyla örtüşmüyor. 31-50 grubu 50 yaşı da kapsıyor.
- TNSA 2013 ve 2018'de en ince yaş kırılımı 10 yıllık. Beşer yıllık çapa olarak yalnız TNSA 2008 var, o da yalnız anneleri kapsıyor.
- DHS tablolarında n ağırlıklı, TBSA 2017'de ağırlıksız.
