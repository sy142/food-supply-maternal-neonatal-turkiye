FAO_KALEM <- data.table(
  seri = c("DES", "ASP", "FV_meyve", "FV_sebze", "SFE_seker", "SFE_bitkiselyag", "SFE_hayvansalyag", "PUL", "CER", "TOPLAM"),
  item_code = c(2901L, 2941L, 2919L, 2918L, 2909L, 2914L, 2946L, 2911L, 2905L, 2901L),
  element_code = c(664L, 674L, 645L, 645L, 664L, 664L, 664L, 645L, 664L, 664L),
  birim = c("kcal/cap/d", "g/cap/d", "kg/cap/yr", "kg/cap/yr", "kcal/cap/d", "kcal/cap/d", "kcal/cap/d", "kg/cap/yr", "kcal/cap/d", "kcal/cap/d"))

fao_seriler <- function() {
  yeni <- fread(file.path(VERI, "fao_fbs_tr.csv"), encoding = "UTF-8")
  eski <- fread(file.path(VERI, "fao_fbsh_tr.csv"), encoding = "UTF-8")
  al <- function(d, yontem) {
    out <- merge(FAO_KALEM, d[, .(item_code = `Item Code`, item = Item, element_code = `Element Code`, element = Element, unit = Unit, yil = Year, deger = Value, flag = Flag)], by = c("item_code", "element_code"), allow.cartesian = TRUE)
    out[, yontem := yontem]
    out
  }
  k <- rbind(al(yeni, "FBS"), al(eski, "FBSH"), fill = TRUE)
  esleme <- unique(k[, .(seri, item_code, element_code, yontem, item, element, unit)])
  fwrite(esleme, file.path(EKSONUC, "fao_kalem_eslemesi.csv"), bom = TRUE)
  g <- dcast(k, yontem + yil ~ seri, value.var = "deger")
  g[, `:=`(
    DES = DES,
    ASP = ASP,
    FV = (FV_meyve + FV_sebze) * 1000 / 365,
    SFE = (SFE_seker + SFE_bitkiselyag + SFE_hayvansalyag) / TOPLAM * 100,
    PUL = PUL * 1000 / 365,
    CER = CER / TOPLAM * 100)]
  g <- g[, .(yontem, yil, DES, ASP, FV, SFE, PUL, CER)]
  cak <- 2010:2013
  oranlar <- rbindlist(lapply(c("DES", "ASP", "FV", "SFE", "PUL", "CER"), function(s) {
    a <- g[yontem == "FBS" & yil %in% cak, c("yil", s), with = FALSE]
    b <- g[yontem == "FBSH" & yil %in% cak, c("yil", s), with = FALSE]
    m <- merge(a, b, by = "yil", suffixes = c("_yeni", "_eski"))
    setnames(m, c("yil", "yeni", "eski"))
    m[, `:=`(seri = s, oran = yeni / eski, fark = yeni - eski)]
    m
  }))
  r <- oranlar[, .(r = mean(oran), r_min = min(oran), r_max = max(oran), ort_fark = mean(fark)), by = seri]
  fwrite(oranlar, file.path(EKSONUC, "fbs_cakisma_yillari.csv"), bom = TRUE)
  fwrite(r, file.path(EKSONUC, "fbs_birlestirme_oranlari.csv"), bom = TRUE)
  birles <- data.table(yil = YILLAR)
  olceksiz <- data.table(yil = YILLAR)
  sadece_eski <- data.table(yil = 1990:2013)
  for (s in c("DES", "ASP", "FV", "SFE", "PUL", "CER")) {
    rr <- r[seri == s, r]
    e <- g[yontem == "FBSH", c("yil", s), with = FALSE]
    y <- g[yontem == "FBS", c("yil", s), with = FALSE]
    v <- c(e[yil %in% 1990:2009][[s]] * rr, y[yil %in% 2010:2023][[s]])
    birles[[s]] <- v
    olceksiz[[s]] <- c(e[yil %in% 1990:2009][[s]], y[yil %in% 2010:2023][[s]])
    sadece_eski[[s]] <- e[yil %in% 1990:2013][[s]]
  }
  list(birles = birles, olceksiz = olceksiz, sadece_eski = sadece_eski, oranlar = r, cakisma = oranlar, ham = g, esleme = esleme)
}

wb_oku <- function(kod) {
  w <- fromJSON(file.path(INDIRILEN, paste0("wb_", kod, "_TUR.json")))[[2]]
  data.table(yil = as.integer(w$date), deger = as.numeric(w$value))[!is.na(deger)][order(yil)]
}

dis_seriler <- function() {
  di <- fread(file.path(VERI, "wpp_di_tr.csv"))[Variant == "Medium" & Time %in% YILLAR, .(yil = Time, LB = Births * 1000, TFR_WPP = TFR)]
  fa <- fread(file.path(VERI, "wpp_fa5_tr.csv"))[Variant == "Medium" & Time %in% YILLAR, .(yil = Time, yas = AgeGrp, ASFR, dogum = Births * 1000)]
  n <- fread(file.path(INDIRILEN, "NCD_RisC_Nature_2026_BMI_age_standardised_country.csv"), encoding = "UTF-8")
  nm <- names(n)
  ob <- nm[grepl("BMI>=30", nm, fixed = TRUE)]
  obf <- n[ISO == "TUR" & Sex == "Women", .(yil = Year, OBF = get(ob[1]) * 100, OBF_alt = get(ob[grepl("lower", ob)]) * 100, OBF_ust = get(ob[grepl("upper", ob)]) * 100)]
  obf2049 <- ncd_kadin_2049()
  gho <- as.data.table(fromJSON(file.path(INDIRILEN, "gho_NCD_BMI_30A_TUR.json"))$value)[Dim1 == "SEX_FMLE", .(yil = TimeDim, OBF_GHO = NumericValue, OBF_GHO_alt = Low, OBF_GHO_ust = High)]
  ane_g <- as.data.table(fromJSON(file.path(INDIRILEN, "gho_ANAEMIA_WRA_TUR.json"))$value)
  ane_g_ozet <- ane_g[, .N, by = .(Dim1, Dim2, Dim3)]
  fwrite(ane_g_ozet, file.path(DENETIM, "gho_anemi_boyutlari.csv"), bom = TRUE)
  ane_wb <- wb_oku("SH.ANM.ALLW.ZS")[, .(yil, ANE = deger)]
  gdp <- wb_oku("NY.GDP.PCAP.PP.KD")[, .(yil, GDP = deger)]
  tfr <- wb_oku("SP.DYN.TFRT.IN")[, .(yil, TFR = deger)]
  che <- wb_oku("SH.XPD.CHEX.PP.CD")[, .(yil, CHE = deger)]
  nmr <- wb_oku("SH.DYN.NMRT")[, .(yil, NMR = deger)]
  mmr <- wb_oku("SH.STA.MMRT")[, .(yil, MMR = deger)]
  e <- fromJSON(file.path(INDIRILEN, "eurostat_demo_gind_LBIRTH_TR.json"))
  ix <- unlist(e$dimension$time$category$index)
  ev <- unlist(e$value)
  eu <- data.table(yil = as.integer(names(ix)), idx = as.integer(ix))
  eu[, LB_TUIK := as.numeric(ev[as.character(idx)])]
  eu <- eu[!is.na(LB_TUIK), .(yil, LB_TUIK)]
  list(di = di, fa = fa, obf = obf, obf2049 = obf2049, gho = gho, ane_wb = ane_wb, ane_gho = ane_g, gdp = gdp, tfr = tfr, che = che, nmr = nmr, mmr = mmr, lb_tuik = eu)
}

NCD_2049_YAS <- c("20-24", "25-29", "30-34", "35-39", "40-44", "45-49")

ncd_kadin_2049 <- function() {
  hedef <- file.path(VERI, "ncd_kadin_yas_tr.csv")
  zipf <- file.path(INDIRILEN, "NCD_RisC_Nature_2026_BMI_female_age_specific_country.zip")
  if (!file.exists(hedef) || file.mtime(hedef) < file.mtime(zipf)) {
    ad <- utils::unzip(zipf, list = TRUE)$Name[1]
    utils::unzip(zipf, files = ad, exdir = ONBELLEK, overwrite = TRUE)
    ham <- fread(file.path(ONBELLEK, ad), encoding = "UTF-8")
    unlink(file.path(ONBELLEK, ad))
    setnames(ham, 1L, "Year")
    fwrite(ham[ISO == "TUR"], hedef, bom = TRUE)
  }
  x <- fread(hedef, encoding = "UTF-8")
  ob <- names(x)[grepl("BMI>=30", names(x), fixed = TRUE) & !grepl("interval", names(x), fixed = TRUE)]
  agr <- WHO_STD[gsub("-", "–", NCD_2049_YAS)]
  agr <- setNames(agr / sum(agr), NCD_2049_YAS)
  a <- x[`Age group` %in% NCD_2049_YAS & Year %in% YILLAR, .(yil = Year, yas = `Age group`, p = get(ob))]
  if (a[, .N, by = yil][N != length(NCD_2049_YAS), .N] > 0) stop("NCD-RisC 20–49 yaş grupları eksik")
  a[, w := agr[yas]]
  list(seri = a[, .(OBF2049 = 100 * sum(p * w)), by = yil][order(yil)], yas = a)
}

ncd_yas_kontrol <- function() {
  x <- fread(file.path(VERI, "ncd_kadin_yas_tr.csv"), encoding = "UTF-8")
  ob <- names(x)[grepl("BMI>=30", names(x), fixed = TRUE) & !grepl("interval", names(x), fixed = TRUE)]
  who <- c("18-19" = 0.4 * 8470, "20-24" = 8220, "25-29" = 7930, "30-34" = 7610, "35-39" = 7150, "40-44" = 6590, "45-49" = 6040, "50-54" = 5370, "55-59" = 4550,
           "60-64" = 3720, "65-69" = 2960, "70-74" = 2210, "75-79" = 1520, "80-84" = 910, "85plus" = 635)
  std <- function(yaslar) x[`Age group` %in% yaslar & Year %in% YILLAR, .(v = 100 * sum(get(ob) * who[`Age group`]) / sum(who[`Age group`])), by = .(yil = Year)]
  a20 <- std(setdiff(names(who), "18-19")); a18 <- std(names(who))
  n <- fread(file.path(INDIRILEN, "NCD_RisC_Nature_2026_BMI_age_standardised_country.csv"), encoding = "UTF-8")
  obs <- names(n)[grepl("BMI>=30", names(n), fixed = TRUE) & !grepl("interval", names(n), fixed = TRUE)]
  r <- n[ISO == "TUR" & Sex == "Women" & Year %in% YILLAR, .(yil = Year, OBF = 100 * get(obs))]
  m <- merge(merge(r, a20[, .(yil, std_20arti = v)], by = "yil"), a18[, .(yil, std_18arti = v)], by = "yil")
  m[, `:=`(fark_20arti = std_20arti - OBF, fark_18arti = std_18arti - OBF)]
  m[]
}

gbd_seri <- function(g, dosya, olcu, yas, metrik, cins = NULL, neden = NULL) {
  x <- g[kaynak_dosya == dosya & measure_name == olcu & age_name == yas & metric_name == metrik]
  if (!is.null(cins)) x <- x[sex_name == cins]
  if (!is.null(neden)) x <- x[cause_name == neden]
  if (anyDuplicated(x$year)) stop("GBD seri süzgeci tekil değil: ", dosya, " ", olcu, " ", yas, " ", metrik)
  x[order(year), .(yil = year, val, lower, upper)]
}

seri_kur <- function(g, fao, dis) {
  s <- data.table(yil = YILLAR)
  s <- merge(s, fao$birles, by = "yil", all.x = TRUE)
  s <- merge(s, dis$di, by = "yil", all.x = TRUE)
  ekle_gbd <- function(kod, x, olcek, payda = TRUE) {
    m <- merge(s[, .(yil, LB)], x, by = "yil", all.x = TRUE)
    bol <- if (payda) m$LB else 1
    s[, (kod) := olcek * m$val / bol]
    s[, (paste0(kod, "_alt")) := olcek * m$lower / bol]
    s[, (paste0(kod, "_ust")) := olcek * m$upper / bol]
    s[, (paste0(kod, "_sayi")) := m$val]
  }
  ekle_gbd("HDP", gbd_seri(g, "gbd_htn_pi.csv", "Incidence", "All ages", "Number", "Female"), 1000)
  ekle_gbd("MH", gbd_seri(g, "gbd_hem_pi.csv", "Incidence", "All ages", "Number", "Female"), 1000)
  ekle_gbd("NEO", gbd_seri(g, "gbd_neonatal_dd.csv", "Deaths", "All ages", "Number", "Both"), 1000)
  ekle_gbd("PTB", gbd_seri(g, "gbd_preterm_dd.csv", "Deaths", "All ages", "Number", "Both"), 1000)
  ekle_gbd("ENC", gbd_seri(g, "gbd_enceph-dd.csv", "Deaths", "All ages", "Number", "Both"), 1000)
  ekle_gbd("MD", gbd_seri(g, "gbd_matdis_pi.csv", "Incidence", "All ages", "Number", "Female"), 1000)
  ekle_gbd("HDPd", gbd_seri(g, "gbd_htn_dd.csv", "Deaths", "All ages", "Number", "Female"), 1e5)
  ekle_gbd("MHd", gbd_seri(g, "gbd_hem_dd.csv", "Deaths", "All ages", "Number", "Female"), 1e5)
  ekle_gbd("MDd", gbd_seri(g, "gbd_matdis_dd_tr.csv", "Deaths", "All ages", "Number", "Female"), 1e5)
  ekle_gbd("NEO28", gbd_seri(g, "gbd_neonatal_yas_tr.csv", "Deaths", "<28 days", "Number", "Both", "Neonatal disorders"), 1000)
  ekle_gbd("PTB28", gbd_seri(g, "gbd_neonatal_yas_tr.csv", "Deaths", "<28 days", "Number", "Both", "Neonatal preterm birth"), 1000)
  ekle_gbd("PRO", gbd_seri(g, "gbd_prolapse_pi.csv", "Prevalence", "Age-standardized", "Rate", "Female"), 1, payda = FALSE)
  ekle_gbd("HDPr", gbd_seri(g, "gbd_htn_pi.csv", "Incidence", "Age-standardized", "Rate", "Female"), 1, payda = FALSE)
  ekle_gbd("MHr", gbd_seri(g, "gbd_hem_pi.csv", "Incidence", "Age-standardized", "Rate", "Female"), 1, payda = FALSE)
  ekle_gbd("NEOr", gbd_seri(g, "gbd_neonatal_dd.csv", "Deaths", "Age-standardized", "Rate", "Both"), 1, payda = FALSE)
  ekle_gbd("PTBr", gbd_seri(g, "gbd_preterm_dd.csv", "Deaths", "Age-standardized", "Rate", "Both"), 1, payda = FALSE)
  for (k in list(dis$obf, dis$obf2049$seri, dis$ane_wb, dis$gdp, dis$tfr, dis$che, dis$nmr, dis$mmr, dis$lb_tuik, dis$gho)) s <- merge(s, k, by = "yil", all.x = TRUE)
  for (v in c("HDP", "MH", "NEO", "PTB")) s[, (paste0(v, "t")) := 1000 * get(paste0(v, "_sayi")) / LB_TUIK]
  sev <- g[kaynak_dosya == "gbd_sev_tr.csv" & age_name == "15-49 years", .(yil = year, ad = fifelse(cause_name == "High body-mass index", "SEV_BMI", "SEV_FE"), val, lower, upper)]
  sev <- dcast(sev, yil ~ ad, value.var = c("val", "lower", "upper"))
  setnames(sev, sub("^val_", "", names(sev)))
  s <- merge(s, sev, by = "yil", all.x = TRUE)
  setorder(s, yil)
  s[, `:=`(lnDES = log(DES), lnASP = log(ASP), lnFV = log(FV), lnGDP = log(GDP), lnTFR = log(TFR), lnCHE = log(CHE),
           lnHDP = log(HDP), lnMH = log(MH), lnNEO = log(NEO), lnPTB = log(PTB), lnENC = log(ENC), lnMD = log(MD),
           lnHDPd = log(HDPd), lnMHd = log(MHd), lnMDd = log(MDd), lnNEO28 = log(NEO28), lnPTB28 = log(PTB28), lnPRO = log(PRO),
           lnHDPr = log(HDPr), lnMHr = log(MHr), lnNEOr = log(NEOr), lnPTBr = log(PTBr), lnNMR = log(NMR), lnMMR = log(MMR),
           lgOBF = qlogis(OBF / 100), lgANE = qlogis(ANE / 100), lgSFE = qlogis(SFE / 100),
           lgOBF2049 = qlogis(OBF2049 / 100), lnHDPt = log(HDPt), lnMHt = log(MHt), lnNEOt = log(NEOt), lnPTBt = log(PTBt))]
  s[]
}

lba_kur <- function(g, dis) {
  yas7 <- c("15-19", "20-24", "25-29", "30-34", "35-39", "40-44", "45-49")
  x <- g[kaynak_dosya == "gbd_yas_pi_tr.csv" & metric_name == "Number" & cause_name == "Maternal hypertensive disorders", .(yil = year, yas = sub(" years", "", age_name), sayi = val, alt = lower, ust = upper)]
  x <- x[yas %in% yas7]
  d <- dis$fa[yas %in% yas7]
  m <- merge(x, d, by = c("yil", "yas"), all.x = TRUE)
  if (m[is.na(dogum), .N] > 0) stop("Yaşa göre doğum eşleşmedi")
  m[, h := 1000 * sayi / dogum]
  m[, `:=`(h_alt = 1000 * alt / dogum, h_ust = 1000 * ust / dogum)]
  setorder(m, yas, yil)
  m[]
}
