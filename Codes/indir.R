suppressPackageStartupMessages({
  library(curl)
})

KAYIT_DOSYA <- file.path(GIRDI, "indirme_kaydi.csv")

kaynaklar <- rbindlist(list(
  list("FBS", "FAOSTAT Food Balances (2010-), bulk normalized", "https://bulks-faostat.fao.org/production/FoodBalanceSheets_E_All_Data_(Normalized).zip", "FoodBalanceSheets_E_All_Data_(Normalized).zip", "CC BY 4.0 (FAO Statistical Database Terms of Use)", "FAOSTAT FBS, DateUpdate datasets_E.json"),
  list("FBSH", "FAOSTAT Food Balances (-2013, old methodology and population), bulk normalized", "https://bulks-faostat.fao.org/production/FoodBalanceSheetsHistoric_E_All_Data_(Normalized).zip", "FoodBalanceSheetsHistoric_E_All_Data_(Normalized).zip", "CC BY 4.0 (FAO Statistical Database Terms of Use)", "FAOSTAT FBSH, DateUpdate datasets_E.json"),
  list("FAO_META", "FAOSTAT bulk dataset catalogue", "https://bulks-faostat.fao.org/production/datasets_E.json", "faostat_datasets_E.json", "CC BY 4.0 (FAO Statistical Database Terms of Use)", "katalog"),
  list("WPP_DI", "UN World Population Prospects 2024, Demographic Indicators (Medium)", "https://population.un.org/wpp/assets/Excel%20Files/1_Indicator%20(Standard)/CSV_FILES/WPP2024_Demographic_Indicators_Medium.csv.gz", "WPP2024_Demographic_Indicators_Medium.csv.gz", "CC BY 3.0 IGO", "WPP 2024"),
  list("WPP_FA5", "UN World Population Prospects 2024, Fertility by Age5", "https://population.un.org/wpp/assets/Excel%20Files/1_Indicator%20(Standard)/CSV_FILES/WPP2024_Fertility_by_Age5.csv.gz", "WPP2024_Fertility_by_Age5.csv.gz", "CC BY 3.0 IGO", "WPP 2024"),
  list("NCDRISC_AS", "NCD-RisC 2026 (Nature) adult BMI, age-standardised, country", "https://ncdrisc.org/downloads/bmi-2026/adult/NCD_RisC_Nature_2026_BMI_age_standardised_country.csv", "NCD_RisC_Nature_2026_BMI_age_standardised_country.csv", "NCD-RisC: atıfla serbest kullanım (ncdrisc.org)", "NCD-RisC 2026"),
  list("NCDRISC_FA", "NCD-RisC 2026 (Nature) adult BMI, female age-specific, country", "https://ncdrisc.org/downloads/bmi-2026/adult/NCD_RisC_Nature_2026_BMI_female_age_specific_country.zip", "NCD_RisC_Nature_2026_BMI_female_age_specific_country.zip", "NCD-RisC: atıfla serbest kullanım (ncdrisc.org)", "NCD-RisC 2026"),
  list("GHO_OBF", "WHO GHO NCD_BMI_30A (obesity, age-standardized, 18+), Türkiye", "https://ghoapi.azureedge.net/api/NCD_BMI_30A?$filter=SpatialDim%20eq%20%27TUR%27", "gho_NCD_BMI_30A_TUR.json", "CC BY-NC-SA 3.0 IGO (WHO)", "GHO OData API"),
  list("GHO_ANE", "WHO GHO NUTRITION_ANAEMIA_REPRODUCTIVEAGE_PREV, Türkiye", "https://ghoapi.azureedge.net/api/NUTRITION_ANAEMIA_REPRODUCTIVEAGE_PREV?$filter=SpatialDim%20eq%20%27TUR%27", "gho_ANAEMIA_WRA_TUR.json", "CC BY-NC-SA 3.0 IGO (WHO)", "GHO OData API"),
  list("WB_GDP", "World Bank WDI NY.GDP.PCAP.PP.KD, Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/NY.GDP.PCAP.PP.KD?format=json&per_page=200", "wb_NY.GDP.PCAP.PP.KD_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("WB_TFR", "World Bank WDI SP.DYN.TFRT.IN, Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/SP.DYN.TFRT.IN?format=json&per_page=200", "wb_SP.DYN.TFRT.IN_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("WB_CHE", "World Bank WDI SH.XPD.CHEX.PP.CD, Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/SH.XPD.CHEX.PP.CD?format=json&per_page=200", "wb_SH.XPD.CHEX.PP.CD_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("WB_NMR", "World Bank WDI SH.DYN.NMRT (UN IGME), Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/SH.DYN.NMRT?format=json&per_page=200", "wb_SH.DYN.NMRT_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("WB_MMR", "World Bank WDI SH.STA.MMRT (MMEIG), Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/SH.STA.MMRT?format=json&per_page=200", "wb_SH.STA.MMRT_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("WB_ANE", "World Bank WDI SH.ANM.ALLW.ZS, Türkiye", "https://api.worldbank.org/v2/country/TUR/indicator/SH.ANM.ALLW.ZS?format=json&per_page=200", "wb_SH.ANM.ALLW.ZS_TUR.json", "CC BY 4.0 (World Bank)", "WDI API v2"),
  list("EUROSTAT_LB", "Eurostat demo_gind LBIRTH (TurkStat registrations), Türkiye", "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/demo_gind?geo=TR&indic_de=LBIRTH&format=JSON&lang=EN", "eurostat_demo_gind_LBIRTH_TR.json", "CC BY 4.0 (Eurostat)", "Eurostat API 1.0")
), use.names = FALSE)
setnames(kaynaklar, c("kod", "aciklama", "url", "dosya", "lisans", "surum"))

indir_hepsi <- function() {
  kayit <- if (file.exists(KAYIT_DOSYA)) fread(KAYIT_DOSYA, encoding = "UTF-8", colClasses = "character") else data.table()
  h <- new_handle()
  handle_setopt(h, useragent = "Mozilla/5.0 (research data download; R curl)", connecttimeout = 60, low_speed_time = 120, low_speed_limit = 100)
  for (i in seq_len(nrow(kaynaklar))) {
    k <- kaynaklar[i]
    hedef <- file.path(INDIRILEN, k$dosya)
    if (file.exists(hedef) && file.size(hedef) > 0) {
      if (!nrow(kayit) || !(k$kod %in% kayit$kod)) {
        kayit <- rbind(kayit, data.table(kod = k$kod, kaynak = k$aciklama, url = k$url, dosya = k$dosya, erisim_tarihi = format(file.mtime(hedef), "%Y-%m-%d"), md5 = md5_dosya(hedef), bayt = as.character(file.size(hedef)), lisans = k$lisans, surum = k$surum), fill = TRUE)
      }
      next
    }
    ok <- FALSE
    for (deneme in 1:3) {
      ok <- tryCatch({
        curl_download(k$url, paste0(hedef, ".part"), handle = h, quiet = TRUE)
        file.rename(paste0(hedef, ".part"), hedef)
        TRUE
      }, error = function(e) { log_yaz("indirme hatası (", k$kod, ", deneme ", deneme, "): ", conditionMessage(e)); FALSE })
      if (ok) break
      Sys.sleep(5)
    }
    if (!ok) { log_yaz("İNDİRİLEMEDİ: ", k$kod); next }
    if (nrow(kayit)) kayit <- kayit[kod != k$kod]
    kayit <- rbind(kayit, data.table(kod = k$kod, kaynak = k$aciklama, url = k$url, dosya = k$dosya, erisim_tarihi = format(Sys.Date(), "%Y-%m-%d"), md5 = md5_dosya(hedef), bayt = as.character(file.size(hedef)), lisans = k$lisans, surum = k$surum), fill = TRUE)
    log_yaz("indirildi: ", k$kod, " (", round(file.size(hedef) / 1e6, 1), " MB)")
  }
  meta <- file.path(INDIRILEN, "faostat_datasets_E.json")
  if (file.exists(meta)) {
    j <- fromJSON(meta)$Datasets$Dataset
    j <- as.data.table(j)[DatasetCode %in% c("FBS", "FBSH")]
    for (r in seq_len(nrow(j))) kayit[kod == j$DatasetCode[r], surum := paste0("FAOSTAT ", j$DatasetCode[r], ", DateUpdate ", substr(j$DateUpdate[r], 1, 10))]
  }
  setorder(kayit, kod)
  fwrite(kayit, KAYIT_DOSYA, bom = TRUE)
  kayit
}

zip_satir_suz <- function(zipf, desen_icinde, ad_deseni, cikti, parca = 250000L) {
  icerik <- unzip(zipf, list = TRUE)$Name
  ad <- icerik[grepl(ad_deseni, icerik)][1]
  if (is.na(ad)) stop("zip içinde dosya yok: ", ad_deseni)
  con <- unz(zipf, ad, open = "rb")
  on.exit(close(con))
  baslik <- readLines(con, n = 1L, warn = FALSE)
  tut <- character(0)
  repeat {
    x <- readLines(con, n = parca, warn = FALSE)
    if (!length(x)) break
    tut <- c(tut, x[grepl(desen_icinde, x, perl = TRUE)])
  }
  writeLines(c(baslik, tut), cikti, useBytes = TRUE)
  invisible(length(tut))
}

gz_satir_suz <- function(gzf, desen_icinde, cikti, parca = 250000L) {
  con <- gzfile(gzf, open = "rb")
  on.exit(close(con))
  baslik <- readLines(con, n = 1L, warn = FALSE)
  tut <- character(0)
  repeat {
    x <- readLines(con, n = parca, warn = FALSE)
    if (!length(x)) break
    tut <- c(tut, x[grepl(desen_icinde, x, perl = TRUE)])
  }
  writeLines(c(baslik, tut), cikti, useBytes = TRUE)
  invisible(length(tut))
}

turkiye_suz <- function() {
  f1 <- file.path(VERI, "fao_fbs_tr.csv")
  if (!file.exists(f1)) zip_satir_suz(file.path(INDIRILEN, "FoodBalanceSheets_E_All_Data_(Normalized).zip"), "^\"?223\"?,", "Normalized\\).csv$", f1)
  f2 <- file.path(VERI, "fao_fbsh_tr.csv")
  if (!file.exists(f2)) zip_satir_suz(file.path(INDIRILEN, "FoodBalanceSheetsHistoric_E_All_Data_(Normalized).zip"), "^\"?223\"?,", "Normalized\\).csv$", f2)
  f3 <- file.path(VERI, "wpp_di_tr.csv")
  if (!file.exists(f3)) gz_satir_suz(file.path(INDIRILEN, "WPP2024_Demographic_Indicators_Medium.csv.gz"), ",TUR,", f3)
  f4 <- file.path(VERI, "wpp_fa5_tr.csv")
  if (!file.exists(f4)) gz_satir_suz(file.path(INDIRILEN, "WPP2024_Fertility_by_Age5.csv.gz"), ",TUR,", f4)
  invisible(TRUE)
}
