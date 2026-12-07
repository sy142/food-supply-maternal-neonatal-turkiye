suppressPackageStartupMessages(library(vars))

P_MAX <- 3L
DF_ORAN_SINIR <- 0.45
FBS2010_ANLAMLI <- character(0)
FBS2010_KARAR <- data.table(seri = character(), t = numeric(), p = numeric())
ZORUNLU_TANI_SAYISI <- 8L

det_matris <- function(yillar, kukla = NULL, fourier_k = NA_integer_) {
  n <- length(yillar)
  tt <- seq_len(n)
  D <- cbind(sabit = 1, trend = tt)
  if (!is.null(kukla) && nrow(kukla)) {
    for (i in seq_len(nrow(kukla))) {
      k <- kukla[i]
      v <- switch(k$tur,
        DU = as.numeric(yillar >= k$yil),
        DT = pmax(0, yillar - k$yil + 1),
        DP = as.numeric(yillar %in% (k$yil:k$yil_son)))
      if (sd(v) > 0) { D <- cbind(D, v); colnames(D)[ncol(D)] <- k$ad }
    }
  }
  if (!is.na(fourier_k)) {
    D <- cbind(D, f_sin = sin(2 * pi * fourier_k * tt / n), f_cos = cos(2 * pi * fourier_k * tt / n))
  }
  D
}

var_tasarim <- function(Y, L, D) {
  n <- nrow(Y); K <- ncol(Y)
  ix <- (L + 1L):n
  X <- D[ix, , drop = FALSE]
  for (l in seq_len(L)) {
    lag <- Y[ix - l, , drop = FALSE]
    colnames(lag) <- paste0(colnames(Y), "_l", l)
    X <- cbind(X, lag)
  }
  list(X = X, Yt = Y[ix, , drop = FALSE], ix = ix)
}

ols <- function(X, y) {
  q <- qr(X)
  b <- qr.coef(q, y)
  e <- y - X %*% b
  list(b = b, e = e, q = q, rank = q$rank)
}

kisit_adlari <- function(adlar, p) as.vector(t(outer(adlar, seq_len(p), function(a, l) paste0(a, "_l", l))))

mwald_hesap <- function(Y, p, dmax, D, jx, jy) {
  L <- p + dmax
  ts <- var_tasarim(Y, L, D)
  X <- ts$X; y <- ts$Yt[, jy]
  q <- qr(X)
  if (q$rank < ncol(X)) return(list(W = NA_real_, s2 = NA_real_))
  b <- qr.coef(q, y)
  e <- y - X %*% b
  dfr <- nrow(X) - ncol(X)
  s2 <- sum(e^2) / dfr
  XtXi <- chol2inv(qr.R(q))
  piv <- q$pivot
  XtXi[piv, piv] <- XtXi
  sec <- match(kisit_adlari(colnames(Y)[jx], p), colnames(X))
  bb <- b[sec]
  V <- s2 * XtXi[sec, sec, drop = FALSE]
  W <- as.numeric(t(bb) %*% solve(V, bb))
  list(W = W, s2 = s2, b = bb, sec = sec, n = nrow(X), k = ncol(X))
}

ty_bootstrap <- function(Y, p, dmax, D, jx, jy, B, tohum, tur = c("kalinti", "wild")) {
  tur <- match.arg(tur)
  L <- p + dmax
  n <- nrow(Y); K <- ncol(Y)
  ts <- var_tasarim(Y, L, D)
  X <- ts$X; Yt <- ts$Yt
  sec <- match(kisit_adlari(colnames(Y)[jx], p), colnames(X))
  Bkat <- matrix(0, ncol(X), K)
  E <- matrix(0, nrow(X), K)
  for (j in seq_len(K)) {
    Xj <- if (j == jy) X[, -sec, drop = FALSE] else X
    q <- qr(Xj)
    bj <- qr.coef(q, Yt[, j]); bj[is.na(bj)] <- 0
    ej <- Yt[, j] - Xj %*% bj
    Q <- qr.Q(q)
    h <- rowSums(Q^2)
    ej <- ej / sqrt(pmax(1e-8, 1 - h))
    E[, j] <- ej - mean(ej)
    if (j == jy) { tam <- numeric(ncol(X)); tam[-sec] <- bj; Bkat[, j] <- tam } else Bkat[, j] <- bj
  }
  ndet <- ncol(D)
  Ddet <- D
  set.seed(tohum)
  nE <- nrow(E)
  W <- numeric(B)
  lagpos <- lapply(seq_len(L), function(l) ndet + (l - 1L) * K + seq_len(K))
  A <- matrix(0, K * L, K * L)
  for (l in seq_len(L)) A[seq_len(K), (l - 1L) * K + seq_len(K)] <- t(Bkat[lagpos[[l]], , drop = FALSE])
  if (L > 1L) A[(K + 1L):(K * L), seq_len(K * (L - 1L))] <- diag(K * (L - 1L))
  kok <- max(Mod(eigen(A, only.values = TRUE)$values))
  aralik0 <- apply(Y, 2, function(z) diff(range(z)))
  ar <- numeric(B)
  for (b in seq_len(B)) {
    Es <- if (tur == "kalinti") E[sample.int(nE, nE, replace = TRUE), , drop = FALSE] else E * sample(c(-1, 1), nE, replace = TRUE)
    Ys <- Y
    for (r in seq_len(nE)) {
      t <- L + r
      yhat <- Ddet[t, , drop = FALSE] %*% Bkat[seq_len(ndet), , drop = FALSE]
      for (l in seq_len(L)) yhat <- yhat + Ys[t - l, , drop = FALSE] %*% Bkat[lagpos[[l]], , drop = FALSE]
      Ys[t, ] <- yhat + Es[r, ]
    }
    ar[b] <- max(apply(Ys, 2, function(z) diff(range(z))) / aralik0)
    W[b] <- mwald_hesap(Ys, p, dmax, D, jx, jy)$W
  }
  attr(W, "kok") <- kok
  attr(W, "aralik") <- unname(quantile(ar[is.finite(ar)], c(0.5, 0.9)))
  W
}

var_tanilar <- function(Y, L, D, p, yillar, jy) {
  n <- nrow(Y)
  ex <- D[, setdiff(colnames(D), c("sabit", "trend")), drop = FALSE]
  if (!ncol(ex)) ex <- NULL
  dfy <- as.data.frame(Y)
  ve <- tryCatch(VAR(dfy, p = L, type = "both", exogen = ex), error = function(e) NULL)
  if (is.null(ve)) return(NULL)
  out <- list()
  ekle <- function(sinama, ist, pv, olcut = "p > 0.05", sonuc = NA) out[[length(out) + 1L]] <<- data.table(sinama = sinama, istatistik = as.numeric(ist)[1], p = as.numeric(pv)[1], olcut = olcut, gecti = if (is.na(sonuc)) isTRUE(as.numeric(pv)[1] > 0.05) else sonuc)
  for (h in 1:2) {
    s <- tryCatch(serial.test(ve, lags.bg = h, type = "ES"), error = function(e) NULL)
    if (!is.null(s)) ekle(paste0("Breusch–Godfrey LM (Edgerton–Shukur F), sıra ", h), unname(s$serial$statistic), unname(s$serial$p.value))
  }
  hpt <- max(L + 2L, min(8L, floor((n - L) / 3)))
  s <- tryCatch(serial.test(ve, lags.pt = hpt, type = "PT.adjusted"), error = function(e) NULL)
  if (!is.null(s)) ekle(paste0("Portmanteau (düzeltilmiş), h = ", hpt), unname(s$serial$statistic), unname(s$serial$p.value))
  a <- tryCatch(arch.test(ve, lags.multi = 1, multivariate.only = TRUE), error = function(e) NULL)
  if (!is.null(a)) ekle("ARCH-LM (çok değişkenli, 1. derece)", unname(a$arch.mul$statistic), unname(a$arch.mul$p.value))
  jb <- tryCatch(normality.test(ve, multivariate.only = TRUE), error = function(e) NULL)
  if (!is.null(jb)) {
    ekle("Jarque–Bera (çok değişkenli)", unname(jb$jb.mul$JB$statistic), unname(jb$jb.mul$JB$p.value), "raporlanır", TRUE)
    ekle("Çarpıklık (çok değişkenli)", unname(jb$jb.mul$Skewness$statistic), unname(jb$jb.mul$Skewness$p.value), "raporlanır", TRUE)
    ekle("Basıklık (çok değişkenli)", unname(jb$jb.mul$Kurtosis$statistic), unname(jb$jb.mul$Kurtosis$p.value), "raporlanır", TRUE)
  }
  vp <- tryCatch(VAR(dfy, p = p, type = "both", exogen = ex), error = function(e) NULL)
  if (!is.null(vp)) {
    r <- max(roots(vp, modulus = TRUE))
    ekle("VAR(p) en büyük kök modülü", r, NA_real_, "≤ 1.02", r <= 1.02)
  }
  st <- tryCatch(stability(ve, type = "OLS-CUSUM"), error = function(e) NULL)
  if (!is.null(st)) {
    pv <- sapply(st$stability, function(z) sctest(z)$p.value)
    ekle("OLS-CUSUM (en küçük p, denklemler)", NA_real_, min(pv))
  }
  ts <- var_tasarim(Y, L, D)
  X <- ts$X; y <- ts$Yt[, jy]
  f <- lm.fit(X, y)
  e <- f$residuals
  z <- e / sd(e)
  aykiri <- yillar[ts$ix][abs(z) > 3]
  ekle("Standartlaştırılmış kalıntı |z| > 3 (Y denklemi)", max(abs(z)), NA_real_, "|z| ≤ 3", length(aykiri) == 0)
  cq <- cusumsq_sinama(X, y)
  ekle("CUSUMSQ (Y denklemi)", cq$stat, cq$p)
  sf <- supf_sinama(X, y, yillar[ts$ix])
  ekle("Andrews sup-F (Y denklemi)", sf$stat, sf$p)
  oran <- ncol(X) / nrow(Y)
  ekle("Parametre sayısı / T", oran, NA_real_, "≤ 0.45", oran <= DF_ORAN_SINIR)
  ts1 <- var_tasarim(Y, p + 1L, D)
  if (nrow(ts1$X) > ncol(ts1$X) + 1L) {
    X0 <- ts1$X[, !endsWith(colnames(ts1$X), paste0("_l", p + 1L)), drop = FALSE]
    E1 <- qr.resid(qr(ts1$X), ts1$Yt); E0 <- qr.resid(qr(X0), ts1$Yt)
    nn <- nrow(ts1$X)
    lr <- (nn - ncol(ts1$X)) * (log(det(crossprod(E0) / nn)) - log(det(crossprod(E1) / nn)))
    ekle("Gecikme yeterliliği: VAR(p + 1) karşısında VAR(p), LR (Sims düzeltmeli)", lr, pchisq(lr, ncol(Y)^2, lower.tail = FALSE), "raporlanır", TRUE)
  }
  list(tablo = rbindlist(out), aykiri = aykiri, supf_yil = sf$yil, supf_p = sf$p, supf_stat = sf$stat, supf_pencere = sf$pencere, oran = oran)
}

cusumsq_sinama <- function(X, y, tekrar = 5000L) {
  w <- tryCatch(recresid(X, y), error = function(e) NULL)
  if (is.null(w) || length(w) < 5) return(list(stat = NA_real_, p = NA_real_))
  st <- function(w) { s <- cumsum(w^2) / sum(w^2); r <- seq_along(w); max(abs(s - r / length(w))) }
  s0 <- st(w)
  nn <- length(w)
  sim <- onbellek("cusumsq_dagilim", list(nn, tekrar, TOHUM, deparse(st), "v2"), { set.seed(TOHUM + nn); replicate(tekrar, st(rnorm(nn))) })
  list(stat = s0, p = mean(sim >= s0))
}

supf_sinama <- function(X, y, yillar) {
  d <- data.frame(y = y, X)
  fm <- as.formula(paste("y ~ 0 +", paste(sprintf("`%s`", colnames(X)), collapse = " + ")))
  fs <- tryCatch(suppressWarnings(Fstats(fm, data = d, from = 0.15)), error = function(e) NULL)
  if (is.null(fs)) return(list(stat = NA_real_, p = NA_real_, yil = NA_integer_, pencere = NA_character_))
  ix <- round(range(time(fs$Fstats)) * fs$nobs)
  list(stat = max(fs$Fstats), p = unname(sctest(fs, type = "supF")$p.value), yil = yillar[fs$breakpoint],
       pencere = paste0(yillar[ix[1]] + 1L, "–", yillar[ix[2]] + 1L))
}

chow_sinama <- function(X, y, yillar, yil) {
  nok <- which(yillar == yil) - 1L
  k <- ncol(X); n <- length(y)
  if (length(nok) != 1L || nok < k + 1L || n - nok < k + 1L) return(list(stat = NA_real_, p = NA_real_, durum = "hesaplanamaz"))
  d <- data.frame(y = y, X)
  fm <- as.formula(paste("y ~ 0 +", paste(sprintf("`%s`", colnames(X)), collapse = " + ")))
  r <- tryCatch(sctest(fm, data = d, type = "Chow", point = nok), error = function(e) NULL)
  if (is.null(r)) return(list(stat = NA_real_, p = NA_real_, durum = "hesaplanamaz"))
  list(stat = unname(r$statistic), p = unname(r$p.value), durum = "hesaplandı")
}

fbs2010_sinama <- function(s) {
  rbindlist(lapply(c("lnDES", "SFE", "lgSFE", "lnASP", "lnFV"), function(a) {
    if (!a %in% names(s)) return(NULL)
    x <- s[!is.na(get(a)), .(yil, y = get(a))][order(yil)]
    n <- nrow(x)
    d <- data.frame(dy = diff(x$y), y = x$y[-1], y1 = x$y[-n], t = seq_len(n)[-1], du = as.integer(x$yil[-1] >= 2010L), dp = as.integer(x$yil[-1] == 2010L))
    tk <- function(f, terim) tryCatch(summary(lm(f, data = d))$coefficients[terim, ], error = function(e) rep(NA_real_, 4))
    b <- list(list("karar", "Δy on constant and 2010 pulse (level shift in y)", tk(dy ~ dp, "dp")),
              list("gecikmeli", "y on constant, trend, y(t−1), DU2010 (used in the 19:04 run)", tk(y ~ t + y1 + du, "du")),
              list("statik", "y on constant, trend, DU2010", tk(y ~ t + du, "du")))
    rbindlist(lapply(b, function(z) data.table(seri = a, bicim = z[[1]], sinama = z[[2]], T = n, theta = unname(z[[3]][1]), t = unname(z[[3]][3]), p = unname(z[[3]][4]),
                                               anlamli = isTRUE(unname(z[[3]][4]) < 0.05))))
  }))
}

OLAYLAR <- rbindlist(list(
  list("SDP2003", 2003L, 2003L, "DU+DT", "sonuc"),
  list("FBS2010", 2010L, 2010L, "DU", "maruziyet"),
  list("COVID", 2020L, 2021L, "DP", "anne"),
  list("KRIZ2001", 2001L, 2001L, "DP", "maruziyet"),
  list("FIYAT2018", 2018L, 2018L, "DP", "maruziyet"),
  list("FIYAT2021", 2021L, 2023L, "DP", "maruziyet")
))
setnames(OLAYLAR, c("olay", "yil", "yil_son", "bicim", "aday_tip"))

seri_tipi <- function(a) {
  if (a %in% c("lnDES", "SFE", "lgSFE", "lnASP", "lnFV")) return("maruziyet")
  if (a %in% c("lnHDP", "lnMH", "lnMD", "lnHDPd", "lnMHd", "lnMDd", "lnMMR", "lnHDPr", "lnMHr", "lnHDPt", "lnMHt")) return("anne")
  if (a %in% c("lnNEO", "lnPTB", "lnENC", "lnNEO28", "lnPTB28", "lnNMR", "lnNEOr", "lnPTBr", "lnNEOt", "lnPTBt")) return("yenidogan")
  if (a %in% c("lnGDP")) return("gelir")
  if (a %in% c("lnPRO")) return("negatif")
  "diger"
}

olay_adaylari <- function(degiskenler, ydeg) {
  tipler <- sapply(degiskenler, seri_tipi)
  ad <- list()
  if (seri_tipi(ydeg) %in% c("anne", "yenidogan")) ad[[length(ad) + 1L]] <- OLAYLAR[olay == "SDP2003"]
  if (any(tipler == "maruziyet")) ad[[length(ad) + 1L]] <- OLAYLAR[olay %in% c("FBS2010", "KRIZ2001", "FIYAT2018", "FIYAT2021")]
  if (seri_tipi(ydeg) == "anne" || any(tipler == "anne")) ad[[length(ad) + 1L]] <- OLAYLAR[olay == "COVID"]
  if (any(tipler == "gelir")) ad[[length(ad) + 1L]] <- OLAYLAR[olay == "KRIZ2001"]
  unique(rbindlist(ad))
}

kirilma_karari <- function(Y, L, D0, yillar, jy, ydeg, degiskenler, bk, tani) {
  ts <- var_tasarim(Y, L, D0)
  X <- ts$X; y <- ts$Yt[, jy]; yy <- yillar[ts$ix]
  adaylar <- list(); kayit <- list()
  n <- length(yillar)
  iki_yan <- function(t0) sum(yillar < t0) >= 6 && sum(yillar >= t0) >= 6
  if (isTRUE(tani$supf_p < 0.05) && !is.na(tani$supf_yil)) {
    t0 <- tani$supf_yil + 1L
    kayit[[length(kayit) + 1L]] <- data.table(aday = paste0("supF@", t0), sinama = "Andrews sup-F (Y denklemi)", istatistik = tani$supf_stat, p = tani$supf_p, tetik = TRUE, terim = paste0("DU", t0))
    if (iki_yan(t0)) adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DU", t0), tur = "DU", yil = t0, yil_son = t0, guc = tani$supf_stat, kaynak = "sup-F")
  }
  ls_bp <- rbindlist(lapply(degiskenler, function(a) {
    r <- bk[seri == a & fark == 0]
    if (!nrow(r)) return(NULL)
    ls_y <- as.character(c(if (isTRUE(r$ls1_red)) r$ls1_kirilma, if (isTRUE(r$ls2_red)) r$ls2_kirilma))
    ls_y <- ls_y[!is.na(ls_y) & nzchar(ls_y)]
    ls_y <- as.integer(unlist(strsplit(ls_y, ";"))) + 1L
    bp <- as.integer(unlist(strsplit(as.character(r$bp_kirilmalar), ";"))) + 1L
    ls_y <- ls_y[!is.na(ls_y)]
    if (!length(ls_y)) return(NULL)
    data.table(seri = a, yil = ls_y, bp_destek = vapply(ls_y, function(t0) any(abs(bp - t0) <= 1L, na.rm = TRUE), logical(1)))
  }))
  ls_bp_destek <- function(t0) if (nrow(ls_bp)) ls_bp[yil == t0 & bp_destek == TRUE, unique(seri)] else character(0)
  ol <- olay_adaylari(degiskenler, ydeg)
  for (i in seq_len(nrow(ol))) {
    o <- ol[i]
    ch <- chow_sinama(X, y, yy, o$yil)
    tetik <- isTRUE(ch$p < 0.05)
    o_terim <- if (o$bicim == "DP") paste0("DP", o$yil, if (o$yil_son > o$yil) paste0("_", o$yil_son) else "") else paste0("DU", o$yil, ";DT", o$yil)
    kayit[[length(kayit) + 1L]] <- data.table(aday = o$olay, sinama = paste0("Chow (", o$yil, ")"), istatistik = ch$stat, p = ch$p, tetik = tetik, durum = ch$durum, terim = o_terim)
    if (!tetik) {
      for (a in ls_bp_destek(o$yil)) {
        tetik <- TRUE
        kayit[[length(kayit) + 1L]] <- data.table(aday = o$olay, sinama = paste0("LS + Bai–Perron (", a, ")"), istatistik = NA_real_, p = NA_real_, tetik = TRUE, terim = o_terim)
      }
    }
    if (o$olay == "FBS2010" && any(degiskenler %in% FBS2010_ANLAMLI) && iki_yan(2010L)) {
      fb <- FBS2010_KARAR[seri %in% intersect(degiskenler, FBS2010_ANLAMLI)][order(p)][1]
      kayit[[length(kayit) + 1L]] <- data.table(aday = o$olay, sinama = paste0("merged-series level-shift test (", paste(intersect(degiskenler, FBS2010_ANLAMLI), collapse = ", "), "; t)"), istatistik = if (nrow(fb)) fb$t else NA_real_, p = if (nrow(fb)) fb$p else NA_real_, tetik = TRUE, durum = "hesaplandı", terim = "DU2010")
      adaylar[[length(adaylar) + 1L]] <- data.table(ad = "DU2010", tur = "DU", yil = 2010L, yil_son = 2010L, guc = Inf, kaynak = "FBS 2010 birleştirme sınaması (D3)")
      next
    }
    if (!tetik) next
    if (o$bicim == "DP") adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DP", o$yil, if (o$yil_son > o$yil) paste0("_", o$yil_son) else ""), tur = "DP", yil = o$yil, yil_son = o$yil_son, guc = ifelse(is.na(ch$stat), 0, ch$stat), kaynak = o$olay)
    else if (iki_yan(o$yil)) {
      adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DU", o$yil), tur = "DU", yil = o$yil, yil_son = o$yil, guc = ifelse(is.na(ch$stat), 0, ch$stat), kaynak = o$olay)
      if (grepl("DT", o$bicim)) {
        bp_tr <- any(sapply(degiskenler, function(a) { r <- bk[seri == a & fark == 0]; nrow(r) > 0 && any(abs(as.integer(unlist(strsplit(as.character(r$bp_kirilmalar), ";"))) + 1L - o$yil) <= 1L, na.rm = TRUE) }))
        if (bp_tr) adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DT", o$yil), tur = "DT", yil = o$yil, yil_son = o$yil, guc = ifelse(is.na(ch$stat), 0, ch$stat), kaynak = paste0(o$olay, " (Bai–Perron trend)"))
      }
    }
  }
  if (nrow(ls_bp)) for (t0 in sort(unique(ls_bp[bp_destek == TRUE, yil]))) {
    if (t0 %in% ol$yil || !iki_yan(t0)) next
    ch <- chow_sinama(X, y, yy, t0)
    kayit[[length(kayit) + 1L]] <- data.table(aday = paste0("LS@", t0), sinama = paste0("LS + Bai–Perron (", paste(ls_bp_destek(t0), collapse = ", "), ")"), istatistik = ch$stat, p = ch$p, tetik = TRUE, terim = paste0("DU", t0))
    adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DU", t0), tur = "DU", yil = t0, yil_son = t0, guc = ifelse(is.na(ch$stat), 0, ch$stat), kaynak = "LS + Bai–Perron")
  }
  for (yk in tani$aykiri) {
    adaylar[[length(adaylar) + 1L]] <- data.table(ad = paste0("DP", yk), tur = "DP", yil = yk, yil_son = yk, guc = 0, kaynak = "aykırı yıl |z| > 3")
    kayit[[length(kayit) + 1L]] <- data.table(aday = paste0("aykiri@", yk), sinama = "Standartlaştırılmış kalıntı", istatistik = NA_real_, p = NA_real_, tetik = TRUE, terim = paste0("DP", yk))
  }
  a <- if (length(adaylar)) unique(rbindlist(adaylar), by = "ad") else data.table(ad = character(), tur = character(), yil = integer(), yil_son = integer(), guc = numeric(), kaynak = character())
  kir <- a[tur %in% c("DU", "DT")][order(-guc)]
  dp <- a[tur == "DP"][order(-guc)]
  secilen <- rbind(head(kir, 2L), head(dp, 1L))
  dislanan <- a[!ad %in% secilen$ad]
  list(secilen = secilen, dislanan = dislanan, kayit = if (length(kayit)) rbindlist(kayit, fill = TRUE) else NULL)
}

DMAX_SINIR_SERILER <- c("lnHDP", "lnMH", "lnNEO", "lnPTB", "lnENC", "lnMD", "lnHDPd", "lnMHd", "lnMDd", "lnNEO28", "lnPTB28", "lnPRO",
                        "lnHDPr", "lnMHr", "lnNEOr", "lnPTBr", "lgOBF", "lgANE", "lnNMR", "lnMMR",
                        "lgOBF2049", "lnHDPt", "lnMHt", "lnNEOt", "lnPTBt")

model_belirle <- function(s, m, bk, senaryo = "ana", p_max = P_MAX, sabit_p = NA_integer_, ek_kukla = NULL, dmax_sinir = FALSE) {
  degiskenler <- m$degiskenler
  x <- s[complete.cases(s[, ..degiskenler]), c("yil", degiskenler), with = FALSE]
  if (!is.null(m$pencere)) x <- x[yil %between% m$pencere]
  yillar <- x$yil
  bos <- data.table(model = m$model, senaryo = senaryo, durum = "kestirilemedi")
  if (any(diff(yillar) != 1L)) return(c(as.list(bos), list(neden = "iç boşluk")))
  if (!is.null(m$T_min) && length(yillar) < m$T_min) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = sprintf("T = %d < %d", length(yillar), m$T_min), T = length(yillar)))
  Y <- as.matrix(x[, ..degiskenler]); colnames(Y) <- degiskenler
  n <- nrow(Y); K <- ncol(Y)
  dI <- sapply(degiskenler, function(a) { r <- bk[seri == a]; if (nrow(r)) r$karar_I[1] else NA_integer_ })
  if (any(is.na(dI))) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = "bütünleşme derecesi yok"))
  dmax_ham <- max(dI)
  dmax_kurali <- "talimat"
  if (dmax_ham > 2L) {
    ust <- names(dI)[dI > 2L]
    if (!dmax_sinir || !all(ust %in% c(DMAX_SINIR_SERILER, m$sinir_ek))) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = "I(2) üstü seri", T = n, dmax = dmax_ham, dI = dI))
    dmax_kurali <- paste0("S3: d_max 2 ile sınırlandı (", paste(ust, collapse = ", "), " I(2) üstü göründü)")
  }
  dmax <- min(dmax_ham, 2L)
  D0 <- det_matris(yillar, ek_kukla)
  ex <- D0[, setdiff(colnames(D0), c("sabit", "trend")), drop = FALSE]
  if (!ncol(ex)) ex <- NULL
  vs <- tryCatch(VARselect(as.data.frame(Y), lag.max = p_max, type = "both", exogen = ex)$selection, error = function(e) c(`SC(n)` = 1L, `AIC(n)` = 1L))
  p_sc <- as.integer(vs["SC(n)"]); p_aic <- as.integer(vs["AIC(n)"])
  p <- if (!is.na(sabit_p)) sabit_p else p_sc
  notlar <- character(0)
  if (p < dmax) { notlar <- c(notlar, sprintf("p = %d < d_max = %d: p = d_max alındı", p, dmax)); p <- dmax }
  jy <- match(m$Y, degiskenler); jx <- match(m$X, degiskenler)
  oran_ok <- function(p, D) (ncol(D) + K * (p + dmax)) / n <= DF_ORAN_SINIR
  if (K == 3L && p + dmax > 4L) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = sprintf("üç değişkenli p + d_max = %d > 4", p + dmax), T = n, dmax = dmax, p_sc = p_sc, p_aic = p_aic))
  if (!oran_ok(p, D0)) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = "parametre / T > 0.45", T = n, dmax = dmax, p_sc = p_sc, p_aic = p_aic, p = p))
  t0 <- var_tanilar(Y, p + dmax, D0, p, yillar, jy)
  ardisik_kotu <- function(t) any(!t$tablo[grepl("Breusch|Portmanteau", sinama), gecti])
  S0_p <- p
  t_s0 <- t0
  if (ardisik_kotu(t0) && p + 1L <= p_max && (K < 3L || p + 1L + dmax <= 4L) && oran_ok(p + 1L, D0)) {
    t1 <- var_tanilar(Y, p + 1L + dmax, D0, p + 1L, yillar, jy)
    notlar <- c(notlar, sprintf("S0: ardışık bağımlılık -> p %d'den %d'e", p, p + 1L))
    S0_p <- p + 1L; t_s0 <- t1
  }
  kk <- kirilma_karari(Y, S0_p + dmax, D0, yillar, jy, m$Y, degiskenler, bk, t_s0)
  kuk <- kk$secilen
  if (!is.null(ek_kukla) && nrow(ek_kukla)) {
    kuk <- unique(rbind(ek_kukla[, .(ad, tur, yil, yil_son, guc = Inf, kaynak = "senaryo")], kuk, fill = TRUE), by = "ad")
    kuk <- rbind(head(kuk[tur %in% c("DU", "DT")], 2L), head(kuk[tur == "DP"], 1L))
  }
  D1 <- det_matris(yillar, kuk)
  bos_kukla <- setdiff(kuk$ad, colnames(D1))
  if (length(bos_kukla)) { notlar <- c(notlar, paste0("pencerede değişmeyen kukla düşürüldü: ", paste(bos_kukla, collapse = ", "))); kuk <- kuk[ad %in% colnames(D1)] }
  p1 <- S0_p
  while (!oran_ok(p1, D1) && nrow(kuk) > 0) { notlar <- c(notlar, paste0("kukla serbestlik sınırı nedeniyle düşürüldü: ", kuk$ad[nrow(kuk)])); kuk <- kuk[-nrow(kuk)]; D1 <- det_matris(yillar, kuk) }
  t_s1 <- var_tanilar(Y, p1 + dmax, D1, p1, yillar, jy)
  arch_var <- any(!t_s1$tablo[grepl("ARCH", sinama), gecti])
  zorunlu <- t_s1$tablo[grepl("Breusch|Portmanteau|kök|Parametre|CUSUM|sup-F", sinama)]
  eksik_tani <- length(zorunlu$gecti) < ZORUNLU_TANI_SAYISI
  if (eksik_tani) notlar <- c(notlar, "S1: zorunlu tanılardan en az biri hesaplanamadı")
  tani_ok <- !eksik_tani && all(zorunlu$gecti) && (p1 >= dmax)
  fk <- NA_integer_
  ssr <- sapply(1:3, function(k) {
    D2 <- det_matris(yillar, NULL, k)
    ts <- var_tasarim(Y, S0_p + dmax, D2)
    if (!oran_ok(S0_p, D2)) return(Inf)
    sum(sapply(seq_len(K), function(j) sum(lm.fit(ts$X, ts$Yt[, j])$residuals^2)))
  })
  if (any(is.finite(ssr))) fk <- which.min(ssr)
  t_s2 <- if (!is.na(fk)) var_tanilar(Y, S0_p + dmax, det_matris(yillar, NULL, fk), S0_p, yillar, jy) else NULL
  list(model = m$model, hipotez = m$hipotez, aile = m$aile, senaryo = senaryo, durum = "kestirildi", X = m$X, Y = m$Y, degiskenler = degiskenler,
       T = n, pencere = paste0(min(yillar), "–", max(yillar)), yillar = yillar, Ymat = Y, jx = jx, jy = jy,
       p_sc = p_sc, p_aic = p_aic, dmax = dmax, dI = dI, dmax_ham = dmax_ham, dmax_kurali = dmax_kurali, p_max = p_max,
       S0 = list(p = S0_p, D = D0, tani = t_s0),
       S1 = list(p = p1, D = D1, kukla = kuk, tani = t_s1, dislanan = kk$dislanan, kirilma_kayit = kk$kayit,
                 boot_tur = if (arch_var) "wild" else "kalinti", tani_ok = tani_ok),
       S2 = list(p = S0_p, D = if (!is.na(fk)) det_matris(yillar, NULL, fk) else NULL, k = fk, tani = t_s2, ssr = ssr),
       notlar = paste(notlar, collapse = "; "))
}

belirleme_satiri <- function(b, kilit_zamani) {
  if (b$durum != "kestirildi") return(data.table(model = b$model, senaryo = b$senaryo, durum = b$durum, neden = b$neden %||% "", T = b$T %||% NA_integer_, d_max = b$dmax %||% NA_integer_, p_sc = b$p_sc %||% NA_integer_, p_aic = b$p_aic %||% NA_integer_,
                                                 I_dereceleri = if (is.null(b$dI)) "" else paste(sprintf("%s:I(%d)", names(b$dI), b$dI), collapse = ", "), kilit_zamani = kilit_zamani))
  kuk <- b$S1$kukla
  kir <- if (nrow(kuk)) paste(sprintf("%s(%s)", kuk$ad, kuk$kaynak), collapse = "; ") else "yok"
  kk <- b$S1$kirilma_kayit
  if (!is.null(kk)) { if (!"terim" %in% names(kk)) kk[, terim := NA_character_]; kk <- kk[tetik == TRUE & vapply(strsplit(fifelse(is.na(terim), "", terim), ";", fixed = TRUE), function(z) any(z %in% kuk$ad), logical(1))] }
  tet <- if (!is.null(kk) && nrow(kk)) paste(kk[, sprintf("%s: %s%s%s", aday, sinama, ifelse(is.na(istatistik), "", sprintf(", istatistik = %.2f", istatistik)), ifelse(is.na(p), "", ifelse(p < 0.001, ", p < 0.001", sprintf(", p = %.3f", p))))], collapse = "; ") else ""
  data.table(model = b$model, hipotez = b$hipotez, aile = b$aile, senaryo = b$senaryo, durum = b$durum, neden = "", degiskenler = paste(b$degiskenler, collapse = ", "),
             yon = paste0(b$X, " → ", b$Y), T = b$T, pencere = b$pencere, p_sc = b$p_sc, p_aic = b$p_aic,
             p_S0 = b$S0$p, p_S1 = b$S1$p, d_max = b$dmax, d_max_kurali = b$dmax_kurali, p_max = b$p_max, I_dereceleri = paste(sprintf("%s:I(%d)", names(b$dI), b$dI), collapse = ", "),
             belirleyici_S1 = paste(colnames(b$S1$D), collapse = ", "), kirilma_terimleri = kir, tetikleyen = tet,
             dislanan_aday = if (nrow(b$S1$dislanan)) paste(b$S1$dislanan$ad, collapse = ", ") else "",
             supf_pencere_S0 = b$S0$tani$supf_pencere %||% NA_character_,
             fourier_k_S2 = b$S2$k, bootstrap_turu = b$S1$boot_tur,
             tekrar_sayisi = if (b$senaryo == "ana") get0("B_ANA", ifnotfound = NA_integer_) else get0("B_DUY", ifnotfound = NA_integer_),
             karar_belirlemesi = if (b$dmax_ham > 2L) "S3 (S1 kestirilemez: I(2) üstü seri)" else "S1",
             tani_durumu = if (b$S1$tani_ok) "sağlıyor" else "tanıları sağlamıyor",
             notlar = b$notlar, kilit_zamani = kilit_zamani)
}

ty_sinama <- function(b, bel = c("S1", "S0", "S2"), B = 10000L, tohum, ters = FALSE) {
  bel <- match.arg(bel)
  sp <- b[[bel]]
  if (is.null(sp$D)) return(NULL)
  jx <- if (ters) b$jy else b$jx
  jy <- if (ters) b$jx else b$jy
  w <- mwald_hesap(b$Ymat, sp$p, b$dmax, sp$D, jx, jy)
  if (is.na(w$W)) return(NULL)
  tur <- if (bel == "S1") sp$boot_tur else "kalinti"
  Ws0 <- ty_bootstrap(b$Ymat, sp$p, b$dmax, sp$D, jx, jy, B, tohum, tur)
  Ws <- Ws0[is.finite(Ws0)]
  pb <- (1 + sum(Ws >= w$W)) / (length(Ws) + 1)
  sdf <- sp$p * length(jx)
  data.table(model = b$model, hipotez = b$hipotez, aile = b$aile, senaryo = b$senaryo, belirleme = bel,
             yon = if (ters) paste0(paste(b$Y, collapse = ", "), " → ", paste(b$X, collapse = ", ")) else paste0(paste(b$X, collapse = ", "), " → ", b$Y), ters = ters,
             T = b$T, p = sp$p, d_max = b$dmax, d_max_kurali = b$dmax_kurali, MWALD = w$W, sd = sdf, asimptotik_p = pchisq(w$W, sdf, lower.tail = FALSE),
             bootstrap_p = pb, B = length(Ws), mc_se = sqrt(pb * (1 - pb) / length(Ws)), bootstrap_turu = tur,
             kritik_95 = unname(quantile(Ws, 0.95)), belirleyici = paste(colnames(sp$D), collapse = ", "),
             dgp_kok = attr(Ws0, "kok"), aralik_orani_medyan = attr(Ws0, "aralik")[1], aralik_orani_p90 = attr(Ws0, "aralik")[2])
}

sabit_belirleme <- function(s, m, pencere, senaryo, bk = NULL, p = 3L, dmax = 2L) {
  degiskenler <- m$degiskenler
  x <- s[complete.cases(s[, ..degiskenler]), c("yil", degiskenler), with = FALSE][yil %between% pencere]
  yillar <- x$yil
  Y <- as.matrix(x[, ..degiskenler]); colnames(Y) <- degiskenler
  n <- nrow(Y); K <- ncol(Y)
  dI <- if (is.null(bk)) setNames(rep(NA_integer_, K), degiskenler) else sapply(degiskenler, function(a) { r <- bk[seri == a]; if (nrow(r)) r$karar_I[1] else NA_integer_ })
  D <- det_matris(yillar)
  oran <- (ncol(D) + K * (p + dmax)) / n
  if (oran > DF_ORAN_SINIR) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = sprintf("parametre / T = %.3f > 0.45", oran), T = n, dmax = dmax, p = p, dI = dI))
  jy <- match(m$Y, degiskenler); jx <- match(m$X, degiskenler)
  if (any(diff(yillar) != 1L)) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = "iç boşluk", T = n, dmax = dmax, p = p, dI = dI))
  t1 <- var_tanilar(Y, p + dmax, D, p, yillar, jy)
  if (is.null(t1)) return(list(model = m$model, senaryo = senaryo, durum = "kestirilemedi", neden = "VAR kestirilemedi", T = n, dmax = dmax, p = p, dI = dI))
  zorunlu <- t1$tablo[grepl("Breusch|Portmanteau|kök|Parametre|CUSUM|sup-F", sinama)]
  tani_ok <- length(zorunlu$gecti) >= ZORUNLU_TANI_SAYISI && all(zorunlu$gecti)
  arch_var <- any(!t1$tablo[grepl("ARCH", sinama), gecti])
  bos <- data.table(ad = character(), tur = character(), yil = integer(), yil_son = integer(), guc = numeric(), kaynak = character())
  list(model = m$model, hipotez = m$hipotez, aile = m$aile, senaryo = senaryo, durum = "kestirildi", X = m$X, Y = m$Y, degiskenler = degiskenler,
       T = n, pencere = paste0(min(yillar), "–", max(yillar)), yillar = yillar, Ymat = Y, jx = jx, jy = jy,
       p_sc = NA_integer_, p_aic = NA_integer_, dmax = dmax, dI = dI, dmax_ham = dmax, dmax_kurali = "sabit ortak belirleme (K87b)", p_max = p,
       S0 = list(p = p, D = D, tani = t1),
       S1 = list(p = p, D = D, kukla = bos, tani = t1, dislanan = bos, kirilma_kayit = NULL, boot_tur = if (arch_var) "wild" else "kalinti", tani_ok = tani_ok),
       S2 = list(p = p, D = NULL, k = NA_integer_), notlar = "")
}

fark_al <- function(v, d) if (d == 0L) v else c(rep(NA_real_, d), diff(v, differences = d))

terim_donustur <- function(D, d) {
  if (d == 0L) return(D)
  X <- D
  for (k in seq_len(d)) X <- rbind(matrix(NA_real_, 1L, ncol(X)), diff(X))
  colnames(X) <- paste0(if (d == 1L) "Δ" else "Δ²", colnames(D))
  X
}

terim_buda <- function(X) {
  sifir <- colnames(X)[colSums(abs(X)) < 1e-12]
  X <- X[, colSums(abs(X)) >= 1e-12, drop = FALSE]
  tut <- integer(0)
  for (j in seq_len(ncol(X))) if (qr(X[, c(tut, j), drop = FALSE])$rank > length(tut)) tut <- c(tut, j)
  bagimli <- setdiff(colnames(X), colnames(X)[tut])
  list(X = X[, tut, drop = FALSE], dusen = c(sifir, bagimli))
}

urb_tasarim <- function(Y, d, D, q, t0) {
  n <- nrow(Y); K <- ncol(Y)
  W <- sapply(seq_len(K), function(j) fark_al(Y[, j], d[j]))
  W <- matrix(W, n, K, dimnames = list(NULL, colnames(Y)))
  ix <- t0:n
  lag <- do.call(cbind, lapply(seq_len(q), function(l) { z <- W[ix - l, , drop = FALSE]; colnames(z) <- paste0(colnames(Y), "_l", l); z }))
  Dj <- lapply(seq_len(K), function(j) terim_buda(terim_donustur(D, d[j])[ix, , drop = FALSE]))
  list(W = W, ix = ix, lag = lag, Dj = lapply(Dj, `[[`, "X"), dusen = lapply(Dj, `[[`, "dusen"), q = q, t0 = t0)
}

urb_fit <- function(ts, jx = NA_integer_, jy = NA_integer_) {
  K <- ncol(ts$W); q <- ts$q; N <- length(ts$ix)
  A <- matrix(0, K, K * q)
  bdet <- vector("list", K); E <- matrix(0, N, K); E0 <- matrix(0, N, K)
  npar <- 0L
  for (j in seq_len(K)) {
    lagc <- seq_len(ncol(ts$lag))
    if (!is.na(jy[1]) && j == jy) lagc <- lagc[!sub("_l[0-9]+$", "", colnames(ts$lag)) %in% colnames(ts$W)[jx]]
    X <- cbind(ts$Dj[[j]], ts$lag[, lagc, drop = FALSE])
    qq <- qr(X)
    b <- qr.coef(qq, ts$W[ts$ix, j]); b[is.na(b)] <- 0
    e <- as.numeric(ts$W[ts$ix, j] - X %*% b)
    E0[, j] <- e
    h <- rowSums(qr.Q(qq)^2)
    e <- e / sqrt(pmax(1e-8, 1 - h))
    E[, j] <- e - mean(e)
    nd <- ncol(ts$Dj[[j]])
    bdet[[j]] <- b[seq_len(nd)]
    bl <- numeric(K * q); bl[lagc] <- b[nd + seq_along(lagc)]
    A[j, ] <- bl
    npar <- npar + ncol(X)
  }
  Cm <- matrix(0, K * q, K * q)
  Cm[seq_len(K), ] <- A
  if (q > 1L) Cm[(K + 1L):(K * q), seq_len(K * (q - 1L))] <- diag(K * (q - 1L))
  list(A = A, bdet = bdet, E = E, E0 = E0, npar = npar, kok = max(Mod(eigen(Cm, only.values = TRUE)$values)))
}

urb_q_sec <- function(Y, d, D, q_max = 3L) {
  t0 <- max(d) + q_max + 1L
  sc <- vapply(seq_len(q_max), function(q) {
    f <- urb_fit(urb_tasarim(Y, d, D, q, t0))
    N <- nrow(f$E0)
    log(det(crossprod(f$E0) / N)) + log(N) / N * f$npar
  }, numeric(1))
  list(q = which.min(sc), sc = sc)
}

urb_belirle <- function(b, q_max = 3L, yonler = c(FALSE, TRUE)) {
  d <- pmin(as.integer(b$dI), 2L); names(d) <- names(b$dI)
  Y <- b$Ymat; D <- b$S1$D
  qs <- urb_q_sec(Y, d, D, q_max)
  q <- qs$q; sc <- qs$sc
  kokler <- rbindlist(lapply(seq_len(q_max), function(qq) rbindlist(lapply(yonler, function(tr) {
    jx <- if (tr) b$jy else b$jx; jy <- if (tr) b$jx else b$jy
    data.table(q = qq, ters = tr, kok = urb_fit(urb_tasarim(Y, d, D, qq, max(d) + qq + 1L), jx, jy)$kok)
  }))))
  ts <- urb_tasarim(Y, d, D, q, max(d) + q + 1L)
  terim <- vapply(seq_along(d), function(j) paste0(names(d)[j], " (d = ", d[j], "): ", if (ncol(ts$Dj[[j]])) paste(colnames(ts$Dj[[j]]), collapse = ", ") else "none"), "")
  dusen <- vapply(seq_along(d), function(j) if (length(ts$dusen[[j]])) paste0(names(d)[j], ": ", paste(ts$dusen[[j]], collapse = ", ")) else "", "")
  list(model = b$model, d = d, q = q, sc = sc, kokler = kokler, terimler = paste(terim, collapse = "; "), dusen = paste(dusen[nzchar(dusen)], collapse = "; "))
}

urb_bootstrap <- function(Y, d, D, q, jx, jy, p, dmax, Dlev, B, tohum) {
  t0 <- max(d) + q + 1L
  ts <- urb_tasarim(Y, d, D, q, t0)
  f <- urb_fit(ts, jx, jy)
  K <- ncol(Y); N <- length(ts$ix)
  detpay <- sapply(seq_len(K), function(j) if (ncol(ts$Dj[[j]])) as.numeric(ts$Dj[[j]] %*% f$bdet[[j]]) else rep(0, N))
  detpay <- matrix(detpay, N, K)
  aralik0 <- apply(Y, 2, function(z) diff(range(z)))
  set.seed(tohum)
  W <- numeric(B); ar <- numeric(B)
  for (bb in seq_len(B)) {
    Es <- f$E[sample.int(N, N, replace = TRUE), , drop = FALSE]
    Ws <- ts$W
    for (r in seq_len(N)) {
      t <- ts$ix[r]
      gec <- as.vector(t(Ws[t - seq_len(q), , drop = FALSE]))
      Ws[t, ] <- detpay[r, ] + as.vector(f$A %*% gec) + Es[r, ]
    }
    Ys <- Y
    for (j in seq_len(K)) {
      if (d[j] == 0L) Ys[ts$ix, j] <- Ws[ts$ix, j]
      else if (d[j] == 1L) Ys[ts$ix, j] <- Y[t0 - 1L, j] + cumsum(Ws[ts$ix, j])
      else { dy <- (Y[t0 - 1L, j] - Y[t0 - 2L, j]) + cumsum(Ws[ts$ix, j]); Ys[ts$ix, j] <- Y[t0 - 1L, j] + cumsum(dy) }
    }
    ar[bb] <- max(apply(Ys, 2, function(z) diff(range(z))) / aralik0)
    W[bb] <- mwald_hesap(Ys, p, dmax, Dlev, jx, jy)$W
  }
  attr(W, "kok") <- f$kok
  attr(W, "aralik") <- unname(quantile(ar[is.finite(ar)], c(0.5, 0.9)))
  W
}

urb_sinama <- function(b, ub, ters = FALSE, B = 5000L, tohum) {
  jx <- if (ters) b$jy else b$jx
  jy <- if (ters) b$jx else b$jy
  sp <- b$S1
  w <- mwald_hesap(b$Ymat, sp$p, b$dmax, sp$D, jx, jy)
  sdf <- sp$p * length(jx)
  tr <- ters; qsec <- ub$q
  kok <- ub$kokler[q == qsec & ters == tr, kok]
  bas <- data.table(model = b$model, yon = if (ters) paste0(b$Y, " → ", paste(b$X, collapse = ", ")) else paste0(paste(b$X, collapse = ", "), " → ", b$Y), ters = ters,
                    fark_dereceleri = paste(sprintf("%s:%d", names(ub$d), ub$d), collapse = ", "), q = ub$q, terimler = ub$terimler, dusen_terimler = ub$dusen,
                    dgp_kok = kok, T = b$T, p = sp$p, d_max = b$dmax, MWALD = w$W, sd = sdf, asimptotik_p = pchisq(w$W, sdf, lower.tail = FALSE))
  if (!isTRUE(kok < 1)) return(cbind(bas, durum = "uygulanamadı (kararsız)"))
  Ws0 <- urb_bootstrap(b$Ymat, ub$d, sp$D, ub$q, jx, jy, sp$p, b$dmax, sp$D, B, tohum)
  Ws <- Ws0[is.finite(Ws0)]
  pb <- (1 + sum(Ws >= w$W)) / (length(Ws) + 1)
  k95 <- unname(quantile(Ws, 0.95))
  cbind(bas, durum = "uygulandı", bootstrap_p = pb, B = length(Ws), mc_se = sqrt(pb * (1 - pb) / length(Ws)), kritik_95 = k95,
        kritik_chi2_orani = k95 / qchisq(0.95, sdf), aralik_orani_medyan = attr(Ws0, "aralik")[1], aralik_orani_p90 = attr(Ws0, "aralik")[2])
}

tablo_kilitle <- function(tab, dosya, etiket) {
  zaman <- format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  tab <- copy(tab)[, kilit_zamani := zaman]
  fwrite(tab, dosya, bom = TRUE)
  md <- md5_dosya(dosya)
  kayit <- file.path(DENETIM, "belirleme_kilidi.csv")
  fwrite(data.table(etiket = etiket, dosya = basename(dosya), md5 = md, kilit_zamani = zaman, mwald_hesaplandi_mi = FALSE), kayit, append = file.exists(kayit))
  log_yaz("Belirleme kilitlendi: ", etiket, " md5 = ", md)
  invisible(list(tablo = tab, md5 = md, zaman = zaman))
}

`%||%` <- function(a, b) if (is.null(a)) b else a
