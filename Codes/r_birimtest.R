kisit_matrisi_testi <- function() {
  set.seed(TOHUM + 51L)
  n <- 34L
  Y <- cbind(x = cumsum(rnorm(n)), y = cumsum(rnorm(n)))
  D <- det_matris(1990:2023)
  p <- 2L; dmax <- 1L
  w <- mwald_hesap(Y, p, dmax, D, 1L, 2L)
  ts <- var_tasarim(Y, p + dmax, D)
  X <- ts$X
  sec_beklenen <- which(colnames(X) %in% c("x_l1", "x_l2"))
  ok1 <- identical(sort(w$sec), sort(sec_beklenen))
  ok2 <- !("x_l3" %in% colnames(X)[w$sec])
  f <- lm(ts$Yt[, 2] ~ 0 + X)
  R <- matrix(0, 2, ncol(X)); R[1, sec_beklenen[1]] <- 1; R[2, sec_beklenen[2]] <- 1
  b <- coef(f); V <- vcov(f)
  W_lm <- as.numeric(t(R %*% b) %*% solve(R %*% V %*% t(R)) %*% (R %*% b))
  data.table(sinama = c("Kısıt matrisi yalnız X'in ilk p gecikmesini seçiyor", "Fazladan d_max gecikmesi kısıtta değil", "MWALD, lm() ile kurulmuş Wald istatistiğine eşit"),
             sonuc = c(ok1, ok2, abs(W_lm - w$W) < 1e-8), ayrinti = c(paste(colnames(X)[w$sec], collapse = ", "), paste(colnames(X)[(ncol(D) + 2L * p + 1L):ncol(X)], collapse = ", "), sprintf("%.10f vs %.10f", w$W, W_lm)))
}

bootstrap_birim_test <- function(tekrar = 1000L, B = 499L, n = 34L, tohum = TOHUM + 61L) {
  senaryolar <- c("boyut: bağımsız iki rastgele yürüyüş", "güç: x_{t−1} → y_t (gecikmeli bağımlılık)",
                  "boyut: düzey kaymalı bağımsız yürüyüşler, DU2003 modelde", "boyut: spline ile düzleştirilmiş bağımsız yürüyüşler, d_max = 2",
                  "boyut: sürüklenmesi 2003'te kırılan bağımsız yürüyüşler, DU2003 modelde",
                  "güç: M3 yapısı (p = 3, d_max = 2, DU2011)", "güç: M7 yapısı (p = 2, d_max = 1, DU2010, DU2013, DP2013)")
  tek <- function(i, sc) {
    set.seed(tohum + i * 7919L + sc * 104729L)
    yil <- 1990L + seq_len(n) - 1L
    ex <- rnorm(n); ey <- rnorm(n)
    kuk <- NULL; dmax <- 1L; sabit_p <- NA_integer_
    if (sc == 1L) { x <- cumsum(ex); y <- cumsum(ey) }
    if (sc == 2L) { x <- cumsum(ex); y <- numeric(n); for (t in 2:n) y[t] <- 0.6 * y[t - 1] + 0.5 * x[t - 1] + ey[t] }
    if (sc == 3L) { du <- as.numeric(yil >= 2003L); x <- cumsum(ex) + 3 * du; y <- cumsum(ey) + 3 * du; kuk <- data.table(ad = "DU2003", tur = "DU", yil = 2003L, yil_son = 2003L) }
    if (sc == 4L) { x <- smooth.spline(seq_len(n), cumsum(ex), df = 8)$y; y <- smooth.spline(seq_len(n), cumsum(ey), df = 8)$y; dmax <- 2L }
    if (sc == 5L) { du <- as.numeric(yil >= 2003L); x <- cumsum(ex + 0.5 * du); y <- cumsum(ey + 0.5 * du); kuk <- data.table(ad = "DU2003", tur = "DU", yil = 2003L, yil_son = 2003L) }
    if (sc %in% 6:7) { x <- cumsum(ex); y <- numeric(n); for (t in 2:n) y[t] <- 0.6 * y[t - 1] + 0.5 * x[t - 1] + ey[t] }
    if (sc == 6L) { sabit_p <- 3L; dmax <- 2L; kuk <- data.table(ad = "DU2011", tur = "DU", yil = 2011L, yil_son = 2011L) }
    if (sc == 7L) { sabit_p <- 2L; kuk <- data.table(ad = c("DU2010", "DU2013", "DP2013"), tur = c("DU", "DU", "DP"), yil = c(2010L, 2013L, 2013L), yil_son = c(2010L, 2013L, 2013L)) }
    Y <- cbind(x = x, y = y)
    D <- det_matris(yil, kuk)
    exg <- D[, setdiff(colnames(D), c("sabit", "trend")), drop = FALSE]
    if (!ncol(exg)) exg <- NULL
    p <- if (!is.na(sabit_p)) sabit_p else max(tryCatch(as.integer(VARselect(as.data.frame(Y), lag.max = 3L, type = "both", exogen = exg)$selection["SC(n)"]), error = function(e) 1L), dmax)
    w <- mwald_hesap(Y, p, dmax, D, 1L, 2L)
    Ws <- ty_bootstrap(Y, p, dmax, D, 1L, 2L, B, tohum + i, "kalinti")
    Ws <- Ws[is.finite(Ws)]
    Wsw <- ty_bootstrap(Y, p, dmax, D, 1L, 2L, B, tohum + i + 1L, "wild")
    Wsw <- Wsw[is.finite(Wsw)]
    c(asim = pchisq(w$W, p, lower.tail = FALSE), boot = (1 + sum(Ws >= w$W)) / (length(Ws) + 1), wild = (1 + sum(Wsw >= w$W)) / (length(Wsw) + 1), p = p)
  }
  out <- list()
  for (sc in seq_along(senaryolar)) {
    r <- if (exists("KUME") && !is.null(KUME)) parallel::parLapply(KUME, seq_len(tekrar), function(i, sc, tek) tek(i, sc), sc = sc, tek = tek) else lapply(seq_len(tekrar), tek, sc = sc)
    m <- do.call(rbind, r)
    out[[sc]] <- data.table(senaryo = senaryolar[sc], tekrar = tekrar, B = B, T = n,
                            ret_asimptotik = mean(m[, "asim"] < 0.05), ret_bootstrap = mean(m[, "boot"] < 0.05), ret_wild = mean(m[, "wild"] < 0.05),
                            mc_se = sqrt(mean(m[, "boot"] < 0.05) * (1 - mean(m[, "boot"] < 0.05)) / tekrar), mc_se_wild = sqrt(mean(m[, "wild"] < 0.05) * (1 - mean(m[, "wild"] < 0.05)) / tekrar), ort_p = mean(m[, "p"]))
  }
  rbindlist(out)
}

supf_boyut_testi <- function(tekrar = 1000L, n = 34L, L = 3:5, tohum = TOHUM + 72L) {
  tek <- function(i, l) {
    set.seed(tohum + i * 7919L + l * 104729L)
    yil <- 1990L + seq_len(n) - 1L
    Y <- cbind(x = cumsum(rnorm(n)), y = cumsum(rnorm(n)))
    ts <- var_tasarim(Y, l, det_matris(yil))
    supf_sinama(ts$X, ts$Yt[, 2], yil[ts$ix])$p
  }
  rbindlist(lapply(L, function(l) {
    pv <- if (exists("KUME") && !is.null(KUME)) unlist(parallel::parLapply(KUME, seq_len(tekrar), function(i, l, tek) tek(i, l), l = l, tek = tek)) else vapply(seq_len(tekrar), tek, numeric(1), l = l)
    data.table(senaryo = paste0("sup-F boyutu: bağımsız iki rastgele yürüyüş, L = ", l), tekrar = tekrar, T = n, gecerli = sum(is.finite(pv)),
               ret = mean(pv[is.finite(pv)] < 0.05))[, mc_se := sqrt(ret * (1 - ret) / gecerli)]
  }))
}

chow_boyut_testi <- function(tekrar = 1000L, n = 34L, L = 3:5, yil0 = 2010L, tohum = TOHUM + 74L) {
  tek <- function(i, l) {
    set.seed(tohum + i * 7919L + l * 104729L)
    yil <- 1990L + seq_len(n) - 1L
    Y <- cbind(x = cumsum(rnorm(n)), y = cumsum(rnorm(n)))
    ts <- var_tasarim(Y, l, det_matris(yil))
    chow_sinama(ts$X, ts$Yt[, 2], yil[ts$ix], yil0)$p
  }
  rbindlist(lapply(L, function(l) {
    pv <- if (exists("KUME") && !is.null(KUME)) unlist(parallel::parLapply(KUME, seq_len(tekrar), function(i, l, tek) tek(i, l), l = l, tek = tek)) else vapply(seq_len(tekrar), tek, numeric(1), l = l)
    data.table(senaryo = paste0("Chow boyutu (", yil0, "): bağımsız iki rastgele yürüyüş, L = ", l), tekrar = tekrar, T = n, gecerli = sum(is.finite(pv)),
               ret = mean(pv[is.finite(pv)] < 0.05))[, mc_se := sqrt(ret * (1 - ret) / gecerli)]
  }))
}

fbs2010_boyut_testi <- function(tekrar = 2000L, n = 34L, tohum = TOHUM + 73L) {
  yil <- 1990L + seq_len(n) - 1L
  bic <- function(y) {
    d <- data.frame(dy = diff(y), y = y[-1], y1 = y[-n], t = seq_len(n)[-1], du = as.integer(yil[-1] >= 2010L), dp = as.integer(yil[-1] == 2010L))
    c(karar = summary(lm(dy ~ dp, d))$coefficients["dp", 4],
      gecikmeli = summary(lm(y ~ t + y1 + du, d))$coefficients["du", 4],
      statik = summary(lm(y ~ t + du, d))$coefficients["du", 4])
  }
  surec <- list(
    "Random walk with drift" = function() cumsum(0.02 + rnorm(n, sd = 0.05)),
    "Random walk with AR(0.5) differences" = function() cumsum(0.02 + as.numeric(stats::filter(rnorm(n, sd = 0.05), 0.5, method = "recursive"))),
    "Trend-stationary AR(0.6)" = function() 0.02 * seq_len(n) + as.numeric(stats::filter(rnorm(n, sd = 0.05), 0.6, method = "recursive")))
  rbindlist(lapply(seq_along(surec), function(j) {
    set.seed(tohum + j)
    pm <- t(vapply(seq_len(tekrar), function(i) bic(surec[[j]]()), numeric(3)))
    data.table(surec = names(surec)[j], bicim = colnames(pm), tekrar = tekrar, ret = unname(colMeans(pm < 0.05)))[, mc_se := sqrt(ret * (1 - ret) / tekrar)]
  }))
}

urb_boyut_testi <- function(tekrar = 1000L, B = 499L, n = 34L, tohum = TOHUM + 63L) {
  tek <- function(i) {
    set.seed(tohum + i * 7919L)
    yil <- 1990L + seq_len(n) - 1L
    x <- smooth.spline(seq_len(n), cumsum(rnorm(n)), df = 8)$y
    y <- smooth.spline(seq_len(n), cumsum(rnorm(n)), df = 8)$y
    Y <- cbind(x = x, y = y)
    D <- det_matris(yil, data.table(ad = "DU2011", tur = "DU", yil = 2011L, yil_son = 2011L))
    d <- c(x = 2L, y = 1L)
    w <- mwald_hesap(Y, 3L, 2L, D, 1L, 2L)
    Ws <- ty_bootstrap(Y, 3L, 2L, D, 1L, 2L, B, tohum + 500000L + i, "kalinti")
    Ws <- Ws[is.finite(Ws)]
    q <- urb_q_sec(Y, d, D, 3L)$q
    kok <- urb_fit(urb_tasarim(Y, d, D, q, max(d) + q + 1L), 1L, 2L)$kok
    pu <- NA_real_
    if (kok < 1) {
      Wu <- urb_bootstrap(Y, d, D, q, 1L, 2L, 3L, 2L, D, B, tohum + 900000L + i)
      Wu <- Wu[is.finite(Wu)]
      pu <- (1 + sum(Wu >= w$W)) / (length(Wu) + 1)
    }
    c(asim = pchisq(w$W, 3L, lower.tail = FALSE), boot = (1 + sum(Ws >= w$W)) / (length(Ws) + 1), urb = pu, q = q, kok = kok)
  }
  r <- if (exists("KUME") && !is.null(KUME)) parallel::parLapply(KUME, seq_len(tekrar), function(i, tek) tek(i), tek = tek) else lapply(seq_len(tekrar), tek)
  m <- do.call(rbind, r)
  u <- m[is.finite(m[, "urb"]), "urb"]
  ra <- mean(m[, "asim"] < 0.05); rb <- mean(m[, "boot"] < 0.05); ru <- mean(u < 0.05)
  list(ozet = data.table(senaryo = "boyut: spline ile düzleştirilmiş bağımsız yürüyüşler, M3 yapısı (p = 3, d_max = 2, DU2011; fark dereceleri 2 ve 1)", tekrar = tekrar, B = B, T = n,
                         ret_asimptotik = ra, ret_bootstrap = rb, ret_urb = ru, uygulanabilir = length(u), kararsiz_pay = 1 - length(u) / tekrar,
                         mc_se_bootstrap = sqrt(rb * (1 - rb) / tekrar), mc_se_urb = sqrt(ru * (1 - ru) / length(u)),
                         q1 = mean(m[, "q"] == 1), q2 = mean(m[, "q"] == 2), q3 = mean(m[, "q"] == 3),
                         olcut = "Bradley serbest ölçütü: 0.025–0.075", urb_olcutte = ru >= 0.025 && ru <= 0.075),
       ham = as.data.table(m))
}
