suppressPackageStartupMessages(library(fixest))

BANT <- c("15–19" = "15–19", "20–24" = "20–29", "25–29" = "20–29", "30–34" = "30–39", "35–39" = "30–39", "40–44" = "40–49", "45–49" = "40–49")
BANTLAR <- c("15–19", "20–29", "30–39", "40–49")

tsa_bant <- function(t) {
  v <- t$veri
  out <- list()
  for (y in TSA_DALGA$dalga) {
    vi <- v[dalga == y]
    vi[, bant := factor(BANT[as.character(yas_grup)], levels = BANTLAR)]
    ds <- tsa_tasarim(vi)
    a <- as.data.table(svyby(~obez, ~bant, ds, svymean, vartype = "se"))
    setnames(a, c("bant", "p", "se"))
    a[, `:=`(dalga = y, n = vi[gecerli == TRUE, .N, by = bant][match(a$bant, bant), N])]
    out[[length(out) + 1L]] <- a
  }
  rbindlist(out)
}

kalibrasyon_capalari <- function(tb, ile_2008 = FALSE) {
  k <- fread(file.path(GIRDI, "kalibrasyon_olculmus.csv"), encoding = "UTF-8")
  k[, yas_grubu := gsub("-", "–", yas_grubu)]
  tum <- k[arastirma == "TNSA" & grepl("^all women", evren) & yas_grubu %in% BANTLAR & !is.na(obez_yuzde)]
  tum <- tum[, .(capa = paste0("TNSA ", yil), capa_yil = yil, bant = yas_grubu, p_olc = obez_yuzde / 100, n_olc = n)]
  s <- tb[dalga %in% c(2012L, 2014L, 2019L)]
  esle <- rbind(
    s[dalga %in% c(2012L, 2014L), .(capa_yil = 2013L, p_oz = mean(p), se_oz = sqrt(sum(se^2)) / 2, tsa = "TSA 2012 + 2014"), by = bant],
    s[dalga == 2019L, .(capa_yil = 2018L, p_oz = p, se_oz = se, tsa = "TSA 2019"), by = bant])
  m <- merge(tum, esle, by = c("capa_yil", "bant"))
  if (ile_2008) {
    k8 <- k[arastirma == "TNSA" & yil == 2008 & !yas_grubu %in% "15–49" & !is.na(obez_yuzde)]
    k8[, bant := BANT[yas_grubu]]
    k8 <- k8[, .(p_olc = sum(obez_yuzde / 100 * n) / sum(n), n_olc = sum(n)), by = bant]
    k8 <- merge(k8, tb[dalga == 2008L, .(bant, p_oz = p, se_oz = se)], by = "bant")
    k8[, `:=`(capa = "TNSA 2008 (mothers)", capa_yil = 2008L, tsa = "TSA 2008")]
    m <- rbind(m, k8, fill = TRUE)
  }
  m[, `:=`(fark = qlogis(p_olc) - qlogis(p_oz), se_olc_logit = 1 / sqrt(n_olc * p_olc * (1 - p_olc)), se_oz_logit = se_oz / (p_oz * (1 - p_oz)))]
  m[]
}

tbsa_denetim <- function(kal) {
  k <- fread(file.path(GIRDI, "kalibrasyon_olculmus.csv"), encoding = "UTF-8")[arastirma == "TBSA" & !is.na(obez_yuzde)]
  k[, yas_grubu := gsub("-", "–", yas_grubu)]
  es <- list("19–30" = c("20–24", "25–29"), "31–50" = c("30–34", "35–39", "40–44", "45–49"))
  dl <- list("2010" = 2010L, "2017" = c(2016L, 2019L))
  h <- kal$hucre
  rbindlist(lapply(seq_len(nrow(k)), function(i) {
    r <- k[i]; g <- es[[r$yas_grubu]]; w <- dl[[as.character(r$yil)]]
    if (is.null(g) || is.null(w)) return(NULL)
    x <- h[dalga %in% w & as.character(yas_grup) %in% g]
    data.table(arastirma = paste("TBSA", r$yil), yas_grubu = r$yas_grubu, olculmus_yuzde = r$obez_yuzde, n_olculmus = r$n, tsa_dalgalari = paste(w, collapse = " + "), tsa_yas_gruplari = paste(g, collapse = ", "),
               tsa_oz_bildirim_yuzde = 100 * weighted.mean(x$obez, x$n), tsa_kalibre_yuzde = 100 * weighted.mean(x$p_kal, x$n), not = "yaklaşık eşleşme: TBSA bantları TSA beşer yıllık gruplarıyla tam örtüşmez")
  }))
}

kalibrasyon_uygula <- function(t, est, ile_2008 = FALSE, B = 5000L, tohum = TOHUM + 21L) {
  tb <- tsa_bant(t)
  cp <- kalibrasyon_capalari(tb, ile_2008)
  theta <- cp[, .(theta = mean(fark), k = .N), by = bant]
  serbest <- lm(qlogis(p_olc) ~ 0 + bant + qlogis(p_oz), data = cp)
  phi <- unname(coef(serbest)["qlogis(p_oz)"])
  theta_s <- coef(serbest)[grepl("^bant", names(coef(serbest)))]
  theta_s <- data.table(bant = sub("^bant", "", names(theta_s)), theta_serbest = unname(theta_s))
  h <- copy(est$hucre)
  h[, bant := BANT[as.character(yas_grup)]]
  h[, `:=`(lg = qlogis(obez), se_lg = se.obez / (obez * (1 - obez)))]
  h <- merge(h, theta, by = "bant")
  h <- merge(h, theta_s, by = "bant")
  h[, `:=`(p_kal = plogis(theta + lg), p_kal_serbest = plogis(theta_serbest + phi * lg))]
  set.seed(tohum)
  capa_yillar <- unique(cp$capa_yil)
  nh <- nrow(h)
  dr <- matrix(NA_real_, B, nh)
  for (b in seq_len(B)) {
    sec <- sample(capa_yillar, length(capa_yillar), replace = TRUE)
    cb <- rbindlist(lapply(sec, function(y) cp[capa_yil == y]))
    cb[, f := (qlogis(p_olc) + rnorm(.N, 0, se_olc_logit)) - (qlogis(p_oz) + rnorm(.N, 0, se_oz_logit))]
    th <- cb[, .(th = mean(f)), by = bant]
    thv <- th$th[match(h$bant, th$bant)]
    dr[b, ] <- thv + h$lg + rnorm(nh, 0, h$se_lg)
  }
  h[, `:=`(p_kal_alt = plogis(apply(dr, 2, quantile, 0.025)), p_kal_ust = plogis(apply(dr, 2, quantile, 0.975)), se_lg_kal = apply(dr, 2, sd))]
  w <- WHO_STD / sum(WHO_STD)
  ix <- match(h$yas_grup, names(WHO_STD))
  std_draw <- sapply(TSA_DALGA$dalga, function(y) { j <- which(h$dalga == y); as.vector(plogis(dr[, j, drop = FALSE]) %*% w[ix[j]]) })
  colnames(std_draw) <- TSA_DALGA$dalga
  std <- data.table(dalga = TSA_DALGA$dalga,
                    obez_std_kal = sapply(TSA_DALGA$dalga, function(y) sum(h[dalga == y][order(yas_grup), p_kal] * w)),
                    alt = apply(std_draw, 2, quantile, 0.025), ust = apply(std_draw, 2, quantile, 0.975))
  list(hucre = h, std = std, capalar = cp, theta = merge(theta, theta_s, by = "bant"), phi = phi, bant = tb)
}

panel_kur <- function(kal, lba) {
  h <- copy(kal$hucre)[dalga %in% c(2008L, 2010L, 2012L, 2014L, 2016L, 2019L, 2022L)]
  h[, yas := gsub("–", "-", as.character(yas_grup))]
  l <- lba[, .(dalga = yil, yas, h_ort = h, dogum, sayi)]
  p <- merge(h, l, by = c("dalga", "yas"))
  orta <- c("15-19" = 17, "20-24" = 22, "25-29" = 27, "30-34" = 32, "35-39" = 37, "40-44" = 42, "45-49" = 47)
  p[, kohort := 5L * ((dalga - orta[yas]) %/% 5L)]
  p[, `:=`(lnh = log(h_ort), x_kal = qlogis(p_kal), x_oz = lg, x_serbest = qlogis(p_kal_serbest), w_kal = 1 / se_lg_kal^2, w_oz = 1 / se_lg^2)]
  p[]
}

webb <- function(G) sample(c(-sqrt(1.5), -1, -sqrt(0.5), sqrt(0.5), 1, sqrt(1.5)), G, replace = TRUE)

wild_kume <- function(p, xvar, wvar, B = 9999L, tohum = TOHUM + 31L, aralik = TRUE) {
  d <- copy(p)
  d[, `:=`(x = get(xvar), w = get(wvar))]
  fm <- feols(lnh ~ x | yas + dalga, data = d, weights = ~w, cluster = ~kohort)
  bhat <- unname(coef(fm)["x"]); se <- unname(se(fm)["x"]); t0 <- bhat / se
  Dm <- model.matrix(~ factor(yas) + factor(dalga), d)
  Wh <- sqrt(d$w)
  q <- qr(Dm * Wh)
  xt <- qr.resid(q, d$x * Wh) / Wh
  yt <- qr.resid(q, d$lnh * Wh) / Wh
  ekb <- sum(d$w * xt^2)
  gidx <- as.integer(factor(d$kohort)); G <- max(gidx)
  et <- yt - bhat * xt
  c_ss <- (se * ekb)^2 / sum(rowsum(d$w * xt * et, gidx)^2)
  set.seed(tohum)
  V <- matrix(0, G, B)
  for (b in seq_len(B)) V[, b] <- webb(G)
  pdeg <- function(b0) {
    e0 <- yt - b0 * xt
    Z <- e0 * V[gidx, , drop = FALSE]
    MZ <- qr.resid(q, Z * Wh) / Wh
    db <- colSums(d$w * xt * Z) / ekb
    U <- MZ - outer(xt, db)
    sstar <- sqrt(c_ss * colSums(rowsum(d$w * xt * U, gidx)^2)) / ekb
    ts <- db / sstar
    ts <- ts[is.finite(ts)]
    list(p = (1 + sum(abs(ts) >= abs((bhat - b0) / se))) / (length(ts) + 1), ts = ts)
  }
  p0 <- pdeg(0)
  out <- list(beta = bhat, se = se, t = t0, p_wild = p0$p, G = G, n = nrow(d), B = length(p0$ts),
              ga_t = bhat + c(-1, 1) * quantile(abs(p0$ts), 0.95) * se, c_ss = c_ss)
  if (!aralik) return(out)
  uc <- function(yon) {
    adim <- se / 4
    ic <- bhat; dis <- bhat + yon * adim
    k <- 0L
    while (pdeg(dis)$p >= 0.05 && k < 400L) { ic <- dis; dis <- dis + yon * adim; k <- k + 1L }
    if (k >= 400L) return(NA_real_)
    while (abs(dis - ic) > 1e-6) { o <- (ic + dis) / 2; if (pdeg(o)$p >= 0.05) ic <- o else dis <- o }
    ic
  }
  out$ga <- c(uc(-1), uc(1))
  out
}

deaton_duzeltme <- function(p, xvar, wvar, sevar) {
  d <- copy(p)
  d[, `:=`(x = get(xvar), w = get(wvar), s2 = get(sevar)^2)]
  Dm <- model.matrix(~ factor(yas) + factor(dalga), d)
  W <- d$w
  Wh <- sqrt(W)
  q <- qr(Dm * Wh)
  rx <- qr.resid(q, d$x * Wh)
  ry <- qr.resid(q, d$lnh * Wh)
  H <- rowSums(qr.Q(q)^2)
  num <- sum(rx * ry)
  den <- sum(rx^2) - sum(W * d$s2 * (1 - H))
  list(beta = if (den > 0) num / den else NA_real_, beta_naif = num / sum(rx^2), duzeltme_payi = sum(W * d$s2 * (1 - H)) / sum(rx^2), tanimli = den > 0)
}

kopru_analizleri <- function(t, est, lba, B = 9999L) {
  kal <- kalibrasyon_uygula(t, est)
  kal8 <- kalibrasyon_uygula(t, est, ile_2008 = TRUE, tohum = TOHUM + 22L)
  p <- panel_kur(kal, lba)
  ana <- wild_kume(p, "x_kal", "w_kal", B)
  oz <- wild_kume(p, "x_oz", "w_oz", B, TOHUM + 32L)
  p[, w_serbest := w_kal]
  ser <- wild_kume(p, "x_serbest", "w_serbest", B, TOHUM + 31L)
  p8 <- p[dalga != 2008L]
  y08 <- wild_kume(p8, "x_kal", "w_kal", B, TOHUM + 34L)
  p_c8 <- panel_kur(kal8, lba)
  c8 <- wild_kume(p_c8, "x_kal", "w_kal", B, TOHUM + 35L)
  p[, w_dogum := dogum]
  dg <- wild_kume(p, "x_kal", "w_dogum", B, TOHUM + 36L)
  dz <- deaton_duzeltme(p, "x_kal", "w_kal", "se_lg")
  ozet <- rbindlist(list(
    data.table(analiz = "Ana: kalibre (φ = 1), ters varyans ağırlıklı", beta = ana$beta, se = ana$se, p_wild = ana$p_wild, ga_alt = ana$ga[1], ga_ust = ana$ga[2], G = ana$G, n = ana$n, B = ana$B),
    data.table(analiz = "J1: kalibrasyonsuz öz bildirim", beta = oz$beta, se = oz$se, p_wild = oz$p_wild, ga_alt = oz$ga[1], ga_ust = oz$ga[2], G = oz$G, n = oz$n, B = oz$B),
    data.table(analiz = "J2: serbest φ kalibrasyonu", beta = ser$beta, se = ser$se, p_wild = ser$p_wild, ga_alt = ser$ga[1], ga_ust = ser$ga[2], G = ser$G, n = ser$n, B = ser$B),
    data.table(analiz = "J3: ölçüm hatası düzeltmeli (Deaton)", beta = dz$beta, se = NA_real_, p_wild = NA_real_, ga_alt = NA_real_, ga_ust = NA_real_, G = ana$G, n = ana$n, B = NA_integer_, duzeltme_payi = dz$duzeltme_payi),
    data.table(analiz = "J4: 2008 dalgası dışlanmış", beta = y08$beta, se = y08$se, p_wild = y08$p_wild, ga_alt = y08$ga[1], ga_ust = y08$ga[2], G = y08$G, n = y08$n, B = y08$B),
    data.table(analiz = "J5: TNSA 2008 (anneler) çapası eklenmiş", beta = c8$beta, se = c8$se, p_wild = c8$p_wild, ga_alt = c8$ga[1], ga_ust = c8$ga[2], G = c8$G, n = c8$n, B = c8$B),
    data.table(analiz = "J6: WPP doğum sayısıyla ağırlıklı", beta = dg$beta, se = dg$se, p_wild = dg$p_wild, ga_alt = dg$ga[1], ga_ust = dg$ga[2], G = dg$G, n = dg$n, B = dg$B)), fill = TRUE)
  ga_t <- list(ana, oz, ser, NULL, y08, c8, dg)
  ozet[, `:=`(ga_alt_t = vapply(ga_t, function(z) if (is.null(z)) NA_real_ else z$ga_t[1], 0), ga_ust_t = vapply(ga_t, function(z) if (is.null(z)) NA_real_ else z$ga_t[2], 0), aralik_yontemi = fifelse(is.na(ga_alt), NA_character_, "test tersine çevirme (wild küme bootstrap, Webb, ortak çekiliş matrisi)"))]
  fw <- tryCatch({
    d <- copy(p)[, `:=`(x = x_kal, w = w_kal)]
    fm <- feols(lnh ~ x + factor(yas) + factor(dalga), data = d, weights = ~w, cluster = ~kohort)
    dqrng::dqset.seed(TOHUM + 31L); set.seed(TOHUM + 31L)
    bt <- fwildclusterboot::boottest(fm, param = "x", clustid = "kohort", B = B, type = "webb", impose_null = TRUE, p_val_type = "two-tailed", conf_int = TRUE, sign_level = 0.05)
    data.table(analiz = "Ana: fwildclusterboot::boottest() karşılaştırması", beta = unname(coef(fm)["x"]), se = unname(se(fm)["x"]), p_wild = unname(bt$p_val), ga_alt = unname(bt$conf_int[1]), ga_ust = unname(bt$conf_int[2]),
               G = ana$G, n = ana$n, B = B, aralik_yontemi = paste0("fwildclusterboot ", as.character(packageVersion("fwildclusterboot")), " boottest (Webb, impose_null, test tersine çevirme; sabit etkiler kukla değişkenle, çünkü boottest ağırlıklı sabit etki kestirimini desteklemiyor)"))
  }, error = function(e) data.table(analiz = "Ana: fwildclusterboot::boottest() karşılaştırması", aralik_yontemi = paste("hesaplanamadı:", conditionMessage(e))))
  ozet <- rbind(ozet, fw, fill = TRUE)
  list(kal = kal, kal8 = kal8, panel = p, ozet = ozet, deaton = dz)
}
