suppressPackageStartupMessages(library(ARDL))
ARDL_R <- as.integer(Sys.getenv("ARDL_R", "40000"))

ardl_uygunluk <- function(m, bk) {
  dI <- sapply(m$degiskenler, function(a) bk[seri == a]$karar_I[1])
  if (any(dI >= 2L)) return(list(ok = FALSE, neden = if (any(dI > 2L)) "uygulanamaz (I(2) üstü)" else "uygulanamaz (I(2))", dI = dI))
  if (dI[[m$Y]] != 1L) return(list(ok = FALSE, neden = "uygulanamaz (bağımlı I(0))", dI = dI))
  list(ok = TRUE, neden = "", dI = dI)
}

ardl_veri <- function(s, m, kukla = NULL) {
  x <- s[complete.cases(s[, m$degiskenler, with = FALSE]), c("yil", m$degiskenler), with = FALSE]
  if (!is.null(m$pencere)) x <- x[yil %between% m$pencere]
  setnames(x, m$degiskenler, make.names(m$degiskenler))
  if (!is.null(kukla) && nrow(kukla)) {
    D <- det_matris(x$yil, kukla)
    for (k in setdiff(colnames(D), c("sabit", "trend"))) x[[k]] <- D[, k]
  }
  x
}

ardl_formul <- function(m, kuk_adlari, trend = FALSE) {
  sag <- paste(make.names(c(m$X, m$kosul)), collapse = " + ")
  if (trend) sag <- paste0(sag, " + trend(", make.names(m$Y), ")")
  f <- paste(make.names(m$Y), "~", sag)
  if (length(kuk_adlari)) f <- paste(f, "|", paste(kuk_adlari, collapse = " + "))
  as.formula(f)
}

uecm_istatistik <- function(yv, xm, Dm, p, q, bilgi = FALSE) {
  n <- length(yv)
  L <- max(p, max(q), 1L)
  ix <- (L + 1L):n
  dy <- c(NA, diff(yv))
  xad <- colnames(xm) %||% paste0("x", seq_len(ncol(xm)))
  Z <- cbind(1, yv[ix - 1L])
  tm <- list(list("sabit", "", 0L), list("duzey", "Y", 1L))
  if (!is.null(Dm)) { Z <- cbind(Z, Dm[ix, , drop = FALSE]); tm <- c(tm, lapply(colnames(Dm), function(k) list("kukla", k, 0L))) }
  for (j in seq_len(ncol(xm))) { Z <- cbind(Z, if (q[j] >= 1L) xm[ix - 1L, j] else xm[ix, j]); tm <- c(tm, list(list("duzey", xad[j], if (q[j] >= 1L) 1L else 0L))) }
  if (p > 1L) for (i in 1:(p - 1L)) { Z <- cbind(Z, dy[ix - i]); tm <- c(tm, list(list("fark", "Y", i))) }
  for (j in seq_len(ncol(xm))) {
    dx <- c(NA, diff(xm[, j]))
    if (q[j] >= 1L) for (i in 0:(q[j] - 1L)) { Z <- cbind(Z, dx[ix - i]); tm <- c(tm, list(list("fark", xad[j], i))) }
  }
  yy <- dy[ix]
  kd <- if (is.null(Dm)) 0L else ncol(Dm)
  seviye <- c(2L, 2L + kd + seq_len(ncol(xm)))
  q1 <- qr(Z); e1 <- qr.resid(q1, yy)
  q0 <- qr(Z[, -seviye, drop = FALSE]); e0 <- qr.resid(q0, yy)
  dfr <- length(yy) - ncol(Z)
  F <- ((sum(e0^2) - sum(e1^2)) / length(seviye)) / (sum(e1^2) / dfr)
  b <- qr.coef(q1, yy)
  V <- chol2inv(qr.R(q1)) * sum(e1^2) / dfr
  tt <- b[2] / sqrt(V[2, 2])
  out <- list(F = F, t = unname(tt), Z = Z, yy = yy, seviye = seviye, ix = ix)
  if (bilgi) out$terimler <- data.table(tur = vapply(tm, `[[`, "", 1L), degisken = vapply(tm, `[[`, "", 2L), gecikme = vapply(tm, `[[`, 0L, 3L))
  out
}

ardl_kisa_donem <- function(yv, xm, Dm, p, q, ydeg, esb) {
  if (!isTRUE(esb) && !is.null(Dm)) { Dm <- rbind(NA, diff(Dm)); colnames(Dm) <- paste0("Δ", colnames(Dm)) }
  u <- uecm_istatistik(yv, xm, Dm, p, q, bilgi = TRUE)
  tm <- u$terimler
  tm[degisken == "Y", degisken := ydeg]
  sec <- if (isTRUE(esb)) seq_len(ncol(u$Z)) else setdiff(seq_len(ncol(u$Z)), u$seviye)
  sec <- sec[apply(u$Z[, sec, drop = FALSE], 2, function(z) any(z != 0))]
  Z <- u$Z[, sec, drop = FALSE]
  q1 <- qr(Z)
  if (q1$rank < ncol(Z)) return(NULL)
  b <- qr.coef(q1, u$yy)
  e <- u$yy - Z %*% b
  df <- length(u$yy) - ncol(Z)
  se <- sqrt(diag(chol2inv(qr.R(q1))) * sum(e^2) / df)
  cbind(tm[sec], data.table(model_turu = if (isTRUE(esb)) "koşullu ECM" else "fark modeli", tahmin = unname(b), se = se, p = 2 * pt(-abs(unname(b) / se), df), T_etkin = length(u$yy), sd = df))
}

ardl_bootstrap_sinir <- function(yv, xm, Dm, p, q, B = 5000L, tohum) {
  n <- length(yv)
  L <- max(p, max(q), 1L)
  gozlem <- uecm_istatistik(yv, xm, Dm, p, q)
  Z <- gozlem$Z; yy <- gozlem$yy; ix <- gozlem$ix
  Zr <- Z[, -gozlem$seviye, drop = FALSE]
  qr_r <- qr(Zr); br <- qr.coef(qr_r, yy); br[is.na(br)] <- 0
  er <- as.vector(yy - Zr %*% br)
  k <- ncol(xm)
  dX <- apply(xm, 2, diff)
  if (is.null(dim(dX))) dX <- matrix(dX, ncol = k)
  dY <- diff(yv)
  m_ix <- (L + 1L):(n - 1L)
  Zm <- cbind(1, if (L >= 1) do.call(cbind, lapply(seq_len(L), function(l) cbind(dX[m_ix - l, , drop = FALSE], dY[m_ix - l]))) else NULL)
  if (!is.null(Dm)) Zm <- cbind(Zm, Dm[m_ix + 1L, , drop = FALSE])
  Bm <- qr.coef(qr(Zm), dX[m_ix, , drop = FALSE]); Bm[is.na(Bm)] <- 0
  Um <- dX[m_ix, , drop = FALSE] - Zm %*% Bm
  ortak <- min(length(er), nrow(Um))
  E <- cbind(tail(er, ortak), tail(Um, ortak))
  E <- sweep(E, 2, colMeans(E))
  set.seed(tohum)
  Fs <- ts_ <- numeric(B)
  for (b in seq_len(B)) {
    Es <- E[sample.int(nrow(E), n, replace = TRUE), , drop = FALSE]
    ys <- yv; xs <- xm
    dys <- c(NA, diff(yv)); dxs <- rbind(NA, dX)
    for (t in (L + 2L):n) {
      zm <- c(1, unlist(lapply(seq_len(L), function(l) c(dxs[t - l, ], dys[t - l]))))
      if (!is.null(Dm)) zm <- c(zm, Dm[t, ])
      dxs[t, ] <- zm %*% Bm + Es[t, -1]
      xs[t, ] <- xs[t - 1L, ] + dxs[t, ]
      zr <- 1
      if (!is.null(Dm)) zr <- c(zr, Dm[t, ])
      if (p > 1L) zr <- c(zr, dys[t - seq_len(p - 1L)])
      for (j in seq_len(k)) if (q[j] >= 1L) zr <- c(zr, dxs[t - 0:(q[j] - 1L), j])
      dys[t] <- sum(zr * br) + Es[t, 1]
      ys[t] <- ys[t - 1L] + dys[t]
    }
    r <- tryCatch(uecm_istatistik(ys, xs, Dm, p, q), error = function(e) NULL)
    if (is.null(r)) { Fs[b] <- NA; ts_[b] <- NA } else { Fs[b] <- r$F; ts_[b] <- r$t }
  }
  ok <- is.finite(Fs) & is.finite(ts_)
  Fs <- Fs[ok]; ts_ <- ts_[ok]
  list(F = gozlem$F, t = gozlem$t, F_p = (1 + sum(Fs >= gozlem$F)) / (length(Fs) + 1), t_p = (1 + sum(ts_ <= gozlem$t)) / (length(ts_) + 1),
       F_kritik95 = unname(quantile(Fs, 0.95)), t_kritik05 = unname(quantile(ts_, 0.05)), B = length(Fs))
}

gregory_hansen <- function(y, X, model = c("C", "CS"), kirp = 0.15, kmax = 3L) {
  model <- match.arg(model)
  n <- length(y); X <- as.matrix(X)
  adaylar <- max(2L, floor(kirp * n)):min(n - 2L, ceiling((1 - kirp) * n))
  en <- list(stat = Inf, tb = NA)
  for (tb in adaylar) {
    du <- as.numeric(seq_len(n) > tb)
    R <- cbind(1, du, X)
    if (model == "CS") R <- cbind(R, X * du)
    e <- qr.resid(qr(R), y)
    a <- adf_sec(e, "none", kmax)
    if (is.finite(a$stat) && a$stat < en$stat) en <- list(stat = a$stat, tb = tb)
  }
  en
}

gh_kritik <- function(n, k, model, tekrar = LS_TEKRAR, tohum = TOHUM + 71L) {
  onbellek("gh_kritik", list(n, k, model, tekrar, tohum, deparse(gregory_hansen), deparse(adf_sec)), {
    tek <- function(i) { set.seed(tohum + i * 7919L + n + 13L * k); X <- apply(matrix(rnorm(n * k), n, k), 2, cumsum); gregory_hansen(cumsum(rnorm(n)), X, model)$stat }
    s <- if (exists("KUME") && !is.null(KUME)) unlist(parallel::parLapply(KUME, seq_len(tekrar), tek)) else vapply(seq_len(tekrar), tek, numeric(1))
    c(cv5 = unname(quantile(s, 0.05)), cv10 = unname(quantile(s, 0.10)))
  })
}

ardl_tanilar <- function(fit) {
  out <- list()
  ek <- function(ad, ist, p, olcut = "p > 0.05") out[[length(out) + 1L]] <<- data.table(sinama = ad, istatistik = ist, p = p, olcut = olcut, gecti = isTRUE(p > 0.05))
  for (h in 1:2) { r <- tryCatch(lmtest::bgtest(fit, order = h, type = "F"), error = function(e) NULL); if (!is.null(r)) ek(paste0("Breusch–Godfrey (F), sıra ", h), unname(r$statistic), unname(r$p.value)) }
  r <- tryCatch(lmtest::bptest(fit), error = function(e) NULL); if (!is.null(r)) ek("Breusch–Pagan", unname(r$statistic), unname(r$p.value))
  e <- resid(fit); f <- fitted(fit)
  aux <- lm(I(e^2) ~ f + I(f^2))
  lm_w <- length(e) * summary(aux)$r.squared
  ek("White (özel biçim: ŷ, ŷ²)", lm_w, pchisq(lm_w, 2, lower.tail = FALSE))
  r <- tryCatch(lmtest::resettest(fit, power = 2:3, type = "fitted"), error = function(e) NULL); if (!is.null(r)) ek("Ramsey RESET", unname(r$statistic), unname(r$p.value))
  X <- model.matrix(fit); y <- model.response(model.frame(fit))
  d <- data.frame(y = y, X, check.names = TRUE)
  r <- tryCatch(sctest(efp(y ~ 0 + ., data = d, type = "Rec-CUSUM")), error = function(e) NULL); if (!is.null(r)) ek("CUSUM (özyinelemeli)", unname(r$statistic), unname(r$p.value))
  cq <- cusumsq_sinama(X, y); ek("CUSUMSQ", cq$stat, cq$p)
  rbindlist(out)
}

ardl_tahmin <- function(s, m, bk, kukla = NULL, durum_kod = 3L, max_gecikme = 2L, B = 5000L, tohum = TOHUM + 81L, etiket = "ana") {
  u <- ardl_uygunluk(m, bk)
  bos <- data.table(model = m$model, senaryo = etiket, durum = u$neden, I_dereceleri = paste(sprintf("%s:I(%d)", names(u$dI), u$dI), collapse = ", "))
  if (!u$ok) return(list(ozet = bos))
  x <- ardl_veri(s, m, kukla)
  kuk_adlari <- if (!is.null(kukla) && nrow(kukla)) intersect(kukla$ad, names(x)) else character(0)
  fo <- ardl_formul(m, kuk_adlari, trend = durum_kod %in% c(4L, 5L))
  sol <- make.names(c(m$Y, m$X, m$kosul))
  mo <- setNames(rep(max_gecikme, length(sol)), sol)
  sec <- tryCatch(auto_ardl(fo, data = as.data.frame(x), max_order = mo, selection = "BIC", grid = TRUE), error = function(e) NULL)
  if (is.null(sec)) return(list(ozet = bos[, durum := "kestirilemedi (auto_ardl)"]))
  fit <- sec$best_model
  ord <- fit$order
  T_et <- nobs(fit)
  set.seed(tohum + 1L)
  bf <- tryCatch(bounds_f_test(fit, case = durum_kod, alpha = 0.05, exact = TRUE, R = ARDL_R), error = function(e) NULL)
  set.seed(tohum + 2L)
  bt <- if (durum_kod %in% c(1L, 3L, 5L)) tryCatch(bounds_t_test(fit, case = durum_kod, alpha = 0.05, exact = TRUE, R = ARDL_R), error = function(e) NULL) else NULL
  um <- uecm(fit)
  rho <- unname(coef(um)[paste0("L(", sol[1], ", 1)")])
  rho_se <- unname(sqrt(diag(vcov(um)))[paste0("L(", sol[1], ", 1)")])
  lr <- tryCatch(as.data.table(multipliers(fit, type = "lr")), error = function(e) NULL)
  xad <- make.names(m$X)[1]
  lrx <- if (!is.null(lr)) lr[Term == xad] else NULL
  yv <- x[[sol[1]]]; xm <- as.matrix(x[, make.names(c(m$X, m$kosul)), with = FALSE])
  Dm <- if (length(kuk_adlari)) as.matrix(x[, kuk_adlari, with = FALSE]) else NULL
  p_ord <- max(1L, ord[1]); q_ord <- pmax(0L, ord[-1])
  bs <- if (durum_kod == 3L) tryCatch(ardl_bootstrap_sinir(yv, xm, Dm, p_ord, q_ord, B, tohum), error = function(e) NULL) else NULL
  tn <- ardl_tanilar(fit)
  ozet <- data.table(model = m$model, senaryo = etiket, durum = "kestirildi", I_dereceleri = bos$I_dereceleri, T = T_et, duzen = paste0("(", paste(ord, collapse = ", "), ")"),
                     durum_kodu = durum_kod, kuklalar = paste(kuk_adlari, collapse = ", "),
                     F = if (!is.null(bf)) unname(bf$statistic) else NA_real_, F_p_kesin = if (!is.null(bf)) unname(bf$p.value) else NA_real_,
                     F_I0_5 = if (!is.null(bf)) unname(bf$parameters[1]) else NA_real_, F_I1_5 = if (!is.null(bf)) unname(bf$parameters[2]) else NA_real_,
                     t = if (!is.null(bt)) unname(bt$statistic) else NA_real_, t_p_kesin = if (!is.null(bt)) unname(bt$p.value) else NA_real_,
                     t_I0_5 = if (!is.null(bt)) unname(bt$parameters[1]) else NA_real_, t_I1_5 = if (!is.null(bt)) unname(bt$parameters[2]) else NA_real_,
                     F_boot_gozlem = bs$F %||% NA_real_, F_boot_p = bs$F_p %||% NA_real_, t_boot_p = bs$t_p %||% NA_real_, F_boot_kritik95 = bs$F_kritik95 %||% NA_real_, t_boot_kritik05 = bs$t_kritik05 %||% NA_real_, B_boot = bs$B %||% NA_integer_,
                     beta_LR = if (!is.null(lrx) && nrow(lrx)) lrx$Estimate else NA_real_, beta_LR_se = if (!is.null(lrx) && nrow(lrx)) lrx$`Std. Error` else NA_real_,
                     rho = rho, rho_se = rho_se,
                     tanilar_gecti = all(tn$gecti, na.rm = TRUE), tani_ozet = paste(sprintf("%s p = %s", tn$sinama, formatC(tn$p, format = "f", digits = 3)), collapse = "; "))
  ozet[, `:=`(beta_LR_alt = beta_LR - 1.96 * beta_LR_se, beta_LR_ust = beta_LR + 1.96 * beta_LR_se,
              F_boot_p_mcse = sqrt(F_boot_p * (1 - F_boot_p) / B_boot), t_boot_p_mcse = sqrt(t_boot_p * (1 - t_boot_p) / B_boot))]
  ozet[, esb_kaynak := if (nzchar(kuklalar)) "bootstrap" else "kesin sınırlar"]
  ozet[, esbutunlesme := if (nzchar(kuklalar)) (if (is.na(F_boot_p)) NA else F_boot_p < 0.05) else (if (is.na(F) || is.na(F_I1_5)) NA else F > F_I1_5)]
  kd <- if (durum_kod == 3L) tryCatch(ardl_kisa_donem(yv, xm, Dm, p_ord, q_ord, m$Y, ozet$esbutunlesme), error = function(e) NULL) else NULL
  if (!is.null(kd)) kd <- cbind(data.table(model = m$model, senaryo = etiket), kd)
  list(ozet = ozet, tanilar = cbind(data.table(model = m$model, senaryo = etiket), tn), fit = fit, kisa = kd)
}
