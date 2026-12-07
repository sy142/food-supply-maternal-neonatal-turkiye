mdl <- function(model, hipotez, aile, X, Y, kosul = NULL, beklenen = "+", p_max = P_MAX, T_min = NULL, pencere = NULL, ters_yok = FALSE) {
  list(model = model, hipotez = hipotez, aile = aile, X = X, Y = Y, degiskenler = unique(c(X, kosul, Y)), kosul = kosul,
       beklenen = beklenen, p_max = p_max, T_min = T_min, pencere = pencere, ters_yok = ters_yok)
}

MODELLER <- list(
  mdl("M1", "H1", "birincil", "lnDES", "lgOBF"),
  mdl("M2", "H1", "birincil", "SFE", "lgOBF"),
  mdl("M3", "H2", "birincil", "lgOBF", "lnHDP"),
  mdl("M4", "H3", "birincil", "lnDES", "lnHDP"),
  mdl("M5", "H3", "birincil", "SFE", "lnHDP"),
  mdl("M6a", "H3", "ikincil", "SFE", "lnHDP", kosul = "lgOBF"),
  mdl("M6b", "H3", "ikincil", c("SFE", "lgOBF"), "lnHDP", ters_yok = TRUE),
  mdl("M7", "H4", "birincil", "lnASP", "lnNEO", beklenen = "−"),
  mdl("M8", "H4", "birincil", "lnFV", "lnNEO", beklenen = "−"),
  mdl("M9", "H4", "birincil", "lnASP", "lnPTB", beklenen = "−"),
  mdl("M10", "H4", "birincil", "lnFV", "lnPTB", beklenen = "−"),
  mdl("M11", "H4", "ikincil", "lnASP", "lnNEO", kosul = "lnGDP", beklenen = "−"),
  mdl("M12", "H4", "ikincil", "lnFV", "lnNEO", kosul = "lnGDP", beklenen = "−"),
  mdl("M13", "H4", "ikincil", "lnASP", "lnPTB", kosul = "lnGDP", beklenen = "−"),
  mdl("M14", "H4", "ikincil", "lnFV", "lnPTB", kosul = "lnGDP", beklenen = "−"),
  mdl("M15", "H5", "keşifsel", "lnASP", "lgANE", beklenen = "−", p_max = 2L, T_min = 20L),
  mdl("M16", "H5", "keşifsel", "lgANE", "lnMH", p_max = 2L, T_min = 20L),
  mdl("M17", "H5", "keşifsel", "lgANE", "lnPTB", p_max = 2L, T_min = 20L),
  mdl("M19", "NK", "negatif", "lnDES", "lnPRO", beklenen = "yok"),
  mdl("M20", "NK", "negatif", "lnASP", "lnPRO", beklenen = "yok"),
  mdl("NK3", "NK", "negatif ek", "SFE", "lnPRO", beklenen = "yok"),
  mdl("NK4", "NK", "negatif ek", "lnFV", "lnPRO", beklenen = "yok"),
  mdl("NK5", "NK", "negatif ek", "lgOBF", "lnPRO", beklenen = "yok")
)
names(MODELLER) <- vapply(MODELLER, `[[`, "", "model")
BIRINCIL <- c("M1", "M2", "M3", "M4", "M5", "M7", "M8", "M9", "M10")
NK_ESLEME <- c(M1 = "M19", M2 = "NK3", M3 = "NK5", M4 = "M19", M5 = "NK3", M7 = "M20", M8 = "NK4", M9 = "M20", M10 = "NK4")

kopya_model <- function(m, ...) { a <- list(...); for (k in names(a)) m[[k]] <- a[[k]]; m$degiskenler <- unique(c(m$X, m$kosul, m$Y)); m }
degistir <- function(m, eski, yeni) {
  m$X[m$X == eski] <- yeni; m$Y[m$Y == eski] <- yeni
  if (!is.null(m$kosul)) m$kosul[m$kosul == eski] <- yeni
  m$degiskenler <- unique(c(m$X, m$kosul, m$Y)); m
}

duyarlilik_senaryolari <- function() {
  B <- MODELLER[BIRINCIL]
  gida <- c("M1", "M2", "M4", "M5", "M7", "M8", "M9", "M10")
  out <- list()
  ekle <- function(kod, soru, m, seriler = "ana", ek_kukla = NULL) out[[length(out) + 1L]] <<- list(kod = kod, soru = soru, m = m, seriler = seriler, ek_kukla = ek_kukla)
  for (k in c("M7", "M8")) ekle("A1", "External neonatal series (UN IGME NMR) in place of GBD", degistir(MODELLER[[k]], "lnNEO", "lnNMR"))
  for (x in c("lnDES", "SFE", "lgOBF")) {
    ekle("A2", "GBD maternal deaths per 100,000 live births (MDd), 2000–2023", mdl(paste0("A2_", x, "_MDd"), "A", "duyarlilik", x, "lnMDd", p_max = 2L, pencere = c(2000L, 2023L)))
    ekle("A2", "External maternal mortality ratio (MMEIG MMR), 2000–2023", mdl(paste0("A2_", x, "_MMR"), "A", "duyarlilik", x, "lnMMR", p_max = 2L, pencere = c(2000L, 2023L)))
  }
  du10 <- data.table(ad = "DU2010", tur = "DU", yil = 2010L, yil_son = 2010L)
  for (k in gida) ekle("B1", "Unscaled FAO series with a 2010 level-shift dummy", MODELLER[[k]], seriler = "olceksiz", ek_kukla = du10)
  for (k in gida) ekle("B2", "Old FBS methodology only, 1990–2013", kopya_model(MODELLER[[k]], pencere = c(1990L, 2013L)), seriler = "eski")
  for (k in c("M2", "M5")) ekle("B3", "Logit-transformed SFE", degistir(MODELLER[[k]], "SFE", "lgSFE"))
  for (k in BIRINCIL) ekle("C2", "Maximum lag p_max = 2", kopya_model(MODELLER[[k]], p_max = 2L))
  for (k in BIRINCIL) ekle("C4", "Maximum lag p_max = 4", kopya_model(MODELLER[[k]], p_max = 4L))
  for (k in BIRINCIL) ekle("D", "Window 1990–2019 (pre-COVID-19)", kopya_model(MODELLER[[k]], pencere = c(1990L, 2019L)))
  for (k in c("M1", "M2", "M3", "M4", "M5")) ekle("F", "Conditional on ln GDP", kopya_model(MODELLER[[k]], kosul = "lnGDP"))
  oran <- c(lnHDP = "lnHDPr", lnNEO = "lnNEOr", lnPTB = "lnPTBr")
  for (k in c("M3", "M4", "M5", "M7", "M8", "M9", "M10")) {
    y <- MODELLER[[k]]$Y
    ekle("G1", "Age-standardized GBD rate as outcome (maternal outcomes per 100,000 women, neonatal outcomes per 100,000 population)", degistir(MODELLER[[k]], y, oran[[y]]))
    ekle("G2", "Conditional on ln TFR", kopya_model(MODELLER[[k]], kosul = "lnTFR"))
  }
  for (k in c("M1", "M2", "M3", "M4", "M5")) ekle("F2", "Conditional on ln current health expenditure per capita (CHE), 2000–2022", kopya_model(MODELLER[[k]], kosul = "lnCHE", p_max = 2L, pencere = c(2000L, 2022L)))
  for (k in gida) ekle("I", "Trailing three-year moving average of exposures", kopya_model(MODELLER[[k]], sinir_ek = c("lnDES", "SFE", "lnASP", "lnFV"), pencere = c(1992L, 2023L)), seriler = "hareketli")
  for (k in c("M7", "M8", "M9", "M10")) {
    y <- MODELLER[[k]]$Y
    ekle("K", "GBD deaths at age <28 days (NEO28, PTB28)", degistir(MODELLER[[k]], y, paste0(y, "28")))
  }
  for (k in c("M3", "M4", "M5", "M7", "M8", "M9", "M10")) {
    y <- MODELLER[[k]]$Y
    ekle("L1", "TurkStat registered live births as denominator, 1995–2023", kopya_model(degistir(MODELLER[[k]], y, paste0(y, "t")), pencere = c(1995L, 2023L)))
  }
  for (k in c("M3", "M4", "M5", "M7", "M8", "M9", "M10")) ekle("L2", "UN WPP live births as denominator, 1995–2023", kopya_model(MODELLER[[k]], pencere = c(1995L, 2023L)))
  ekle("N", "Obesity in women aged 20–49 years (M3b)", mdl("M3b", "H2", "duyarlilik", "lgOBF2049", "lnHDP"))
  out
}

seri_varyanti <- function(s, fao, tur) {
  x <- copy(s)
  if (tur == "olceksiz") {
    o <- fao$olceksiz
    for (v in c("DES", "ASP", "FV", "SFE")) x[o, on = "yil", (v) := get(paste0("i.", v))]
  } else if (tur == "eski") {
    o <- fao$sadece_eski
    x <- x[yil <= 2013L]
    for (v in c("DES", "ASP", "FV", "SFE")) x[o, on = "yil", (v) := get(paste0("i.", v))]
  } else if (tur == "hareketli") {
    for (v in c("DES", "ASP", "FV", "SFE")) x[, (v) := frollmean(get(v), 3L, align = "right")]
  }
  x[, `:=`(lnDES = log(DES), lnASP = log(ASP), lnFV = log(FV), lgSFE = qlogis(SFE / 100))]
  x[]
}

gerekli_seriler <- function() {
  sc <- duyarlilik_senaryolari()
  unique(c(unlist(lapply(MODELLER, `[[`, "degiskenler")), unlist(lapply(sc, function(z) z$m$degiskenler)), "lgSFE"))
}

belirle_hepsi <- function(s, bk, modeller, senaryo = "ana", ek_kukla = NULL, sabit_p = NA_integer_) {
  lapply(modeller, function(m) {
    b <- model_belirle(s, m, bk, senaryo = senaryo, p_max = m$p_max, sabit_p = sabit_p, ek_kukla = ek_kukla, dmax_sinir = TRUE)
    b$beklenen <- m$beklenen; b$ters_yok <- m$ters_yok; b$kosul <- m$kosul
    b
  })
}

BK_PENCERE <- new.env()

pencere_birim_kok <- function(s, seriler_adi, degiskenler, pencere) {
  x <- s[complete.cases(s[, ..degiskenler]), c("yil", degiskenler), with = FALSE][yil %between% pencere]
  if (nrow(x) < 10L) return(data.table(seri = character(), fark = integer(), karar_I = integer()))
  a0 <- min(x$yil); a1 <- max(x$yil)
  rbindlist(lapply(degiskenler, function(a) {
    k <- paste(seriler_adi, a, a0, a1, sep = "|")
    if (is.null(BK_PENCERE[[k]])) {
      r <- tryCatch(birim_kok_seri(x[[a]], x$yil, a), error = function(e) data.table(seri = a, fark = 0L, T = nrow(x), karar_I = NA_integer_, karar_gerekce = paste0("hesaplanamadı: ", conditionMessage(e))))
      ad <- c("adf", "pp", "kpss", "dfgls", "za", "ls1", "ls2", "bp_supF")
      r[, hesaplanamadi := vapply(seq_len(.N), function(i) paste(ad[vapply(ad, function(z) z %in% names(r) && !is.finite(r[[z]][i]), logical(1))], collapse = ", "), "")]
      BK_PENCERE[[k]] <- cbind(seriler = seriler_adi, pencere_bas = a0, pencere_son = a1, r)
    }
    BK_PENCERE[[k]]
  }), fill = TRUE)
}

pencere_fbs2010 <- function(s, pencere) {
  x <- s[yil %between% pencere]
  if (sum(x$yil < 2010L) < 6L || sum(x$yil >= 2010L) < 6L) return(list(anlamli = character(0), karar = data.table(seri = character(), t = numeric(), p = numeric()), tablo = NULL))
  f <- fbs2010_sinama(x)
  k <- f[bicim == "karar"]
  list(anlamli = k[anlamli == TRUE, seri], karar = k[, .(seri, t, p)], tablo = f)
}

belirleme_kilitle <- function(belirlemeler, dosya, etiket) {
  zaman <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  tab <- rbindlist(lapply(belirlemeler, belirleme_satiri, kilit_zamani = zaman), fill = TRUE)
  fwrite(tab, dosya, bom = TRUE)
  md <- md5_dosya(dosya)
  kayit <- file.path(DENETIM, "belirleme_kilidi.csv")
  fwrite(data.table(etiket = etiket, dosya = basename(dosya), md5 = md, kilit_zamani = zaman, mwald_hesaplandi_mi = FALSE), kayit, append = file.exists(kayit))
  log_yaz("Belirleme kilitlendi: ", etiket, " md5 = ", md)
  invisible(list(tablo = tab, md5 = md, zaman = zaman))
}

tani_tablosu <- function(belirlemeler) {
  rbindlist(lapply(belirlemeler, function(b) {
    if (b$durum != "kestirildi") return(NULL)
    rbindlist(lapply(c("S0", "S1", "S2"), function(bel) {
      t <- b[[bel]]$tani
      if (is.null(t)) return(NULL)
      cbind(data.table(model = b$model, senaryo = b$senaryo, belirleme = bel, p_var = b[[bel]]$p, d_max = b$dmax, belirleyici = paste(colnames(b[[bel]]$D), collapse = ", ")), t$tablo)
    }), fill = TRUE)
  }), fill = TRUE)
}

kirilma_tablosu <- function(belirlemeler) {
  rbindlist(lapply(belirlemeler, function(b) {
    if (b$durum != "kestirildi" || is.null(b$S1$kirilma_kayit)) return(NULL)
    cbind(data.table(model = b$model, senaryo = b$senaryo), b$S1$kirilma_kayit)
  }), fill = TRUE)
}

sinama_gorevleri <- function(belirlemeler, B, tohum_taban, belirlemeler_sec = c("S1", "S0", "S2"), ters = TRUE) {
  g <- list()
  for (b in belirlemeler) {
    if (b$durum != "kestirildi") next
    for (bel in belirlemeler_sec) {
      if (bel == "S2" && is.null(b$S2$D)) next
      for (tr in if (ters && !isTRUE(b$ters_yok)) c(FALSE, TRUE) else FALSE) {
        g[[length(g) + 1L]] <- list(b = b, bel = bel, ters = tr, B = B,
                                    tohum = tohum_taban + as.integer(digest::digest2int(paste(b$model, b$senaryo, bel, tr))) %% 1000000L)
      }
    }
  }
  g
}

sinamalari_kos <- function(gorevler) {
  f <- function(g) {
    r <- ty_sinama(g$b, g$bel, g$B, g$tohum, g$ters)
    if (!is.null(r)) r[, `:=`(tohum = g$tohum, dmax_ham = g$b$dmax_ham, tani_ok = if (g$bel == "S1") g$b$S1$tani_ok else NA, beklenen = g$b$beklenen %||% NA_character_)]
    r
  }
  sonuc <- if (exists("KUME") && !is.null(KUME)) parallel::parLapply(KUME, gorevler, f) else lapply(gorevler, f)
  rbindlist(sonuc, fill = TRUE)
}

holm_bh <- function(ty) {
  ty <- copy(ty)
  ana <- ty[senaryo == "ana" & belirleme == "S1" & ters == FALSE & model %in% BIRINCIL]
  ana[, `:=`(holm_p = p.adjust(bootstrap_p, "holm"), bh_q = p.adjust(bootstrap_p, "BH"))]
  ty[ana, on = .(model, senaryo, belirleme, ters), `:=`(holm_p = i.holm_p, bh_q = i.bh_q)]
  ty[]
}

gbd_belirsizlik <- function(s, b, kritik95, cekilis = 1000L, tohum = TOHUM + 91L) {
  if (is.null(b) || b$durum != "kestirildi") return(NULL)
  yk <- sub("^ln", "", b$Y)
  if (!all(c(yk, paste0(yk, "_alt"), paste0(yk, "_ust")) %in% names(s))) return(NULL)
  x <- s[yil %in% b$yillar]
  sig <- (log(x[[paste0(yk, "_ust")]]) - log(x[[paste0(yk, "_alt")]])) / (2 * qnorm(0.975))
  mu <- log(x[[yk]])
  sp <- b$S1
  out <- list()
  for (varsayim in c("tam bağımlılık", "bağımsızlık")) {
    set.seed(tohum + (varsayim == "bağımsızlık"))
    W <- numeric(cekilis)
    for (d in seq_len(cekilis)) {
      z <- if (varsayim == "tam bağımlılık") rep(rnorm(1), length(mu)) else rnorm(length(mu))
      Y <- b$Ymat; Y[, b$jy] <- mu + sig * z
      W[d] <- mwald_hesap(Y, sp$p, b$dmax, sp$D, b$jx, b$jy)$W
    }
    pa <- pchisq(W, sp$p * length(b$jx), lower.tail = FALSE)
    out[[varsayim]] <- data.table(model = b$model, varsayim = varsayim, cekilis = cekilis, p_medyan = median(pa), p_2.5 = unname(quantile(pa, 0.025)), p_97.5 = unname(quantile(pa, 0.975)),
                                  asimptotik_p_0.05_alti_pay = mean(pa < 0.05), bootstrap_kritik_ustu_pay = mean(W >= kritik95), bootstrap_kritik95 = kritik95)
  }
  rbindlist(out)
}

hipotez_siniflama <- function(ty, ardl) {
  ana <- ty[senaryo == "ana" & belirleme == "S1" & ters == FALSE]
  nk <- ana[model %in% NK_ESLEME]
  sonuc <- list()
  for (mm in BIRINCIL) {
    r <- ana[model == mm]
    h <- MODELLER[[mm]]$hipotez
    if (!nrow(r)) { sonuc[[length(sonuc) + 1L]] <- data.table(hipotez = h, model = mm, sinif_uygulanabilir_kosullar = "test edilemedi", sinif_kati_okuma = "test edilemedi"); next }
    k1 <- isTRUE(r$holm_p < 0.05)
    a <- if (!is.null(ardl)) ardl[model == mm & senaryo == "ana"] else NULL
    ardl_var <- !is.null(a) && nrow(a) > 0 && a$durum[1] == "kestirildi"
    if (ardl_var) {
      esb <- isTRUE(a$esbutunlesme[1])
      isaret_ok <- if (MODELLER[[mm]]$beklenen == "+") isTRUE(a$beta_LR > 0) else isTRUE(a$beta_LR < 0)
      k2 <- esb && isaret_ok
    } else k2 <- NA
    nkm <- unname(NK_ESLEME[mm])
    n <- nk[model == nkm]
    k3 <- if (!nrow(n)) NA else !isTRUE(n$bootstrap_p < 0.05)
    k4 <- isTRUE(r$tani_ok)
    kos <- c(k1, k2, k3)
    uyg <- kos[!is.na(kos)]
    s_uyg <- if (all(uyg) && k4) "desteklendi" else if (sum(uyg) >= 2L) "kısmen" else "desteklenmedi"
    kat <- sum(kos, na.rm = TRUE)
    s_kat <- if (kat == 3L && k4) "desteklendi" else if (kat >= 2L) "kısmen" else "desteklenmedi"
    sonuc[[length(sonuc) + 1L]] <- data.table(hipotez = h, model = mm, yon = r$yon, bootstrap_p = r$bootstrap_p, holm_p = r$holm_p, d_max_kurali = r$d_max_kurali,
                                              karar_belirlemesi = if (isTRUE(r$dmax_ham > 2L)) "S3 (S1 kestirilemez)" else "S1",
                                              k1_ty = k1, k2_ardl = k2, ardl_durumu = if (!is.null(a) && nrow(a)) a$durum[1] else "yok", ardl_esb_kaynak = if (ardl_var) a$esb_kaynak[1] else NA_character_,
                                              k3_negatif_kontrol = k3, negatif_kontrol_modeli = nkm, negatif_kontrol_boot_p = if (nrow(n)) n$bootstrap_p else NA_real_,
                                              negatif_kontrol_tanilar = if (nrow(n)) isTRUE(n$tani_ok) else NA, negatif_kontrol_dgp_kok = if (nrow(n)) n$dgp_kok else NA_real_,
                                              k3_okuma = if (!nrow(n)) NA_character_ else if (isTRUE(n$tani_ok) && isTRUE(n$dgp_kok <= 1.02)) "bilgi verir" else "kural gereği; özgüllük hakkında bilgi vermez",
                                              k4_tanilar = k4, sinif_uygulanabilir_kosullar = s_uyg, sinif_kati_okuma = s_kat)
  }
  rbindlist(sonuc, fill = TRUE)
}

deneme_karistir <- function(x, tohum = 99L) {
  x <- copy(x)
  set.seed(tohum)
  for (v in intersect(gerekli_seriler(), names(x))) {
    ok <- !is.na(x[[v]])
    x[ok, (v) := mean(x[[v]][ok]) + cumsum(rnorm(sum(ok), 0, sd(diff(x[[v]][ok]))))]
  }
  for (v in c("HDP", "NEO", "PTB")) {
    x[, (v) := exp(get(paste0("ln", v)))]
    x[, (paste0(v, "_alt")) := get(v) * 0.9]
    x[, (paste0(v, "_ust")) := get(v) * 1.1]
  }
  x[]
}
