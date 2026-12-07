if (basename(getwd()) == "Codes") setwd("..")
KAYNAKLAR <- file.path("Codes", c("r_yardimci.R", "indir.R", "r_dogrulama.R", "r_seriler.R", "r_tsa.R", "r_birimkok.R", "r_ty.R", "r_modeller.R", "r_ardl.R", "r_birimtest.R", "r_kopru.R"))
for (f in KAYNAKLAR) source(f, encoding = "UTF-8")
B_ANA <- as.integer(Sys.getenv("B_ANA", "10000"))
B_DUY <- as.integer(Sys.getenv("B_DUY", "5000"))
B_ARDL <- as.integer(Sys.getenv("B_ARDL", "5000"))
B_PANEL <- as.integer(Sys.getenv("B_PANEL", "9999"))
BT_TEKRAR <- as.integer(Sys.getenv("BT_TEKRAR", "1000"))
H_CEKILIS <- as.integer(Sys.getenv("H_CEKILIS", "1000"))
log_yaz("analiz.R başladı; işçi = ", ISCI, ", B_ANA = ", B_ANA, ", B_DUY = ", B_DUY, ", LS_TEKRAR = ", LS_TEKRAR)
set.seed(TOHUM)
kume_kur(ISCI, normalizePath(KAYNAKLAR, winslash = "/"))
options(warn = 1)

adim("Aşama 0: indirme ve doğrulama", {
  indir_hepsi()
  if (!file.exists(file.path(VERI, "fao_fbs_tr.csv"))) turkiye_suz()
  gbd0 <- asama0_gbd()
  G <- gbd0$gbd
  TSA <- tsa_hazirla()
  kapi_tsa <- tsa_kapi(TSA)
  ikiz19 <- tsa_2019_ikiz()
  b2_ana <- sort(round(TSA$veri[dalga == 2019L, kilo_ham / (boy_ham / 100)^2], 6))
  kapi_tsa <- rbind(kapi_tsa, data.table(buyukluk = "TSA 2019 turkce/english BKİ dağılımı aynı", beklenen = "TRUE", bulunan = as.character(identical(b2_ana, ikiz19$b2[[1]])), fark = NA_real_, gecti = identical(b2_ana, ikiz19$b2[[1]]), grup = "TSA"))
  kontrol <- rbind(gbd0$kontrol, kapi_tsa, fill = TRUE)
  fwrite(kontrol, file.path(SONUC, "dogrulama_kontrolleri.csv"), bom = TRUE)
  if (!all(kontrol$gecti)) stop("Aşama 0 kapısı geçilemedi: ", paste(kontrol[gecti == FALSE, buyukluk], collapse = "; "))
  fwrite(TSA$bilgi, file.path(DENETIM, "tsa_dosya_bilgisi.csv"), bom = TRUE)
  sayi_ekle("asama0.gbd_kontrol", sprintf("%d/%d", sum(gbd0$kontrol$gecti), nrow(gbd0$kontrol)))
  sayi_ekle("asama0.tsa_kontrol", sprintf("%d/%d", sum(kapi_tsa$gecti), nrow(kapi_tsa)))
  ik <- fread(file.path(GIRDI, "indirme_kaydi.csv"))
  for (i in seq_len(nrow(ik))) sayi_ekle(paste0("indirme.", ik$kod[i]), list(erisim_tarihi = ik$erisim_tarihi[i], surum = ik$surum[i], md5 = ik$md5[i]))
})

adim("Aşama 1: seriler", {
  FAO <- fao_seriler()
  DIS <- dis_seriler()
  S <- seri_kur(G, FAO, DIS)
  LBA <- lba_kur(G, DIS)
  fwrite(S, file.path(SONUC, "seriler.csv"), bom = TRUE)
  fwrite(LBA, file.path(EKSONUC, "yasa_ozgu_hdp_dogum_basina.csv"), bom = TRUE)
  lb_kars <- merge(S[, .(yil, LB_WPP = LB)], DIS$lb_tuik, by = "yil")[, fark_yuzde := 100 * (LB_WPP / LB_TUIK - 1)]
  fwrite(lb_kars, file.path(EKSONUC, "canli_dogum_wpp_tuik.csv"), bom = TRUE)
  sayi_ekle("seriler.canli_dogum_wpp_tuik_fark_yuzde", setNames(as.list(signif(lb_kars$fark_yuzde, 8)), lb_kars$yil))
  sayi_ekle("seriler.fbs_oranlari", setNames(as.list(signif(FAO$oranlar$r, 8)), FAO$oranlar$seri))
  ser_say <- c("DES", "ASP", "FV", "SFE", "OBF", "ANE", "HDP", "MH", "NEO", "PTB", "PRO", "GDP", "NMR", "MMR", "MDd", "NEO28", "PTB28", "HDPr", "NEOr", "PTBr", "TFR", "OBF2049", "HDPt", "NEOt", "PTBt")
  for (v in ser_say) {
    x <- S[!is.na(get(v)), .(yil, d = get(v))]
    sayi_ekle(paste0("seriler.duzey.", v), list(ilk_yil = x$yil[1], ilk = signif(x$d[1], 8), son_yil = x$yil[nrow(x)], son = signif(x$d[nrow(x)], 8),
                                                y2008 = if (2008L %in% x$yil) signif(x[yil == 2008L, d], 8) else NULL))
  }
  dt <- rbindlist(list(
    list("DES", "Dietary energy supply", "kcal/capita/day", "FAO FBS (2010–2023) + FBSH scaled (1990–2009)", "ln", "exposure"),
    list("SFE", "Share of energy from sugar and fats (sugar & sweeteners, vegetable oils, animal fats)", "% of DES", "FAO FBS/FBSH", "level (logit in sensitivity)", "exposure"),
    list("ASP", "Animal protein supply", "g/capita/day", "FAO FBS/FBSH", "ln", "exposure"),
    list("FV", "Fruit and vegetable supply", "g/capita/day", "FAO FBS/FBSH", "ln", "exposure"),
    list("OBF", "Obesity prevalence, women aged 20 years or older, age-standardized (BMI ≥ 30 kg/m²)", "%", "NCD-RisC 2026 (modeled)", "logit", "bridge"),
    list("OBF2049", "Obesity prevalence, women aged 20–49 years, age-standardized to the WHO standard population (BMI ≥ 30 kg/m²)", "%", "NCD-RisC 2026 age-specific estimates (modeled)", "logit", "bridge (sensitivity N)"),
    list("ANE", "Anemia prevalence, women 15–49 years", "%", "WHO GHO / World Bank (modeled)", "logit", "bridge"),
    list("HDP", "Maternal hypertensive disorders, modeled incident events per 1000 live births", "per 1000 LB", "GBD 2023 (modeled) / UN WPP 2024 births", "ln", "outcome"),
    list("MH", "Maternal hemorrhage, modeled incident events per 1000 live births", "per 1000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome"),
    list("NEO", "Deaths due to neonatal disorders (all ages) per 1000 live births", "per 1000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome"),
    list("PTB", "Deaths due to neonatal preterm birth (all ages) per 1000 live births", "per 1000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome"),
    list("HDPt/NEOt/PTBt", "HDP, NEO and PTB per 1000 TurkStat registered live births", "per 1000 LB", "GBD 2023 / TurkStat via Eurostat demo_gind", "ln", "outcome (sensitivity L1)"),
    list("PRO", "Genital prolapse prevalence, age-standardized", "per 100,000 women", "GBD 2023", "ln", "negative control"),
    list("GDP", "GDP per capita, PPP (constant 2021 international $)", "int. $", "World Bank WDI", "ln", "conditioning"),
    list("TFR", "Total fertility rate", "births per woman", "World Bank WDI", "ln", "conditioning (sensitivity)"),
    list("NMR", "Neonatal mortality rate", "per 1000 LB", "UN IGME via World Bank WDI (modeled)", "ln", "external outcome"),
    list("MMR", "Maternal mortality ratio", "per 100,000 LB", "MMEIG via World Bank WDI (modeled)", "ln", "external outcome"),
    list("MDd", "Maternal disorders deaths per 100,000 live births", "per 100,000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome (sensitivity A)"),
    list("NEO28", "Deaths due to neonatal disorders at <28 days per 1000 live births", "per 1000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome (sensitivity K)"),
    list("PTB28", "Deaths due to preterm birth at <28 days per 1000 live births", "per 1000 LB", "GBD 2023 / UN WPP 2024", "ln", "outcome (sensitivity K)"),
    list("HDPr/NEOr/PTBr", "Age-standardized GBD rates (HDPr per 100,000 women; NEOr and PTBr per 100,000 population)", "per 100,000", "GBD 2023", "ln", "outcome (sensitivity G)")))
  setnames(dt, c("kod", "tanim", "birim", "kaynak", "donusum", "rol"))
  dt <- rbind(dt, data.table(kod = "CHE", tanim = "Current health expenditure per capita, PPP (current international $)", birim = "int. $", kaynak = "World Bank WDI", donusum = "ln", rol = "conditioning (sensitivity F2)"))
  fwrite(dt, file.path(SONUC, "degisken_tanimlari.csv"), bom = TRUE)
  arrow::write_parquet(S, file.path(VERI, "seriler.parquet"))
  env <- rbindlist(lapply(c(ser_say, "CHE"), function(v) {
    x <- S[!is.na(get(v)), yil]
    kd0 <- if (v %in% c("HDPr", "NEOr", "PTBr")) "HDPr/NEOr/PTBr" else if (v %in% c("HDPt", "NEOt", "PTBt")) "HDPt/NEOt/PTBt" else v
    data.table(kod = v, ilk_yil = min(x), son_yil = max(x), yil_sayisi = length(x), eksik_ic_yillar = paste(setdiff(min(x):max(x), x), collapse = ";"),
               birim = dt[kod == kd0, birim], kaynak = dt[kod == kd0, kaynak])
  }))
  fwrite(env, file.path(DENETIM, "seri_envanteri.csv"), bom = TRUE)
  NCDK <- ncd_yas_kontrol()
  fwrite(NCDK, file.path(DENETIM, "ncd_obf_yas_kontrolu.csv"), bom = TRUE)
  sayi_ekle("ncd_obf_yas_kontrolu", list(en_buyuk_mutlak_fark_20arti = signif(max(abs(NCDK$fark_20arti)), 8), en_buyuk_mutlak_fark_18arti = signif(max(abs(NCDK$fark_18arti)), 8)))
  fwrite(DIS$obf2049$yas, file.path(EKSONUC, "ncd_kadin_20_49_yas.csv"), bom = TRUE)
  GHO_MODELDE <- any(grepl("GHO", unlist(lapply(c(MODELLER, lapply(duyarlilik_senaryolari(), `[[`, "m")), `[[`, "degiskenler"))))
  sayi_ekle("obf_gho_modelde", GHO_MODELDE)
  if (GHO_MODELDE) stop("GHO 18+ obezite serisi bir modele girmiş")
  rz <- function(d) { m <- median(d); s <- mad(d); if (s > 0) (d - m) / s else rep(0, length(d)) }
  sic <- rbind(S[!is.na(HDP)][order(yil), .(seri = "HDP per 1000 live births", yil = yil[-1], dln = diff(log(HDP)))],
               LBA[order(yas, yil), .(seri = paste0("HDP per 1000 births, age ", yas), yil = yil[-1], dln = diff(log(h))), by = yas][, yas := NULL])
  sic[, robust_z := rz(dln), by = seri]
  sic[, sicrama := abs(robust_z) > 3]
  fwrite(sic, file.path(DENETIM, "hdp_sicramalar.csv"), bom = TRUE)
  sayi_ekle("hdp_sicramalar", if (sic[sicrama == TRUE, .N]) split(sic[sicrama == TRUE, yil], sic[sicrama == TRUE, seri]) else list())
})

adim("Aşama 2: TSA ve köprü", {
  EST <- tsa_kestirim(TSA)
  eks <- eksik_ozet(TSA$veri)
  fwrite(eks, file.path(EKSONUC, "tsa_evren_akisi.csv"), bom = TRUE)
  fwrite(EST$hucre[, .(dalga, yas_grup, n, obez, se.obez, bki, se.bki, isaret)], file.path(EKSONUC, "tsa_yas_hucreleri.csv"), bom = TRUE)
  fwrite(EST$std, file.path(SONUC, "tsa_yasa_standardize.csv"), bom = TRUE)
  fwrite(EST$sinirsiz, file.path(EKSONUC, "tsa_sinirsiz_duyarlilik.csv"), bom = TRUE)
  fwrite(EST$kohort, file.path(EKSONUC, "tsa_kohort_hucreleri.csv"), bom = TRUE)
  fwrite(EST$besin, file.path(EKSONUC, "tsa_meyve_sebze.csv"), bom = TRUE)
  fwrite(EST$egitim, file.path(EKSONUC, "tsa_egitim_paylari.csv"), bom = TRUE)
  e08 <- eksik_karsilastirma_2008(TSA$veri)
  fwrite(e08$ozet, file.path(DENETIM, "tsa_2008_eksik_karsilastirma.csv"), bom = TRUE)
  tsa_kaydet_sozluk(TSA)
  KOPRU <- onbellek("kopru", list(EST, LBA, B_PANEL, TSA$bilgi$md5, md5_dosya(file.path(GIRDI, "kalibrasyon_olculmus.csv")), TOHUM,
                                  lapply(list(kopru_analizleri, kalibrasyon_uygula, kalibrasyon_capalari, tsa_bant, panel_kur, wild_kume, deaton_duzeltme), deparse)),
                    kopru_analizleri(TSA, EST, LBA, B_PANEL))
  TB <- tbsa_denetim(KOPRU$kal)
  fwrite(TB, file.path(DENETIM, "tbsa_kalibrasyon_denetimi.csv"), bom = TRUE)
  OBF_TSA <- merge(merge(EST$std[, .(yil = dalga, tsa_oz_bildirim = 100 * obez_std)], KOPRU$kal$std[, .(yil = dalga, tsa_kalibre = 100 * obez_std_kal, tsa_kalibre_alt = 100 * alt, tsa_kalibre_ust = 100 * ust)], by = "yil"),
                   S[, .(yil, OBF_NCDRisC = OBF)], by = "yil", all.x = TRUE)
  OBF_TSA[, `:=`(fark_kalibre_eksi_OBF = tsa_kalibre - OBF_NCDRisC, fark_oz_bildirim_eksi_OBF = tsa_oz_bildirim - OBF_NCDRisC)]
  w2049 <- WHO_STD[-1] / sum(WHO_STD[-1])
  TSA2049 <- KOPRU$kal$hucre[as.character(yas_grup) %in% names(w2049), .(tsa_kalibre_2049 = 100 * sum(p_kal * w2049[as.character(yas_grup)])), by = .(yil = dalga)]
  OBF_TSA <- merge(merge(OBF_TSA, TSA2049, by = "yil", all.x = TRUE), S[, .(yil, OBF2049_NCDRisC = OBF2049)], by = "yil", all.x = TRUE)
  OBF_TSA[, fark_kalibre2049_eksi_OBF2049 := tsa_kalibre_2049 - OBF2049_NCDRisC]
  sayi_ekle("tsa.obez_std_kalibre_2049", setNames(as.list(signif(TSA2049$tsa_kalibre_2049, 8)), TSA2049$yil))
  fwrite(OBF_TSA, file.path(DENETIM, "tsa_obf_tutarlilik.csv"), bom = TRUE)
  fwrite(KOPRU$kal$capalar, file.path(EKSONUC, "kalibrasyon_capalari.csv"), bom = TRUE)
  fwrite(KOPRU$kal$theta, file.path(EKSONUC, "kalibrasyon_katsayilari.csv"), bom = TRUE)
  fwrite(KOPRU$kal$std, file.path(SONUC, "tsa_kalibre_yasa_standardize.csv"), bom = TRUE)
  fwrite(KOPRU$kal$hucre[, .(dalga, yas_grup, n, obez, p_kal, p_kal_alt, p_kal_ust, p_kal_serbest, isaret)], file.path(EKSONUC, "tsa_kalibre_hucreler.csv"), bom = TRUE)
  fwrite(KOPRU$panel[, .(dalga, yas, kohort, n, h_ort, p_kal, obez, w_kal)], file.path(EKSONUC, "h6_panel_hucreleri.csv"), bom = TRUE)
  fwrite(KOPRU$ozet, file.path(SONUC, "h6_panel.csv"), bom = TRUE)
  sayi_ekle("tsa.kadin_1549", setNames(as.list(eks$kadin_1549), eks$dalga))
  sayi_ekle("tsa.gecerli", setNames(as.list(eks$gecerli), eks$dalga))
  sayi_ekle("tsa.eksik_pay", setNames(as.list(signif(eks$eksik_pay, 8)), eks$dalga))
  sayi_ekle("tsa.obez_std_kalibresiz", setNames(as.list(signif(100 * EST$std$obez_std, 8)), EST$std$dalga))
  sayi_ekle("tsa.obez_std_kalibre", setNames(as.list(signif(100 * KOPRU$kal$std$obez_std_kal, 8)), KOPRU$kal$std$dalga))
  sayi_ekle("kalibrasyon.theta", setNames(as.list(signif(KOPRU$kal$theta$theta, 8)), KOPRU$kal$theta$bant))
  sayi_ekle("kalibrasyon.phi_serbest", signif(KOPRU$kal$phi, 8))
  sayi_ekle("h6", lapply(split(KOPRU$ozet, KOPRU$ozet$analiz), function(r) as.list(r[, -1])))
  sayi_ekle("tsa.gizli_hucre", EST$hucre[n < 20, .N])
  sayi_ekle("tsa.isaretli_hucre", EST$hucre[n >= 20 & n <= 50, .N])
})

adim("Aşama 3: eğilimler, birim kök, kırılma", {
  SERILER <- intersect(gerekli_seriler(), names(S))
  EG <- betimleyici_egilim(S, c("DES", "SFE", "ASP", "FV", "OBF", "ANE", "HDP", "MH", "NEO", "PTB", "PRO", "GDP", "NMR", "MMR", "MDd", "NEO28", "PTB28"))
  fwrite(EG, file.path(SONUC, "egilimler.csv"), bom = TRUE)
  for (i in seq_len(nrow(EG))) sayi_ekle(paste0("egilim.", EG$seri[i]), as.list(EG[i, .(ilk_yil, son_yil, toplam_degisim_yuzde = signif(toplam_degisim_yuzde, 8), yillik_ort_degisim_yuzde = signif(yillik_ort_degisim_yuzde, 8), alt = signif(alt, 8), ust = signif(ust, 8))]))
  uz <- unique(c(vapply(SERILER, function(a) sum(!is.na(S[[a]])), integer(1)), 24L, 32L))
  for (N in uz[uz >= 17L]) for (mm in 1:2) { ls_kritik(N, "C", mm); ls_kritik(N - 1L, "A", mm); ls_kritik(N - 2L, "A", mm) }
  BK <- birim_kok_hepsi(S, SERILER)
  fwrite(BK, file.path(EKSONUC, "birim_kok.csv"), bom = TRUE)
  ozet <- unique(BK[, .(seri, karar_I, karar_gerekce, bp_kirilmalar)])
  fwrite(ozet, file.path(SONUC, "butunlesme_dereceleri.csv"), bom = TRUE)
  sayi_ekle("butunlesme", setNames(as.list(ozet$karar_I), ozet$seri))
  DUZ <- duzlestirme_benzetimi(as.integer(Sys.getenv("DUZ_TEKRAR", "200")))
  fwrite(DUZ, file.path(DENETIM, "duzlestirme_benzetimi.csv"), bom = TRUE)
  sayi_ekle("duzlestirme_benzetimi", lapply(split(DUZ, paste(DUZ$surec, DUZ$duzlestirme)), function(r) as.list(r[, .(I0, I1, I2, I2_ustu)])))
  kir <- BK[, .(seri, fark, sinama = "Zivot–Andrews (C)", istatistik = za, kritik5 = za_cv5, kirilma = as.character(za_kirilma))]
  kir <- rbind(kir,
               BK[, .(seri, fark, sinama = "Zivot–Andrews (A)", istatistik = za_A, kritik5 = za_A_cv5, kirilma = as.character(za_A_kirilma))],
               BK[, .(seri, fark, sinama = "Zivot–Andrews (B)", istatistik = za_B, kritik5 = za_B_cv5, kirilma = as.character(za_B_kirilma))],
               BK[, .(seri, fark, sinama = paste0("Lee–Strazicich (", ls_model, ", 1 kırılma)"), istatistik = ls1, kritik5 = ls1_cv5, kirilma = ls1_kirilma)],
               BK[, .(seri, fark, sinama = paste0("Lee–Strazicich (", ls_model, ", 2 kırılma)"), istatistik = ls2, kritik5 = ls2_cv5, kirilma = ls2_kirilma)],
               unique(BK[, .(seri, fark = 0L, sinama = "Bai–Perron (sup-F; BIC ile kırılma sayısı)", istatistik = bp_supF, kritik5 = NA_real_, kirilma = bp_kirilmalar)]))
  fwrite(kir, file.path(EKSONUC, "kirilma_testleri_seri.csv"), bom = TRUE)
})

DENEME <- Sys.getenv("ANALIZ_DENEME") == "1"
if (DENEME) log_yaz("DENEME KİPİ: model serileri sentetik serilerle değiştirildi; sonuçlar gerçek değildir.")
adim("Aşama 4a: model belirleme ve kilit (MWALD öncesi)", {
  if (DENEME) S <- deneme_karistir(S)
  SC <- duyarlilik_senaryolari()
  varyant_bk <- list()
  S_VAR <- list(ana = S)
  for (tur in c("olceksiz", "eski", "hareketli")) {
    S_VAR[[tur]] <- seri_varyanti(S, FAO, tur)
    if (DENEME) S_VAR[[tur]] <- deneme_karistir(S_VAR[[tur]])
    ex <- intersect(c("lnDES", "SFE", "lnASP", "lnFV", "lgSFE"), names(S_VAR[[tur]]))
    varyant_bk[[tur]] <- rbind(BK[!seri %in% ex], birim_kok_hepsi(S_VAR[[tur]], ex), fill = TRUE)
  }
  FBS2010 <- rbindlist(lapply(c("ana", "olceksiz", "hareketli"), function(v) cbind(seriler = v, fbs2010_sinama(S_VAR[[v]]))))
  fwrite(FBS2010, file.path(EKSONUC, "fbs2010_sinamasi.csv"), bom = TRUE)
  FB_ANL <- lapply(split(FBS2010[bicim == "karar"], FBS2010[bicim == "karar"]$seriler), function(r) r[anlamli == TRUE, seri])
  sayi_ekle("fbs2010_sinamasi", lapply(split(FBS2010, FBS2010$seriler), function(r) lapply(split(r, r$bicim), function(q) setNames(lapply(seq_len(nrow(q)), function(j) list(theta = signif(q$theta[j], 8), t = signif(q$t[j], 8), p = signif(q$p[j], 8))), q$seri))))
  FB_KAR <- lapply(split(FBS2010[bicim == "karar", .(seriler, seri, t, p)], FBS2010[bicim == "karar"]$seriler), function(r) r[, .(seri, t, p)])
  FBS2010_ANLAMLI <- FB_ANL[["ana"]]
  FBS2010_KARAR <- FB_KAR[["ana"]]
  BEL <- belirle_hepsi(S, BK, MODELLER, "ana")
  BEL_DUY <- list()
  FBP <- list()
  for (i in seq_along(SC)) {
    z <- SC[[i]]
    bk_z <- if (z$seriler == "ana") BK else varyant_bk[[z$seriler]]
    FBS2010_ANLAMLI <- FB_ANL[[z$seriler]]
    FBS2010_KARAR <- if (is.null(FB_KAR[[z$seriler]])) FB_KAR[["ana"]][0] else FB_KAR[[z$seriler]]
    if (!is.null(z$m$pencere)) {
      bk_z <- pencere_birim_kok(S_VAR[[z$seriler]], z$seriler, z$m$degiskenler, z$m$pencere)
      fb <- if (z$seriler == "eski") list(anlamli = character(0), karar = FB_KAR[["ana"]][0], tablo = NULL) else pencere_fbs2010(S_VAR[[z$seriler]], z$m$pencere)
      FBS2010_ANLAMLI <- fb$anlamli; FBS2010_KARAR <- fb$karar
      if (!is.null(fb$tablo)) FBP[[paste(z$seriler, z$m$pencere[1], z$m$pencere[2])]] <- cbind(seriler = z$seriler, pencere = paste0(z$m$pencere[1], "–", z$m$pencere[2]), fb$tablo)
    }
    b <- model_belirle(S_VAR[[z$seriler]], z$m, bk_z, senaryo = z$kod, p_max = z$m$p_max, ek_kukla = z$ek_kukla, dmax_sinir = TRUE)
    b$beklenen <- z$m$beklenen; b$soru <- z$soru; b$seriler <- z$seriler; b$ters_yok <- z$kod != "N"
    BEL_DUY[[i]] <- b
  }
  FBS2010_ANLAMLI <- character(0); FBS2010_KARAR <- FB_KAR[["ana"]][0]
  BEL_BY <- list()
  for (e in 2016:2023) for (mm in c("M3", "NK5")) {
    m <- kopya_model(MODELLER[[mm]], pencere = c(1990L, e))
    bk_e <- pencere_birim_kok(S, "ana", m$degiskenler, m$pencere)
    ba <- model_belirle(S, m, bk_e, senaryo = sprintf("BYa_%d", e), p_max = m$p_max, dmax_sinir = TRUE)
    bb <- sabit_belirleme(S, m, m$pencere, sprintf("BYb_%d", e), bk_e)
    for (x in list(ba, bb)) {
      x$beklenen <- m$beklenen; x$ters_yok <- mm != "M3"; x$bitis <- e
      BEL_BY[[length(BEL_BY) + 1L]] <- x
    }
  }
  FBS2010_ANLAMLI <- FB_ANL[["ana"]]
  FBS2010_KARAR <- FB_KAR[["ana"]]
  BKP <- rbindlist(as.list(BK_PENCERE), fill = TRUE)
  setorder(BKP, seriler, pencere_bas, pencere_son, seri, fark)
  fwrite(BKP, file.path(EKSONUC, "birim_kok_pencere.csv"), bom = TRUE)
  if (length(FBP)) fwrite(rbindlist(FBP, fill = TRUE), file.path(EKSONUC, "fbs2010_pencere.csv"), bom = TRUE)
  URB_BEL <- lapply(c(M3 = "M3", NK5 = "NK5", M10 = "M10"), function(mm) urb_belirle(BEL[[mm]]))
  urb_tab <- rbindlist(lapply(URB_BEL, function(u) u$kokler[, .(model = u$model, fark_dereceleri = paste(sprintf("%s:%d", names(u$d), u$d), collapse = ", "), q, yon = fifelse(ters, "ters", "ileri"), sc = u$sc[q], secilen_q = u$q, kisitli_kok = kok, terimler = u$terimler, dusen_terimler = u$dusen)]))
  k1 <- belirleme_kilitle(c(BEL, BEL_BY), file.path(SONUC, "model_belirlemeleri.csv"), "ana")
  k2 <- belirleme_kilitle(BEL_DUY, file.path(EKSONUC, "model_belirlemeleri_duyarlilik.csv"), "duyarlılık")
  k3 <- tablo_kilitle(urb_tab, file.path(EKSONUC, "urb_belirlemeleri.csv"), "birim kökü dayatılmış bootstrap (D1 2.1)")
  fwrite(tani_tablosu(c(BEL, BEL_DUY, BEL_BY)), file.path(EKSONUC, "varsayim_sinamalari.csv"), bom = TRUE)
  ktm <- kirilma_tablosu(c(BEL, BEL_DUY, BEL_BY))
  fwrite(ktm, file.path(EKSONUC, "kirilma_testleri_model.csv"), bom = TRUE)
  fwrite(rbind(cbind(duzey = "seri", fread(file.path(EKSONUC, "kirilma_testleri_seri.csv"))), cbind(duzey = "model", ktm), fill = TRUE), file.path(EKSONUC, "kirilma_testleri.csv"), bom = TRUE)
  sayi_ekle("kilit", list(ana_md5 = k1$md5, ana_zaman = k1$zaman, duyarlilik_md5 = k2$md5, duyarlilik_zaman = k2$zaman, urb_md5 = k3$md5, urb_zaman = k3$zaman))
  saveRDS(list(BEL = BEL, BEL_DUY = BEL_DUY, BEL_BY = BEL_BY, URB_BEL = URB_BEL, S_VAR = S_VAR, varyant_bk = varyant_bk), file.path(VERI, "belirlemeler.rds"))
})

adim("Aşama 4b: bootstrap birim testleri", {
  KM <- kisit_matrisi_testi()
  BT <- bootstrap_birim_test(BT_TEKRAR, 499L)
  fwrite(rbind(KM[, .(senaryo = sinama, sonuc = as.character(sonuc), ayrinti)], BT[, .(senaryo, sonuc = sprintf("ret: asimptotik %.3f, bootstrap %.3f, wild %.3f", ret_asimptotik, ret_bootstrap, ret_wild), ayrinti = sprintf("tekrar %d, B %d, T %d, MC SE (bootstrap) %.4f, MC SE (wild) %.4f", tekrar, B, T, mc_se, mc_se_wild))]),
         file.path(DENETIM, "bootstrap_birim_test.csv"), bom = TRUE)
  fwrite(BT, file.path(DENETIM, "bootstrap_birim_test_ayrinti.csv"), bom = TRUE)
  sayi_ekle("bootstrap_birim_test", lapply(split(BT, BT$senaryo), function(r) as.list(r[, .(ret_asimptotik, ret_bootstrap, ret_wild, mc_se, mc_se_wild)])))
  SFB <- supf_boyut_testi(BT_TEKRAR)
  fwrite(SFB, file.path(DENETIM, "supf_boyut_testi.csv"), bom = TRUE)
  sayi_ekle("supf_boyut_testi", setNames(as.list(signif(SFB$ret, 8)), sub("^.*L = ", "L", SFB$senaryo)))
  CHB <- chow_boyut_testi(BT_TEKRAR)
  fwrite(CHB, file.path(DENETIM, "chow_boyut_testi.csv"), bom = TRUE)
  sayi_ekle("chow_boyut_testi", setNames(as.list(signif(CHB$ret, 8)), sub("^.*L = ", "L", CHB$senaryo)))
  FBB <- fbs2010_boyut_testi(2L * BT_TEKRAR)
  fwrite(FBB, file.path(DENETIM, "fbs2010_boyut_testi.csv"), bom = TRUE)
  sayi_ekle("fbs2010_boyut_testi", lapply(split(FBB, FBB$surec), function(r) setNames(as.list(signif(r$ret, 8)), r$bicim)))
  UBT <- urb_boyut_testi(BT_TEKRAR, 499L)
  fwrite(UBT$ozet, file.path(DENETIM, "urb_boyut_testi.csv"), bom = TRUE)
  fwrite(UBT$ham, file.path(DENETIM, "urb_boyut_testi_ham.csv"), bom = TRUE)
  sayi_ekle("urb_boyut_testi", lapply(as.list(UBT$ozet[, .(tekrar, B, T, ret_asimptotik, ret_bootstrap, ret_urb, uygulanabilir, kararsiz_pay, mc_se_bootstrap, mc_se_urb, q1, q2, q3, urb_olcutte)]), function(v) if (is.numeric(v)) signif(v, 8) else v))
})

adim("Aşama 4c: Toda–Yamamoto sınamaları", {
  fwrite(data.table(etiket = "MWALD başladı", dosya = NA_character_, md5 = NA_character_, kilit_zamani = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), mwald_hesaplandi_mi = TRUE), file.path(DENETIM, "belirleme_kilidi.csv"), append = TRUE)
  pilot_b <- BEL[["M7"]]
  t0 <- Sys.time(); invisible(ty_sinama(pilot_b, "S1", 500L, TOHUM + 1L)); sn500 <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  gorev_ana <- sinama_gorevleri(BEL, B_ANA, TOHUM + 100000L)
  gorev_duy <- sinama_gorevleri(BEL_DUY, B_DUY, TOHUM + 200000L, "S1", ters = TRUE)
  gorev_by <- sinama_gorevleri(BEL_BY, B_DUY, TOHUM + 400000L, "S1", ters = TRUE)
  toplam_tekrar <- length(gorev_ana) * B_ANA + (length(gorev_duy) + length(gorev_by)) * B_DUY
  butce <- data.table(pilot_model = "M7 (S1)", pilot_tekrar = 500L, pilot_saniye = round(sn500, 2), tekrar_basina_ms = round(1000 * sn500 / 500, 3),
                      gorev_ana = length(gorev_ana), gorev_duyarlilik = length(gorev_duy), toplam_tekrar = toplam_tekrar,
                      tahmini_dakika_tek_cekirdek = round(sn500 / 500 * toplam_tekrar / 60, 1), isci = ISCI, tahmini_dakika = round(sn500 / 500 * toplam_tekrar / 60 / ISCI, 1))
  fwrite(butce, file.path(LOGK, "pilot_butce.csv"), bom = TRUE)
  log_yaz("Pilot bütçe: ", butce$tahmini_dakika, " dk (", ISCI, " işçi)")
  TY_KOD <- lapply(list(ty_bootstrap, mwald_hesap, ty_sinama, var_tasarim), deparse)
  TY <- onbellek("ty_ana", list(gorev_ana, TY_KOD), sinamalari_kos(gorev_ana))
  TY <- holm_bh(TY)
  TY_DUY <- onbellek("ty_duyarlilik", list(gorev_duy, TY_KOD), sinamalari_kos(gorev_duy))
  TY_BY <- onbellek("ty_bitis_yili", list(gorev_by, TY_KOD), sinamalari_kos(gorev_by))
  BYB <- rbindlist(lapply(BEL_BY, function(b) data.table(model = b$model, senaryo = b$senaryo, belirleme = substr(b$senaryo, 3L, 3L), bitis = b$bitis, durum = b$durum, neden = b$neden %||% "",
                                                         T_bel = b$T %||% NA_integer_, kirilma_terimleri = if (identical(b$durum, "kestirildi") && nrow(b$S1$kukla)) paste(b$S1$kukla$ad, collapse = ", ") else if (identical(b$durum, "kestirildi")) "none" else NA_character_,
                                                         I_dereceleri = if (is.null(b$dI)) "" else paste(sprintf("%s:I(%s)", names(b$dI), b$dI), collapse = ", "))))
  BY_TAB <- merge(BYB, TY_BY[, .(model, senaryo, ters, yon, T, p, d_max, MWALD, sd, asimptotik_p, bootstrap_p, B, mc_se, kritik_95, dgp_kok, tani_ok, bootstrap_turu, belirleyici)], by = c("model", "senaryo"), all.x = TRUE)
  BY_TAB[, oran := MWALD / kritik_95]
  BY_TAB[is.na(ters), ters := FALSE]
  setorder(BY_TAB, belirleme, model, ters, bitis)
  fwrite(BY_TAB, file.path(EKSONUC, "m3_bitis_yili.csv"), bom = TRUE)
  for (i in which(!is.na(BY_TAB$MWALD))) {
    r <- BY_TAB[i]
    sayi_ekle(paste0("bitis_yili.", r$belirleme, ".", r$model, ".", if (r$ters) "ters" else "ileri", ".", r$bitis),
              list(T = r$T, p = r$p, d_max = r$d_max, MWALD = signif(r$MWALD, 8), sd = r$sd, asimptotik_p = signif(r$asimptotik_p, 8), bootstrap_p = signif(r$bootstrap_p, 8), B = r$B,
                   kritik_95 = signif(r$kritik_95, 8), oran = signif(r$oran, 8), dgp_kok = signif(r$dgp_kok, 8), tani_ok = r$tani_ok, kirilma_terimleri = r$kirilma_terimleri))
  }
  URB_GOREV <- list(list(m = "M3", ters = FALSE), list(m = "M3", ters = TRUE), list(m = "NK5", ters = FALSE), list(m = "M10", ters = FALSE))
  for (k in seq_along(URB_GOREV)) URB_GOREV[[k]]$tohum <- TOHUM + 300000L + as.integer(digest::digest2int(paste(URB_GOREV[[k]]$m, URB_GOREV[[k]]$ters))) %% 1000000L
  URB_KOD <- lapply(list(urb_sinama, urb_bootstrap, urb_fit, urb_tasarim, terim_donustur, terim_buda, mwald_hesap, var_tasarim), deparse)
  URB <- onbellek("urb", list(URB_GOREV, URB_BEL, lapply(URB_GOREV, function(g) BEL[[g$m]]$Ymat), B_DUY, URB_KOD),
                  rbindlist(parallel::parLapply(KUME, URB_GOREV, function(g, BEL, URB_BEL, B) cbind(urb_sinama(BEL[[g$m]], URB_BEL[[g$m]], g$ters, B, g$tohum), tohum = g$tohum), BEL = BEL[c("M3", "NK5", "M10")], URB_BEL = URB_BEL, B = B_DUY), fill = TRUE))
  URB <- merge(URB, TY[belirleme == "S1", .(model, ters, ana_bootstrap_p = bootstrap_p, ana_kritik_95 = kritik_95, ana_dgp_kok = dgp_kok)], by = c("model", "ters"), all.x = TRUE)
  fwrite(URB, file.path(EKSONUC, "urb_bootstrap.csv"), bom = TRUE)
  for (i in seq_len(nrow(URB))) {
    r <- URB[i]
    sayi_ekle(paste0("urb.", r$model, ".", if (r$ters) "ters" else "ileri"), list(q = r$q, fark_dereceleri = r$fark_dereceleri, dgp_kok = signif(r$dgp_kok, 8), durum = r$durum, MWALD = signif(r$MWALD, 8), asimptotik_p = signif(r$asimptotik_p, 8),
      bootstrap_p = if (is.null(r$bootstrap_p) || is.na(r$bootstrap_p)) NULL else signif(r$bootstrap_p, 8), B = if (is.null(r$B) || is.na(r$B)) NULL else r$B, mc_se = if (is.null(r$mc_se) || is.na(r$mc_se)) NULL else signif(r$mc_se, 8),
      kritik_95 = if (is.null(r$kritik_95) || is.na(r$kritik_95)) NULL else signif(r$kritik_95, 8), kritik_chi2_orani = if (is.null(r$kritik_chi2_orani) || is.na(r$kritik_chi2_orani)) NULL else signif(r$kritik_chi2_orani, 8),
      aralik_orani_medyan = if (is.null(r$aralik_orani_medyan) || is.na(r$aralik_orani_medyan)) NULL else signif(r$aralik_orani_medyan, 8), ana_bootstrap_p = signif(r$ana_bootstrap_p, 8)))
  }
  sc_bilgi <- rbindlist(lapply(BEL_DUY, function(b) data.table(model = b$model, senaryo = b$senaryo, Y = b$Y %||% NA_character_, soru = b$soru %||% "", durum = b$durum, neden = b$neden %||% "")))
  fwrite(TY, file.path(SONUC, "toda_yamamoto.csv"), bom = TRUE)
  fwrite(TY_DUY, file.path(EKSONUC, "duyarlilik_ty.csv"), bom = TRUE)
  fwrite(sc_bilgi, file.path(EKSONUC, "duyarlilik_senaryo_durumu.csv"), bom = TRUE)
  HU <- rbindlist(lapply(c("M3", "M4", "M5", "M7", "M8", "M9", "M10"), function(mm) {
    k <- TY[model == mm & senaryo == "ana" & belirleme == "S1" & ters == FALSE, kritik_95]
    if (!length(k)) return(NULL)
    gbd_belirsizlik(S, BEL[[mm]], k, H_CEKILIS)
  }))
  fwrite(HU, file.path(EKSONUC, "duyarlilik_H_gbd_belirsizligi.csv"), bom = TRUE)
  for (i in seq_len(nrow(TY))) {
    r <- TY[i]
    sayi_ekle(paste0("ty.", r$model, ".", r$belirleme, ".", if (r$ters) "ters" else "ileri"),
              list(T = r$T, p = r$p, d_max = r$d_max, MWALD = signif(r$MWALD, 8), sd = r$sd, asimptotik_p = signif(r$asimptotik_p, 8), bootstrap_p = signif(r$bootstrap_p, 8),
                   holm_p = if (is.na(r$holm_p)) NULL else signif(r$holm_p, 8), B = r$B, mc_se = signif(r$mc_se, 8), belirleyici = r$belirleyici, d_max_kurali = r$d_max_kurali,
                   kritik_95 = signif(r$kritik_95, 8), dgp_kok = signif(r$dgp_kok, 8), aralik_orani_medyan = signif(r$aralik_orani_medyan, 8), aralik_orani_p90 = signif(r$aralik_orani_p90, 8), tani_ok = r$tani_ok))
  }
})

adim("Aşama 5: ARDL", {
  ardl_modeller <- c("M1", "M2", "M3", "M4", "M5", "M7", "M8", "M9", "M10", "M11", "M12", "M13", "M14")
  gorevler <- list()
  for (mm in ardl_modeller) {
    kuk <- if (BEL[[mm]]$durum == "kestirildi") BEL[[mm]]$S1$kukla else NULL
    gorevler[[length(gorevler) + 1L]] <- list(m = MODELLER[[mm]], kuk = kuk, durum = 3L, mg = 2L, et = "ana")
    gorevler[[length(gorevler) + 1L]] <- list(m = MODELLER[[mm]], kuk = kuk, durum = 4L, mg = 2L, et = "Durum IV")
    gorevler[[length(gorevler) + 1L]] <- list(m = MODELLER[[mm]], kuk = kuk, durum = 3L, mg = 3L, et = "en büyük gecikme 3")
    if (!is.null(kuk) && nrow(kuk)) gorevler[[length(gorevler) + 1L]] <- list(m = MODELLER[[mm]], kuk = NULL, durum = 3L, mg = 2L, et = "kuklasız")
  }
  for (mm in c("M7", "M8")) {
    bK <- Filter(function(b) identical(b$senaryo, "K") && identical(b$model, mm) && identical(b$Y, "lnNEO28") && identical(b$durum, "kestirildi"), BEL_DUY)
    kukK <- if (length(bK)) bK[[1]]$S1$kukla else NULL
    gorevler[[length(gorevler) + 1L]] <- list(m = degistir(MODELLER[[mm]], "lnNEO", "lnNEO28"), kuk = kukK, durum = 3L, mg = 2L, et = "K (NEO28)")
  }
  f <- function(g, S, BK, B) ardl_tahmin(S, g$m, BK, kukla = g$kuk, durum_kod = g$durum, max_gecikme = g$mg, B = B, tohum = TOHUM + 81L + as.integer(digest::digest2int(paste(g$m$model, g$et))) %% 100000L, etiket = g$et)
  AR <- onbellek("ardl", list(gorevler, S, BK, B_ARDL, ARDL_R, TOHUM, lapply(list(ardl_tahmin, ardl_bootstrap_sinir, uecm_istatistik, ardl_kisa_donem, ardl_tanilar, ardl_uygunluk, ardl_veri, det_matris), deparse)),
                parallel::parLapply(KUME, gorevler, f, S = S, BK = BK, B = B_ARDL))
  ARDL_KD <- rbindlist(lapply(AR, `[[`, "kisa"), fill = TRUE)
  fwrite(ARDL_KD, file.path(EKSONUC, "ardl_kisa_donem.csv"), bom = TRUE)
  ARDL_OZ <- rbindlist(lapply(AR, `[[`, "ozet"), fill = TRUE)
  ARDL_TN <- rbindlist(lapply(AR, `[[`, "tanilar"), fill = TRUE)
  ardl_uyg <- ARDL_OZ[senaryo == "ana" & durum == "kestirildi", model]
  GH <- rbindlist(lapply(ardl_uyg, function(mm) {
    m <- MODELLER[[mm]]
    x <- ardl_veri(S, m)
    yv <- x[[make.names(m$Y)]]; X <- as.matrix(x[, make.names(c(m$X, m$kosul)), with = FALSE])
    rbindlist(lapply(c("C", "CS"), function(md) {
      g <- gregory_hansen(yv, X, md); k <- gh_kritik(length(yv), ncol(X), md)
      data.table(model = mm, gh_model = md, ADF_min = g$stat, kirilma_yili = x$yil[g$tb + 1L], kritik5 = k["cv5"], kritik10 = k["cv10"])
    }))
  }))
  fwrite(ARDL_OZ, file.path(SONUC, "ardl.csv"), bom = TRUE)
  fwrite(ARDL_TN, file.path(EKSONUC, "ardl_tanilari.csv"), bom = TRUE)
  fwrite(GH, file.path(EKSONUC, "gregory_hansen.csv"), bom = TRUE)
  for (i in which(ARDL_OZ$durum == "kestirildi")) {
    r <- ARDL_OZ[i]
    sayi_ekle(paste0("ardl.", r$model, ".", gsub("_+$", "", gsub("[^A-Za-z0-9]+", "_", chartr("çğıöşüÇĞİÖŞÜ", "cgiosuCGIOSU", r$senaryo)))), list(T = r$T, duzen = r$duzen, F = signif(r$F, 8), F_I0_5 = signif(r$F_I0_5, 8), F_I1_5 = signif(r$F_I1_5, 8), F_boot_p = signif(r$F_boot_p, 8),
      t = signif(r$t, 8), beta_LR = signif(r$beta_LR, 8), beta_LR_alt = signif(r$beta_LR_alt, 8), beta_LR_ust = signif(r$beta_LR_ust, 8), rho = signif(r$rho, 8),
      t_boot_p = signif(r$t_boot_p, 8), F_boot_kritik95 = signif(r$F_boot_kritik95, 8), F_p_kesin = signif(r$F_p_kesin, 8),
      F_boot_p_mcse = signif(r$F_boot_p_mcse, 8), t_boot_p_mcse = signif(r$t_boot_p_mcse, 8), beta_LR_se = signif(r$beta_LR_se, 8), rho_se = signif(r$rho_se, 8), esbutunlesme = r$esbutunlesme, tanilar_gecti = r$tanilar_gecti))
  }
})

adim("Aşama 6: hipotez sınıflaması", {
  HS <- hipotez_siniflama(TY, ARDL_OZ)
  fwrite(HS, file.path(SONUC, "hipotez_siniflamasi.csv"), bom = TRUE)
  sayi_ekle("hipotez", lapply(split(HS, HS$model), function(r) as.list(r[, .(sinif_uygulanabilir_kosullar, sinif_kati_okuma, k3_negatif_kontrol, negatif_kontrol_tanilar, negatif_kontrol_dgp_kok)])))
  saveRDS(list(S = S, LBA = LBA, BK = BK, EST = EST, KOPRU = KOPRU, TY = TY, TY_DUY = TY_DUY, TY_BY = TY_BY, BY_TAB = BY_TAB, URB = URB, ARDL_OZ = ARDL_OZ, ARDL_KD = ARDL_KD, GH = GH, HU = HU, HS = HS, EG = EG, FAO = FAO, TB = TB, OBF_TSA = OBF_TSA), file.path(VERI, "analiz_sonuclari.rds"))
})

adim("Çıktılar: tablolar, figür verileri, denklemler", {
  source("Codes/r_tablolar.R", encoding = "UTF-8")
  source("Codes/r_denklem.R", encoding = "UTF-8")
  tablolari_yaz()
  figur_verilerini_yaz()
  denklemleri_yaz()
  sayilar_yaz()
})

adim("Ortam kayıtları", {
  writeLines(capture.output(sessionInfo()), file.path(SONUC, "sessionInfo.txt"))
  pk <- c(urca = "birim kök ve durağanlık sınamaları (ADF, PP, KPSS, DF-GLS, Zivot–Andrews)", vars = "VAR kestirimi, gecikme seçimi, VAR tanıları",
          strucchange = "Bai–Perron, sup-F, Chow, OLS-CUSUM", ARDL = "ARDL kestirimi, sınır F ve t sınamaları, uzun dönem çarpanları", survey = "TSA ağırlıklı yaygınlık ve yaşa standardizasyon",
          fixest = "H6 yaş–dönem paneli", fwildclusterboot = "H6 karşılaştırma satırı (boottest)", lmtest = "ARDL tanıları (Breusch–Godfrey, Breusch–Pagan, RESET)", sandwich = "Newey–West standart hataları",
          data.table = "veri düzenleme (yardımcı)", arrow = "parquet okuma (yardımcı)", jsonlite = "JSON okuma ve sayilar.json (yardımcı)", digest = "önbellek anahtarı ve tohum türetme (yardımcı)",
          flextable = "tablo docx (yardımcı)", officer = "tablo docx (yardımcı)", openxlsx = "tablolar_tumu.xlsx (yardımcı)", curl = "açık verilerin indirilmesi (yardımcı)")
  out <- c("Analizde doğrudan rol oynayan ve yardımcı paketler. Bootstrap (Toda–Yamamoto, ARDL sınır testi, kümeli wild bootstrap) ve Lee–Strazicich, Gregory–Hansen kendi fonksiyonlarımızdır (Codes/r_ty.R, r_ardl.R, r_birimkok.R, r_kopru.R).", "")
  for (p in names(pk)) {
    out <- c(out, sprintf("== %s %s — %s", p, as.character(packageVersion(p)), pk[[p]]))
    out <- c(out, capture.output(print(citation(p), style = "text")), "")
  }
  out <- c(out, "== R", capture.output(print(citation(), style = "text")), "", "== GBD 2023 atıf metni (Sena Sayan/citation.txt)")
  ct <- file.path(GBD_KLASOR, "citation.txt")
  if (file.exists(ct)) out <- c(out, readLines(ct, warn = FALSE, encoding = "UTF-8"))
  writeLines(out, file.path(SONUC, "paket_atiflari.txt"), useBytes = TRUE)
  tryCatch(renv::snapshot(project = KOK, lockfile = file.path(KOK, "renv.lock"), packages = names(pk), prompt = FALSE, force = TRUE), error = function(e) log_yaz("renv.lock yazılamadı: ", conditionMessage(e)))
})
log_yaz("analiz.R bitti")
kume_kapat()
