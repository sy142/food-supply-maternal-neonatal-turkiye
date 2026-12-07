denklem_oku <- function(dosya = file.path(KOK, "Codes", "denklemler_genel.txt")) {
  x <- readLines(dosya, encoding = "UTF-8", warn = FALSE)
  bas <- grep("^=== ", x)
  son <- c(bas[-1] - 1L, length(x))
  lapply(seq_along(bas), function(i) {
    blok <- x[(bas[i] + 1L):son[i]]
    ayr <- match("---", blok)
    if (is.na(ayr)) stop("denklemler_genel.txt: '---' ayırıcısı yok: ", x[bas[i]])
    ltx <- trimws(blok[seq_len(ayr - 1L)]); nt <- trimws(blok[-seq_len(ayr)])
    list(baslik = sub("^=== ", "", x[bas[i]]), ltx = paste(ltx[nzchar(ltx)], collapse = " "), not = paste(nt[nzchar(nt)], collapse = " "))
  })
}
DENKLEM_GENEL <- denklem_oku()

satirlara_bol <- function(ltx) gsub("\\qquad", "\\\\\n", ltx, fixed = TRUE)
tex_baslik <- function(x) gsub("d_max", "$d_{\\max}$", x, fixed = TRUE)
tex_blok <- function(ltx) c("\\begin{equation*}", "\\begin{gathered}", satirlara_bol(ltx), "\\end{gathered}", "\\end{equation*}")

ltx_degisken <- function(v) {
  k <- etiketler$kisa[[v]] %||% v
  if (startsWith(v, "ln")) paste0("\\ln \\mathrm{", k, "}") else if (startsWith(v, "lg")) paste0("\\operatorname{logit} \\mathrm{", k, "}") else paste0("\\mathrm{", k, "}")
}
ltx_belirleyici <- function(ad, fk = NA_integer_) {
  if (ad %in% c("sabit", "trend")) return(NULL)
  kk <- if (is.na(fk)) "k" else as.character(fk)
  if (ad == "f_sin") return(sprintf("\\zeta_{1}\\sin(2\\pi \\cdot %s\\, t/T)", kk))
  if (ad == "f_cos") return(sprintf("\\zeta_{2}\\cos(2\\pi \\cdot %s\\, t/T)", kk))
  m <- regmatches(ad, regexec("^(DU|DT|DP)([0-9]{4})(_([0-9]{4}))?$", ad))[[1]]
  if (!length(m)) return(ad)
  ust <- if (nzchar(m[5])) paste0(m[3], "\\text{–}", m[5]) else m[3]
  paste0("\\Phi^{\\mathrm{", m[2], "}}_{", ust, "}\\, ", m[2], "_{", ust, ",t}")
}

kesin_denklem <- function(b, bel = "S1") {
  if (b$durum != "kestirildi") return(NULL)
  sp <- b[[bel]]
  if (is.null(sp$D)) return(NULL)
  L <- sp$p + b$dmax
  fk <- if (bel == "S2") b$S2$k else NA_integer_
  det <- unlist(lapply(colnames(sp$D), ltx_belirleyici, fk = fk))
  yv <- ltx_degisken(b$Y)
  xv <- vapply(b$X, ltx_degisken, "")
  kv <- if (length(b$kosul)) vapply(b$kosul, ltx_degisken, "") else character(0)
  xk <- if (length(xv) == 1L) "YX" else paste0("YX_{", seq_along(xv), "}")
  sag <- c("\\mu_{Y}", "\\delta_{Y} t", det, sprintf("\\sum_{i=1}^{%d} a_{YY,i}\\, %s_{t-i}", L, yv))
  for (j in seq_along(xv)) sag <- c(sag, sprintf("\\sum_{i=1}^{%d} a_{%s,i}\\, %s_{t-i}", L, xk[j], xv[j]))
  for (j in seq_along(kv)) sag <- c(sag, sprintf("\\sum_{i=1}^{%d} a_{YW,i}\\, %s_{t-i}", L, kv[j]))
  sag <- c(sag, "u_{Y,t}")
  h0 <- paste(vapply(seq_along(xv), function(j) if (sp$p == 1L) sprintf("a_{%s,1} = 0", xk[j]) else sprintf("a_{%s,1} = \\cdots = a_{%s,%d} = 0", xk[j], xk[j], sp$p), ""), collapse = ",\\; ")
  ltx <- paste0(yv, "_{t} = ", paste(sag, collapse = " + "), ",\\qquad H_0\\colon ", h0)
  bel_ad <- if (bel == "S1" && isTRUE(b$dmax_ham > 2L)) "S3 (S1 terms, d_max = 2)" else bel
  list(etiket = sprintf("%s, %s (%s): p = %d, d_max = %d, T = %d (%s)", b$model, bel_ad, paste0(paste(b$X, collapse = ", "), " -> ", b$Y, if (length(b$kosul)) paste0(" | ", paste(b$kosul, collapse = ", ")) else ""), sp$p, b$dmax, b$T, b$pencere), ltx = ltx)
}

denklemleri_yaz <- function() {
  if (!exists("BEL")) list2env(readRDS(file.path(VERI, "belirlemeler.rds")), globalenv())
  bas <- c("\\documentclass{article}", "\\usepackage[utf8]{inputenc}", "\\usepackage[T1]{fontenc}", "\\usepackage{amsmath,amssymb}", "\\usepackage[margin=2cm]{geometry}", "\\begin{document}")
  genel <- bas
  for (i in seq_along(DENKLEM_GENEL)) {
    d <- DENKLEM_GENEL[[i]]
    genel <- c(genel, sprintf("%% (%d) %s", i, d$baslik), sprintf("\\paragraph{%s}", tex_baslik(d$baslik)), tex_blok(d$ltx), sprintf("\\noindent %s", d$not), "\\medskip", "")
  }
  genel <- c(genel, "\\end{document}")
  writeLines(enc2utf8(genel), file.path(SONUC, "denklemler_genel.tex"), useBytes = TRUE)
  md5b <- md5_dosya(file.path(SONUC, "model_belirlemeleri.csv"))
  kes <- list()
  for (b in BEL) for (bel in c("S1", "S0", "S2")) { e <- kesin_denklem(b, bel); if (!is.null(e)) kes[[length(kes) + 1L]] <- c(e, list(bel = bel)) }
  kesin <- c(bas, paste0("% model_belirlemeleri.csv md5: ", md5b))
  for (e in kes) kesin <- c(kesin, paste0("% ", e$etiket), sprintf("\\paragraph{%s}", gsub("_", "\\_", gsub("->", "$\\to$", e$etiket, fixed = TRUE), fixed = TRUE)), tex_blok(e$ltx), "")
  kesin <- c(kesin, "\\end{document}")
  writeLines(enc2utf8(kesin), file.path(SONUC, "denklemler_kesin.tex"), useBytes = TRUE)
  md <- c("<!-- Codes/denklemler_genel.txt dosyasından üretildi (r_denklem.R); elle düzenlenmez -->", "")
  for (i in seq_along(DENKLEM_GENEL)) {
    d <- DENKLEM_GENEL[[i]]
    md <- c(md, sprintf("**%s.**", d$baslik), "", "$$", "\\begin{gathered}", satirlara_bol(d$ltx), "\\end{gathered}", "$$", "", d$not, "")
  }
  writeLines(enc2utf8(md), file.path(SONUC, "denklemler_genel.md"), useBytes = TRUE)
  mdk <- c(sprintf("<!-- model_belirlemeleri.csv md5 %s; r_denklem.R üretti; elle düzenlenmez -->", md5b), "")
  for (e in kes) if (e$bel == "S1") mdk <- c(mdk, sprintf("*%s*", gsub("->", "→", e$etiket, fixed = TRUE)), "", "$$", "\\begin{gathered}", satirlara_bol(e$ltx), "\\end{gathered}", "$$", "")
  writeLines(enc2utf8(mdk), file.path(SONUC, "denklemler_kesin_S1.md"), useBytes = TRUE)
  govde <- function(ogeler) unlist(lapply(ogeler, function(o) c(sprintf("<p class='e'>%s</p>", htmltools_esc(o$baslik)), sprintf("$$\\begin{gathered}%s\\end{gathered}$$", htmltools_esc(satirlara_bol(o$ltx))), if (!is.null(o$not)) sprintf("<p class='n'>%s</p>", htmltools_esc(o$not)))))
  html <- c("<!DOCTYPE html><html><head><meta charset='utf-8'><title>Equations</title>",
            "<script>window.MathJax = {tex: {packages: {'[+]': ['ams']}, inlineMath: [['$', '$'], ['\\\\(', '\\\\)']]}, startup: {pageReady: () => MathJax.startup.defaultPageReady().then(() => { document.body.setAttribute('data-hazir', '1'); })}};</script>",
            "<script id='MathJax-script' async src='https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js'></script>",
            "<style>body{font-family:Georgia,serif;max-width:1100px;margin:2em auto;} p.e{color:#333;font-weight:bold;margin-bottom:0} p.n{color:#555;font-size:90%;margin-top:0}</style></head><body>",
            "<h2>General forms</h2>", govde(DENKLEM_GENEL), "<h2>Locked specifications</h2>",
            govde(lapply(kes, function(e) list(baslik = e$etiket, ltx = e$ltx))), "</body></html>")
  writeLines(enc2utf8(html), file.path(SONUC, "denklemler_onizleme.html"), useBytes = TRUE)
  invisible(TRUE)
}

htmltools_esc <- function(x) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x)))
