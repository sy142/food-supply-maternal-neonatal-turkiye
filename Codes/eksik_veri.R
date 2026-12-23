if (basename(getwd()) == "Codes") setwd("..")
for (f in file.path("Codes", c("r_yardimci.R", "r_tsa.R", "r_kopru.R"))) source(f, encoding = "UTF-8")
suppressPackageStartupMessages(library(mice))
if (nzchar(Sys.getenv("TSA_KLASOR"))) TSA_KLASOR <- Sys.getenv("TSA_KLASOR")

DENEME <- nzchar(Sys.getenv("EV_DENEME"))
EV_YIL <- c(2008L, 2010L, 2012L)
EV_M <- as.integer(Sys.getenv("EV_M", "50"))
EV_ITER <- as.integer(Sys.getenv("EV_ITER", "20"))
EV_B <- as.integer(Sys.getenv("EV_B", "5000"))
EV_K <- c(0.5, 2, 3)
EV_SONUC <- file.path(SONUC, "eksik_veri")
EV_DONEM <- list(c(2008L, 2025L), c(2008L, 2022L), c(2014L, 2025L), c(2022L, 2025L))
EV_WPP <- setNames(YAS_GRUP, gsub("–", "-", YAS_GRUP))
EV_GENC <- c("20–24", "25–29", "30–34")
EV_SUTUN <- list(
  "2008" = c(medeni = "B02S017", calisma = "B02S18", hipertansiyon = "S004007000", seker = "S004013000", kir = "KENT_KIR"),
  "2010" = c(medeni = "B02S14", calisma = "B02S15", hipertansiyon = "S004008000", seker = "S004014000", kir = "KIR_KENT"),
  "2012" = c(medeni = "B02S14", calisma = "B02S15", hipertansiyon = "S004008000", seker = "S004014000", kir = "KIR_KENT"))
EV_ORTAK <- c(saglik = "S001000000", suregen = "S002000000", bolge = "IBBS1_SOZDE")
EV_YARDIMCI <- c("medeni", "calisma", "hipertansiyon", "seker", "saglik", "suregen", "kir", "bolge")
dir.create(EV_SONUC, showWarnings = FALSE, recursive = TRUE)

ev_gizle <- function(n) fifelse(n > 0 & n < 20, "<20", as.character(n))
ev_iki_gizle <- function(n) { a <- ev_gizle(n); k <- n > 0L & n < 20L; if (sum(k) == 1L && length(n) > 1L) a[which(!k)[which.min(n[!k])]] <- NA_character_; a }
ev_yaz <- function(d, ad) fwrite(d, file.path(EV_SONUC, ad), bom = TRUE)

ev_ham <- function(y, sutun) {
  d <- TSA_DALGA[dalga == y]
  f <- file.path(TSA_KLASOR, d$dosya)
  if (!DENEME && !identical(md5_dosya(f), d$md5)) stop(y, ": mikro veri dosyasının md5'i beklenen değil")
  bas <- readLines(f, n = 1L, warn = FALSE)
  ayrac <- if (lengths(regmatches(bas, gregexpr(";", bas))) > lengths(regmatches(bas, gregexpr(",", bas)))) ";" else ","
  AD <- toupper(gsub("\"", "", sub("^\ufeff", "", strsplit(bas, ayrac, fixed = TRUE)[[1]])))
  gerek <- c(cins = d$cins, yas = d$yas, boy_ham = d$boy, kilo_ham = d$kilo, hane = "HANE", w = "FERTFAKTOR", sutun)
  if (!all(gerek %in% AD)) stop(y, ": eksik sütun: ", paste(setdiff(gerek, AD), collapse = ", "))
  x <- fread(f, sep = ayrac, select = match(gerek, AD), colClasses = "character", encoding = "Latin-1", na.strings = c("", "NA"), showProgress = FALSE)
  setnames(x, names(gerek))
  x[, yas := as.integer(sayiya(yas))]
  x <- x[cins == "2" & !is.na(yas) & yas >= 15L & yas <= 49L]
  for (k in c("boy_ham", "kilo_ham", "w")) set(x, j = k, value = sayiya(x[[k]]))
  x[]
}

ev_kod <- function(z, izin) { z <- suppressWarnings(as.integer(trimws(z))); fifelse(z %in% izin, z, NA_integer_) }

ev_etiket <- function(z) as.integer(factor(toupper(trimws(z))))

ev_esles <- function(a, b, y) {
  if (nrow(a) != nrow(b) || !isTRUE(all.equal(a$boy_ham, b$boy_ham)) || !isTRUE(all.equal(a$kilo_ham, b$kilo_ham)) || !isTRUE(all.equal(a$w, b$w)) || !identical(as.character(a$hane), as.character(b$hane))) stop(y, ": satır sırası kayıtlı veriyle eşleşmedi")
}

ev_oku <- function(v) {
  rbindlist(lapply(EV_YIL, function(y) {
    a <- v[dalga == y]
    b <- ev_ham(y, c(EV_SUTUN[[as.character(y)]], EV_ORTAK))
    ev_esles(a, b, y)
    out <- cbind(a[, .(dalga, hane, w, yas, yas_grup, egitim3, boy, kilo, obez, gecerli, eksik = as.integer(eksik_boy | eksik_kilo))],
                 b[, .(medeni = c(1L, 2L, 3L, 3L)[ev_kod(medeni, 1:4)], calisma = ev_kod(calisma, 1:2), hipertansiyon = ev_kod(hipertansiyon, 1:2), seker = ev_kod(seker, 1:2),
                       saglik = ev_kod(saglik, 1:5), suregen = ev_kod(suregen, 1:2), kir = ev_etiket(kir), bolge = ev_etiket(bolge), kir_ham = toupper(trimws(kir)))])
    if (out[yas <= 17L, mean(medeni == 1L, na.rm = TRUE)] < 0.8) stop(y, ": medeni durum değişkeni beklendiği gibi değil")
    if (anyNA(out$kir) || uniqueN(out$kir) != 2L || anyNA(out$bolge) || uniqueN(out$bolge) != 12L || anyNA(out$egitim3)) stop(y, ": kır/kent, bölge ya da eğitim değişkeni beklendiği gibi değil")
    dn <- out[, .(hipertansiyon = 100 * weighted.mean(hipertansiyon == 1L, w, na.rm = TRUE), seker = 100 * weighted.mean(seker == 1L, w, na.rm = TRUE), calisma = 100 * weighted.mean(calisma == 1L, w, na.rm = TRUE)), by = .(yas40 = yas >= 40L)]
    if (!DENEME && (dn[yas40 == TRUE, hipertansiyon] <= dn[yas40 == FALSE, hipertansiyon] || dn[yas40 == TRUE, seker] <= dn[yas40 == FALSE, seker])) stop(y, ": hipertansiyon ya da şeker hastalığı yaşla artmıyor, değişken adı yanlış olabilir")
    log_yaz("eksik_veri ", y, ": çalışan %", paste(round(dn$calisma, 1), collapse = "/"), ", hipertansiyon %", paste(round(dn$hipertansiyon, 1), collapse = "/"), ", şeker %", paste(round(dn$seker, 1), collapse = "/"))
    out[]
  }))
}

ev_dokum <- function(v, x) {
  a <- v[, .(n = .N, hane = uniqueN(hane), yalniz_boy = sum(eksik_boy & !eksik_kilo), yalniz_kilo = sum(!eksik_boy & eksik_kilo), ikisi = sum(eksik_boy & eksik_kilo), biri = sum(eksik_boy | eksik_kilo),
             bilmiyor = sum((eksik_boy | eksik_kilo) & !(boy_ham %in% 999 | kilo_ham %in% 999)), en_az_biri_yanitsiz = sum(boy_ham %in% 999 | kilo_ham %in% 999),
             aralik_disi = sum(!eksik_boy & !eksik_kilo & !gecerli), analize_giren = sum(gecerli), biri_yuzde = 100 * mean(eksik_boy | eksik_kilo), biri_yuzde_agirlikli = 100 * weighted.mean(eksik_boy | eksik_kilo, w)), by = dalga]
  az <- a$en_az_biri_yanitsiz > 0L & a$en_az_biri_yanitsiz < 20L
  for (k in c("yalniz_boy", "yalniz_kilo", "ikisi", "biri", "bilmiyor", "en_az_biri_yanitsiz", "aralik_disi")) set(a, j = k, value = ev_gizle(a[[k]]))
  a[az, bilmiyor := NA_character_]
  g <- function(d, ad) d[, .(degisken = ad, duzey = as.character(get(ad)), n = .N, eksik_n = sum(eksik_boy | eksik_kilo), eksik_yuzde = 100 * weighted.mean(eksik_boy | eksik_kilo, w)), by = c("dalga", ad)][, .(degisken, duzey, n, eksik_n = ev_iki_gizle(eksik_n), eksik_yuzde = fifelse(eksik_n > 0L & eksik_n < 20L, NA_real_, eksik_yuzde)), by = dalga][order(dalga, duzey)]
  p <- rbind(g(v[dalga %in% EV_YIL], "yas_grup"), g(v[dalga %in% EV_YIL], "egitim3"))
  q <- function(d) d[, .(boy_0_5 = 100 * weighted.mean(boy_ham[!eksik_boy] %% 5 == 0, w[!eksik_boy]), kilo_0_5 = 100 * weighted.mean(kilo_ham[!eksik_kilo] %% 5 == 0, w[!eksik_kilo])), by = .(dalga, egitim3)]
  y <- rbind(q(v[!is.na(egitim3)]), q(copy(v)[, egitim3 := 0]))[order(egitim3, dalga)]
  list(ana = a, pay = p, yigilma = y, yardimci = x[, lapply(.SD, function(z) ev_gizle(sum(is.na(z)))), by = dalga, .SDcols = EV_YARDIMCI])
}

ev_eksik_modeli <- function(x) {
  out <- list(); ob <- list()
  for (y in EV_YIL) {
    z <- copy(x[dalga == y])
    z[, saglik := fcase(saglik <= 2L, 1L, saglik == 3L, 2L, saglik >= 4L, 3L)]
    for (k in c("medeni", "saglik", "suregen", "calisma")) {
      j <- which(is.na(z[[k]]))
      if (length(j)) set(z, j, k, if (length(j) < 20L) as.integer(names(which.max(table(z[[k]])))) else 9L)
    }
    z[, `:=`(egitim3 = relevel(factor(egitim3), ref = "3"), medeni = relevel(factor(medeni), ref = "2"), saglik = factor(saglik), suregen = relevel(factor(suregen), ref = "2"), calisma = relevel(factor(calisma), ref = "2"),
             kir = factor(kir), bolge = factor(bolge), yas_grup = relevel(factor(as.character(yas_grup), levels = YAS_GRUP), ref = "25–29"))]
    ds <- svydesign(ids = ~hane, weights = ~w, data = z)
    m <- svyglm(eksik ~ yas_grup + egitim3 + medeni + calisma + kir + saglik + suregen + bolge, design = ds, family = quasibinomial())
    s <- summary(m)$coefficients; g <- confint(m)
    o <- data.table(dalga = y, terim = rownames(s), or = exp(s[, 1]), alt = exp(g[, 1]), ust = exp(g[, 2]), p = s[, 4])
    wt <- rbindlist(lapply(c("yas_grup", "egitim3", "bolge"), function(k) data.table(dalga = y, terim = paste0("Wald: ", k), or = NA_real_, alt = NA_real_, ust = NA_real_, p = as.numeric(regTermTest(m, as.formula(paste0("~", k)), method = "Wald")$p))))
    out[[length(out) + 1L]] <- rbind(o[!grepl("^bolge|Intercept", terim)], wt)
    mo <- svyglm(obez ~ yas_grup + egitim3, design = subset(ds, gecerli), family = quasibinomial())
    so <- summary(mo)$coefficients; go <- confint(mo); j <- grep("^egitim3", rownames(so))
    ob[[length(ob) + 1L]] <- data.table(dalga = y, terim = rownames(so)[j], or = exp(so[j, 1]), alt = exp(go[j, 1]), ust = exp(go[j, 2]))
  }
  list(or = rbindlist(out), obez_egitim = rbindlist(ob))
}

ev_rhat <- function(im, dg) {
  a <- im$chainMean[dg, , ]; n <- ncol(im$chainMean); a <- a[(n %/% 2 + 1):n, , drop = FALSE]
  n <- nrow(a); W <- mean(apply(a, 2, var)); B <- n * var(colMeans(a))
  sqrt(((n - 1) / n * W + B / n) / W)
}

ev_ata <- function(x) {
  res <- list(); yak <- list()
  for (y in EV_YIL) {
    z <- copy(x[dalga == y])
    et <- model.matrix(~ yas_grup * factor(egitim3) + yas, z)[, -1]
    colnames(et) <- paste0("e", seq_len(ncol(et)))
    d <- data.frame(lboy = log(z$boy), lkilo = log(z$kilo), et, medeni = factor(z$medeni), calisma = z$calisma, hipertansiyon = z$hipertansiyon, seker = z$seker, saglik = z$saglik, suregen = z$suregen,
                    kir = factor(z$kir), bolge = factor(z$bolge), lw = log(z$w))
    if (anyNA(d$medeni)) d$medeni <- as.integer(d$medeni)
    met <- make.method(d); met[met != ""] <- "pmm"
    t0 <- Sys.time()
    im <- mice(d, m = EV_M, maxit = EV_ITER, method = met, donors = 5L, seed = TOHUM + y, printFlag = FALSE)
    log_yaz("atama ", y, ": m = ", EV_M, ", süre ", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " dk")
    yak[[length(yak) + 1L]] <- data.table(dalga = y, degisken = c("boy", "kilo"), rhat = c(ev_rhat(im, "lboy"), ev_rhat(im, "lkilo")), uyari = if (is.null(im$loggedEvents)) 0L else nrow(im$loggedEvents))
    al <- function(k) exp(sapply(seq_len(EV_M), function(i) mice::complete(im, i)[[k]]))
    res[[as.character(y)]] <- list(boy = al("lboy"), kilo = al("lkilo"))
  }
  list(deger = res, yakinsama = rbindlist(yak))
}

ev_oran <- function(z, grup) {
  ds <- svydesign(ids = ~hane, weights = ~w, data = z)
  a <- as.data.table(svyby(~obz, as.formula(paste0("~", grup)), subset(ds, !is.na(obz)), svymean, vartype = "se"))
  setnames(a, c("g", "p", "se"))
  a[, g := as.character(g)][]
}

ev_rubin <- function(P, SE) {
  q <- qlogis(P); u <- (SE / (P * (1 - P)))^2
  m <- ncol(q); B <- apply(q, 1, var); U <- rowMeans(u); T <- U + (1 + 1 / m) * B
  data.table(lg = rowMeans(q), se_lg = sqrt(T), fmi = (1 + 1 / m) * B / T)
}

ev_atama_ozet <- function(x, at, v) {
  hucre <- list(); bant <- list(); eks <- list(); eg <- list(); tek <- list()
  for (y in EV_YIL) {
    z <- copy(x[dalga == y]); z[, bant := BANT[as.character(yas_grup)]]
    es <- z$eksik == 1L; ww <- z$w; H <- at$deger[[as.character(y)]]
    PA <- SA <- PM <- matrix(NA_real_, 7L, EV_M); PB <- SB <- matrix(NA_real_, 4L, EV_M); OZ <- matrix(NA_real_, EV_M, 5L); EG <- matrix(NA_real_, 3L, EV_M)
    for (i in seq_len(EV_M)) {
      b <- H$kilo[, i] / (H$boy[, i] / 100)^2
      z[, obz := fifelse(b >= 12 & b <= 60, as.integer(b >= 30), NA_integer_)]
      a <- ev_oran(z, "yas_grup"); j <- match(YAS_GRUP, a$g); PA[, i] <- a$p[j]; SA[, i] <- a$se[j]
      a <- ev_oran(z, "bant"); j <- match(BANTLAR, a$g); PB[, i] <- a$p[j]; SB[, i] <- a$se[j]
      PM[, i] <- z[eksik == 1L & !is.na(obz), .(p = weighted.mean(obz, w)), by = yas_grup][match(YAS_GRUP, as.character(yas_grup)), p]
      EG[, i] <- z[!is.na(obz), .(p = 100 * weighted.mean(obz, w)), keyby = egitim3]$p
      OZ[i, ] <- c(weighted.mean(H$boy[es, i], ww[es]), weighted.mean(H$kilo[es, i], ww[es]), weighted.mean(b[es], ww[es]), 100 * weighted.mean(z$obz[es], ww[es], na.rm = TRUE), sum(is.na(z$obz)))
    }
    pay <- z[, .(m = weighted.mean(eksik, w), p_goz = weighted.mean(obez[eksik == 0L], w[eksik == 0L]), n_eksik = sum(eksik)), by = yas_grup][match(YAS_GRUP, as.character(yas_grup))]
    pb <- z[, .(m = weighted.mean(eksik, w), p_goz = weighted.mean(obez[eksik == 0L], w[eksik == 0L])), by = bant][match(BANTLAR, bant)]
    wm <- z[eksik == 1L, .(s = sum(w)), by = yas_grup][match(YAS_GRUP, as.character(yas_grup)), s]
    pe <- rowMeans(PM); PMB <- sapply(BANTLAR, function(b) { g <- which(BANT[YAS_GRUP] == b); sum(pe[g] * wm[g]) / sum(wm[g]) })
    hucre[[length(hucre) + 1L]] <- cbind(data.table(dalga = y, yas_grup = YAS_GRUP, p = rowMeans(PA), m = pay$m, p_goz = pay$p_goz, p_eks = pe, w_eks = wm, n_eksik = pay$n_eksik), ev_rubin(PA, SA))
    bant[[length(bant) + 1L]] <- cbind(data.table(dalga = y, bant = BANTLAR, p = rowMeans(PB), m = pb$m, p_goz = pb$p_goz, p_eks = as.numeric(PMB)), ev_rubin(PB, SB))
    g <- z[eksik == 0L]
    eks[[length(eks) + 1L]] <- data.table(dalga = y, grup = c("degeri olan", "degeri atanan"), boy = c(weighted.mean(g$boy, g$w), mean(OZ[, 1])), kilo = c(weighted.mean(g$kilo, g$w), mean(OZ[, 2])), bki = c(weighted.mean(g$kilo / (g$boy / 100)^2, g$w), mean(OZ[, 3])), obez_oz_yuzde = c(100 * weighted.mean(g$obez, g$w), mean(OZ[, 4])), bki_aralik_disi_atama_basina = c(NA, mean(OZ[, 5])))
    eg[[length(eg) + 1L]] <- data.table(dalga = y, egitim3 = 1:3, tam_kayit = g[, .(p = 100 * weighted.mean(obez, w)), keyby = egitim3]$p, atanmis = rowMeans(EG))
    tek[[as.character(y)]] <- list(PA = PA, SA = SA, PB = PB, SB = SB)
  }
  e14 <- v[dalga == 2014L & gecerli == TRUE, .(gozlenen_2014 = 100 * weighted.mean(obez, w)), keyby = egitim3]
  list(hucre = rbindlist(hucre), bant = rbindlist(bant), eksik = rbindlist(eks), egitim = merge(rbindlist(eg), e14, by = "egitim3")[order(dalga, egitim3)], tek = tek)
}

ev_capalar <- function(tb, y2013 = c(2012L, 2014L)) {
  k <- fread(file.path(GIRDI, "kalibrasyon_olculmus.csv"), encoding = "UTF-8")
  k[, yas_grubu := gsub("-", "–", yas_grubu)]
  tum <- k[arastirma == "TNSA" & grepl("^all women", evren) & yas_grubu %in% BANTLAR & !is.na(obez_yuzde), .(capa_yil = yil, bant = yas_grubu, p_olc = obez_yuzde / 100, n_olc = n)]
  esle <- rbind(tb[dalga %in% y2013, .(capa_yil = 2013L, p_oz = mean(p), se_oz = sqrt(sum(se^2)) / .N), by = bant], tb[dalga == 2019L, .(capa_yil = 2018L, p_oz = p, se_oz = se), by = bant])
  m <- merge(tum, esle, by = c("capa_yil", "bant"))
  m[, `:=`(fark = qlogis(p_olc) - qlogis(p_oz), se_olc_logit = 1 / sqrt(n_olc * p_olc * (1 - p_olc)), se_oz_logit = se_oz / (p_oz * (1 - p_oz)))]
  m[]
}

ev_dogum <- function() {
  fa <- fread(file.path(VERI, "wpp_fa5_tr.csv"))[Variant == "Medium" & Time %in% TSA_DALGA$dalga & AgeGrp %in% names(EV_WPP), .(yil = Time, yas_grup = EV_WPP[AgeGrp], dogum = Births)]
  if (nrow(fa) != 7L * nrow(TSA_DALGA)) stop("WPP: yaşa göre doğum eksik")
  M <- sapply(TSA_DALGA$dalga, function(y) { d <- fa[yil == y]; w <- d$dogum[match(YAS_GRUP, d$yas_grup)]; w / sum(w) })
  colnames(M) <- TSA_DALGA$dalga
  M
}

ev_dogum_kayitli <- function() {
  k <- fread(file.path(GIRDI, "dogum_tuik_yas.csv"))
  if (!all(TSA_DALGA$dalga %in% k$yil) || k[, any(rowSums(.SD) != toplam), .SDcols = setdiff(names(k), c("yil", "toplam"))]) stop("dogum_tuik_yas.csv eksik ya da toplamı tutmuyor")
  M <- sapply(TSA_DALGA$dalga, function(y) { w <- unlist(k[yil == y, .(y15_17 + y18_19, y20_24, y25_29, y30_34, y35_39, y40_44, y45_49)]); w / sum(w) })
  dimnames(M) <- list(NULL, TSA_DALGA$dalga)
  M
}

ev_kur <- function(yeni_hucre = NULL, yeni_bant = NULL, y2013 = c(2012L, 2014L), tasarim = 1) {
  h <- copy(KOPRU$kal$hucre)[, .(dalga, yas_grup = as.character(yas_grup), bant, lg, se_lg = se_lg * sqrt(tasarim))]
  tb <- copy(KOPRU$kal$bant)[, .(dalga, bant = as.character(bant), p, se = se * sqrt(tasarim))]
  if (!is.null(yeni_hucre)) {
    j <- match(paste(h$dalga, h$yas_grup), paste(yeni_hucre$dalga, yeni_hucre$yas_grup)); s <- which(!is.na(j))
    set(h, s, "lg", yeni_hucre$lg[j[s]]); set(h, s, "se_lg", yeni_hucre$se_lg[j[s]])
    j <- match(paste(tb$dalga, tb$bant), paste(yeni_bant$dalga, yeni_bant$bant)); s <- which(!is.na(j))
    pb <- plogis(yeni_bant$lg)
    set(tb, s, "p", pb[j[s]]); set(tb, s, "se", (yeni_bant$se_lg * pb * (1 - pb))[j[s]])
  }
  list(h = h, cp = ev_capalar(tb, y2013))
}

ev_rasgele <- NULL
ev_akis <- function(yl, nh, nb) {
  set.seed(TOHUM + 21L)
  S <- matrix(0L, EV_B, 2L); Z1 <- Z2 <- matrix(0, EV_B, 2L * nb); Z3 <- matrix(0, EV_B, nh)
  for (b in seq_len(EV_B)) {
    S[b, ] <- sample(yl, 2L, replace = TRUE)
    Z1[b, ] <- rnorm(2L * nb); Z2[b, ] <- rnorm(2L * nb); Z3[b, ] <- rnorm(nh)
  }
  list(sec = S, zo = Z1, zs = Z2, zh = Z3)
}

ev_cekilis <- function(h, cp, sat = seq_len(EV_B)) {
  bl <- cp[capa_yil == cp$capa_yil[1], bant]; nb <- length(bl); R <- ev_rasgele
  th <- matrix(0, length(sat), nb)
  for (j in seq_len(nb)) for (s in 1:2) {
    r <- match(paste(R$sec[sat, s], bl[j]), paste(cp$capa_yil, cp$bant)); z <- (s - 1L) * nb + j
    th[, j] <- th[, j] + (qlogis(cp$p_olc[r]) + R$zo[sat, z] * cp$se_olc_logit[r] - qlogis(cp$p_oz[r]) - R$zs[sat, z] * cp$se_oz_logit[r]) / 2
  }
  plogis(th[, match(h$bant, bl)] + matrix(h$lg, length(sat), nrow(h), byrow = TRUE) + sweep(R$zh[sat, , drop = FALSE], 2, h$se_lg, "*"))
}

ev_kalibre <- function(k) {
  h <- copy(k$h); cp <- k$cp
  if (is.null(ev_rasgele)) ev_rasgele <<- ev_akis(unique(cp$capa_yil), nrow(h), length(BANTLAR))
  theta <- cp[, .(theta = mean(fark)), by = bant]
  h[, p_kal := plogis(theta$theta[match(bant, theta$bant)] + lg)]
  list(h = h, dr = ev_cekilis(h, cp))
}

ev_serbest <- function(k) {
  h <- copy(k$h); cp <- k$cp; a <- cp[capa_yil == 2013L][match(BANTLAR, bant)]; b <- cp[capa_yil == 2018L][match(BANTLAR, bant)]
  coz <- function(ya, yb, xa, xb) { dx <- xb - xa; phi <- rowSums(dx * (yb - ya)) / rowSums(dx^2); list(phi = phi, th = (ya + yb) / 2 - phi * (xa + xb) / 2) }
  L <- function(z) matrix(z, 1L)
  n <- coz(L(qlogis(a$p_olc)), L(qlogis(b$p_olc)), L(qlogis(a$p_oz)), L(qlogis(b$p_oz)))
  h[, p_kal := plogis(n$th[1, match(bant, BANTLAR)] + n$phi * lg)]
  set.seed(TOHUM + 22L)
  R <- function(m, s) matrix(m, EV_B, 4L, byrow = TRUE) + matrix(rnorm(4L * EV_B), EV_B) * matrix(s, EV_B, 4L, byrow = TRUE)
  c1 <- coz(R(qlogis(a$p_olc), a$se_olc_logit), R(qlogis(b$p_olc), b$se_olc_logit), R(qlogis(a$p_oz), a$se_oz_logit), R(qlogis(b$p_oz), b$se_oz_logit))
  lg <- matrix(h$lg, EV_B, nrow(h), byrow = TRUE) + sweep(ev_rasgele$zh, 2, h$se_lg, "*")
  list(h = h, dr = plogis(c1$th[, match(h$bant, BANTLAR)] + c1$phi * lg), phi = n$phi, phi_ga = quantile(c1$phi, c(0.025, 0.975), names = FALSE))
}

ev_sonuc <- function(kc, D) {
  h <- kc$h
  ix <- function(y) { j <- which(h$dalga == y); j[match(YAS_GRUP, h$yas_grup[j])] }
  q <- function(z) quantile(z, c(0.025, 0.975), names = FALSE)
  w <- WHO_STD / sum(WHO_STD); gn <- D[, "2025"] * (YAS_GRUP %in% EV_GENC); gn <- gn / sum(gn)
  a <- rbindlist(lapply(TSA_DALGA$dalga, function(y) {
    j <- ix(y); A <- cbind(D[, as.character(y)], w, gn); g <- apply(100 * kc$dr[, j] %*% A, 2, q)
    data.table(olcu = c("100 dogumda", "yasa standart", "20-34 yas"), donem = as.character(y), est = drop(100 * h$p_kal[j] %*% A), alt = g[1, ], ust = g[2, ])
  }))
  b <- rbindlist(lapply(EV_DONEM, function(d) {
    j1 <- ix(d[1]); j2 <- ix(d[2]); c1 <- D[, as.character(d[1])]; c2 <- D[, as.character(d[2])]
    r1 <- h$p_kal[j1]; r2 <- h$p_kal[j2]; P1 <- kc$dr[, j1]; P2 <- kc$dr[, j2]
    est <- 100 * c(sum(c2 * r2) - sum(c1 * r1), sum((c2 - c1) * (r1 + r2) / 2), sum((r2 - r1) * (c1 + c2) / 2), sum((r2 - r1) * gn))
    G <- 100 * cbind(P2 %*% c2 - P1 %*% c1, (P1 + P2) %*% ((c2 - c1) / 2), (P2 - P1) %*% ((c1 + c2) / 2), (P2 - P1) %*% gn)
    g <- apply(G, 2, q)
    data.table(olcu = c("degisim", "degisim, anne yasi", "degisim, yasa ozgu", "degisim, 20-34 yas"), donem = paste0(d[1], "–", d[2]), est = est, alt = g[1, ], ust = g[2, ])
  }))
  rbind(a, b)
}

ev_mnar <- function(oz, k) {
  f <- function(r) {
    r <- copy(r); pe <- pmin(pmax(r$p_eks, 0.001), 0.999)
    p1 <- (1 - r$m) * r$p_goz + r$m * pe
    p2 <- (1 - r$m) * r$p_goz + r$m * plogis(qlogis(pe) + log(k))
    r[, lg := lg + qlogis(p2) - qlogis(p1)][]
  }
  list(hucre = f(oz$hucre), bant = f(oz$bant))
}

ev_devrilme <- function(oz, D) {
  s <- function(lk) { z <- ev_mnar(oz, exp(lk)); ev_sonuc(ev_kalibre(ev_kur(z$hucre, z$bant)), D) }
  hd <- list("2008-2025 artisinin alt siniri sifir" = c("degisim", "2008–2025", "alt"), "2008-2022 artisi sifir" = c("degisim", "2008–2022", "est"), "2008-2025 yasa ozgu payin alt siniri sifir" = c("degisim, yasa ozgu", "2008–2025", "alt"))
  h <- oz$hucre[dalga == 2008L]
  yz <- function(lk) 100 * sum(plogis(qlogis(pmax(h$p_eks, 0.001)) + lk) * h$w_eks) / sum(h$w_eks)
  rbindlist(lapply(names(hd), function(n) {
    t <- hd[[n]]; f <- function(lk) s(lk)[olcu == t[1] & donem == t[2]][[t[3]]]
    f0 <- f(0); lk <- if (f0 <= 0) NA_real_ else if (f(8) > 0) Inf else uniroot(f, c(0, 8), tol = 1e-3)$root
    data.table(hedef = n, k = exp(lk), eksiklerde_oz_bildirim_obezite_2008 = if (is.finite(lk)) yz(lk) else NA_real_, atanan_2008 = yz(0))
  }))
}

ev_havuz <- function(oz, D) {
  gr <- split(seq_len(EV_B), rep(seq_len(EV_M), length.out = EV_B)); dr <- NULL; sira <- integer(0)
  for (i in seq_len(EV_M)) {
    al <- function(P, S, ad, dz) rbindlist(lapply(EV_YIL, function(y) { t <- oz$tek[[as.character(y)]]; p <- t[[P]][, i]; setnames(data.table(dalga = y, g = dz, lg = qlogis(p), se_lg = t[[S]][, i] / (p * (1 - p))), "g", ad) }))
    k <- ev_kur(al("PA", "SA", "yas_grup", YAS_GRUP), al("PB", "SB", "bant", BANTLAR))
    dr <- rbind(dr, ev_cekilis(k$h, k$cp, gr[[i]])); sira <- c(sira, gr[[i]])
  }
  kc <- ev_kalibre(ev_kur(oz$hucre, oz$bant)); kc$dr <- dr[order(sira), ]
  ev_sonuc(kc, D)
}

ev_tasarim_esigi <- function(D) {
  f <- function(d, o, n) ev_sonuc(ev_kalibre(ev_kur(tasarim = d)), D)[olcu == o & donem == n, alt]
  t <- data.table(olcu = c("degisim", "degisim", "degisim, yasa ozgu", "degisim, 20-34 yas"), donem = c("2022–2025", "2014–2025", "2014–2025", "2022–2025"))
  t[, esik := mapply(function(o, n) if (f(1, o, n) <= 0) NA_real_ else if (f(30, o, n) > 0) Inf else uniroot(f, c(1, 30), o = o, n = n, tol = 1e-3)$root, olcu, donem)][]
}

log_yaz("eksik_veri.R başladı")
KOPRU <- readRDS(file.path(VERI, "analiz_sonuclari.rds"))$KOPRU
v <- readRDS(file.path(VERI, "tsa_kadin_1549.rds"))
D <- ev_dogum()
kp <- merge(v[, .(n = .N, gecerli = sum(gecerli)), by = dalga], TSA_DALGA[, .(dalga, kadin1549, gecerli_n)], by = "dalga")
if (!DENEME && kp[, any(n != kadin1549 | gecerli != gecerli_n)]) stop("örneklem beklenen sayıları vermedi")
ANA <- ev_sonuc(ev_kalibre(ev_kur()), D)
ref <- c("2008" = 16.6, "2010" = 19.1, "2012" = 19.4, "2014" = 20.8, "2016" = 20.9, "2019" = 21.7, "2022" = 21.4, "2025" = 26.0)
kp <- ANA[olcu == "100 dogumda", .(kontrol = donem, bulunan = round(est, 1), beklenen = ref[donem])][, gecti := abs(bulunan - beklenen) < 1e-9]
st <- merge(ANA[olcu == "yasa standart", .(dalga = as.integer(donem), est, alt, ust)], KOPRU$kal$std[, .(dalga, e = 100 * obez_std_kal, a = 100 * alt, u = 100 * ust)], by = "dalga")
sf <- st[, max(abs(est - e), abs(alt - a), abs(ust - u))]
kp <- rbind(kp, data.table(kontrol = "kayıtlı aralıklarla en büyük fark", bulunan = sf, beklenen = 0, gecti = sf < 1e-8))
ev_yaz(kp, "kapi.csv")
if (!DENEME && !all(kp$gecti)) stop("kapı tutmadı: Results/eksik_veri/kapi.csv")

x <- ev_oku(v)
DK <- ev_dokum(v, x)
x <- x[eksik == 1L | gecerli == TRUE]
x[eksik == 1L, `:=`(obez = NA_integer_)]
MD <- ev_eksik_modeli(x)
log_yaz("eksiklik modeli bitti")
AT <- ev_ata(x)
OZ <- ev_atama_ozet(x, AT, v)
log_yaz("atama özetleri bitti")
kos <- function(ad, k) ev_sonuc(ev_kalibre(k), D)[, yontem := ad]
SR <- ev_serbest(ev_kur())
TUM <- rbindlist(c(
  list(copy(ANA)[, yontem := "Tam kayit (ana)"], kos("Coklu atama", ev_kur(OZ$hucre, OZ$bant))),
  lapply(EV_K, function(k) { z <- ev_mnar(OZ, k); kos(paste0("Eksiklerde odds x ", k), ev_kur(z$hucre, z$bant)) }),
  list(ev_sonuc(ev_kalibre(ev_kur()), ev_dogum_kayitli())[, yontem := "Kayitli dogumlar (TUIK)"], kos("2013 kalibrasyonu yalniz TSA 2014", ev_kur(y2013 = 2014L)), ev_sonuc(SR, D)[, yontem := "Serbest egimli kalibrasyon"], kos("Tasarim etkisi 1,5", ev_kur(tasarim = 1.5)), kos("Tasarim etkisi 2", ev_kur(tasarim = 2)),
       ev_havuz(OZ, D)[, yontem := "Denetim: atama basina onyukleme"])))
DV <- ev_devrilme(OZ, D)
TE <- ev_tasarim_esigi(D)
log_yaz("kalibrasyon ve ayrıştırma bitti")

ev_yaz(x[, .(n = .N, s = sum(w)), keyby = .(dalga, kir, kir_ham)][, .(kir, kir_ham, n, agirlikli_yuzde = 100 * s / sum(s)), by = dalga], "kir_kent_kodlari.csv")
ev_yaz(DK$ana, "dokum.csv")
ev_yaz(DK$pay, "eksik_paylari.csv")
ev_yaz(DK$yigilma, "yigilma.csv")
ev_yaz(DK$yardimci, "yardimci_degisken_eksik.csv")
ev_yaz(MD$or, "eksiklik_modeli_or.csv")
ev_yaz(MD$obez_egitim, "obezite_egitim_or.csv")
ev_yaz(OZ$hucre[, .(dalga, yas_grup, n_eksik = ev_gizle(n_eksik), eksik_yuzde = 100 * m, tam_kayit = 100 * p_goz, atanmis = 100 * p, eksiklerde_atanan = fifelse(n_eksik < 20L, NA_real_, 100 * p_eks), fmi)], "atama_yas_grubu.csv")
ev_yaz(OZ$bant[, .(dalga, bant, tam_kayit = 100 * p_goz, atanmis = 100 * p, fmi)], "atama_bant.csv")
ev_yaz(OZ$eksik, "atama_dagilim.csv")
ev_yaz(OZ$egitim, "atama_egitim_2014_karsilastirma.csv")
ev_yaz(AT$yakinsama, "atama_yakinsama.csv")
ev_yaz(TUM[, .(yontem, olcu, donem, est, alt, ust)], "tahminler.csv")
ev_yaz(DV, "devrilme.csv")
ev_yaz(TE, "tasarim_esigi.csv")
ev_yaz(data.table(phi = SR$phi, alt = SR$phi_ga[1], ust = SR$phi_ga[2]), "serbest_egim.csv")
writeLines(capture.output(sessionInfo()), file.path(EV_SONUC, "sessionInfo_eksik_veri.txt"))
log_yaz("eksik_veri.R bitti: Results/eksik_veri")
