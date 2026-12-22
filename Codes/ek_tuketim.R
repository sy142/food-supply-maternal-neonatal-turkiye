if (basename(getwd()) == "Codes") setwd("..")
for (f in file.path("Codes", c("r_yardimci.R", "r_tsa.R"))) source(f, encoding = "UTF-8")
if (nzchar(Sys.getenv("TSA_KLASOR"))) TSA_KLASOR <- Sys.getenv("TSA_KLASOR")

DENEME <- nzchar(Sys.getenv("EV_DENEME"))
ET_YIL <- c(2014L, 2016L, 2019L, 2022L, 2025L)
ET_ESKI <- list("2008" = c(meyve = "S118000000", sebze = "S119000000"), "2010" = c(meyve = "S122000000", sebze = "S123000000"), "2012" = c(meyve = "S122000000", sebze = "S123000000"))
ET_SONUC <- file.path(SONUC, "ek_tuketim")
ET_WPP <- setNames(YAS_GRUP, gsub("–", "-", YAS_GRUP))
dir.create(ET_SONUC, showWarnings = FALSE, recursive = TRUE)
et_yaz <- function(d, ad) fwrite(d, file.path(ET_SONUC, ad), bom = TRUE)
et_gizle <- function(n) fifelse(n > 0 & n < 20, "<20", as.character(n))
Z <- qnorm(0.975)

et_ham <- function(y, sutun) {
  d <- TSA_DALGA[dalga == y]
  f <- file.path(TSA_KLASOR, d$dosya)
  if (!DENEME && !identical(md5_dosya(f), d$md5)) stop(y, ": mikro veri dosyasının md5'i beklenen değil")
  bas <- readLines(f, n = 1L, warn = FALSE)
  ayrac <- if (lengths(regmatches(bas, gregexpr(";", bas))) > lengths(regmatches(bas, gregexpr(",", bas)))) ";" else ","
  AD <- toupper(gsub("\"", "", sub("^\ufeff", "", strsplit(bas, ayrac, fixed = TRUE)[[1]])))
  gerek <- c(cins = d$cins, yas = d$yas, hane = "HANE", w = "FERTFAKTOR", sutun)
  if (!all(gerek %in% AD)) stop(y, ": eksik sütun: ", paste(setdiff(gerek, AD), collapse = ", "))
  x <- fread(f, sep = ayrac, select = match(gerek, AD), colClasses = "character", encoding = "Latin-1", na.strings = c("", "NA"), showProgress = FALSE)
  setnames(x, names(gerek))
  x[, yas := as.integer(sayiya(yas))]
  x <- x[cins == "2" & !is.na(yas) & yas >= 15L & yas <= 49L]
  x[, w := sayiya(w)]
  a <- v[dalga == y]
  if (nrow(a) != nrow(x) || !isTRUE(all.equal(a$w, x$w)) || !identical(as.character(a$hane), as.character(x$hane)) || !identical(a$yas, x$yas)) stop(y, ": satır sırası kayıtlı veriyle eşleşmedi")
  x[]
}

et_calisma <- function(y) {
  x <- et_ham(y, if (y <= 2016L) c(durum = "CALISMA_DURUM", neden = "CALISMAMA_NEDEN") else c(durum = "CALISMA_DURUM"))
  k <- suppressWarnings(as.integer(trimws(x$durum)))
  if (y <= 2016L) {
    if (!all(na.omit(unique(k)) %in% 1:3)) stop(y, ": CALISMA_DURUM kodları beklenen gibi değil: ", paste(sort(unique(k)), collapse = " "))
    n <- suppressWarnings(as.integer(trimws(x$neden)))
    return(data.table(cal = fcase(k %in% 1:2, 1L, k == 3L & n == 3L, 2L, k == 3L, 3L), ucretli = NA_integer_))
  }
  if (!all(na.omit(unique(k)) %in% c(11:13, 21:22, 231L, 232L, 24:26))) stop(y, ": CALISMA_DURUM kodları beklenen gibi değil: ", paste(sort(unique(k)), collapse = " "))
  data.table(cal = fcase(k %in% 11:13, 1L, k == 22L, 2L, !is.na(k), 3L), ucretli = as.integer(k == 11L))
}

et_std <- function(d, dg) {
  ds <- svydesign(ids = ~hane, weights = ~w, data = d)
  a <- svyby(as.formula(paste0("~", dg)), ~yas_grup, subset(ds, !is.na(get(dg))), svymean, vartype = "se")
  data.table(yas_grup = as.character(a$yas_grup), p = a[[dg]], se = a$se)
}

et_agirlikli <- function(a, w, carp = 100) {
  w <- w[a$yas_grup]; w <- w / sum(w); e <- sum(w * a$p); s <- sqrt(sum((w * a$se)^2))
  data.table(est = carp * e, se = carp * s, alt = carp * (e - Z * s), ust = carp * (e + Z * s))
}

et_dogum <- function() {
  fa <- fread(file.path(VERI, "wpp_fa5_tr.csv"))[Variant == "Medium" & Time %in% TSA_DALGA$dalga & AgeGrp %in% names(ET_WPP), .(yil = Time, yas_grup = ET_WPP[AgeGrp], dogum = Births)]
  lapply(split(fa, fa$yil), function(d) setNames(d$dogum, d$yas_grup)[YAS_GRUP])
}

et_eski_dalga <- function() {
  out <- list(); dag <- list()
  for (y in c(2008L, 2010L, 2012L)) {
    x <- et_ham(y, ET_ESKI[[as.character(y)]]); a <- v[dalga == y, .(hane, w, yas_grup)]
    for (b in c("sebze", "meyve")) {
      k <- suppressWarnings(as.integer(trimws(x[[b]]))); k[!k %in% 1:6] <- NA_integer_
      d <- copy(a)[, `:=`(g = as.integer(k <= 2L), kat = k)]
      s <- et_std(d, "g")
      out[[length(out) + 1L]] <- rbind(et_agirlikli(s, WHO_STD)[, olcu := "yaşa standardize"], et_agirlikli(s, DG[[as.character(y)]])[, olcu := "100 doğumda"])[, `:=`(dalga = y, besin = b, eksik_n = et_gizle(sum(is.na(k))))]
      dag[[length(dag) + 1L]] <- d[!is.na(kat), .(n = .N, s = sum(w)), keyby = kat][, .(dalga = y, besin = b, kat, n = et_gizle(n), agirlikli_yuzde = 100 * s / sum(s))]
    }
  }
  for (y in ET_YIL) for (b in c("sebze", "meyve")) {
    s <- et_std(v[dalga == y, .(hane, w, yas_grup, g = get(paste0(b, "_gunluk")))], "g")
    out[[length(out) + 1L]] <- rbind(et_agirlikli(s, WHO_STD)[, olcu := "yaşa standardize"], et_agirlikli(s, DG[[as.character(y)]])[, olcu := "100 doğumda"])[, `:=`(dalga = y, besin = b, eksik_n = et_gizle(v[dalga == y, sum(is.na(get(paste0(b, "_gunluk"))))]))]
  }
  list(gunluk = rbindlist(out)[order(besin, olcu, dalga)], dagilim = rbindlist(dag))
}

et_dort_gun <- function() {
  a <- rbindlist(lapply(TSA_DALGA$dalga, function(y) rbindlist(lapply(c("sebze", "meyve"), function(b) {
    k <- if (y <= 2012L) suppressWarnings(as.integer(trimws(et_ham(y, ET_ESKI[[as.character(y)]])[[b]]))) else suppressWarnings(as.integer(trimws(v[dalga == y][[b]])))
    g <- if (y <= 2012L) fifelse(k %in% 1:6, as.integer(k <= 3L), NA_integer_) else if (y <= 2019L) fifelse(k %in% 1:5, as.integer(k <= 2L), NA_integer_) else fifelse(k %in% 3:7, as.integer(k %in% c(7L, 3L)), NA_integer_)
    et_agirlikli(et_std(copy(v[dalga == y, .(hane, w, yas_grup)])[, g := g], "g"), WHO_STD)[, `:=`(dalga = y, besin = b)]
  }))))
  f <- function(b, y1, y2) { d <- a[besin == b & dalga == y2, est] - a[besin == b & dalga == y1, est]; s <- sqrt(a[besin == b & dalga == y1, se]^2 + a[besin == b & dalga == y2, se]^2); data.table(est = d, se = s, alt = d - Z * s, ust = d + Z * s, dalga = paste0(y1, "–", y2), besin = b) }
  rbind(a[, dalga := as.character(dalga)], f("sebze", 2019, 2025), f("sebze", 2022, 2025), f("meyve", 2019, 2025), f("meyve", 2022, 2025))[order(besin, dalga)]
}

et_std_p <- function(m, iz) {
  b <- coef(m)
  if (anyNA(b)) stop("modelde tahmin edilemeyen katsayı var")
  tt <- delete.response(terms(m)); yg <- m$xlevels$yas_grup; om <- WHO_STD[yg] / sum(WHO_STD[yg])
  P <- numeric(nrow(iz)); G <- matrix(0, nrow(iz), length(b))
  for (a in seq_along(yg)) {
    X <- model.matrix(tt, model.frame(tt, copy(iz)[, yas_grup := factor(yg[a], levels = yg)], xlev = m$xlevels))
    if (!identical(colnames(X), names(b))) stop("model matrisi sütunları katsayılarla eşleşmedi")
    p <- plogis(drop(X %*% b)); P <- P + om[a] * p; G <- G + om[a] * (p * (1 - p)) * X
  }
  list(p = P, S = G %*% vcov(m) %*% t(G))
}

et_fark <- function(s, L) { e <- sum(L * s$p); q <- sqrt(drop(t(L) %*% s$S %*% L)); data.table(est = 100 * e, alt = 100 * (e - Z * q), ust = 100 * (e + Z * q), p = 2 * pnorm(-abs(e / q))) }
et_oran <- function(s, L) { e <- sum(L * log(s$p)); g <- L / s$p; q <- sqrt(drop(t(g) %*% s$S %*% g)); data.table(est = exp(e), alt = exp(e - Z * q), ust = exp(e + Z * q), p = 2 * pnorm(-abs(e / q))) }

et_model <- function(d, terim, adlar, ref, yaslar = YAS_GRUP, etiket = terim) {
  vv <- copy(d)[!is.na(get(terim)) & as.character(yas_grup) %in% yaslar]
  yl <- sort(unique(vv$dalga))
  vv[, `:=`(yil = factor(dalga, levels = yl), g = factor(get(terim), levels = seq_along(adlar)), yas_grup = factor(as.character(yas_grup), levels = yaslar), hid = paste(dalga, hane, sep = "_"))]
  ds <- svydesign(ids = ~hid, strata = ~dalga, weights = ~w, data = vv, nest = TRUE)
  out <- list()
  for (b in c("sebze", "meyve")) {
    m <- svyglm(as.formula(paste0(b, "_gunluk ~ yil * g + yas_grup")), design = ds, family = quasibinomial())
    iz <- CJ(yil = factor(yl, levels = yl), g = factor(seq_along(adlar), levels = seq_along(adlar)))
    s <- et_std_p(m, iz); ix <- function(y, k) which(iz$yil == y & iz$g == k); L0 <- numeric(nrow(iz))
    q <- list()
    for (i in seq_len(nrow(iz))) { L <- L0; L[i] <- 1; q[[length(q) + 1L]] <- et_fark(s, L)[, `:=`(olcu = "düzey", grup = adlar[as.integer(iz$g[i])], donem = as.character(iz$yil[i]), p = NA_real_)] }
    for (dn in Filter(function(z) all(z %in% yl), list(c(2019L, 2025L), c(2019L, 2022L), c(2022L, 2025L), c(2014L, 2025L)))) {
      ad <- paste0(dn[1], "–", dn[2])
      for (k in seq_along(adlar)) {
        L <- L0; L[ix(dn[2], k)] <- 1; L[ix(dn[1], k)] <- -1
        q[[length(q) + 1L]] <- et_fark(s, L)[, `:=`(olcu = "değişim", grup = adlar[k], donem = ad)]
        if (k == ref) next
        L[ix(dn[2], ref)] <- -1; L[ix(dn[1], ref)] <- 1
        q[[length(q) + 1L]] <- et_fark(s, L)[, `:=`(olcu = "değişim farkı", grup = paste(adlar[k], "-", adlar[ref]), donem = ad)]
        q[[length(q) + 1L]] <- et_oran(s, L)[, `:=`(olcu = "oranların oranı", grup = paste(adlar[k], "/", adlar[ref]), donem = ad)]
      }
      cf <- names(coef(m)); gr <- setdiff(seq_along(adlar), 1L)
      W <- do.call(rbind, lapply(gr, function(k) { r <- numeric(length(cf)); i2 <- match(paste0("yil", dn[2], ":g", k), cf); i1 <- match(paste0("yil", dn[1], ":g", k), cf); if (!is.na(i2)) r[i2] <- 1; if (!is.na(i1)) r[i1] <- -1; r }))
      bb <- drop(W %*% coef(m)); Fs <- drop(crossprod(bb, solve(W %*% vcov(m) %*% t(W), bb))) / nrow(W)
      q[[length(q) + 1L]] <- data.table(est = Fs, alt = nrow(W), ust = m$df.residual, p = pf(Fs, nrow(W), m$df.residual, lower.tail = FALSE), olcu = "etkileşim (F; sd1; sd2)", grup = "", donem = ad)
    }
    out[[b]] <- rbindlist(q, use.names = TRUE)[, `:=`(besin = b, model = etiket)]
  }
  rbindlist(out)[, .(model, besin, olcu, grup, donem, est, alt, ust, p)]
}

et_porsiyon <- function() {
  rbindlist(lapply(ET_YIL, function(y) {
    d <- v[dalga == y, .(hane, w, yas_grup, sebze_gunluk, meyve_gunluk, sp = sayiya(sebze_porsiyon), mp = sayiya(meyve_porsiyon))]
    d[, `:=`(sp = fifelse(sp > 0 & sp <= 20, sp, NA_real_), mp = fifelse(mp > 0 & mp <= 20, mp, NA_real_))]
    d[, `:=`(s1 = fifelse(sebze_gunluk == 1L, sp, NA_real_), m1 = fifelse(meyve_gunluk == 1L, mp, NA_real_), s0 = fifelse(sebze_gunluk == 1L, sp, 0), m0 = fifelse(meyve_gunluk == 1L, mp, 0))]
    d[, bes := as.integer(s0 + m0 >= 5)]
    rbindlist(lapply(c(s1 = "s1", m1 = "m1", s0 = "s0", m0 = "m0", bes = "bes"), function(k) et_agirlikli(et_std(d, k), WHO_STD, if (k == "bes") 100 else 1)), idcol = "k")[, `:=`(dalga = y, olcu = c(s1 = "sebze, her gün yiyenlerde porsiyon", m1 = "meyve, her gün yiyenlerde porsiyon", s0 = "sebze, bütün kadınlarda porsiyon", m0 = "meyve, bütün kadınlarda porsiyon", bes = "günde en az beş porsiyon, %")[k], eksik_n = et_gizle(d[, sum((sebze_gunluk == 1L & is.na(sp)) | (meyve_gunluk == 1L & is.na(mp)))]))][, .(olcu, dalga, est, alt, ust, eksik_n)]
  }))[order(olcu, dalga)]
}

et_ozellik <- function() {
  g <- function(d, ad, k) d[!is.na(get(k)), .(n = .N, s = sum(w)), by = c("dalga", k)][, .(ozellik = ad, duzey = as.character(get(k)), n = et_gizle(n), agirlikli_yuzde = 100 * s / sum(s)), by = dalga]
  rbind(v[, .(ozellik = "Kadın sayısı", duzey = "", n = as.character(.N), agirlikli_yuzde = NA_real_), by = dalga], v[, .(ozellik = "Hane sayısı", duzey = "", n = as.character(uniqueN(hane)), agirlikli_yuzde = NA_real_), by = dalga],
        g(v, "Yaş grubu", "yas_grup"), g(v, "Eğitim", "egitim3"), g(v[!is.na(cal)], "Çalışma durumu", "cal"), g(v[!is.na(ucretli)], "Ücretli çalışan", "ucretli"))[order(ozellik, duzey, dalga)]
}

log_yaz("ek_tuketim.R başladı")
v <- readRDS(file.path(VERI, "tsa_kadin_1549.rds"))
kp <- v[dalga %in% ET_YIL, .(sebze = round(100 * weighted.mean(sebze_gunluk, w), 1), meyve = round(100 * weighted.mean(meyve_gunluk, w), 1)), keyby = dalga]
kp[, `:=`(sebze_beklenen = c(61.7, 62.1, 57.4, 41.8, 33.0), meyve_beklenen = c(46.4, 50.8, 45.0, 35.2, 26.9))][, gecti := abs(sebze - sebze_beklenen) < 0.051 & abs(meyve - meyve_beklenen) < 0.051]
et_yaz(kp, "kapi.csv")
if (!DENEME && !all(kp$gecti)) stop("kapı tutmadı: Results/ek_tuketim/kapi.csv")
DG <- et_dogum()
v[, `:=`(cal = NA_integer_, ucretli = NA_integer_)]
for (y in ET_YIL) { ck <- et_calisma(y); v[dalga == y, `:=`(cal = ck$cal, ucretli = ck$ucretli)] }
log_yaz("çalışma durumu eşlendi")
v5 <- v[dalga %in% ET_YIL]
EG <- et_model(v5, "egitim3", c("İlkokul ve altı", "Ortaöğretim", "Yükseköğretim"), 1L, etiket = "Eğitim")
g <- EG[besin == "sebze" & olcu == "değişim" & donem == "2019–2025"]
CA <- et_model(v5, "cal", c("Çalışıyor", "Öğrenci", "Diğer"), 3L, etiket = "Çalışma durumu, 15–49 yaş")
CA25 <- et_model(copy(v5)[, cal2 := fifelse(cal == 1L, 1L, 2L)], "cal2", c("Çalışıyor", "Çalışmıyor"), 2L, YAS_GRUP[3:7], "Çalışma durumu, 25–49 yaş")
UC25 <- et_model(copy(v5[dalga >= 2019L])[, u2 := fifelse(ucretli == 1L, 1L, 2L)], "u2", c("Ücretli çalışan", "Diğer"), 2L, YAS_GRUP[3:7], "Ücretli çalışan, 25–49 yaş")
log_yaz("modeller bitti")
ES <- et_eski_dalga()
et_yaz(rbind(EG, CA, CA25, UC25), "modeller.csv")
et_yaz(ES$gunluk, "gunluk_2008_2025.csv")
et_yaz(ES$dagilim, "siklik_2008_2012.csv")
et_yaz(et_porsiyon(), "porsiyon.csv")
et_yaz(et_dort_gun(), "haftada_en_az_dort_gun.csv")
et_yaz(et_ozellik(), "ozellikler.csv")
writeLines(capture.output(sessionInfo()), file.path(ET_SONUC, "sessionInfo_ek_tuketim.txt"))
log_yaz("ek_tuketim.R bitti: Results/ek_tuketim")
