suppressPackageStartupMessages(library(survey))

TSA_DALGA <- data.table(
  dalga = c(2008L, 2010L, 2012L, 2014L, 2016L, 2019L, 2022L, 2025L),
  dosya = c("Sağlık_2008/turkce/MIKROVERI_TSA_2008.csv", "Sağlık_2010/turkce/MIKROVERI_TSA_2010.csv", "Sağlık_2012/turkce/MIKROVERI_TSA_2012.csv", "Sağlık_2014/turkce/mikroveri_tsa_2014.csv", "Sağlık_2016/turkce/mikroveri_tsa_2016.csv", "Sağlık_2019/english/tsa_2019_mikroveri.csv", "Sağlık_2022/TSA_2022_MIKROVERI_REV.csv", "Sağlık_2025/TSA2025_MIKROVERI.csv"),
  ikiz = c("Sağlık_2008/english/MIKROVERI_TSA_2008.csv", "Sağlık_2010/english/MIKROVERI_TSA_2010.csv", "Sağlık_2012/english/MIKROVERI_TSA_2012.csv", "Sağlık_2014/english/mikroveri_tsa_2014.csv", "Sağlık_2016/english/mikroveri_tsa_2016.csv", NA, NA, NA),
  satir = c(20624L, 20200L, 37979L, 26075L, 23606L, 23199L, 29761L, 27551L),
  sutun = c(560L, 805L, 806L, 476L, 450L, 295L, 295L, 285L),
  md5 = c("e7f629c8af5225c0ebb4d35158bb08fb", "77004ed97a9d3eed36cce0d87e079b8f", "9524d430302b06cea37de48d6e9d6e7b", "a7d89f91c19b079c9953b03168e71d49", "8e2c0d1617b0c56e32697636001dc678", "fced2da945bb24d2b1cd4820bdc892d3", "1b723096cb25628b80b51386cbe8a2cb", "391612c0926769ad0f7380be0baf409c"),
  cins = c("B02S04", "B02S04", "B02S04", "CINSIYET", "CINSIYET", "CINSIYET", "CINSIYET", "CINSIYET"),
  yas = c("YAS", "YAS", "YAS", "HESAPLANAN_YAS", "HESAPLANAN_YAS", "YAS", "YAS", "YAS"),
  boy = c("S109000000", "S113000000", "S113000000", "BOY", "BOY", "BOY", "BOY", "BOY"),
  kilo = c("S110000000", "S114000000", "S114000000", "KILO", "KILO", "KILO", "KILO", "KILO"),
  egitim = c("EGITIM", "B02S13", "B02S13", "EGITIM", "EGITIM", "EGITIM", "EGITIM", "EGITIM"),
  kadin1549 = c(5732L, 5598L, 10245L, 6826L, 6039L, 5836L, 7486L, 6917L),
  gecerli_n = c(4715L, 4927L, 9423L, 6823L, 6038L, 5835L, 7481L, 6916L),
  gecerli_yuzde = c(82.3, 88.0, 92.0, 100.0, 100.0, 100.0, 99.9, 100.0),
  hane_n = c(4436L, 4360L, 8056L, 5435L, 4876L, 4794L, 5971L, 5468L),
  ham_obez = c(13.9, 15.0, 15.1, 17.0, 16.2, 17.1, 15.6, 17.2),
  fert_toplam_milyon = c(69.5, 71.2, 73.5, 75.9, 77.3, 81.1, 83.7, 84.1))

EGITIM_ESLEME <- rbindlist(list(
  data.table(dalga = 2008L, kod = c("1", "2", "8", "3", "4", "5", "6", "7"), duzey = c(1, 1, 1, 2, 2, 2, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "İlköğretim", "Ortaokul veya mesleki ortaokul", "Lise ve dengi", "Yüksekokul veya fakülte", "Yüksek lisans, doktora")),
  data.table(dalga = 2010L, kod = as.character(1:8), duzey = c(1, 1, 1, 2, 2, 2, 3, 3), etiket = c("Okuma-yazma bilmiyor", "Okuma-yazma biliyor, okul bitirmedi", "İlkokul", "İlköğretim", "Ortaokul veya mesleki ortaokul", "Lise ve dengi", "Yüksekokul veya fakülte", "Yüksek lisans, doktora")),
  data.table(dalga = 2012L, kod = as.character(1:8), duzey = c(1, 1, 1, 2, 2, 2, 3, 3), etiket = c("Okuma-yazma bilmiyor", "Okuma-yazma biliyor, okul bitirmedi", "İlkokul", "İlköğretim", "Ortaokul veya mesleki ortaokul", "Lise ve dengi", "Yüksekokul veya fakülte", "Yüksek lisans, doktora")),
  data.table(dalga = 2014L, kod = c("0", "1", "8", "21", "22", "23", "3", "4", "5", "6", "7"), duzey = c(1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "Genel ortaokul", "Mesleki veya teknik ortaokul", "İlköğretim", "Lise veya mesleki lise", "2 veya 3 yıllık yüksekokul", "4 yıllık yüksekokul veya fakülte", "Yüksek lisans", "Doktora")),
  data.table(dalga = 2016L, kod = c("0", "1", "8", "21", "22", "23", "3", "4", "5", "6", "7"), duzey = c(1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "Genel ortaokul", "Mesleki veya teknik ortaokul", "İlköğretim", "Lise veya mesleki lise", "2 veya 3 yıllık yüksekokul", "4 yıllık yüksekokul veya fakülte", "Yüksek lisans", "Doktora")),
  data.table(dalga = 2019L, kod = c("1", "2", "6", "31", "32", "33", "4", "511", "512", "52", "53"), duzey = c(1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "Genel ortaokul", "Mesleki veya teknik ortaokul", "İlköğretim", "Genel/mesleki lise", "2 veya 3 yıllık yüksekokul", "4 yıllık yüksekokul veya fakülte", "Yüksek lisans", "Doktora")),
  data.table(dalga = 2022L, kod = c("1", "2", "6", "31", "32", "33", "4", "511", "512", "52", "53"), duzey = c(1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "Genel ortaokul", "Mesleki veya teknik ortaokul", "İlköğretim", "Genel/mesleki lise", "2 veya 3 yıllık yüksekokul", "4 yıllık yüksekokul veya fakülte", "Yüksek lisans", "Doktora")),
  data.table(dalga = 2025L, kod = c("1", "2", "6", "3", "41", "42", "511", "512", "52", "53"), duzey = c(1, 1, 1, 2, 2, 2, 3, 3, 3, 3), etiket = c("Bir okul bitirmedi", "İlkokul", "Okuma-yazma bilmeyen", "Genel/mesleki ortaokul", "Genel lise", "Mesleki veya teknik lise", "2 veya 3 yıllık yüksekokul", "4 yıllık yüksekokul veya fakülte", "Yüksek lisans", "Doktora"))
))

YAS_GRUP <- c("15–19", "20–24", "25–29", "30–34", "35–39", "40–44", "45–49")
WHO_STD <- c(8470, 8220, 7930, 7610, 7150, 6590, 6040)
names(WHO_STD) <- YAS_GRUP
KOHORT_BANT <- seq(1960L, 2005L, 5L)

sayiya <- function(x) suppressWarnings(as.numeric(gsub(",", ".", x, fixed = TRUE)))

tsa_dalga_oku <- function(i) {
  d <- TSA_DALGA[i]
  f <- file.path(TSA_KLASOR, d$dosya)
  bas <- readLines(f, n = 1L, warn = FALSE)
  ayrac <- if (lengths(regmatches(bas, gregexpr(";", bas))) > lengths(regmatches(bas, gregexpr(",", bas)))) ";" else ","
  ad <- strsplit(bas, ayrac, fixed = TRUE)[[1]]
  ad <- sub("^﻿", "", ad)
  AD <- toupper(ad)
  gerek <- c(d$cins, d$yas, d$boy, d$kilo, d$egitim, "FERTFAKTOR", "HANE")
  if (d$dalga >= 2014L) gerek <- c(gerek, "MEYVE_YEMESIKLIK", "SEBZE_SALATA_YEMESIKLIK", "MEYVE_PORSIYON", "SEBZE_SALATA_PORSIYON")
  if (!all(gerek %in% AD)) stop(d$dalga, ": eksik sütun: ", paste(setdiff(gerek, AD), collapse = ", "))
  sec <- ad[match(gerek, AD)]
  x <- fread(f, sep = ayrac, select = sec, colClasses = "character", encoding = "Latin-1", na.strings = c("", "NA"), showProgress = FALSE)
  setnames(x, toupper(names(x)))
  satir <- nrow(fread(f, sep = ayrac, select = sec[1], colClasses = "character", showProgress = FALSE))
  fert_ham <- x$FERTFAKTOR
  ondalik_virgul <- sum(grepl(",", fert_ham, fixed = TRUE))
  ondalik_nokta <- sum(grepl(".", fert_ham, fixed = TRUE))
  y <- data.table(dalga = d$dalga,
                  cins = x[[d$cins]], yas = as.integer(sayiya(x[[d$yas]])),
                  boy_ham = sayiya(x[[d$boy]]), kilo_ham = sayiya(x[[d$kilo]]),
                  egitim_kod = trimws(x[[d$egitim]]), w = sayiya(x$FERTFAKTOR), hane = x$HANE)
  if (d$dalga >= 2014L) {
    y[, `:=`(meyve = trimws(x$MEYVE_YEMESIKLIK), sebze = trimws(x$SEBZE_SALATA_YEMESIKLIK), meyve_porsiyon = x$MEYVE_PORSIYON, sebze_porsiyon = x$SEBZE_SALATA_PORSIYON)]
  }
  bilgi <- data.table(dalga = d$dalga, dosya = d$dosya, ayrac = ayrac, satir = satir, sutun = length(ad), md5 = md5_dosya(f),
                      fertfaktor_virgullu = ondalik_virgul, fertfaktor_noktali = ondalik_nokta,
                      fertfaktor_toplam_milyon = round(sum(y$w, na.rm = TRUE) / 1e6, 1), fertfaktor_na = sum(is.na(y$w)),
                      fertfaktor_medyan = median(y$w, na.rm = TRUE))
  if (!is.na(d$ikiz)) bilgi[, ikiz_md5_ayni := md5_dosya(file.path(TSA_KLASOR, d$ikiz)) == md5]
  list(veri = y, bilgi = bilgi)
}

tsa_hazirla <- function() {
  anahtar <- list(TSA_DALGA, EGITIM_ESLEME, "v3")
  onbellek("tsa_hazirla", anahtar, {
    parcalar <- list(); bilgiler <- list()
    for (i in seq_len(nrow(TSA_DALGA))) {
      o <- tsa_dalga_oku(i)
      v <- o$veri[cins == "2" & !is.na(yas) & yas >= 15L & yas <= 49L]
      v[, eksik_boy := is.na(boy_ham) | boy_ham %in% c(998, 999)]
      v[, eksik_kilo := is.na(kilo_ham) | kilo_ham %in% c(998, 999)]
      v[, boy := fifelse(eksik_boy, NA_real_, boy_ham)]
      v[, kilo := fifelse(eksik_kilo, NA_real_, kilo_ham)]
      v[, bki := kilo / (boy / 100)^2]
      v[, gecerli := !is.na(bki) & boy >= 130 & boy <= 200 & kilo >= 30 & kilo <= 200 & bki >= 12 & bki <= 60]
      v[, gecerli_sinirsiz := !is.na(bki)]
      v[, obez := as.integer(bki >= 30)]
      v[, yas_grup := factor(YAS_GRUP[pmin(7L, (yas - 15L) %/% 5L + 1L)], levels = YAS_GRUP)]
      v[, dogum_yili := dalga - yas]
      v[, kohort := KOHORT_BANT[pmax(1L, findInterval(dogum_yili, KOHORT_BANT))]]
      v[dogum_yili < 1960L | dogum_yili > 2009L, kohort := NA_integer_]
      e <- EGITIM_ESLEME[dalga == TSA_DALGA$dalga[i]]
      v[, egitim3 := e$duzey[match(egitim_kod, e$kod)]]
      if (TSA_DALGA$dalga[i] >= 2014L) {
        gunluk <- gunluk_kodu(TSA_DALGA$dalga[i])
        v[, meyve_gunluk := fifelse(is.na(meyve) | meyve %in% c("99", "9"), NA_integer_, as.integer(meyve == gunluk))]
        v[, sebze_gunluk := fifelse(is.na(sebze) | sebze %in% c("99", "9"), NA_integer_, as.integer(sebze == gunluk))]
        v[, porsiyon_kodu_tutarli := (meyve == gunluk) == !is.na(meyve_porsiyon)]
      }
      parcalar[[i]] <- v
      bilgiler[[i]] <- o$bilgi
      rm(o); gc(verbose = FALSE)
    }
    list(veri = rbindlist(parcalar, fill = TRUE), bilgi = rbindlist(bilgiler, fill = TRUE))
  })
}

gunluk_kodu <- function(dalga) if (dalga >= 2022L) "7" else "1"

tsa_kaydet_sozluk <- function(t) {
  saveRDS(t$veri, file.path(VERI, "tsa_kadin_1549.rds"))
  kl <- file.path(VERI, "kilavuz")
  roller <- c(cins = "cinsiyet", yas = "yaş", boy = "boy (cm, öz bildirim)", kilo = "kilo (kg, öz bildirim)", egitim = "eğitim")
  out <- list()
  for (i in seq_len(nrow(TSA_DALGA))) {
    d <- TSA_DALGA[i]
    f <- file.path(kl, sprintf("kilavuz_%d_tr.txt", d$dalga))
    satir <- if (file.exists(f)) readLines(f, encoding = "UTF-8", warn = FALSE) else character(0)
    f_en <- file.path(kl, sprintf("kilavuz_%d_en.txt", d$dalga))
    ts_en <- if (file.exists(f_en)) trimws(readLines(f_en, encoding = "UTF-8", warn = FALSE)) else character(0)
    bul <- function(kod) {
      for (dil in 1:2) {
        b <- bul1(kod, if (dil == 1L) trimws(satir) else ts_en)
        if (grepl("?", b$soru, fixed = TRUE)) return(c(b, list(dosya = basename(if (dil == 1L) f else f_en))))
      }
      list(j = NA_integer_, soru = "", dosya = basename(f))
    }
    bul1 <- function(kod, ts_) {
      j <- which(startsWith(ts_, paste0(kod, ".")))[1]
      if (!is.na(j)) return(list(j = j, soru = trimws(sub(paste0("^", kod, "\\.\\s*"), "", ts_[j]))))
      for (j in which(ts_ == kod)) {
        if (j >= length(ts_)) next
        blok <- ts_[(j + 1L):min(length(ts_), j + 8L)]
        dur <- which(grepl("^[A-Z][A-Z0-9_]+$", blok))[1]
        if (!is.na(dur)) blok <- blok[seq_len(dur - 1L)]
        blok <- blok[nzchar(blok)]
        s <- which(grepl("?", blok, fixed = TRUE))[1]
        if (is.na(s) || grepl("^[A-Z][A-Z0-9_]*[0-9]", blok[1])) next
        soru <- trimws(sub("\\?.*$", "?", sub("^[0-9]+\\.\\s*", "", paste(blok[seq_len(s)], collapse = " "))))
        if (grepl("^[a-z]", soru) && !grepl("^[0-9]+\\.", blok[1]) && j > 1L) {
          geri <- ts_[max(1L, j - 4L):(j - 1L)]
          k <- tail(which(grepl("^[A-Z][a-z]", geri) & !grepl("?", geri, fixed = TRUE)), 1L)
          if (length(k)) soru <- paste(trimws(geri[k]), soru)
        }
        return(list(j = j, soru = soru))
      }
      list(j = NA_integer_, soru = "")
    }
    kodlar <- c(sapply(names(roller), function(r) d[[r]]), if (d$dalga >= 2014L) c(meyve = "MEYVE_YEMESIKLIK", sebze = "SEBZE_SALATA_YEMESIKLIK"))
    rol_ad <- c(roller, meyve = "meyve yeme sıklığı", sebze = "sebze veya salata yeme sıklığı")
    for (r in names(kodlar)) {
      kod <- kodlar[[r]]
      b <- bul(kod)
      out[[length(out) + 1L]] <- data.table(dalga = d$dalga, rol = rol_ad[[r]], degisken = kod, soru_metni = b$soru, gunluk_kodu = if (r %in% c("meyve", "sebze")) gunluk_kodu(d$dalga) else NA_character_,
                                            kilavuz = b$dosya, kilavuz_satiri = b$j)
    }
  }
  fwrite(rbindlist(out), file.path(VERI, "sozluk_tsa.csv"), bom = TRUE)
}

tsa_2019_ikiz <- function() {
  f2 <- file.path(TSA_KLASOR, "Sağlık_2019/turkce/TSA_2019_MIKROVERI (2).csv")
  bas <- readLines(f2, n = 1L, warn = FALSE)
  ad <- toupper(strsplit(bas, ",", fixed = TRUE)[[1]])
  x <- fread(f2, sep = ",", select = match(c("CINSIYET", "HESAPLANAN_YAS", "BOY", "KILO"), ad), colClasses = "character", showProgress = FALSE)
  setnames(x, c("cins", "yas", "boy", "kilo"))
  x <- x[cins == "2" & as.integer(yas) %between% c(15L, 49L)]
  b2 <- sort(round(sayiya(x$kilo) / (sayiya(x$boy) / 100)^2, 6))
  data.table(dosya = "turkce/TSA_2019_MIKROVERI (2).csv", ayrac = ",", md5 = md5_dosya(f2), satir = nrow(fread(f2, sep = ",", select = 1L, showProgress = FALSE)), kadin_1549 = nrow(x), bki_ozet = paste(round(quantile(b2, c(0.1, 0.5, 0.9), na.rm = TRUE), 3), collapse = "/"), b2 = list(b2))
}

tsa_kapi <- function(t) {
  v <- t$veri; b <- t$bilgi
  k <- list()
  ekle <- function(ad, bek, bul, tol = 0) {
    fark <- if (is.numeric(bek)) bul - bek else NA_real_
    k[[length(k) + 1L]] <<- data.table(buyukluk = ad, beklenen = as.character(bek), bulunan = as.character(bul), fark = fark, gecti = if (is.numeric(bek)) isTRUE(abs(fark) <= tol) else identical(as.character(bek), as.character(bul)))
  }
  for (i in seq_len(nrow(TSA_DALGA))) {
    d <- TSA_DALGA[i]; bi <- b[dalga == d$dalga]; vi <- v[dalga == d$dalga]
    ekle(paste0("TSA ", d$dalga, " md5"), d$md5, bi$md5)
    ekle(paste0("TSA ", d$dalga, " satır"), d$satir, bi$satir)
    ekle(paste0("TSA ", d$dalga, " sütun"), d$sutun, bi$sutun)
    ekle(paste0("TSA ", d$dalga, " kadın 15–49"), d$kadin1549, nrow(vi))
    ekle(paste0("TSA ", d$dalga, " geçerli BKİ n"), d$gecerli_n, vi[, sum(gecerli)])
    ekle(paste0("TSA ", d$dalga, " geçerli BKİ %"), d$gecerli_yuzde, round(100 * vi[, mean(gecerli)], 1), 0.05)
    ekle(paste0("TSA ", d$dalga, " hane sayısı (kadın 15–49)"), d$hane_n, uniqueN(vi$hane))
    ekle(paste0("TSA ", d$dalga, " ham obezite % (ağırlıklı, geçerli BKİ)"), d$ham_obez, round(100 * vi[gecerli == TRUE, weighted.mean(obez, w)], 1), 0.05)
    ekle(paste0("TSA ", d$dalga, " FERTFAKTOR toplamı (milyon)"), d$fert_toplam_milyon, bi$fertfaktor_toplam_milyon, 0.05)
    if (!is.na(d$ikiz)) ekle(paste0("TSA ", d$dalga, " turkce = english md5"), "TRUE", as.character(bi$ikiz_md5_ayni))
  }
  kk <- rbindlist(k); kk[, grup := "TSA"]
  kk
}

eksik_ozet <- function(v) {
  v[, .(kadin_1549 = .N, boy_eksik = sum(eksik_boy), boy_998 = sum(boy_ham == 998, na.rm = TRUE), boy_999 = sum(boy_ham == 999, na.rm = TRUE),
        kilo_eksik = sum(eksik_kilo), kilo_998 = sum(kilo_ham == 998, na.rm = TRUE), kilo_999 = sum(kilo_ham == 999, na.rm = TRUE),
        boy_veya_kilo_eksik = sum(eksik_boy | eksik_kilo), aralik_disi = sum(!eksik_boy & !eksik_kilo & !gecerli), gecerli = sum(gecerli),
        eksik_pay = 100 * mean(eksik_boy | eksik_kilo), egitim_eslenmeyen = sum(is.na(egitim3))), by = dalga]
}

tsa_tasarim <- function(vi, sutun_gecerli = "gecerli") {
  vi <- copy(vi)
  vi[, sec := get(sutun_gecerli)]
  ds <- svydesign(ids = ~hane, weights = ~w, data = vi)
  subset(ds, sec)
}

tsa_kestirim <- function(t) {
  v <- t$veri
  hucre <- list(); std <- list(); koh <- list(); bes <- list(); sinirsiz <- list(); egt <- list()
  for (y in TSA_DALGA$dalga) {
    vi <- v[dalga == y]
    ds <- tsa_tasarim(vi)
    a <- svyby(~obez + bki, ~yas_grup, ds, svymean, vartype = "se", keep.var = TRUE)
    n <- vi[gecerli == TRUE, .(n = .N), by = yas_grup]
    a <- merge(as.data.table(a), n, by = "yas_grup")
    a[, dalga := y]
    hucre[[length(hucre) + 1L]] <- a
    dss <- svystandardize(ds, by = ~yas_grup, over = ~1, population = WHO_STD)
    m <- svymean(~obez, dss)
    std[[length(std) + 1L]] <- data.table(dalga = y, obez_std = coef(m)[[1]], se = SE(m)[[1]], n = vi[, sum(gecerli)])
    ds2 <- tsa_tasarim(vi, "gecerli_sinirsiz")
    m2 <- svymean(~obez, svystandardize(ds2, by = ~yas_grup, over = ~1, population = WHO_STD))
    sinirsiz[[length(sinirsiz) + 1L]] <- data.table(dalga = y, obez_std_sinirsiz = coef(m2)[[1]], se = SE(m2)[[1]], n = vi[, sum(gecerli_sinirsiz)])
    k <- svyby(~obez, ~kohort, subset(ds, !is.na(kohort)), svymean, vartype = "se")
    kn <- vi[gecerli == TRUE & !is.na(kohort), .(n = .N, yas_ort = mean(yas)), by = kohort]
    koh[[length(koh) + 1L]] <- merge(as.data.table(k), kn, by = "kohort")[, dalga := y]
    e <- svyby(~I(egitim3 == 1) + I(egitim3 == 2) + I(egitim3 == 3), ~dalga, subset(ds, !is.na(egitim3)), svymean, vartype = "se")
    egt[[length(egt) + 1L]] <- as.data.table(e)
    if (y >= 2014L) {
      dsf <- svydesign(ids = ~hane, weights = ~w, data = vi)
      mf <- svymean(~meyve_gunluk + sebze_gunluk, dsf, na.rm = TRUE)
      bes[[length(bes) + 1L]] <- data.table(dalga = y, meyve_gunluk = coef(mf)[[1]], meyve_se = SE(mf)[[1]], sebze_gunluk = coef(mf)[[2]], sebze_se = SE(mf)[[2]],
                                            n = vi[!is.na(meyve_gunluk) & !is.na(sebze_gunluk), .N], porsiyon_kodu_tutarli = vi[, mean(porsiyon_kodu_tutarli, na.rm = TRUE)])
    }
  }
  hucre <- rbindlist(hucre)
  setnames(hucre, c("yas_grup", "obez", "bki", "se.obez", "se.bki", "n", "dalga"))
  hucre[, isaret := fifelse(n < 20, "gizli", fifelse(n <= 50, "işaretli", ""))]
  koh <- rbindlist(koh)
  setnames(koh, c("kohort", "obez", "se", "n", "yas_ort", "dalga"))
  koh[, isaret := fifelse(n < 20, "gizli", fifelse(n <= 50, "işaretli", ""))]
  koh[n < 20, `:=`(obez = NA_real_, se = NA_real_)]
  egt <- rbindlist(egt)
  list(hucre = hucre, std = rbindlist(std), sinirsiz = rbindlist(sinirsiz), kohort = koh, besin = rbindlist(bes), egitim = egt)
}

eksik_karsilastirma_2008 <- function(v) {
  vi <- v[dalga == 2008L]
  vi[, grup := fifelse(eksik_boy | eksik_kilo, "eksik", "tam")]
  a <- vi[, .(n = .N, yas_ort = weighted.mean(yas, w), egitim_ilkokul_ve_alti = weighted.mean(egitim3 == 1, w, na.rm = TRUE), egitim_orta = weighted.mean(egitim3 == 2, w, na.rm = TRUE), egitim_yuksek = weighted.mean(egitim3 == 3, w, na.rm = TRUE)), by = grup]
  ya <- dcast(vi[, .(n = .N), by = .(grup, yas_grup)], yas_grup ~ grup, value.var = "n")
  list(ozet = a, yas = ya)
}
