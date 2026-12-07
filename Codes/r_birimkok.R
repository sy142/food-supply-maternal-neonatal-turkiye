suppressPackageStartupMessages({
  library(urca)
  library(strucchange)
  library(sandwich)
  library(lmtest)
})

adf_sec <- function(y, tur, lag_max = 3L) {
  y <- as.numeric(y); n <- length(y)
  aic <- vapply(0:lag_max, function(k) {
    m <- ur.df(y[(lag_max - k + 1L):n], type = tur, lags = k)
    e <- m@testreg$residuals; nn <- length(e)
    nn * log(sum(e^2) / nn) + 2 * nrow(m@testreg$coefficients)
  }, numeric(1))
  k <- (0:lag_max)[which.min(aic)]
  m2 <- ur.df(y, type = tur, lags = k)
  list(stat = unname(m2@teststat[1]), cv5 = unname(m2@cval[1, "5pct"]), cv1 = unname(m2@cval[1, "1pct"]), cv10 = unname(m2@cval[1, "10pct"]), lag = k)
}

pp_sec <- function(y, model) {
  m <- ur.pp(y, type = "Z-tau", model = model, lags = "short")
  list(stat = unname(m@teststat[1]), cv5 = unname(m@cval[1, "5pct"]))
}

kpss_sec <- function(y, tur) {
  m <- ur.kpss(y, type = tur, lags = "short")
  list(stat = unname(m@teststat[1]), cv5 = unname(m@cval[1, "5pct"]))
}

dfgls_sec <- function(y, model, lag) {
  m <- ur.ers(y, type = "DF-GLS", model = model, lag.max = max(1L, lag))
  list(stat = unname(m@teststat[1]), cv5 = unname(m@cval[1, "5pct"]))
}

za_sec <- function(y, model, lag, yillar) {
  m <- tryCatch(ur.za(y, model = model, lag = lag), error = function(e) NULL)
  if (is.null(m)) return(list(stat = NA_real_, cv5 = NA_real_, kirilma = NA_integer_))
  list(stat = unname(m@teststat[1]), cv5 = unname(m@cval[2]), kirilma = yillar[m@bpoint])
}

ls_istatistik <- function(y, model = c("A", "C"), m = 1L, kmax = 3L, kirp = 0.1) {
  model <- match.arg(model)
  n <- length(y)
  tt <- seq_len(n)
  dy <- diff(y)
  bas <- max(2L, ceiling(kirp * n)); son <- min(n - 2L, floor((1 - kirp) * n))
  adaylar <- bas:son
  if (m == 1L) kombin <- matrix(adaylar, ncol = 1) else {
    ara <- if (model == "A") 2L else 3L
    kombin <- t(combn(adaylar, 2))
    kombin <- kombin[kombin[, 2] - kombin[, 1] >= ara, , drop = FALSE]
  }
  en_iyi <- list(stat = Inf, tb = NA, k = NA)
  for (r in seq_len(nrow(kombin))) {
    tb <- kombin[r, ]
    Z <- cbind(1, tt)
    for (j in seq_along(tb)) {
      D <- as.numeric(tt >= tb[j] + 1)
      Z <- cbind(Z, D)
      if (model == "C") Z <- cbind(Z, (tt - tb[j]) * D)
    }
    dZ <- diff(Z)[, -1, drop = FALSE]
    d <- .lm.fit(dZ, dy)$coefficients
    psi <- y[1] - sum(Z[1, -1] * d)
    S <- y - psi - as.vector(Z[, -1, drop = FALSE] %*% d)
    dS <- c(NA, diff(S))
    k <- kmax
    repeat {
      ix <- (k + 2L):n
      X <- cbind(dZ[ix - 1L, , drop = FALSE], S[ix - 1L])
      if (k > 0) for (i in seq_len(k)) X <- cbind(X, dS[ix - i])
      yy <- dy[ix - 1L]
      f <- .lm.fit(X, yy)
      e <- f$residuals
      df <- length(yy) - ncol(X)
      s2 <- sum(e^2) / df
      XtXi <- tryCatch(chol2inv(qr.R(qr(X))), error = function(e) NULL)
      if (is.null(XtXi)) { tst <- NA; break }
      se <- sqrt(diag(XtXi) * s2)
      tval <- f$coefficients / se
      if (k == 0 || abs(tval[ncol(X)]) > 1.645) { tst <- tval[ncol(dZ) + 1L]; break }
      k <- k - 1L
    }
    if (!is.na(tst) && tst < en_iyi$stat) en_iyi <- list(stat = unname(tst), tb = tb, k = k)
  }
  en_iyi
}

LS_TEKRAR <- as.integer(Sys.getenv("LS_TEKRAR", "1000"))

ls_kritik <- function(n, model, m, tekrar = LS_TEKRAR, tohum = TOHUM + 11L) {
  onbellek("ls_kritik", list(n, model, m, tekrar, tohum, deparse(ls_istatistik)), {
    taban <- tohum + n * 10L + m + if (model == "C") 1000L else 0L
    tek <- function(i) { set.seed(taban + i * 7919L); ls_istatistik(cumsum(rnorm(n)), model, m)$stat }
    s <- if (exists("KUME") && !is.null(KUME)) unlist(parallel::parLapply(KUME, seq_len(tekrar), tek)) else vapply(seq_len(tekrar), tek, numeric(1))
    c(cv1 = unname(quantile(s, 0.01)), cv5 = unname(quantile(s, 0.05)), cv10 = unname(quantile(s, 0.10)))
  })
}

bai_perron <- function(y, yillar) {
  d <- data.frame(y = y, t = seq_along(y))
  h <- 6L
  bp <- tryCatch(breakpoints(y ~ t, data = d, h = h, breaks = 2), error = function(e) NULL)
  if (is.null(bp)) return(list(m = NA, kirilmalar = NA_character_, supF = NA, supF_p = NA))
  bic <- summary(bp)$RSS["BIC", ]
  m <- as.integer(names(bic)[which.min(bic)])
  kir <- if (m > 0) yillar[breakpoints(bp, breaks = m)$breakpoints] else integer(0)
  fs <- tryCatch(Fstats(y ~ t, data = d, from = h), error = function(e) NULL)
  sp <- if (is.null(fs)) NA else sctest(fs, type = "supF")$p.value
  list(m = m, kirilmalar = paste(kir, collapse = ";"), supF = if (is.null(fs)) NA else max(fs$Fstats), supF_p = unname(sp))
}

birim_kok_seri <- function(y, yillar, ad, ls = TRUE, bp = TRUE) {
  sonuc <- list()
  for (d in 0:2) {
    z <- if (d == 0) y else diff(y, differences = d)
    zy <- yillar[(d + 1):length(yillar)]
    adf <- adf_sec(z, "trend")
    adf_c <- adf_sec(z, "drift")
    pp <- pp_sec(z, "trend")
    kp <- kpss_sec(z, "tau")
    kp_mu <- kpss_sec(z, "mu")
    gl <- dfgls_sec(z, "trend", adf$lag)
    za <- za_sec(z, "both", adf$lag, zy)
    za_a <- za_sec(z, "intercept", adf$lag, zy)
    za_b <- za_sec(z, "trend", adf$lag, zy)
    lsm <- if (d == 0) "C" else "A"
    if (ls) {
      ls1 <- ls_istatistik(z, lsm, 1L)
      ls2 <- ls_istatistik(z, lsm, 2L)
      k1 <- ls_kritik(length(z), lsm, 1L)
      k2 <- ls_kritik(length(z), lsm, 2L)
    } else {
      ls1 <- ls2 <- list(stat = -Inf, tb = integer(0))
      k1 <- k2 <- c(cv5 = Inf)
    }
    sonuc[[d + 1L]] <- data.table(seri = ad, fark = d, T = length(z),
      adf = adf$stat, adf_cv5 = adf$cv5, adf_lag = adf$lag, adf_red = adf$stat < adf$cv5,
      adf_sabit = adf_c$stat, adf_sabit_cv5 = adf_c$cv5, adf_sabit_red = adf_c$stat < adf_c$cv5,
      pp = pp$stat, pp_cv5 = pp$cv5, pp_red = pp$stat < pp$cv5,
      kpss = kp$stat, kpss_cv5 = kp$cv5, kpss_durağan = kp$stat < kp$cv5,
      kpss_mu = kp_mu$stat, kpss_mu_cv5 = kp_mu$cv5, kpss_mu_durağan = kp_mu$stat < kp_mu$cv5,
      dfgls = gl$stat, dfgls_cv5 = gl$cv5, dfgls_red = gl$stat < gl$cv5,
      za = za$stat, za_cv5 = za$cv5, za_red = isTRUE(za$stat < za$cv5), za_kirilma = za$kirilma,
      za_A = za_a$stat, za_A_cv5 = za_a$cv5, za_A_red = isTRUE(za_a$stat < za_a$cv5), za_A_kirilma = za_a$kirilma,
      za_B = za_b$stat, za_B_cv5 = za_b$cv5, za_B_red = isTRUE(za_b$stat < za_b$cv5), za_B_kirilma = za_b$kirilma,
      ls_model = lsm, ls1 = ls1$stat, ls1_cv5 = k1["cv5"], ls1_red = isTRUE(ls1$stat < k1["cv5"]), ls1_kirilma = paste(zy[ls1$tb], collapse = ";"),
      ls2 = ls2$stat, ls2_cv5 = k2["cv5"], ls2_red = isTRUE(ls2$stat < k2["cv5"]), ls2_kirilma = paste(zy[ls2$tb], collapse = ";"))
  }
  b <- rbindlist(sonuc)
  kr <- kural_karar(b)
  b[, `:=`(karar_I = kr$karar, karar_gerekce = kr$gerekce)]
  b[, kirilmali_durağan := fark == 0 & (za_red & (ls1_red | ls2_red))]
  if (bp) {
    bpr <- bai_perron(y, yillar)
    b[, `:=`(bp_m = bpr$m, bp_kirilmalar = bpr$kirilmalar, bp_supF = bpr$supF, bp_supF_p = bpr$supF_p)]
  }
  b
}

kural_karar <- function(b) {
  karar <- NA_integer_
  gerekce <- character(0)
  for (d in 0:2) {
    r <- b[fark == d]
    adf_dur <- r$adf_red; kpss_dur <- r$kpss_durağan
    ls_red <- r$ls1_red || r$ls2_red
    if (adf_dur == kpss_dur) {
      durağan <- adf_dur
      gerekce <- c(gerekce, sprintf("d=%d: ADF ve KPSS uyumlu (%s)", d, if (durağan) "durağan" else "birim kök"))
    } else {
      oy <- sum(c(adf_dur, kpss_dur, r$za_red, r$dfgls_red))
      durağan <- oy >= 3 && r$za_red && ls_red
      gerekce <- c(gerekce, sprintf("d=%d: ADF/KPSS çelişkili; ZA=%s, DF-GLS=%s, LS=%s; çoğunluk %d/4 -> %s", d, r$za_red, r$dfgls_red, ls_red, oy, if (durağan) "durağan (kırılmalı sınamalar da reddediyor)" else "birim kök (ihtiyatlı yön)"))
    }
    if (durağan) { karar <- d; break }
  }
  if (is.na(karar)) karar <- 3L
  list(karar = karar, gerekce = paste(gerekce, collapse = " | "))
}

duzlestirme_benzetimi <- function(tekrar = 200L, n = 34L, df_sp = 8, tohum = TOHUM + 41L) {
  surecler <- data.table(sure = c("I(1)", "I(2)", "I(1)", "I(2)"), duzlestirme = c("yok", "yok", "spline", "spline"))
  tek <- function(i, sure, duz) {
    set.seed(tohum + i * 104729L + (sure == "I(2)") * 17L + (duz == "spline") * 31L)
    e <- rnorm(n, 0, 0.02)
    y <- if (sure == "I(1)") cumsum(0.01 + e) else cumsum(cumsum(0.002 + e / 10))
    if (duz == "spline") y <- smooth.spline(seq_len(n), y, df = df_sp)$y
    b <- birim_kok_seri(y, 1990L + seq_len(n) - 1L, "sim", ls = FALSE, bp = FALSE)
    b$karar_I[1]
  }
  out <- list()
  for (r in seq_len(nrow(surecler))) {
    su <- surecler$sure[r]; du <- surecler$duzlestirme[r]
    f <- function(i) tek(i, su, du)
    k <- if (exists("KUME") && !is.null(KUME)) unlist(parallel::parLapply(KUME, seq_len(tekrar), function(i, su, du, tek) tek(i, su, du), su = su, du = du, tek = tek)) else vapply(seq_len(tekrar), f, integer(1))
    out[[r]] <- data.table(surec = su, duzlestirme = du, tekrar = tekrar, I0 = mean(k == 0), I1 = mean(k == 1), I2 = mean(k == 2), I2_ustu = mean(k >= 3))
  }
  rbindlist(out)
}

birim_kok_hepsi <- function(s, seriler) {
  out <- list()
  for (a in seriler) {
    x <- s[!is.na(get(a)), .(yil, v = get(a))]
    yy <- x$yil
    if (any(diff(yy) != 1)) stop("İç boşluklu seri: ", a)
    out[[a]] <- birim_kok_seri(x$v, yy, a)
  }
  rbindlist(out)
}

betimleyici_egilim <- function(s, seriler) {
  rbindlist(lapply(seriler, function(a) {
    x <- s[!is.na(get(a)), .(yil, v = get(a))]
    if (nrow(x) < 5 || any(x$v <= 0)) return(NULL)
    m <- lm(log(v) ~ yil, data = x)
    nw <- NeweyWest(m, lag = NULL, prewhite = FALSE, adjust = TRUE)
    b <- coef(m)[2]; se <- sqrt(nw[2, 2])
    data.table(seri = a, ilk_yil = min(x$yil), son_yil = max(x$yil), ilk = x$v[1], son = x$v[nrow(x)],
               toplam_degisim_yuzde = 100 * (x$v[nrow(x)] / x$v[1] - 1),
               yillik_ort_degisim_yuzde = 100 * (exp(b) - 1), alt = 100 * (exp(b - 1.96 * se) - 1), ust = 100 * (exp(b + 1.96 * se) - 1))
  }))
}
