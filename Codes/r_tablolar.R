suppressPackageStartupMessages({
  library(flextable)
  library(officer)
  library(openxlsx)
})

YT <- "Times New Roman"
WORD_SABLON <- file.path(VERI, "word_bos.docx")
SIMGE <- "(_|\\^|~)\\{([^}]*)\\}"
duz <- function(x) gsub(SIMGE, "\\2", x)
ek_tab <- fread(file.path(KOK, "Codes", "ek_numaralari.csv"), encoding = "UTF-8", colClasses = "character")
ek <- function(k) { r <- ek_tab[oge_kimligi == k, nihai_no]; if (length(r) != 1L) stop("ek_numaralari.csv: ", k); r }
ek_ad <- function(k) paste0(gsub(" ", "", ek(k)), "_", k)
kd <- function(v) { x <- etiketler$kod[[v]]; if (is.null(x)) v else x }
ks <- function(v) { x <- etiketler$kisa[[v]]; if (is.null(x)) v else x }
kosul_yaz <- function(mm) { k <- MODELLER[[mm]]$kosul; if (length(k)) paste0(" | ", paste(vapply(k, ks, ""), collapse = ", ")) else "" }

parcala <- function(s) {
  m <- gregexpr(SIMGE, s, perl = TRUE)[[1]]
  bas <- c(1, m + attr(m, "match.length"))
  out <- list()
  for (k in seq_along(m)) {
    if (m[k] > bas[k]) out[[length(out) + 1]] <- as_chunk(substr(s, bas[k], m[k] - 1))
    tok <- substr(s, m[k], m[k] + attr(m, "match.length")[k] - 1)
    ic <- sub(SIMGE, "\\2", tok)
    out[[length(out) + 1]] <- switch(substr(tok, 1, 1), "_" = as_sub(ic), "~" = as_i(ic), as_sup(ic))
  }
  if (bas[length(bas)] <= nchar(s)) out[[length(out) + 1]] <- as_chunk(substr(s, bas[length(bas)], nchar(s)))
  out
}

XL <- createWorkbook()
XL_STIL <- list(
  govde = createStyle(fontName = YT, fontSize = 9, valign = "center"),
  baslik = createStyle(fontName = YT, fontSize = 9, textDecoration = "bold", halign = "center", valign = "center", wrapText = TRUE),
  ust = createStyle(border = "top", borderStyle = "medium"), alt_ince = createStyle(border = "bottom", borderStyle = "thin"),
  alt_kalin = createStyle(border = "bottom", borderStyle = "medium"), not = createStyle(fontName = YT, fontSize = 8),
  kalin = createStyle(textDecoration = "bold"), girinti = createStyle(indent = 1), tbaslik = createStyle(fontName = YT, fontSize = 10, textDecoration = "bold"),
  sag = createStyle(halign = "right"))

ft_kur <- function(disp, ust = NULL, notlar = character(0), grup = integer(0), girinti = integer(0), yatay = FALSE, genislik = NULL, sol = 1L, birlestir = integer(0), birlestir_j = integer(0), yazi = 9, maks = NULL) {
  disp <- as.data.frame(disp, stringsAsFactors = FALSE, check.names = FALSE)
  disp[] <- lapply(disp, function(x) { x <- as.character(x); x[is.na(x)] <- ""; x })
  anah <- paste0("s", seq_len(ncol(disp))); et <- names(disp); names(disp) <- anah
  ft <- flextable(disp, col_keys = anah)
  ft <- set_header_labels(ft, values = setNames(as.list(duz(et)), anah))
  if (!is.null(ust)) ft <- add_header_row(ft, values = duz(ust$degerler), colwidths = ust$genislik, top = TRUE)
  ft <- border_remove(ft)
  kalin <- fp_border(color = "black", width = 1); ince <- fp_border(color = "black", width = 0.5)
  ft <- font(ft, fontname = YT, part = "all"); ft <- fontsize(ft, size = yazi, part = "all")
  ft <- bold(ft, part = "header"); ft <- align(ft, align = "center", part = "header")
  ft <- align(ft, j = seq_len(ncol(disp)), align = "right", part = "body")
  ft <- align(ft, j = sol, align = "left", part = "body")
  ft <- align(ft, j = 1, align = "left", part = "header")
  ft <- valign(ft, valign = "bottom", part = "header")
  ft <- padding(ft, padding.top = 1, padding.bottom = 1, padding.left = 3, padding.right = 3, part = "all")
  if (!is.null(ust)) {
    bas_j <- cumsum(c(1, head(ust$genislik, -1)))
    for (k in which(ust$degerler != "")) ft <- hline(ft, i = 1, j = bas_j[k]:(bas_j[k] + ust$genislik[k] - 1), border = ince, part = "header")
    for (k in which(ust$degerler == "")) ft <- merge_v(ft, j = bas_j[k], part = "header")
  }
  ft <- hline_top(ft, border = kalin, part = "header"); ft <- hline_bottom(ft, border = ince, part = "header"); ft <- hline_bottom(ft, border = kalin, part = "body")
  for (j in seq_len(ncol(disp))) for (i in which(grepl(SIMGE, disp[[j]]))) ft <- compose(ft, i = i, j = j, part = "body", value = do.call(as_paragraph, parcala(disp[[j]][i])))
  hi <- nrow_part(ft, "header")
  for (j in which(grepl(SIMGE, et))) ft <- compose(ft, i = hi, j = j, part = "header", value = do.call(as_paragraph, parcala(et[j])))
  if (!is.null(ust)) for (k in which(grepl(SIMGE, ust$degerler))) ft <- compose(ft, i = 1, j = cumsum(c(1, head(ust$genislik, -1)))[k], part = "header", value = do.call(as_paragraph, parcala(ust$degerler[k])))
  if (length(grup)) {
    ft <- merge_h_range(ft, i = grup, j1 = 1, j2 = ncol(disp), part = "body")
    ft <- bold(ft, i = grup, j = 1, part = "body"); ft <- align(ft, i = grup, j = 1, align = "left", part = "body")
  }
  if (length(girinti)) ft <- padding(ft, i = girinti, j = 1, padding.left = 12, part = "body")
  if (length(birlestir) && length(birlestir_j)) {
    ft <- merge_h_range(ft, i = birlestir, j1 = min(birlestir_j), j2 = max(birlestir_j), part = "body")
    ft <- align(ft, i = birlestir, j = min(birlestir_j), align = "left", part = "body")
  }
  for (k in seq_along(notlar)) ft <- add_footer_lines(ft, values = duz(notlar[k]))
  for (k in which(grepl(SIMGE, notlar))) ft <- compose(ft, i = k, j = 1, part = "footer", value = do.call(as_paragraph, parcala(notlar[k])))
  if (length(notlar)) { ft <- fontsize(ft, size = 8, part = "footer"); ft <- font(ft, fontname = YT, part = "footer"); ft <- padding(ft, padding.top = 0, padding.bottom = 0, part = "footer") }
  ft <- autofit(ft, add_w = 0.03, add_h = 0)
  if (is.null(maks)) maks <- if (yatay) 9.4 else 6.7
  gen <- dim(ft)$widths
  if (!is.null(genislik)) gen <- genislik
  if (sum(gen) > maks) { gen[1] <- min(gen[1], maks * 0.3); if (sum(gen) > maks) gen[-1] <- gen[-1] * (maks - gen[1]) / sum(gen[-1]) }
  ft <- width(ft, width = gen)
  list(ft = ft, disp = disp, et = et)
}

tablo_cikar <- function(disp, ad, baslik, ust = NULL, notlar = character(0), grup = integer(0), girinti = integer(0), yatay = FALSE, genislik = NULL, sol = 1L, birlestir = integer(0), birlestir_j = integer(0), yazi = 9, maks = NULL) {
  klasor <- if (grepl("^TableS", ad)) EKSONUC else SONUC
  disp <- as.data.frame(disp, stringsAsFactors = FALSE, check.names = FALSE)
  disp[] <- lapply(disp, function(x) if (is.character(x)) cevir_en(x) else x)
  tr_denetle(ad, baslik, names(disp), unlist(disp), ust$degerler, notlar)
  k <- ft_kur(disp, ust, notlar, grup, girinti, yatay, genislik, sol, birlestir, birlestir_j, yazi, maks)
  doc <- read_docx(path = WORD_SABLON)
  doc <- body_set_default_section(doc, prop_section(page_size = page_size(orient = if (yatay) "landscape" else "portrait"), page_margins = page_mar(top = 0.8, bottom = 0.8, left = 0.8, right = 0.8)))
  et <- regmatches(baslik, regexpr("^Table S?[0-9]+\\.", baslik))
  doc <- body_add_fpar(doc, fpar(ftext(et, prop = fp_text(font.family = YT, font.size = 10, bold = TRUE)), ftext(duz(substring(baslik, nchar(et) + 1)), prop = fp_text(font.family = YT, font.size = 10)), fp_p = fp_par(keep_with_next = TRUE)))
  doc <- body_add_flextable(doc, k$ft)
  print(doc, target = file.path(klasor, paste0(ad, ".docx")))
  csv <- as.data.frame(lapply(k$disp, duz), check.names = FALSE)
  ad_csv <- duz(k$et)
  if (!is.null(ust)) ad_csv <- trimws(ifelse(rep(ust$degerler, ust$genislik) != "", paste(rep(duz(ust$degerler), ust$genislik), ad_csv), ad_csv))
  names(csv) <- make.unique(ad_csv, sep = " ")
  fwrite(csv, file.path(klasor, paste0(ad, ".csv")), bom = TRUE)
  if (length(notlar)) cat(paste0("\"", gsub("\"", "\"\"", duz(notlar)), "\""), file = file.path(klasor, paste0(ad, ".csv")), sep = "\n", append = TRUE)
  sayfa <- substr(ad, 1, 31)
  addWorksheet(XL, sayfa)
  writeData(XL, sayfa, baslik, startRow = 1); addStyle(XL, sayfa, XL_STIL$tbaslik, rows = 1, cols = 1)
  r0 <- 3; nc <- ncol(k$disp)
  if (!is.null(ust)) {
    writeData(XL, sayfa, t(unlist(mapply(function(v, g) c(v, rep("", g - 1)), ust$degerler, ust$genislik))), startRow = r0, colNames = FALSE)
    cc <- 1; for (g in ust$genislik) { if (g > 1) mergeCells(XL, sayfa, cols = cc:(cc + g - 1), rows = r0); cc <- cc + g }
    addStyle(XL, sayfa, XL_STIL$baslik, rows = r0, cols = 1:nc, gridExpand = TRUE); addStyle(XL, sayfa, XL_STIL$ust, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
    r0 <- r0 + 1
  }
  writeData(XL, sayfa, t(k$et), startRow = r0, colNames = FALSE)
  addStyle(XL, sayfa, XL_STIL$baslik, rows = r0, cols = 1:nc, gridExpand = TRUE)
  if (is.null(ust)) addStyle(XL, sayfa, XL_STIL$ust, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  addStyle(XL, sayfa, XL_STIL$alt_ince, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  writeData(XL, sayfa, as.data.frame(k$disp), startRow = r0 + 1, colNames = FALSE)
  sat <- (r0 + 1):(r0 + nrow(k$disp))
  addStyle(XL, sayfa, XL_STIL$govde, rows = sat, cols = 1:nc, gridExpand = TRUE)
  if (nc > 1) addStyle(XL, sayfa, XL_STIL$sag, rows = sat, cols = setdiff(1:nc, sol), gridExpand = TRUE, stack = TRUE)
  if (length(grup)) { addStyle(XL, sayfa, XL_STIL$kalin, rows = r0 + grup, cols = 1, stack = TRUE); for (i in grup) mergeCells(XL, sayfa, cols = 1:nc, rows = r0 + i) }
  if (length(girinti)) addStyle(XL, sayfa, XL_STIL$girinti, rows = r0 + girinti, cols = 1, stack = TRUE)
  addStyle(XL, sayfa, XL_STIL$alt_kalin, rows = max(sat), cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  if (length(notlar)) { writeData(XL, sayfa, notlar, startRow = max(sat) + 1); addStyle(XL, sayfa, XL_STIL$not, rows = max(sat) + seq_along(notlar), cols = 1) }
  setColWidths(XL, sayfa, cols = 1:nc, widths = c(40, rep(14, nc - 1)))
  invisible(k$ft)
}

gruplu <- function(parcalar) {
  disp <- list(); grup <- integer(0); gir <- integer(0); n <- 0L
  for (p in parcalar) {
    if (!is.null(p$baslik)) { satir <- as.list(setNames(rep("", ncol(p$veri)), names(p$veri))); satir[[1]] <- p$baslik; disp[[length(disp) + 1L]] <- as.data.table(satir); n <- n + 1L; grup <- c(grup, n) }
    disp[[length(disp) + 1L]] <- p$veri
    if (isTRUE(p$girinti)) gir <- c(gir, n + seq_len(nrow(p$veri))) else if (!is.null(p$girinti_sat)) gir <- c(gir, n + p$girinti_sat)
    n <- n + nrow(p$veri)
  }
  list(disp = rbindlist(disp, use.names = FALSE), grup = grup, girinti = gir)
}

f2 <- function(x) bicim_sayi(x, 2)
f3 <- function(x) bicim_sayi(x, 3)
fs3 <- function(x) bicim_anlamli(x, 3)
fp <- function(p) bicim_p(p)
fga <- function(a, b, d = 3) bicim_ga(a, b, d)
tavan3 <- function(x) bicim_sayi(ceiling(round(x * 1000, 6)) / 1000, 3)
ve_bag <- function(v) if (length(v) <= 1L) paste(v) else if (length(v) == 2L) paste(v, collapse = " and ") else paste0(paste(v[-length(v)], collapse = ", "), ", and ", v[length(v)])
fp_esik <- function(p) fifelse(!is.na(p) & abs(p - 0.05) < 0.0005, bicim_sayi(p, 4), fp(p))
neden_en <- function(x) {
  x <- as.character(x); x[is.na(x)] <- ""
  x <- gsub("parametre / etkin T > 0.45", "parameters per effective observation > 0.45", x, fixed = TRUE)
  x <- gsub("parametre / T > 0.45", "parameters per equation above 0.45 T", x, fixed = TRUE)
  x <- gsub("üç değişkenli p + d_max", "trivariate model with p + d_max", x, fixed = TRUE)
  x <- gsub("I(2) üstü seri", "series above I(2)", x, fixed = TRUE)
  x <- gsub("bütünleşme derecesi yok", "order of integration not determined", x, fixed = TRUE)
  x <- gsub("iç boşluk", "gap within the series", x, fixed = TRUE)
  x
}
CEVIRI_EN <- c(
  "Lee–Strazicich \\(([AC]), 1 kırılma\\)" = "Lee–Strazicich (model \\1, one break)",
  "Lee–Strazicich \\(([AC]), 2 kırılma\\)" = "Lee–Strazicich (model \\1, two breaks)",
  "Bai–Perron \\(sup-F; BIC ile kırılma sayısı\\)" = "Bai–Perron (sup-F; number of breaks by BIC)",
  ", sıra ([0-9])" = ", order \\1",
  "Portmanteau \\(düzeltilmiş\\)" = "Portmanteau (adjusted)",
  "ARCH-LM \\(çok değişkenli, 1\\. derece\\)" = "ARCH-LM (multivariate, order 1)",
  "\\(çok değişkenli\\)" = "(multivariate)",
  "^Çarpıklık" = "Skewness", "^Basıklık" = "Kurtosis",
  "VAR\\(p\\) en büyük kök modülü" = "VAR(p) largest root modulus",
  "OLS-CUSUM \\(en küçük p, denklemler\\)" = "OLS-CUSUM (smallest p across equations)",
  "Standartlaştırılmış kalıntı" = "Standardized residuals",
  "\\(Y denklemi, %15 kırpma\\)" = "(Y equation, 15% trimming)",
  "\\(Y denklemi\\)" = "(Y equation)",
  "Parametre sayısı / etkin T" = "Parameters / effective T",
  "Parametre sayısı / T" = "Parameters / T",
  "^raporlanır$" = "reported",
  "White \\(özel biçim: ŷ, ŷ²\\)" = "White (special form: ŷ, ŷ²)",
  "CUSUM \\(özyinelemeli\\)" = "CUSUM (recursive)",
  "^boyut: bağımsız iki rastgele yürüyüş$" = "Size: two independent random walks",
  "^güç: (.*) → y_t \\(gecikmeli bağımlılık\\)$" = "Power: \\1 → y_{t} (lagged dependence)",
  "^boyut: düzey kaymalı bağımsız yürüyüşler, DU2003 modelde$" = "Size: independent random walks with a level shift, DU_{2003} in the model",
  "^boyut: spline ile düzleştirilmiş bağımsız yürüyüşler, d_max = 2$" = "Size: spline-smoothed independent random walks, d_{max} = 2",
  "^boyut: sürüklenmesi 2003'te kırılan bağımsız yürüyüşler, DU2003 modelde$" = "Size: independent random walks with a drift shift in 2003, DU_{2003} in the model",
  "^güç: M3 yapısı \\(p = 3, d_max = 2, DU2011\\)$" = "Power: M3 structure (p = 3, d_{max} = 2, DU_{2011})",
  "^güç: M7 yapısı \\(p = 2, d_max = 1, DU2010, DU2013, DP2013\\)$" = "Power: M7 structure (p = 2, d_{max} = 1, DU_{2010}, DU_{2013}, DP_{2013})")
cevir_en <- function(x) {
  for (k in seq_along(CEVIRI_EN)) x <- gsub(names(CEVIRI_EN)[k], CEVIRI_EN[[k]], x, perl = TRUE)
  x
}
TR_HARF <- "[ğĞşŞıİçÇöÖüÜ]"
TR_SOZCUK <- "@|\\b(istatistik|aykiri|TNSA|kalinti|ana|yok|var|ve|ile|Durum|kukla[a-z]*|gecikme|senaryo|kestiril[a-z]*|uygulan[a-z]*|birim|seri|dalga|yas|kadin|toplam|SDP[0-9]*|KRIZ[0-9]*|FIYAT[0-9]*)\\b"
tr_denetle <- function(ad, ...) {
  v <- unique(unlist(lapply(list(...), as.character)))
  v <- v[!is.na(v) & (grepl(TR_HARF, gsub("Türkiye", "", v, fixed = TRUE)) | grepl(TR_SOZCUK, v, perl = TRUE))]
  if (length(v)) stop(ad, ": tabloda Türkçe metin kaldı: ", paste(head(v, 5), collapse = " | "), call. = FALSE)
  invisible(TRUE)
}
tarih_en <- function(x) { d <- as.Date(x); paste(as.integer(format(d, "%d")), month.name[as.integer(format(d, "%m"))], format(d, "%Y")) }
model_sira <- function(m) {
  n <- suppressWarnings(as.integer(sub("^M([0-9]+).*$", "\\1", m)))
  nk <- grepl("^NK[0-9]+$", m); n[nk] <- 100L + as.integer(sub("^NK", "", m[nk]))
  n[is.na(n)] <- 1000L
  n
}
OLAY_EN <- c(SDP2003 = "HTP 2003", FBS2010 = "FBS method 2010", KRIZ2001 = "Economic crisis 2001", FIYAT2018 = "Food price shock 2018", FIYAT2021 = "Food price shock 2021–2023")
tetik_en <- function(x) {
  x <- as.character(x); x[is.na(x)] <- ""
  x <- gsub("supF@([0-9]{4}): Andrews sup-F \\(Y denklemi\\)", "Andrews sup-F of the Y equation, break at \\1", x, perl = TRUE)
  x <- gsub("supF@([0-9]{4})", "sup-F at \\1", x, perl = TRUE)
  x <- gsub("aykiri@([0-9]{4}): Standartlaştırılmış kalıntı", "outlying Y-equation residual in \\1 (|z| > 3)", x, perl = TRUE)
  x <- gsub("LS@([0-9]{4}): LS \\+ Bai–Perron", "Lee–Strazicich break with Bai–Perron support at \\1", x, perl = TRUE)
  x <- gsub("LS \\+ Bai–Perron", "Lee–Strazicich break with Bai–Perron support", x, perl = TRUE)
  x <- gsub("istatistik = ", "statistic = ", x, fixed = TRUE)
  for (k in names(OLAY_EN)) x <- gsub(paste0("\\b", k, "\\b"), OLAY_EN[[k]], x, perl = TRUE)
  x <- gsub("\\bCOVID(?!-)", "COVID-19 2020–2021", x, perl = TRUE)
  x <- gsub("p = 0.000", "p < 0.001", x, fixed = TRUE)
  x <- gsub(" + ", " and ", x, fixed = TRUE)
  m <- gregexpr("\\((ln|lg)[A-Za-z0-9]+\\)", x, perl = TRUE)
  regmatches(x, m) <- lapply(regmatches(x, m), function(v) if (length(v)) paste0("(", vapply(substr(v, 2, nchar(v) - 1), kd, ""), ")") else v)
  gsub("\\bp ([<=])", "~{p} \\1", x, perl = TRUE)
}
yil_ar <- function(a, b) paste0(a, ENDASH, b)
belirleyici_yaz <- function(s) {
  if (is.na(s) || s == "") return("")
  p <- strsplit(s, ", ")[[1]]
  sira <- vapply(p, function(z) { m <- regmatches(z, regexec("^(DU|DT|DP)([0-9]{4})", z))[[1]]; if (length(m)) match(m[2], c("DU", "DT", "DP")) * 1e4 + as.numeric(m[3]) else if (z == "sabit") 1 else if (z == "trend") 2 else 3 }, numeric(1))
  p <- p[order(sira)]
  p <- vapply(p, function(z) {
    if (z == "sabit") return("c"); if (z == "trend") return("t")
    if (z %in% c("f_sin", "f_cos")) return(if (z == "f_sin") "sin(2πkt/T)" else "cos(2πkt/T)")
    m <- regmatches(z, regexec("^(DU|DT|DP)([0-9]{4})(_([0-9]{4}))?$", z))[[1]]
    if (length(m)) paste0(m[2], "_{", m[3], if (nzchar(m[5])) paste0(ENDASH, m[5]) else "", "}") else z
  }, character(1))
  paste(p, collapse = ", ")
}
yon_yaz <- function(y) {
  p <- strsplit(y, " → ")[[1]]
  sol <- paste(vapply(strsplit(p[1], ", ")[[1]], ks, ""), collapse = ", ")
  paste0(sol, " → ", ks(p[2]))
}

tablo1 <- function() {
  ik <- fread(file.path(GIRDI, "indirme_kaydi.csv"))
  surum_en <- function(s) { m <- regmatches(s, regexpr("[0-9]{4}-[0-9]{2}-[0-9]{2}", s)); if (length(m)) sub(paste0("DateUpdate ", m), paste0("updated ", tarih_en(m)), s, fixed = TRUE) else s }
  erisim <- function(k) { r <- ik[kod == k]; if (!nrow(r)) return(""); paste0(sub("^https?://([^/]+).*$", "\\1", r$url), " (accessed on ", tarih_en(r$erisim_tarihi), "; ", surum_en(r$surum), ")") }
  gbd_e <- "GBD Results Tool, vizhub.healthdata.org (GBD 2023, IHME 2024 release; files accessed on 12–29 July 2026; Türkiye; metric Number, all ages; female (HDP, MH), both sexes (NEO, PTB); query settings and md5 checksums in the code repository)"
  gbd_ek_e <- function(olcu) paste0("As HDP; ", olcu, "; file accessed on 6 December 2026")
  r <- function(kod, deg, kay, yil, eris, dog) data.table(Code = kod, Variable = deg, Source = kay, Years = yil, Access = eris, Nature = dog)
  yl <- function(v) { x <- S[!is.na(get(v)), yil]; yil_ar(min(x), max(x)) }
  parc <- list(
    list(baslik = etiketler$rol$exposure, veri = rbind(
      r("DES", etiketler$seri$DES, "FAOSTAT Food Balances (FBS; FBSH scaled before 2010)", yl("DES"), paste(erisim("FBS"), erisim("FBSH"), sep = "; "), etiketler$dogasi$muhasebe),
      r("SFE", etiketler$seri$SFE, "FAOSTAT Food Balances", yl("SFE"), "As DES", etiketler$dogasi$muhasebe),
      r("ASP", etiketler$seri$ASP, "FAOSTAT Food Balances", yl("ASP"), "As DES", etiketler$dogasi$muhasebe),
      r("FV", etiketler$seri$FV, "FAOSTAT Food Balances", yl("FV"), "As DES", etiketler$dogasi$muhasebe))),
    list(baslik = etiketler$rol$bridge, veri = rbind(
      r("OBF", etiketler$seri$OBF, "NCD Risk Factor Collaboration (NCD-RisC 2026)", yl("OBF"), erisim("NCDRISC_AS"), etiketler$dogasi$model),
      r("ANE", etiketler$seri$ANE, "WHO Global Health Observatory / World Bank WDI", yl("ANE"), erisim("WB_ANE"), etiketler$dogasi$model),
      r("THS", "Obesity in women aged 15–49 years, self-reported height and weight; calibrated to measured surveys", "TurkStat Türkiye Health Survey (THS; 8 waves) and TDHS 2013, 2018", "2008–2025", "TurkStat microdata (licensed); TDHS reports", etiketler$dogasi$anket))),
    list(baslik = etiketler$rol$outcome, veri = rbind(
      r("HDP", etiketler$seri$HDP, "GBD 2023; live births from UN WPP 2024", yl("HDP"), paste(gbd_e, erisim("WPP_DI"), sep = "; "), etiketler$dogasi$model),
      r("MH", etiketler$seri$MH, "GBD 2023; UN WPP 2024", yl("MH"), "As HDP", etiketler$dogasi$model),
      r("NEO", etiketler$seri$NEO, "GBD 2023; UN WPP 2024", yl("NEO"), "As HDP", etiketler$dogasi$model),
      r("PTB", etiketler$seri$PTB, "GBD 2023; UN WPP 2024", yl("PTB"), "As HDP", etiketler$dogasi$model),
      r("HDP by age", "Maternal hypertensive disorders, modeled incident events per 1000 live births by maternal age (seven five-year groups, 15–49 years; H6)", "GBD 2023 (age-specific); births by maternal age from UN WPP 2024", paste0(yil_ar(min(LBA$yil), max(LBA$yil)), " (H6: seven waves, 2008–2022)"), paste(gbd_ek_e("number by five-year age group, female"), erisim("WPP_FA5"), sep = "; "), etiketler$dogasi$model))),
    list(baslik = etiketler$rol$conditioning, veri = rbind(
      r("GDP", etiketler$seri$GDP, "World Bank WDI", yl("GDP"), erisim("WB_GDP"), etiketler$dogasi$muhasebe),
      r("TFR", etiketler$seri$TFR, "World Bank WDI", yl("TFR"), erisim("WB_TFR"), etiketler$dogasi$model))),
    list(baslik = etiketler$rol$`external outcome`, veri = rbind(
      r("NMR", etiketler$seri$NMR, "UN IGME via World Bank WDI", yl("NMR"), erisim("WB_NMR"), etiketler$dogasi$model),
      r("MMR", etiketler$seri$MMR, "MMEIG via World Bank WDI", paste0(yl("MMR"), " (A2: 2000–2023)"), erisim("WB_MMR"), etiketler$dogasi$model))),
    list(baslik = etiketler$rol$`negative control`, veri = rbind(
      r("PRO", etiketler$seri$PRO, "GBD 2023", yl("PRO"), "As HDP; age-standardized rate, female", etiketler$dogasi$model))),
    list(baslik = etiketler$rol$duyarlilik, veri = rbind(
      r("MDd", etiketler$seri$MDd, "GBD 2023; UN WPP 2024", paste0(yl("MDd"), " (A2: 2000–2023)"), gbd_ek_e("number, all ages, female"), etiketler$dogasi$model),
      r("NEO28, PTB28", "Deaths due to neonatal disorders and neonatal preterm birth at age <28 days per 1000 live births (K)", "GBD 2023; UN WPP 2024", yl("NEO28"), gbd_ek_e("number, age <28 days, both sexes"), etiketler$dogasi$model),
      r("HDPr, NEOr, PTBr", "Age-standardized GBD rates: maternal hypertensive disorders incidence per 100,000 women; deaths due to neonatal disorders and neonatal preterm birth per 100,000 (G1)", "GBD 2023", yl("HDPr"), "As HDP; age-standardized rate; female (HDPr), both sexes (NEOr, PTBr)", etiketler$dogasi$model),
      r("CHE", "Current health expenditure per capita, PPP (current international $; F2)", "World Bank WDI", yl("CHE"), erisim("WB_CHE"), etiketler$dogasi$muhasebe),
      r("SEV", "Summary exposure values for high body-mass index and iron deficiency, women 15–49 years (Figure S1)", "GBD 2023", yl("SEV_BMI"), gbd_ek_e("summary exposure value, women 15–49 years"), etiketler$dogasi$model),
      r("OBF2049", paste0(etiketler$seri$OBF2049, "; WHO standard population weights for 20–49 years (N)"), "NCD-RisC 2026, age-specific estimates for women", yl("OBF2049"), erisim("NCDRISC_FA"), etiketler$dogasi$model),
      r("HDPt, NEOt, PTBt", "HDP, NEO and PTB per 1000 TurkStat registered live births (L1)", "GBD 2023; TurkStat via Eurostat (demo_gind)", yl("HDPt"), "As HDP and LB (TurkStat)", etiketler$dogasi$model),
      r("TDHS 2008", "Measured obesity in mothers (additional calibration anchor, J5)", "Türkiye Demographic and Health Survey 2008 report", "2008", "Survey report", etiketler$dogasi$anket),
      r("TNHS", "Measured obesity by age band (audit of the calibration; Table S12)", "Türkiye Nutrition and Health Survey 2010 and 2017 reports", "2010, 2017", "Survey reports", etiketler$dogasi$anket),
      r("LB (TurkStat)", paste0("Registered live births (rounded to thousands before ", S[!is.na(LB_TUIK) & LB_TUIK %% 1000 != 0, min(yil)], "; denominator in L1; comparison with the UN WPP denominator in Table S15)"), "TurkStat via Eurostat (demo_gind)", yl("LB_TUIK"), erisim("EUROSTAT_LB"), etiketler$dogasi$kayit))))
  g <- gruplu(parc)
  tablo_cikar(g$disp, "Table1", "Table 1. Data sources and series.", grup = g$grup, yatay = TRUE, sol = 1:6,
              notlar = c("FBS, Food Balances (2010 methodology); FBSH, Food Balances historic (old methodology), scaled to FBS by the mean 2010–2013 ratio. GBD, Global Burden of Disease Study; UN WPP, United Nations World Population Prospects; UN IGME, UN Inter-agency Group for Child Mortality Estimation; MMEIG, Maternal Mortality Estimation Inter-Agency Group; TDHS, Türkiye Demographic and Health Survey; THS, Türkiye Health Survey; TNHS, Türkiye Nutrition and Health Survey; NCD-RisC, NCD Risk Factor Collaboration; WHO, World Health Organization; PPP, purchasing power parity; WDI, World Development Indicators; IHME, Institute for Health Metrics and Evaluation.",
                         "GBD outcome series per live birth are ratios of GBD-modeled incident events or deaths to UN WPP live births, not risks per pregnancy. HDP counts the modeled incident events of all maternal hypertensive disorders in a year (GBD case definition: hypertension first detected after 20 weeks of gestation, including pre-eclampsia and eclampsia, and excluding chronic hypertension unless complicated by superimposed pre-eclampsia); in GBD, incidence is modeled per live birth and scaled by age-specific fertility, with covariates that include high blood pressure and high body-mass index exposure (GBD 2023 methods appendix). NEO and PTB are deaths at all ages from these causes.",
                         {ot1 <- fread(file.path(DENETIM, "tsa_obf_tutarlilik.csv"))[!is.na(fark_kalibre2049_eksi_OBF2049)]; if (!nrow(ot1) || any(ot1$fark_kalibre2049_eksi_OBF2049 <= 0) || any(ot1$fark_kalibre_eksi_OBF >= 0)) stop("Table 1 notu: kalibre THS ile NCD-RisC karşılaştırmasının yönü değişti; notu yeniden yaz"); paste0("OBF refers to women aged 20 years or older, age-standardized (NCD-RisC 2026), a wider age range than the reproductive ages targeted by H2 and H6; OBF2049 restricts the same estimates to women aged 20–49 years. The calibrated THS series for women aged 15–49 years is lower than OBF; at matched ages (20–49 years) it is ", bicim_sayi(min(ot1$fark_kalibre2049_eksi_OBF2049), 1), ENDASH, bicim_sayi(max(ot1$fark_kalibre2049_eksi_OBF2049), 1), " percentage points higher than OBF2049 in the ", if (nrow(ot1) < 10) c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine")[nrow(ot1)] else nrow(ot1), " waves of ", min(ot1$yil), ENDASH, max(ot1$yil), " (Table S12).")},
                         "Sensitivity and audit series: analysis codes in parentheses (Table S9). Access, host of the download; full URLs, access dates, versions and md5 checksums are in the download log of the code repository, except for the GBD files, which were downloaded manually from the GBD Results Tool (main files accessed on 12–29 July 2026, additional files on 6 December 2026; query settings and md5 checksums in the repository)."),
              genislik = c(0.6, 2.2, 1.7, 0.75, 2.9, 1.05))
}

TABLO2_SERI <- c("lnDES", "SFE", "lnASP", "lnFV", "lgOBF", "lgANE", "lnHDP", "lnMH", "lnNEO", "lnPTB", "lnPRO", "lnGDP")

tablo2 <- function() {
  DZ_S <- fread(file.path(DENETIM, "duzlestirme_benzetimi.csv"))
  d <- rbindlist(lapply(TABLO2_SERI, function(a) {
    b0 <- BK[seri == a & fark == 0]; b1 <- BK[seri == a & fark == 1]
    if (!nrow(b0)) return(NULL)
    ls_k <- if (isTRUE(b0$ls2 < b0$ls1 - 1e-9) && b0$ls2_red) list(st = b0$ls2, y = b0$ls2_kirilma) else list(st = b0$ls1, y = b0$ls1_kirilma)
    karar <- b0$karar_I
    data.table(Series = kd(a), T = b0$T,
               `ADF L` = f2(b0$adf), `ADF Δ` = f2(b1$adf), `PP L` = f2(b0$pp), `PP Δ` = f2(b1$pp),
               `KPSS L` = f2(b0$kpss), `KPSS Δ` = f2(b1$kpss), `DF-GLS L` = f2(b0$dfgls), `DF-GLS Δ` = f2(b1$dfgls),
               `ZA stat` = f2(b0$za), `ZA year` = as.character(b0$za_kirilma),
               `LS stat` = f2(ls_k$st), `LS years` = gsub(";", ", ", ls_k$y),
               `Order` = if (karar > 2L) "I(>2)^{a}" else paste0("I(", karar, ")"))
  }))
  setnames(d, c("Series", "T", "Level", "Δ", "Level ", "Δ ", "Level  ", "Δ  ", "Level   ", "Δ   ", "Statistic", "Break", "Statistic ", "Breaks", "Order of integration"))
  ust <- list(degerler = c("", "", "ADF", "PP", "KPSS", "DF-GLS", "Zivot–Andrews (C)", "Lee–Strazicich", ""), genislik = c(1, 1, 2, 2, 2, 2, 2, 2, 1))
  cv <- BK[seri == "lnDES"]
  tablo_cikar(d, "Table2", "Table 2. Stationarity, unit root tests with structural breaks and order of integration.", ust = ust, yatay = TRUE,
              notlar = c(sprintf("ADF, augmented Dickey–Fuller; PP, Phillips–Perron; KPSS, Kwiatkowski–Phillips–Schmidt–Shin; DF-GLS, Dickey–Fuller with GLS detrending. ADF, PP and DF-GLS with constant and trend (ADF lag by AIC, 0 to 3); KPSS against trend stationarity. Level, log or logit level; Δ, first difference. 5%% critical values (T = 34): ADF %s (level) and %s (Δ); PP %s; KPSS %s; DF-GLS %s; Zivot–Andrews (break in intercept and trend) %s. Lee–Strazicich minimum LM statistic with one or two breaks (model C in levels); 5%% critical values simulated for the sample size (%s, one break; %s, two breaks). Breaks are the last year of the old regime.",
                                 f2(cv$adf_cv5[1]), f2(cv$adf_cv5[2]), f2(cv$pp_cv5[1]), f2(cv$kpss_cv5[1]), f2(cv$dfgls_cv5[1]), f2(cv$za_cv5[1]), f2(cv$ls1_cv5[1]), f2(cv$ls2_cv5[1])),
                         "Order of integration follows a rule fixed before the analysis: the ADF and KPSS verdict when they agree; otherwise stationarity requires at least three of ADF, KPSS, Zivot–Andrews and DF-GLS and rejection by both Zivot–Andrews and Lee–Strazicich, and the higher order is retained when this fails. Full output for levels, first and second differences and the remaining series in Table S2.",
                         sprintf("^{a} Above I(2) under the rule. These modeled series are smoothed in their source models; in simulation, the rule classified spline-smoothed I(1) random walks above I(2) in %s%% of replications (unsmoothed: %s%%; Table S11). They enter Toda–Yamamoto with d_{max} = 2 (specification S3) and are excluded from ARDL.", bicim_sayi(100 * DZ_S[surec == "I(1)" & duzlestirme == "spline", I2_ustu], 0), bicim_sayi(100 * DZ_S[surec == "I(1)" & duzlestirme == "yok", I2_ustu], 0))))
}

ty_satir <- function(r, ileri = TRUE) {
  data.table(Model = if (ileri) paste0(r$model, if (!is.na(r$d_max_kurali) && r$d_max_kurali != "talimat") " (S3)" else "") else "", Direction = if (ileri) paste0(yon_yaz(r$yon), kosul_yaz(r$model)) else paste0("Reverse: ", yon_yaz(r$yon), kosul_yaz(r$model)), T = as.character(r$T), p = as.character(r$p),
             d = paste0(r$d_max, if (!is.na(r$d_max_kurali) && r$d_max_kurali != "talimat") "^{a}" else ""),
             Det = belirleyici_yaz(r$belirleyici), MW = paste0(f2(r$MWALD), " (", r$sd, ")"),
             pa = fp(r$asimptotik_p), pb = paste0(fp(r$bootstrap_p), if (r$bootstrap_turu == "wild") "^{b}" else ""), ph = if (!ileri || is.na(r$holm_p)) "" else fp(r$holm_p))
}

tablo3 <- function() {
  ana <- TY[senaryo == "ana" & belirleme == "S1"]
  gruplar <- list(H1 = c("M1", "M2"), H2 = "M3", H3 = c("M4", "M5", "M6a", "M6b"), H4 = c("M7", "M8", "M9", "M10"), H5 = c("M15", "M16", "M17"), NK = c("M19", "M20", "NK3", "NK4", "NK5"))
  parc <- list()
  for (h in names(gruplar)) {
    sat <- list(); gir <- integer(0)
    for (mm in gruplar[[h]]) {
      f <- ana[model == mm & ters == FALSE]; t <- ana[model == mm & ters == TRUE]
      if (!nrow(f)) {
        b <- BEL[[mm]]
        sat[[length(sat) + 1L]] <- data.table(Model = mm, Direction = paste0(paste(vapply(MODELLER[[mm]]$X, ks, ""), collapse = ", "), " → ", ks(MODELLER[[mm]]$Y), kosul_yaz(mm)), T = as.character(b$T %||% ""), p = "", d = "", Det = "", MW = paste0("Not estimable (", neden_en(b$neden %||% ""), ")"), pa = "", pb = "", ph = "")
        next
      }
      sat[[length(sat) + 1L]] <- ty_satir(f, TRUE)
      if (nrow(t)) { sat[[length(sat) + 1L]] <- ty_satir(t, FALSE); gir <- c(gir, length(sat)) }
    }
    parc[[length(parc) + 1L]] <- list(baslik = etiketler$hipotez[[h]], veri = rbindlist(sat), girinti_sat = gir)
  }
  g <- gruplu(parc)
  setnames(g$disp, c("Model", "Direction", "~{T}", "Lags (~{p})", "~{d}_{max}", "Deterministic terms", "MWALD (df)", "Asymptotic ~{p}", "Bootstrap ~{p}", "Holm-adjusted ~{p}"))
  fk <- character(0); s2y <- character(0)
  for (mm in BIRINCIL) {
    x <- TY[senaryo == "ana" & ters == FALSE & model == mm]
    s1 <- x[belirleme == "S1", bootstrap_p]
    d <- x[belirleme %in% c("S0", "S2") & bootstrap_p < 0.05]
    if (length(s1) == 1L && isTRUE(s1 >= 0.05) && nrow(d)) fk <- c(fk, paste0(mm, " (", paste(paste(d$belirleme, "~{p} =", fp(d$bootstrap_p)), collapse = "; "), ")"))
    if (nrow(x) && !nrow(x[belirleme == "S2"])) s2y <- c(s2y, mm)
  }
  t3_ek <- paste0(if (length(fk)) paste0("S0 or S2 gives a bootstrap ~{p} < 0.05 where S1 does not for ", ve_bag(fk), ". ") else "",
                  if (length(s2y)) paste0("S2 is not estimable for ", ve_bag(s2y), " (parameters per equation above 0.45 ~{T}). ") else "")
  t3_dt <- if (any(grepl("DT[0-9]", ana$belirleyici))) "DT, trend shift; " else ""
  tablo_cikar(g$disp, "Table3", "Table 3. Toda–Yamamoto temporal precedence tests (locked specification S1).", grup = g$grup, girinti = g$girinti, yatay = TRUE, sol = 1:2,
              genislik = c(0.55, 1.75, 0.35, 0.3, 0.45, 1.6, 0.95, 0.85, 0.8, 0.95), birlestir = which(grepl("^Not estimable", g$disp[[7]])), birlestir_j = 7:10,
              notlar = c(trimws(sprintf("Bivariate (trivariate for M6a, M6b) vector autoregressions in levels with ~{p} lags chosen by the Schwarz criterion (maximum 3) and ~{d}_{max} extra lags that are not tested; ~{T}, number of years. X → Y | Z, precedence of X for Y with Z in the VAR as a conditioning variable; in M6b the two exposures are tested jointly. MWALD, modified Wald statistic for the first ~{p} lags of the exposure variable(s). Bootstrap ~{p}, leveraged residual bootstrap under the null (%s replications; Monte Carlo standard error ≤ %s). Holm adjustment over the primary family (M1–M5, M7–M10, hypothesized direction). Secondary (M6, M11–M14), exploratory (H5), reverse-direction and negative control tests are unadjusted. Deterministic terms: c, constant; t, trend; DU, step dummy (in a levels VAR it shifts the drift of an integrated series and the level of a stationary one); %sDP, pulse (year of change in subscript), entered by the break-term rule (Table S4; locking history in its note). S0 and Fourier (S2) specifications in Table S6. %s",
                                 bicim_sayi(max(ana$B, na.rm = TRUE), 0), tavan3(max(ana$mc_se, na.rm = TRUE)), t3_dt, t3_ek)),
                         "^{a} ~{d}_{max} capped at 2 (specification S3): at least one series was classified above I(2) under the prespecified rule, which simulation shows for smoothed modeled series (Table S11). With the uncapped d_{max} of S1 these models are not estimable, so the result shown is S3.",
                         "^{b} Wild bootstrap with Rademacher weights (conditional heteroskedasticity in the VAR residuals).",
                         paste0("Negative controls: genital prolapse prevalence (PRO), chosen because it shares the secular decline and the GBD modeling structure of the outcomes while no direct link with food supply is expected. Obesity and parity are known risk factors for genital prolapse, so NK5 (OBF → PRO) is a weak control. M19 and M20 were prespecified; NK3–NK5 complete the exposure set.", {nkx <- ana[model %in% unique(unname(NK_ESLEME)) & ters == FALSE]; nka <- nkx[asimptotik_p < 0.05, model]; nka <- nka[order(model_sira(nka), nka)]; sayi_en <- c("One", "Two", "Three", "Four", "Five"); if (nrow(nkx) && !any(nkx$tani_ok %in% TRUE)) paste0(" Negative controls did not meet the required diagnostics (Table S5), so specificity could not be assessed", if (length(nka)) paste0("; ", tolower(sayi_en[length(nka)]), " control", if (length(nka) > 1L) "s" else "", " (", ve_bag(nka), ") ha", if (length(nka) > 1L) "ve" else "s", " an asymptotic ~{p} below 0.05 in the exposure-to-prolapse direction, so the asymptotic signal cannot be interpreted on its own") else "", ".") else ""})))
}

tablo4 <- function() {
  a <- ARDL_OZ[senaryo == "ana"]
  sat <- rbindlist(lapply(c("M1", "M2", "M3", "M4", "M5", "M7", "M8", "M9", "M10", "M11", "M12", "M13", "M14"), function(mm) {
    r <- a[model == mm]
    yon <- paste0(paste(vapply(MODELLER[[mm]]$X, ks, ""), collapse = ", "), " → ", ks(MODELLER[[mm]]$Y), kosul_yaz(mm))
    if (!nrow(r) || r$durum != "kestirildi") {
      ac <- c("uygulanamaz (I(2))" = "Not applicable (I(2) series)", "uygulanamaz (I(2) üstü)" = "Not applicable (series above I(2))", "uygulanamaz (bağımlı I(0))" = "Not applicable (dependent series I(0))",
              "kestirilemedi (auto_ardl)" = "Not estimable (lag selection failed)")
      return(data.table(Model = mm, Direction = yon, kuk = if (nrow(r)) unname(ac[r$durum]) else "Not estimated", pq = "", F = "", I0 = "", I1 = "", Fb = "", t = "", tb = "", b = "", rho = "", tani = ""))
    }
    esik <- !nzchar(r$kuklalar) || is.na(r$F_boot_p_mcse) || abs(r$F_boot_p - 0.05) >= 2 * r$F_boot_p_mcse
    data.table(Model = mm, Direction = yon, kuk = if (nzchar(r$kuklalar)) belirleyici_yaz(r$kuklalar) else "None", pq = r$duzen, F = f2(r$F), I0 = f2(r$F_I0_5), I1 = f2(r$F_I1_5),
               Fb = paste0(fp(r$F_boot_p), if (nzchar(r$kuklalar)) "^{b}" else "", if (!esik) "^{c}" else "", if (!is.na(r$F_boot_kritik95)) paste0(" (", f2(r$F_boot_kritik95), ")") else ""), t = f2(r$t), tb = fp(r$t_boot_p),
               b = if (is.na(r$beta_LR)) "" else if (!isTRUE(r$esbutunlesme)) "Not reported^{a}" else paste0(f3(r$beta_LR), " (", fga(r$beta_LR_alt, r$beta_LR_ust, 3), ")"), rho = paste0(f3(r$rho), " (", f3(r$rho_se), ")"),
               tani = if (isTRUE(r$tanilar_gecti)) "Met" else "Not met")
  }))
  setnames(sat, c("Model", "Direction", "Break terms", "(~{p}, ~{q})", "~{F}", "I(0)", "I(1)", "Bootstrap ~{p} (~{F})", "~{t}", "Bootstrap ~{p} (~{t})", "β_{LR} (95% CI)", "ρ (SE)", "Diagnostics"))
  ust <- list(degerler = c("", "", "", "", "Bounds F test (5% critical bounds)", "Bounds t test", "Long-run", "Adjustment", ""), genislik = c(1, 1, 1, 1, 4, 2, 1, 1, 1))
  esik_m <- a[grepl("^kestirildi", durum) & nzchar(kuklalar) & !is.na(F_boot_p_mcse) & abs(F_boot_p - 0.05) < 2 * F_boot_p_mcse]
  tablo_cikar(sat, "Table4", "Table 4. ARDL bounds tests and long-run coefficients.", ust = ust, yatay = TRUE, sol = 1:3,
              birlestir = which(sat[["~{F}"]] == "" & grepl("^Not", sat[["Break terms"]])), birlestir_j = 3:13,
              notlar = c(sprintf("ARDL, autoregressive distributed lag model, in error-correction form with unrestricted constant and no trend (case III); lags chosen by the Schwarz criterion over the full grid of orders (maximum 2). Break terms, the S1 level shifts of the Toda–Yamamoto model (Table 3), entered as fixed regressors. Critical bounds are exact small-sample values simulated for the sample size and number of regressors, separately for each model (%s replications; Monte Carlo error of the bounds about ±0.05); the bootstrap ~{p} value comes from a bootstrap bounds test under the null of no level relationship (McNown, Sam and Goh), used for models with break dummies; bootstrap 95th percentile of ~{F} in parentheses (B = %s; Monte Carlo standard error of the bootstrap ~{p} values ≤ %s). Bootstrap ~{p} (~{t}), the same bootstrap for the ~{t} statistic of ρ; the level relationship is judged on the bootstrap ~{F} test and the ~{t} test is reported. β_{LR}, long-run coefficient −θ/ρ with delta-method 95%% confidence interval; in log–log models an elasticity. ρ, speed of adjustment. Diagnostics, residual tests of Table S7 (all ~{p} > 0.05: met).%s The third test of McNown, Sam and Goh (~{F} test on the lagged level of X) is not applied.", bicim_sayi(ARDL_R, 0), bicim_sayi(max(a$B_boot, na.rm = TRUE), 0), tavan3(max(c(a$F_boot_p_mcse, a$t_boot_p_mcse), na.rm = TRUE)), {tg4 <- a[senaryo == "ana" & grepl("^kestirildi", durum) & tanilar_gecti %in% FALSE, model]; if (length(tg4)) paste0(" Inference for ", ve_bag(tg4), " may be optimistic.") else ""}),
                         "ARDL is applied only when the dependent series is I(1) and regressors are I(0) or I(1) (Table 2). Diagnostics, case IV, maximum lag 3 and Gregory–Hansen tests in Table S7.",
                         paste0("^{a} The bounds test does not support a level relationship; the long-run coefficient is not reported (short-run model in differences in Table S8). ^{b} Model with break dummies: the level relationship is judged by the bootstrap bounds test, because tabulated and simulated critical bounds do not allow for the dummies.",
                                if (nrow(esik_m)) paste0(" ^{c} Within two Monte Carlo standard errors of 0.05 (", paste(esik_m[, sprintf("%s: Monte Carlo standard error %s", model, f3(F_boot_p_mcse))], collapse = "; "), ").") else "")))
}

kilit_notu <- function(mb, kilit) {
  ik_d <- file.path("docs", "ilk_kilit")
  if (!file.exists(file.path(ik_d, "belirleme_kilidi.csv"))) return(sprintf("Specifications were written to model_belirlemeleri.csv and locked (md5 %s, %s) before any MWALD statistic was computed.", kilit$md5[1], kilit$kilit_zamani[1]))
  ik <- fread(file.path(ik_d, "belirleme_kilidi.csv"), encoding = "UTF-8")
  if (identical(ik[etiket == "ana"]$md5[1], kilit$md5[1])) return(sprintf("Specifications were written to model_belirlemeleri.csv and locked (md5 %s, %s) before any MWALD statistic was computed.", kilit$md5[1], kilit$kilit_zamani[1]))
  eski <- fread(file.path(ik_d, "model_belirlemeleri.csv"), encoding = "UTF-8")
  kume <- function(x) vapply(strsplit(as.character(x), ", ", fixed = TRUE), function(v) paste(sort(v), collapse = ","), "")
  k <- merge(mb[, .(model, yeni = kume(belirleyici_S1))], eski[, .(model, eski = kume(belirleyici_S1))], by = "model", all = TRUE)
  fark <- k[is.na(yeni) | is.na(eski) | yeni != eski, model]
  sprintf("Specifications were first written to model_belirlemeleri.csv and locked (md5 %s, %s) before any MWALD statistic was computed (first MWALD run %s). After an internal audit, code corrections were made and the 2010 FAO merge test was added after the first results; after the review of the analysis, the denominator of the parameter ratio was corrected to the number of years T, as specified in the protocol. The file was regenerated and re-locked (md5 %s, %s). %s",
          ik[etiket == "ana"]$md5[1], ik[etiket == "ana"]$kilit_zamani[1], ik[etiket == "MWALD başladı"]$kilit_zamani[1], kilit$md5[1], kilit$kilit_zamani[1],
          if (length(fark)) paste0("S1 deterministic terms differ from the first lock in ", paste(fark, collapse = ", "), ".") else "The S1 deterministic terms of every model are identical to the first lock.")
}

ek_tablolar <- function() {
  o <- copy(FAO$oranlar)
  o[, r2010 := FAO$cakisma[yil == 2010L][match(o$seri, seri), oran]]
  fbd <- file.path(EKSONUC, "fbs2010_sinamasi.csv")
  fbt <- if (file.exists(fbd)) fread(fbd, encoding = "UTF-8")[seriler == "ana" & bicim == "karar"] else data.table(seri = character(), p = numeric())
  esl <- c(DES = "lnDES", SFE = "SFE", ASP = "lnASP", FV = "lnFV")
  o[, fbp := fbt$p[match(unname(esl[seri]), fbt$seri)]]
  d <- o[, .(Series = seri, `Mean ratio r (2010–2013)` = bicim_sayi(r, 4), Minimum = bicim_sayi(r_min, 4), Maximum = bicim_sayi(r_max, 4), `Mean difference (new − old)` = f2(ort_fark),
             `Step at 2010 (%)` = f2(100 * (r2010 / r - 1)), `2010 level-shift test p` = fifelse(is.na(fbp), "", fp(fbp)))]
  tablo_cikar(d, ek_ad("fao"), paste0(ek("fao"), ". FAO food balance merge ratios (new/old methodology) in the overlap years."),
              notlar = c("FAO items: grand total (2901), animal products protein (2941), fruits (2919), vegetables (2918), sugar and sweeteners (2909), vegetable oils (2914), animal fats (2946); PUL, pulses (2911), and CER, cereals excluding beer (2905), are descriptive only. Full item mapping in fao_kalem_eslemesi.csv.",
                         "Step at 2010, 100 × (r_{2010}/r − 1), the jump at 2010 left by scaling the old series with the mean ratio. Level-shift test, first difference of the merged series (log for DES, ASP and FV; SFE in percentage points) regressed on a constant and a 2010 pulse; a significant result would add a 2010 level shift to S1 (Table S4). This form was chosen after the first results among three candidate forms because it alone keeps the nominal 5% size in simulation (Table S11)."))
  b <- BK[, .(Series = vapply(seri, kd, ""), Difference = c("Level", "Δ", "Δ²")[fark + 1L], T, ADF = f2(adf), `ADF (c)` = f2(adf_sabit), PP = f2(pp), KPSS = f2(kpss), `KPSS (μ)` = f2(kpss_mu), `DF-GLS` = f2(dfgls),
              ZA = paste0(f2(za), " (", za_kirilma, ")"), `LS 1` = paste0(f2(ls1), " (", ls1_kirilma, ")"), `LS 2` = paste0(f2(ls2), " (", gsub(";", ", ", ls2_kirilma), ")"), `I(d)` = ifelse(karar_I > 2L, "I(>2)", paste0("I(", karar_I, ")")))]
  b[Difference != "Level", `I(d)` := ""]
  tablo_cikar(b, ek_ad("birimkok"), paste0(ek("birimkok"), ". Unit root and stationarity tests for all series (levels, first and second differences)."), yatay = TRUE, sol = 1:2,
              notlar = "ADF, PP, DF-GLS with constant and trend at each difference level; ADF (c), constant only; KPSS against trend stationarity, KPSS (μ) against level stationarity. ZA, Zivot–Andrews with break in intercept and trend; LS, Lee–Strazicich minimum LM (model C in levels, model A in differences), break years in parentheses.")
  kr0 <- fread(file.path(EKSONUC, "kirilma_testleri_seri.csv"), encoding = "UTF-8")[fark == 0]
  kr_h <- function(st, cv, yil) fifelse(is.na(st), "", paste0(f2(st), " (", gsub(";", ", ", yil), ")", fifelse(!is.na(cv) & st < cv, "^{*}", "")))
  kr_s <- function(test) { r <- kr0[sinama == test]; setNames(r[, kr_h(istatistik, kritik5, kirilma)], r$seri) }
  sirasi <- unique(kr0$seri)
  bpk <- unique(BK[fark == 0, .(seri, bp_m, bp_kirilmalar, bp_supF, bp_supF_p)])[match(sirasi, seri)]
  za_cv <- kr0[startsWith(sinama, "Zivot"), .(cv = unique(na.omit(kritik5))[1]), by = sinama]
  ls_cv <- unique(kr0[startsWith(sinama, "Lee"), .(sinama, kritik5)])
  kr <- data.table(Series = vapply(sirasi, kd, ""), A = kr_s("Zivot–Andrews (A)")[sirasi], B = kr_s("Zivot–Andrews (B)")[sirasi], C = kr_s("Zivot–Andrews (C)")[sirasi],
                   `One break` = kr_s("Lee–Strazicich (C, 1 kırılma)")[sirasi], `Two breaks` = kr_s("Lee–Strazicich (C, 2 kırılma)")[sirasi],
                   `sup-F (p)` = paste0(f2(bpk$bp_supF), " (", fp(bpk$bp_supF_p), ")"), Breaks = fifelse(is.na(bpk$bp_m), "", fifelse(bpk$bp_m == 0L, "0", paste0(bpk$bp_m, " (", gsub(";", ", ", bpk$bp_kirilmalar), ")"))))
  kr[is.na(kr)] <- ""
  zcv <- function(m) { v <- za_cv[sinama == paste0("Zivot–Andrews (", m, ")"), cv]; if (length(v) && !is.na(v)) f2(v) else "not stored" }
  lcv <- function(k) { v <- sort(unique(ls_cv[sinama == k, kritik5])); paste(f2(v), collapse = " to ") }
  tablo_cikar(kr, ek_ad("kirilma"), paste0(ek("kirilma"), ". Structural break tests for the series (levels)."), yatay = TRUE, sol = 1,
              ust = list(degerler = c("", "Zivot–Andrews", "Lee–Strazicich (model C)", "Bai–Perron"), genislik = c(1, 3, 2, 2)),
              genislik = c(0.95, 1.05, 1.05, 1.05, 1.1, 1.55, 1.0, 1.25),
              notlar = c("Statistic (break year); break years are the last year of the old regime. ^{*} Unit root null rejected at the 5% level.",
                         sprintf("Zivot–Andrews: A, break in intercept; B, break in trend; C, break in both; asymptotic 5%% critical values %s, %s and %s. Lee–Strazicich minimum LM test with one or two breaks; 5%% critical values simulated for each sample size (one break %s; two breaks %s).",
                                 zcv("A"), zcv("B"), zcv("C"), lcv("Lee–Strazicich (C, 1 kırılma)"), lcv("Lee–Strazicich (C, 2 kırılma)")),
                         "Bai–Perron: linear trend regression with a minimum segment of six years; sup-F test of no break against one break (asymptotic ~{p} value); number of breaks (at most two) chosen by BIC, with break years in parentheses.",
                         "Model-level break candidates (sup-F, Chow tests at the prespecified event years, Lee–Strazicich dates supported by Bai–Perron) and the terms that entered S1 are listed in Table S4."))
  mb_tum <- fread(file.path(SONUC, "model_belirlemeleri.csv"), encoding = "UTF-8")
  mb <- mb_tum[senaryo == "ana"]
  mb <- mb[order(model_sira(model), model)]
  degisken_yaz <- function(mm, yedek) { m <- MODELLER[[mm]]; v <- if (is.null(m)) strsplit(yedek, ", ")[[1]] else c(m$X, m$kosul, m$Y); paste(vapply(v[!is.na(v) & nzchar(v)], ks, ""), collapse = ", ") }
  kilit <- fread(file.path(DENETIM, "belirleme_kilidi.csv"), fill = TRUE)[etiket == "ana"][.N]
  mb2 <- mb[, .(Model = model, Variables = mapply(degisken_yaz, model, fifelse(is.na(degiskenler), "", degiskenler)), T, `p (SC)` = p_sc, `p (AIC)` = p_aic, `p S0` = p_S0, `p S1` = p_S1, `d_{max}` = d_max,
                `S1 deterministic terms` = vapply(belirleyici_S1, belirleyici_yaz, ""), `Triggering tests` = tetik_en(tetikleyen), `Fourier k (S2)` = fourier_k_S2,
                Bootstrap = fifelse(bootstrap_turu == "kalinti", "Residual", fifelse(bootstrap_turu == "wild", "Wild", "")), Diagnostics = fifelse(is.na(tani_durumu) | durum != "kestirildi", "", fifelse(tani_durumu == "sağlıyor", "met", "not met")))]
  ke <- which(mb$durum != "kestirildi")
  mb2[ke, `S1 deterministic terms` := paste0("Not estimable (", neden_en(mb$neden[ke]), ")")]
  tablo_cikar(mb2, ek_ad("belirleme"), paste0(ek("belirleme"), ". Locked model specifications (S0, S1, S2)."), yatay = TRUE, sol = c(1, 2, 9, 10, 12), yazi = 8, maks = 10,
              birlestir = ke, birlestir_j = 9:13, genislik = c(0.45, 0.95, 0.3, 0.45, 0.5, 0.4, 0.4, 0.42, 1.2, 2.65, 0.6, 0.7, 0.75),
              notlar = c(paste0("~{p} (SC), ~{p} (AIC), lag order by the Schwarz and Akaike criteria (maximum 3); ~{p} S0 and ~{p} S1, lag order after the diagnostic step (~{p} is not re-selected after break terms enter S1). S1 deterministic terms: c, constant; t, trend; DU, step dummy (shifts the drift of an integrated series and the level of a stationary one); ",
                                if (any(grepl("DT[0-9]", mb$belirleyici_S1))) "DT, trend shift; " else "", "DP, pulse (year in subscript). ",
                                "Triggering tests, the tests that admitted the break terms of S1 (sup-F of the S0 outcome equation, Chow tests at prespecified event years, the merged-series test for the 2010 FAO method change, Lee–Strazicich breaks with Bai–Perron support within one year, or outlying residuals; statistic and ~{p} value; sup-F in the Wald scale, Chow tests as F statistics); when more than two level or trend shifts are triggered, candidates are ranked by these statistics and outlying-residual pulses rank last; candidates that were tested but did not enter S1 are listed in model_belirlemeleri.csv. ",
                                if (any(grepl("HTP", mb2$`Triggering tests`))) "HTP, Health Transformation Program; " else "", "FBS method, change in the FAO food balance methodology. ",
                                "A Chow test at an event year is not computable when a segment has fewer than ~{k} + 1 observations, ~{k} being the number of regressors (status per model in kirilma_testleri_model.csv). ",
                                "Fourier ~{k} (S2) is blank where S2 is not estimable (parameters per equation above 0.45 ~{T}). Bootstrap: residual (leveraged) or wild (Rademacher) bootstrap."),
                         paste0(kilit_notu(mb, kilit), if (any(mb_tum$senaryo != "ana")) " The end-year scan specifications of M3 and NK5 (Figure S3), added in a later correction round, are locked in the same file before their tests; the rows of the main models are unchanged." else "")))
  tn <- fread(file.path(EKSONUC, "varsayim_sinamalari.csv"), encoding = "UTF-8")
  tn <- tn[senaryo == "ana"]
  TS <- c(BG1 = "sıra 1$", BG2 = "sıra 2$", PM = "^Portmanteau", ARCH = "^ARCH", JB = "^Jarque", SK = "^Çarpıklık", KU = "^Basıklık", OC = "^OLS-CUSUM", CSQ = "^CUSUMSQ", AND = "^Andrews", Z = "^Standartlaştırılmış", ROOT = "kök modülü", PT = "^Parametre", LAG = "^Gecikme yeterliliği")
  tn[, sut := NA_character_]
  for (k in names(TS)) tn[is.na(sut) & grepl(TS[[k]], sinama, perl = TRUE), sut := k]
  if (anyNA(tn$sut)) stop("varsayim_sinamalari.csv: sınıflanmayan tanı: ", paste(unique(tn[is.na(sut), sinama]), collapse = " | "))
  tn[, deger := fifelse(sut == "ROOT", f3(istatistik), fifelse(sut %in% c("Z", "PT"), f2(istatistik), fp_esik(p)))]
  tn[sut == "AND" & is.na(p), deger := "n.c."]
  tn[gecti %in% FALSE & olcut != "raporlanır", deger := paste0(deger, "^{a}")]
  tw <- dcast(tn, model + belirleme ~ sut, value.var = "deger", fun.aggregate = function(x) x[1], fill = "")
  for (k in setdiff(names(TS), names(tw))) tw[, (k) := ""]
  tw <- tw[order(model_sira(model), model, belirleme)]
  tn3 <- tw[, .(Model = model, Spec = belirleme, `BG (1)` = BG1, `BG (2)` = BG2, Portmanteau = PM, `ARCH-LM` = ARCH, `Jarque–Bera` = JB, Skewness = SK, Kurtosis = KU,
                `OLS-CUSUM` = OC, CUSUMSQ = CSQ, `Andrews sup-F` = AND, `Max |z|` = Z, `Root modulus` = ROOT, `Parameters / T` = PT, `Lag p + 1` = LAG)]
  ph <- paste(sort(unique(as.integer(sub("^.*h = ([0-9]+).*$", "\\1", tn[sut == "PM", sinama])))), collapse = " or ")
  tablo_cikar(tn3, ek_ad("tanilar"), paste0(ek("tanilar"), ". VAR diagnostics by model and specification."), yatay = TRUE, sol = 1:2, yazi = 8,
              ust = list(degerler = c("", "", "Serial correlation, p", "ARCH, p", "Normality, p", "Stability, p", "Other"), genislik = c(1, 1, 3, 1, 3, 3, 4)),
              genislik = c(0.45, 0.35, 0.5, 0.5, 0.75, 0.6, 0.65, 0.65, 0.6, 0.7, 0.7, 0.65, 0.55, 0.6, 0.7, 0.55),
              notlar = c(sprintf("BG (1) and BG (2), Breusch–Godfrey LM tests with the Edgerton–Shukur F correction, order 1 and 2; Portmanteau, adjusted test with ~{h} = %s; ARCH-LM, multivariate, order 1; Jarque–Bera, skewness and kurtosis, multivariate normality tests (reported, not used as criteria); OLS-CUSUM, smallest p across equations; CUSUMSQ and Andrews sup-F for the Y equation (candidate break dates trimmed by 15%% at each end and, where the equation has more parameters, so that each regime has at least ~{k} + 1 observations, ~{k} being the number of parameters; window per model in model_belirlemeleri.csv); Max |~{z}|, largest absolute standardized residual of the Y equation; Root modulus, largest modulus of the VAR(~{p}) roots; Parameters / ~{T}, parameters per equation over the number of years ~{T}; Lag ~{p} + 1, likelihood ratio test (Sims small-sample correction) of VAR(~{p} + 1) against VAR(~{p}), reported.", ph),
                         paste0(if (any(tn$sut == "AND" & is.na(tn$p))) "n.c., not computable: no candidate break date leaves at least ~{k} + 1 observations in each regime; counted as a diagnostic not met. " else "",
                                {nc5 <- unique(tn[sut == "AND" & is.na(p), paste(model, belirleme)]); ba5 <- unique(tn[gecti %in% FALSE & olcut != "raporlanır" & !(sut == "AND" & is.na(p)), paste(model, belirleme)]); if (length(nc5) && all(nc5 %in% ba5)) "In every row with n.c., at least one other required diagnostic is also not met. " else ""},
                                if (any(!is.na(tn$p) & abs(tn$p - 0.05) < 0.0005 & !tn$sut %in% c("ROOT", "Z", "PT"))) "~{p} values within 0.0005 of 0.05 are shown with four decimals. " else "",
                                "Criteria: ~{p} > 0.05 for tests; Max |~{z}| ≤ 3; Root modulus ≤ 1.02; Parameters / ~{T} ≤ 0.45. ^{a} Criterion not met.")))
  ek_ty <- TY[order(model_sira(model), model, belirleme, ters)]
  ek_ty <- ek_ty[, .(Model = model, Spec = belirleme, Direction = paste0(fifelse(ters, paste0("Reverse: ", vapply(yon, yon_yaz, "")), vapply(yon, yon_yaz, "")), vapply(model, kosul_yaz, "")), T, p,
                     `d_{max}` = paste0(d_max, fifelse(!is.na(d_max_kurali) & d_max_kurali != "talimat", "^{a}", "")), `Deterministic terms` = vapply(belirleyici, belirleyici_yaz, ""), `MWALD (df)` = paste0(f2(MWALD), " (", sd, ")"),
                     `Asymptotic p` = fp(asimptotik_p), `Bootstrap p` = paste0(fp(bootstrap_p), fifelse(bootstrap_turu == "wild", "^{b}", "")), `BH q` = fifelse(is.na(bh_q), "", fp(bh_q)), `Critical / χ²` = f2(kritik_95 / qchisq(0.95, sd)),
                     `Bootstrap DGP root` = paste0(f3(dgp_kok), fifelse(!is.na(dgp_kok) & dgp_kok > 1.02, "^{c}", "")), `Range ratio` = fifelse(!is.na(aralik_orani_medyan) & aralik_orani_medyan >= 100, bicim_sayi(aralik_orani_medyan, 0), f2(aralik_orani_medyan)))]
  s3_m <- mb[grepl("^S3", karar_belirlemesi), model]
  ek_ty[Spec == "S1" & Model %in% s3_m, Spec := "S3"]
  urb_d <- file.path(EKSONUC, "urb_bootstrap.csv")
  urb_v <- file.exists(urb_d)
  if (urb_v) {
    ub <- fread(urb_d, encoding = "UTF-8")
    ub <- ub[order(model_sira(model), model, ters)]
    if (!"bootstrap_p" %in% names(ub)) ub[, `:=`(bootstrap_p = NA_real_, kritik_chi2_orani = NA_real_, aralik_orani_medyan = NA_real_, mc_se = NA_real_)]
    dterim <- function(x) { x <- gsub("Δ²", "Δ^{2}", x, fixed = TRUE); for (v in c("lgOBF", "lnHDP", "lnPRO", "lnFV", "lnPTB")) x <- gsub(paste0("\\b", v, "\\b"), ks(v), x, perl = TRUE); x <- gsub("sabit", "c", x, fixed = TRUE); x <- gsub("trend", "t", x, fixed = TRUE); x <- gsub("\\b(DU|DP|DT)([0-9]{4})\\b", "\\1_{\\2}", x, perl = TRUE); gsub("none", "none", x, fixed = TRUE) }
    urb_sat <- ub[, .(Model = model, Spec = paste0("URB^{d}"), Direction = fifelse(ters, paste0("Reverse: ", vapply(yon, yon_yaz, "")), vapply(yon, yon_yaz, "")), T, p,
                      `d_{max}` = paste0(d_max, fifelse(model %in% s3_m, "^{a}", "")), `Deterministic terms` = paste0("~{q} = ", q, "; ", dterim(terimler)), `MWALD (df)` = paste0(f2(MWALD), " (", sd, ")"),
                      `Asymptotic p` = fp(asimptotik_p), `Bootstrap p` = fifelse(is.na(bootstrap_p), "Not applicable (unstable)", fp(bootstrap_p)), `BH q` = "", `Critical / χ²` = fifelse(is.na(kritik_chi2_orani), "", f2(kritik_chi2_orani)),
                      `Bootstrap DGP root` = f3(dgp_kok), `Range ratio` = fifelse(is.na(aralik_orani_medyan), "", f2(aralik_orani_medyan)))]
    ek_ty <- rbind(ek_ty, urb_sat)
    ubt <- fread(file.path(DENETIM, "urb_boyut_testi.csv"), encoding = "UTF-8")
  }
  s2_yok <- mb[durum == "kestirildi" & (is.na(fourier_k_S2) | as.character(fourier_k_S2) == ""), model]
  s2_yok <- s2_yok[order(model_sira(s2_yok), s2_yok)]
  tablo_cikar(ek_ty, ek_ad("ty_ek"), paste0(ek("ty_ek"), ". Toda–Yamamoto tests under all specifications (S0, S1 or S3, and Fourier S2 where estimable), all models and both directions."), yatay = TRUE, sol = c(1, 2, 3, 7), maks = 10,
              genislik = c(0.45, 0.35, 1.4, 0.3, 0.28, 0.4, 1.6, 0.85, 0.7, 0.75, 0.5, 0.55, 0.6, 0.5),
              notlar = c(paste0("S1 (or S3) rows for the primary family in the hypothesized direction repeat Table 3. S3, the S1 deterministic terms with ~{d}_{max} capped at 2, used where a series was classified above I(2). ",
                                if (length(s2_yok)) paste0("S2 is not estimable for ", ve_bag(s2_yok), ": with the Fourier terms the parameters per equation exceed 0.45 ~{T}. ") else "",
                                "Reverse-direction tests use the deterministic terms, lag order and bootstrap type of the forward specification. BH ~{q}, Benjamini–Hochberg ~{q} value over the primary family (M1–M5, M7–M10, hypothesized direction, S1). Critical / χ², bootstrap 95th percentile of MWALD over the 95th percentile of the χ² distribution with the same degrees of freedom. Bootstrap DGP root, largest root modulus of the restricted VAR(~{p} + ~{d}_{max}) that generates the bootstrap samples; values above 1 indicate an explosive generating process. Range ratio, median over bootstrap samples of the largest ratio, across the series of the model, of the range of a generated series to its observed range."),
                         "^{a} ~{d}_{max} capped at 2 (specification S3; Table 2). ^{b} Wild bootstrap with Rademacher weights. ^{c} Root above 1.02, the VAR root criterion of Table S5: the generating process is explosive and the validity of the bootstrap ~{p} value is not established.",
                         if (urb_v) sprintf("^{d} Unit-root-imposed bootstrap (URB), added after the results were seen (correction round): bootstrap samples are generated from a VAR(~{q}) in differences, each series differenced by its order of integration (second differences for series classified above I(2), as in S3), with the deterministic terms of the S1 equation differenced in the same way (in first differences the constant drops out, the trend becomes a constant, a step dummy becomes a pulse and a pulse a pair of pulses; second differences apply the same operator twice), ~{q} by the Schwarz criterion (maximum 3) and the tested lags excluded from the outcome equation; joint resampling of leverage-adjusted residuals, recursive generation and integration from the observed initial values; MWALD is then computed with the locked S1 specification in levels (B = %s; Monte Carlo SE of the URB ~{p}: %s). In M3, the differenced DU_{2011} terms (a pulse in the %s equation, a pair of pulses in the %s equation) both describe one permanent jump in level from 2011. The test is applied only when the largest root of the generating VAR is below 1. In simulation under the M3 structure (spline-smoothed independent walks, ~{T} = 34) it rejected at %s at the 5%% level in the %s of %s replications in which it was applicable (Monte Carlo 95%% interval %s; in all %s replications, asymptotic %s and main residual bootstrap %s)%s. The validity of bootstrap samples that impose unit roots has been shown for unit root tests, not for MWALD with mixed orders of integration; these rows carry limited inferential weight. M10 is shown as a comparison model whose main bootstrap generating process has a largest root below 1 (%s); its required diagnostics were not met (portmanteau ~{p} = %s). In the URB rows, the bootstrap DGP root is the largest root of the VAR in differences that generates the URB samples.", bicim_sayi(max(ub$B, na.rm = TRUE), 0), paste(ub[!is.na(mc_se), paste0(model, if (any(ters)) fifelse(ters, " reverse", "") else "", " ", f3(mc_se))], collapse = ", "), ks("lnHDP"), ks("lgOBF"), f3(ubt$ret_urb), bicim_sayi(ubt$uygulanabilir, 0), bicim_sayi(ubt$tekrar, 0), paste0(f3(ubt$ret_urb - 1.96 * ubt$mc_se_urb), ENDASH, f3(ubt$ret_urb + 1.96 * ubt$mc_se_urb)), bicim_sayi(ubt$tekrar, 0), f3(ubt$ret_asimptotik), f3(ubt$ret_bootstrap), if (isTRUE(ubt$urb_olcutte)) "" else "; outside 0.025–0.075 (Bradley's liberal criterion), so these results are descriptive only", {m10k <- ub[model == "M10" & ters == FALSE, ana_dgp_kok]; if (length(m10k) != 1L || !is.finite(m10k) || m10k >= 1) stop("Table S6 notu: M10'un ana üretici kökü 1'in altında değil"); f3(m10k)}, {pm10 <- fread(file.path(EKSONUC, "varsayim_sinamalari.csv"), encoding = "UTF-8")[model == "M10" & senaryo == "ana" & belirleme == "S1" & grepl("^Portmanteau", sinama)]; if (nrow(pm10) != 1L || isTRUE(pm10$gecti)) stop("Table S6 notu: M10 Portmanteau satırı beklenen biçimde değil"); fp(pm10$p)}) else NULL))
  tnd <- fread(file.path(EKSONUC, "ardl_tanilari.csv"), encoding = "UTF-8")
  TANI_SUT <- c("Breusch–Godfrey (F), sıra 1" = "BG1", "Breusch–Godfrey (F), sıra 2" = "BG2", "Breusch–Pagan" = "BP", "White (özel biçim: ŷ, ŷ²)" = "White", "Ramsey RESET" = "RESET", "CUSUM (özyinelemeli)" = "CUSUM", "CUSUMSQ" = "CUSUMSQ")
  if (!all(names(TANI_SUT) %in% tnd$sinama)) stop("ardl_tanilari.csv: beklenen tanı adları yok")
  tnd <- tnd[sinama %in% names(TANI_SUT)][, sut := unname(TANI_SUT[sinama])]
  tg <- dcast(tnd, model + senaryo ~ sut, value.var = "p")
  ANALIZ_EN <- c("ana" = "Main (case III)", "Durum IV" = "Case IV (restricted trend)", "en büyük gecikme 3" = "Maximum lag 3", "kuklasız" = "Without break dummies", "K (NEO28)" = "NEO28 outcome (K)")
  if (!all(unique(ARDL_OZ$senaryo) %in% names(ANALIZ_EN))) stop("ARDL senaryosunun İngilizce karşılığı yok: ", paste(setdiff(unique(ARDL_OZ$senaryo), names(ANALIZ_EN)), collapse = ", "))
  ak <- merge(ARDL_OZ[durum == "kestirildi"], tg, by = c("model", "senaryo"), all.x = TRUE)
  ak[, `:=`(mno = as.integer(sub("^M([0-9]+).*$", "\\1", model)), sno = match(senaryo, names(ANALIZ_EN)))]
  setorder(ak, mno, sno)
  ar <- ak[, .(Model = model, Analysis = unname(ANALIZ_EN[senaryo]), T = as.character(T), `(p, q)` = duzen, F = f2(F), `Exact p` = fp(F_p_kesin), `Bootstrap p` = fp(F_boot_p),
                 t = f2(t), `Bootstrap p ` = fp(t_boot_p), `β_{LR} (95% CI)` = fifelse(is.na(beta_LR), "", fifelse(esbutunlesme %in% TRUE, paste0(f3(beta_LR), " (", fga(beta_LR_alt, beta_LR_ust, 3), ")"), "Not reported^{a}")), `ρ (SE)` = paste0(f3(rho), " (", f3(rho_se), ")"),
                 `BG (1)` = fp(BG1), `BG (2)` = fp(BG2), BP = fp(BP), White = fp(White), RESET = fp(RESET), CUSUM = fp(CUSUM), CUSUMSQ = fp(CUSUMSQ))]
  parc7 <- list(list(baslik = "ARDL bounds tests", veri = ar))
  if (nrow(GH)) {
    gh <- GH[order(as.integer(sub("^M([0-9]+).*$", "\\1", model)), gh_model)]
    gh <- gh[, c(list(Model = model, Analysis = fifelse(gh_model == "C", "Level shift (C)", "Regime shift (C/S)"),
                      T = sprintf("ADF* = %s (5%% critical value %s); break after %s", f2(ADF_min), f2(kritik5), kirilma_yili)), setNames(as.list(rep("", ncol(ar) - 3L)), names(ar)[-(1:3)]))]
    parc7[[2]] <- list(baslik = "Gregory–Hansen cointegration test with one break (main specification)", veri = gh)
  }
  g7 <- gruplu(parc7)
  na7 <- ARDL_OZ[senaryo == "ana" & durum != "kestirildi"]
  na_yaz <- function(kod) { m <- na7[durum == kod, model]; m <- m[order(as.integer(sub("^M([0-9]+).*$", "\\1", m)))]; if (length(m)) paste(m, collapse = ", ") else "" }
  na_ned <- c("uygulanamaz (I(2) üstü)" = "a series above I(2)", "uygulanamaz (I(2))" = "an I(2) series", "uygulanamaz (bağımlı I(0))" = "dependent series I(0)", "kestirilemedi (auto_ardl)" = "lag selection failed")
  na_par <- unlist(lapply(names(na_ned), function(k) { m <- na_yaz(k); if (nzchar(m)) paste0(m, " (", na_ned[[k]], ")") }))
  k_var <- ARDL_OZ[senaryo == "K (NEO28)" & durum == "kestirildi", .N] > 0
  tablo_cikar(g7$disp, ek_ad("ardl_ek"), paste0(ek("ardl_ek"), ". ARDL models: main, case IV, maximum lag 3, without break dummies", if (k_var) " and NEO28 outcome" else "", "; diagnostics and Gregory–Hansen tests."), yatay = TRUE, sol = 1:2,
              ust = list(degerler = c("", "", "", "", "Bounds F test", "Bounds t test", "Long-run", "Adjustment", "Diagnostics, p"), genislik = c(1, 1, 1, 1, 3, 2, 1, 1, 7)), yazi = 8, maks = 10,
              grup = g7$grup, birlestir = which(startsWith(g7$disp[[3]], "ADF*")), birlestir_j = 3:ncol(g7$disp),
              genislik = c(0.45, 0.85, 0.28, 0.5, 0.36, 0.45, 0.6, 0.38, 0.6, 1.3, 0.86, 0.4, 0.4, 0.36, 0.42, 0.45, 0.56, 0.76),
              notlar = c(paste0("Case III, unrestricted constant; case IV, unrestricted constant and restricted trend. Lags by the Schwarz criterion over the full grid of orders (maximum 2, or 3 in the maximum lag analysis). ", {kk7 <- unique(ARDL_OZ[senaryo == "ana" & durum == "kestirildi" & nzchar(kuklalar), .(model, kuklalar)]); if (nrow(kk7)) paste0("Break dummies (S1 terms, Table 3) in all analyses except the one without break dummies: ", paste(kk7[, sprintf("%s %s", model, vapply(kuklalar, belirleyici_yaz, ""))], collapse = "; "), ". ") else ""}, "Exact ~{p} values of the bounds ~{F} test are simulated for the sample size and number of regressors (critical bounds for the main analysis in Table 4); bootstrap ~{p} values (McNown, Sam and Goh) are computed for case III specifications. ~{T}, effective number of observations.", if (k_var) " NEO28, GBD neonatal deaths at age <28 days (sensitivity K)." else ""),
                         "Diagnostics: BG (1) and BG (2), Breusch–Godfrey ~{F} tests for serial correlation of order 1 and 2; BP, Breusch–Pagan; White, special form with ŷ and ŷ²; RESET, Ramsey; CUSUM on recursive residuals; CUSUMSQ, CUSUM of squares.",
                         "Gregory–Hansen: minimum ADF* over break dates with 15% trimming; 5% critical values simulated for the sample size. C, level shift; C/S, regime shift. The break year is the last year of the old regime.",
                         "^{a} Long-run coefficient not reported: the bounds test does not support a level relationship (bootstrap test in models with break dummies, exact bounds otherwise), or the relationship cannot be tested (case IV with break dummies, for which no bootstrap test is run).",
                         if (length(na_par)) paste0("Models outside the ARDL rule (Table 4) are omitted: ", paste(na_par, collapse = "; "), ".") else NULL))
  if (exists("ARDL_KD") && !is.null(ARDL_KD) && nrow(ARDL_KD)) {
    kd8 <- ARDL_KD[senaryo == "ana"]
    alt_g <- function(g) if (g == 0L) "_{t}" else paste0("_{t−", g, "}")
    terim_yaz <- function(tur, deg, gec) switch(tur, sabit = "Constant", duzey = paste0(ks(deg), alt_g(gec)), kukla = belirleyici_yaz(deg), fark = paste0("Δ", ks(deg), alt_g(gec)), deg)
    kd8[, Term := mapply(terim_yaz, tur, degisken, gecikme)]
    kd8[, mno := as.integer(sub("^M([0-9]+).*$", "\\1", model))]
    setorder(kd8, mno)
    parc_kd <- lapply(unique(kd8$model), function(mm) {
      x <- kd8[model == mm]
      m <- MODELLER[[mm]]
      yon <- paste0(paste(vapply(m$X, ks, ""), collapse = ", "), " → ", ks(m$Y), kosul_yaz(m$model))
      tur_en <- if (x$model_turu[1] == "koşullu ECM") "conditional error-correction model" else "model in first differences"
      list(baslik = sprintf("%s: %s (%s; T = %s)", mm, yon, tur_en, x$T_etkin[1]), veri = x[, .(Term, `Estimate (SE)` = paste0(fs3(tahmin), " (", fs3(se), ")"), p = fp(p))])
    })
    gkd <- gruplu(parc_kd)
    tablo_cikar(gkd$disp, ek_ad("ardl_kisa"), paste0(ek("ardl_kisa"), ". ARDL short-run models (main specification): models in first differences when the bounds test does not support a level relationship, conditional error-correction models otherwise."), sol = 1, grup = gkd$grup,
                genislik = c(2.2, 1.6, 0.8),
                notlar = c("Ordinary least squares estimates with standard errors; Δ, first difference; subscripts, lags. The model in first differences omits the lagged levels (ρ = 0 and θ = 0) and keeps the lag orders selected for the ARDL model; the S1 break dummies enter in first differences (a level shift becomes a one-year pulse). Its coefficients are short-run associations and carry no long-run interpretation.",
                           paste0({q0 <- unique(kd8$model)[vapply(unique(kd8$model), function(mm) !any(kd8[model == mm, tur %in% c("fark", "duzey") & degisken %in% MODELLER[[mm]]$X]), TRUE)]; if (length(q0)) paste0("With ~{q} = 0, ", ve_bag(q0), if (length(q0) > 1L) " have" else " has", " no exposure term in the model in first differences. ") else ""}, "Levels, lag orders and bounds tests in Table 4; diagnostics in Table S7.")))
  }
  ana_p <- TY[senaryo == "ana" & belirleme == "S1" & ters == FALSE, .(model, ana_boot = bootstrap_p)]
  s9_supf <- function() {
    mbd <- fread(file.path(EKSONUC, "model_belirlemeleri_duyarlilik.csv"), encoding = "UTF-8")
    x <- mbd[durum == "kestirildi" & (is.na(supf_pencere_S0) | !nzchar(as.character(supf_pencere_S0)))]
    if (!nrow(x)) return("")
    x[, et := fifelse(grepl("^(M[0-9]+[a-z]?|NK[0-9]+)$", model), model, mapply(function(mm, y) { pr <- strsplit(mm, "_", fixed = TRUE)[[1]]; if (length(pr) == 3L) paste0(ks(pr[2]), " → ", ks(pr[3])) else mm }, model, yon))]
    g <- x[, .(et = ve_bag(et)), by = senaryo][order(senaryo)]
    paste0(" The S0 sup-F test is not computable (no candidate break date leaves at least ~{k} + 1 observations in each regime) for ", ve_bag(g[, paste0(senaryo, " (", et, ")")]), "; in these rows the break-term rule works through the Chow, Lee–Strazicich with Bai–Perron support and outlying-residual routes only.")
  }
  sd8 <- fread(file.path(EKSONUC, "duyarlilik_senaryo_durumu.csv"), encoding = "UTF-8")
  sd8[, soru := gsub("p_max", "p_{max}", soru, fixed = TRUE)]
  tyd <- TY_DUY[ters == FALSE, .(senaryo, model, yon, T, p, d_max, d_max_kurali, MWALD, sd, bootstrap_p, bootstrap_turu)]
  tyd[, Y := sub("^.* → ", "", yon)]
  if ("Y" %in% names(sd8) && !all(is.na(sd8$Y))) {
    anah8 <- c("model", "senaryo", "Y")
  } else {
    tyd[, sira8 := rowid(senaryo, model)]; sd8[, sira8 := rowid(senaryo, model)]; anah8 <- c("model", "senaryo", "sira8")
  }
  if (anyDuplicated(tyd[, ..anah8])) stop("TY_DUY: anahtar başına birden çok ileri yönlü satır")
  du <- merge(tyd, sd8[, c(anah8, "soru", "durum", "neden"), with = FALSE], by = anah8, all.y = TRUE)
  if (nrow(du) != nrow(sd8)) stop("S8: duyarlılık satırları eşleşmedi")
  du[, temel := sub("^(M[0-9]+).*$", "\\1", model)]
  du <- merge(du, ana_p, by.x = "temel", by.y = "model", all.x = TRUE)
  kp <- du[senaryo == "K" & temel %in% c("M7", "M8"), .(temel, k_boot = bootstrap_p)]
  if (anyDuplicated(kp$temel)) stop("K: model başına birden çok NEO28 satırı")
  du <- merge(du, kp, by = "temel", all.x = TRUE)
  du[, karsilastirma := "ana"]
  du[senaryo == "A1", `:=`(ana_boot = k_boot, karsilastirma = "K (NEO28)")]
  du[, k_boot := NULL]
  l2p <- du[senaryo == "L2", .(temel, l2_boot = bootstrap_p)]
  if (nrow(l2p)) { du <- merge(du, l2p, by = "temel", all.x = TRUE); du[senaryo == "L1", `:=`(ana_boot = l2_boot, karsilastirma = "L2")]; du[, l2_boot := NULL] }
  yon_d <- function(mm, yon) {
    if (nzchar(yon)) return(yon_yaz(yon))
    m <- MODELLER[[mm]]
    if (!is.null(m)) return(paste0(paste(vapply(m$X, ks, ""), collapse = ", "), " → ", ks(m$Y)))
    pr <- strsplit(mm, "_", fixed = TRUE)[[1]]
    if (length(pr) == 3L) paste0(ks(pr[2]), " → ", ks(pr[3])) else ""
  }
  du[, Yon := mapply(yon_d, model, fifelse(is.na(yon), "", yon))]
  du <- du[order(senaryo, soru, model_sira(model), model)]
  fwrite(du[, .(senaryo, soru, model, yon = Yon, durum, neden, T, p, d_max, d_max_kurali, MWALD, sd, bootstrap_p, bootstrap_turu, ana_model = temel, karsilastirma, ana_bootstrap_p = ana_boot)], file.path(EKSONUC, "duyarlilik.csv"), bom = TRUE)
  ke8 <- is.na(du$bootstrap_p)
  d8 <- du[, .(Model = fifelse(grepl("^(M[0-9]+[a-z]?|NK[0-9]+)$", model), model, ""), Direction = Yon,
               T = fifelse(ke8, paste0("Not estimable (", neden_en(fifelse(is.na(neden) | !nzchar(neden), "", neden)), ")"), as.character(T)), p = fifelse(ke8, "", as.character(p)),
               `d_{max}` = fifelse(ke8, "", paste0(d_max, fifelse(!is.na(d_max_kurali) & d_max_kurali != "talimat", "^{a}", ""))),
               `MWALD (df)` = fifelse(ke8, "", paste0(f2(MWALD), " (", sd, ")")), `Bootstrap p` = fifelse(ke8, "", paste0(fp(bootstrap_p), fifelse(bootstrap_turu %in% "wild", "^{b}", ""))), `Main bootstrap p` = paste0(fp(ana_boot), fifelse(karsilastirma == "K (NEO28)" & !is.na(ana_boot), "^{c}", fifelse(karsilastirma == "L2" & !is.na(ana_boot), "^{d}", ""))))]
  d8[, T := sub(" \\(\\)$", "", T)]
  gruplar8 <- unique(du[, .(senaryo, soru)])
  D1_PENCERE <- c("A2", "B2", "D", "F2", "I"); D1_YENI <- c("L1", "L2", "N")
  parc8 <- lapply(seq_len(nrow(gruplar8)), function(i) { s <- which(du$senaryo == gruplar8$senaryo[i] & du$soru == gruplar8$soru[i]); list(baslik = paste0(gruplar8$senaryo[i], ". ", gruplar8$soru[i], if (gruplar8$senaryo[i] %in% D1_PENCERE) "^{e}" else if (gruplar8$senaryo[i] %in% D1_YENI) "^{f}" else ""), veri = d8[s]) })
  n_ters <- TY_DUY[senaryo == "N" & ters == TRUE]
  g8 <- gruplu(parc8)
  tablo_cikar(g8$disp, ek_ad("duyarlilik"), paste0(ek("duyarlilik"), ". Sensitivity analyses (locked S1 rule in each scenario)."), yatay = TRUE, sol = 1:2, grup = g8$grup,
              birlestir = which(startsWith(g8$disp$T, "Not estimable")), birlestir_j = 3:7, genislik = c(0.6, 1.9, 0.9, 0.4, 0.6, 1.1, 0.95, 1.2),
              notlar = c(paste0("Each analysis answers one question (Methods); the locked S1 rule is re-applied to the modified data. Main bootstrap ~{p}, S1 result of the corresponding main model (Table 3). Models without a code are built for the analysis from the series shown. E (Fourier) is reported in Table S6 (S2); H in Table S10; J in Table S13. In G1 and I, several models enter with ~{d}_{max} = 2 (column ~{d}_{max}); these rows also check whether the integration order of a smoothed outcome series was understated in the main model.", s9_supf()), {s9y <- du[, .(yok = all(is.na(bootstrap_p))), by = senaryo][yok == TRUE, senaryo]; if (length(s9y)) paste0("No model was estimable in ", if (length(s9y) > 1) "analyses " else "analysis ", paste(s9y, collapse = " and "), " (more than 0.45 ~{T} parameters per equation); ", if (length(s9y) > 1) "these analyses do" else "this analysis does", " not inform the hypotheses.") else NULL},
                         paste0("^{a} ~{d}_{max} capped at 2 (specification S3). ^{b} Wild bootstrap with Rademacher weights. ^{c} Comparator for the UN IGME neonatal mortality rate is the NEO28 model of analysis K (deaths at age <28 days, the same age window). ^{d} Comparator for L1 is the same model with the UN WPP denominator over the same years (L2)."),
                         paste0("^{e} Recomputed in a correction round with every step inside the window: unit root tests and order of integration, series-level break tests (Lee–Strazicich critical values simulated for the window length, Bai–Perron with a minimum segment of six years), the 2010 merged-series test where the window has at least six years on each side of 2010, the break-term rule, lag selection and the bootstrap (window-specific results are provided with the code). In I, the moving average is trailing (current and two previous years), so the window starts in 1992. ", {fbw <- fread(file.path(EKSONUC, "fbs2010_pencere.csv"), encoding = "UTF-8")[bicim == "karar" & anlamli == TRUE]; mbw <- fread(file.path(EKSONUC, "model_belirlemeleri_duyarlilik.csv"), encoding = "UTF-8")[grepl("DU2010(FBS 2010", kirilma_terimleri, fixed = TRUE)]; kch <- fread(file.path(EKSONUC, "kirilma_testleri_model.csv"), encoding = "UTF-8")[sinama == "Chow (2010)" & tetik %in% TRUE]; mch <- mbw[paste(senaryo, model) %in% kch[, paste(senaryo, model)]]; if (nrow(fbw)) paste0("Within the window, the 2010 merged-series test was significant for ", paste(sprintf("%s in %s (~{p} = %s)", vapply(fbw$seri, ks, ""), fbw$pencere, f3(fbw$p)), collapse = "; "), ", so DU_{2010} entered ", ve_bag(sprintf("%s %s", mbw$senaryo, mbw$model)), if (nrow(mch)) paste0(" (in ", ve_bag(sprintf("%s %s", mch$senaryo, mch$model)), " the Chow test at 2010 also triggered it)") else "", "; in the other windows it was not significant.") else "Within the windows, the 2010 merged-series test was not significant."}),
                         paste0("^{f} Added after the results were seen (correction round); exploratory. L1 and L2 use 1995–2023, the years with TurkStat registered births; their S1 terms were selected separately and differ in all models, so the L1–L2 difference is not due to the denominator alone. N replaces OBF with obesity in women aged 20–49 years (OBF2049).", if (nrow(n_ters)) sprintf(" Reverse direction in N (%s): MWALD %s (%s), bootstrap ~{p} %s.", yon_yaz(n_ters$yon[1]), f2(n_ters$MWALD[1]), n_ters$sd[1], fp(n_ters$bootstrap_p[1])) else "")))
  if (nrow(HU)) {
    h <- HU[, .(Model = model, Assumption = fifelse(varsayim == "tam bağımlılık", "full dependence across years", "independence across years"), Draws = cekilis, `Median asymptotic p` = fp(p_medyan), `2.5th–97.5th percentile` = paste0(fp(p_2.5), ENDASH, fp(p_97.5)),
                `Share p < 0.05` = f3(asimptotik_p_0.05_alti_pay), `Share MWALD ≥ bootstrap critical value` = f3(bootstrap_kritik_ustu_pay))]
    tablo_cikar(h, ek_ad("belirsizlik"), paste0(ek("belirsizlik"), ". Dependence of Toda–Yamamoto results on GBD point estimates (bounding analysis, sensitivity H)."), sol = 1:2,
                notlar = "Outcome values redrawn from log-normal distributions implied by the GBD 95% uncertainty intervals, with fully dependent or independent draws across years; the locked S1 specification is re-estimated for each draw. This is a bounding analysis, not uncertainty propagation.")
  }
  bt <- fread(file.path(DENETIM, "bootstrap_birim_test_ayrinti.csv"))
  dz <- fread(file.path(DENETIM, "duzlestirme_benzetimi.csv"))
  v1 <- bt[, .(Check = senaryo, Replications = bicim_sayi(tekrar, 0), B = bicim_sayi(B, 0), Asymptotic = f3(ret_asimptotik), Bootstrap = f3(ret_bootstrap), `Wild bootstrap` = f3(ret_wild))]
  v2 <- dz[, .(Check = paste0(surec, " random walk, ", fifelse(duzlestirme == "yok", "unsmoothed", "spline-smoothed")), Replications = bicim_sayi(tekrar, 0), B = "",
               Asymptotic = sprintf("I(0) %s; I(1) %s; I(2) %s; above I(2) %s", f3(I0), f3(I1), f3(I2), f3(I2_ustu)), Bootstrap = "", `Wild bootstrap` = "")]
  parc10 <- list(list(baslik = "Bootstrap Toda–Yamamoto test: rejection rate at the 5% level", veri = v1), list(baslik = "Unit root rule: share of replications classified in each order", veri = v2))
  sfb_d <- file.path(DENETIM, "supf_boyut_testi.csv")
  if (file.exists(sfb_d)) {
    sfb <- fread(sfb_d, encoding = "UTF-8")
    v3 <- sfb[, .(Check = paste0("Two independent random walks, outcome equation with ", sub("^.*L = ", "", senaryo), " lags"), Replications = bicim_sayi(tekrar, 0), B = "", Asymptotic = f3(ret), Bootstrap = "", `Wild bootstrap` = "")]
    parc10[[3]] <- list(baslik = "Andrews sup-F test of the outcome equation (break-term rule): rejection rate at the 5% level under no break", veri = v3)
  }
  chb_d <- file.path(DENETIM, "chow_boyut_testi.csv")
  if (file.exists(chb_d)) {
    chb <- fread(chb_d, encoding = "UTF-8")
    v5 <- chb[, .(Check = paste0("Two independent random walks, outcome equation with ", sub("^.*L = ", "", senaryo), " lags"), Replications = bicim_sayi(tekrar, 0), B = "", Asymptotic = f3(ret), Bootstrap = "", `Wild bootstrap` = "")]
    parc10[[length(parc10) + 1L]] <- list(baslik = "Chow test at an event year (2010) in the outcome equation (break-term rule): rejection rate at the 5% level under no break", veri = v5)
  }
  fbb_d <- file.path(DENETIM, "fbs2010_boyut_testi.csv")
  if (file.exists(fbb_d)) {
    fbb <- fread(fbb_d, encoding = "UTF-8")
    bic_en <- c(karar = "Δy on constant and 2010 pulse (used)", gecikmeli = "y on constant, trend, y_{t−1} and DU2010", statik = "y on constant, trend and DU2010")
    v4 <- fbb[, .(Check = paste0(surec, ": ", bic_en[bicim]), Replications = bicim_sayi(tekrar, 0), B = "", Asymptotic = f3(ret), Bootstrap = "", `Wild bootstrap` = "")]
    parc10[[length(parc10) + 1L]] <- list(baslik = "2010 merged-series level-shift test (rule D3): rejection rate at the 5% level under no break", veri = v4)
  }
  ubd <- file.path(DENETIM, "urb_boyut_testi.csv")
  if (file.exists(ubd)) {
    ubt <- fread(ubd, encoding = "UTF-8")
    v6 <- rbind(ubt[, .(Check = "Main residual bootstrap (null imposed in levels)", Replications = bicim_sayi(tekrar, 0), B = bicim_sayi(B, 0), Asymptotic = f3(ret_asimptotik), Bootstrap = f3(ret_bootstrap), `Wild bootstrap` = "")],
                ubt[, .(Check = sprintf("Unit-root-imposed bootstrap (differences 2 and 1; ~{q} by the Schwarz criterion; applicable in %s replications)", bicim_sayi(uygulanabilir, 0)), Replications = bicim_sayi(tekrar, 0), B = bicim_sayi(B, 0), Asymptotic = "", Bootstrap = f3(ret_urb), `Wild bootstrap` = "")])
    parc10[[length(parc10) + 1L]] <- list(baslik = "Size under the M3 structure (spline-smoothed independent walks; ~{p} = 3, ~{d}_{max} = 2, DU_{2011}): rejection rate at the 5% level", veri = v6)
  }
  g10 <- gruplu(parc10)
  tablo_cikar(g10$disp, ek_ad("dogrulama"), paste0(ek("dogrulama"), ". Validation of the bootstrap Toda–Yamamoto test, the unit root rule, the sup-F and Chow break tests and the 2010 merged-series test by simulation (T = 34)."), sol = 1,
              grup = g10$grup, birlestir = which(startsWith(g10$disp[[4]], "I(0) ")), birlestir_j = 4:6, genislik = c(2.6, 0.85, 0.5, 0.9, 0.9, 1.0),
              notlar = "Size rows report rejection of a true null; power rows report rejection of a false null (y_{t} = 0.6y_{t−1} + 0.5x_{t−1} + e_{t}), with ~{p} chosen by the Schwarz criterion or fixed at the lag order, ~{d}_{max} and break terms of M3 and M7. Drift shift: 0.5 added to the increments of both walks from 2003. Smoothing: cubic smoothing spline with 8 degrees of freedom, as an analogue of smoothing in modeled estimates; ~{d}_{max} = 2 as in specification S3. sup-F and Chow: constant and trend in the equation, asymptotic ~{p} value (Chow as an ~{F} test with the break before 2010), trimming of sup-F as in the analysis; lags = ~{p} + ~{d}_{max} (3 for M5 and M7–M10, 4 for M4, M19, M20 and NK3, 5 for M1–M3, NK4 and NK5); trivariate models (M11–M14) were not simulated. 2010 merged-series test: series of 34 years with drift 0.02 and innovation standard deviation 0.05; the two forms in levels are shown for comparison (the form with y_{t−1} was used in an earlier run).")
  ev <- fread(file.path(EKSONUC, "tsa_evren_akisi.csv"))
  cp <- KOPRU$kal$capalar
  ms <- fread(file.path(EKSONUC, "tsa_meyve_sebze.csv"))
  ot <- fread(file.path(DENETIM, "tsa_obf_tutarlilik.csv"))
  e08 <- fread(file.path(DENETIM, "tsa_2008_eksik_karsilastirma.csv"))
  tbd <- fread(file.path(DENETIM, "tbsa_kalibrasyon_denetimi.csv"), encoding = "UTF-8")
  ev <- merge(ev, ms[, .(dalga, meyve_gunluk, sebze_gunluk)], by = "dalga", all.x = TRUE)
  ev <- merge(ev, ot[, .(dalga = yil, tsa_oz_bildirim, tsa_kalibre, tsa_kalibre_alt, tsa_kalibre_ust, OBF_NCDRisC, tsa_kalibre_2049, OBF2049_NCDRisC)], by = "dalga", all.x = TRUE)
  ev <- merge(ev, S[, .(dalga = yil, FV)], by = "dalga", all.x = TRUE)
  b1 <- function(x) fifelse(is.na(x), "", bicim_sayi(x, 1))
  ts1 <- ev[, .(Wave = dalga, `Women 15–49` = bicim_sayi(kadin_1549, 0), `Height or weight missing` = bicim_sayi(boy_veya_kilo_eksik, 0), `Missing (%)` = bicim_sayi(eksik_pay, 1), `Out of range` = bicim_sayi(aralik_disi, 0), `Analytic sample` = bicim_sayi(gecerli, 0),
                `Self-reported` = b1(tsa_oz_bildirim), `Calibrated (95% CI)` = paste0(b1(tsa_kalibre), " (", fga(tsa_kalibre_alt, tsa_kalibre_ust, 1), ")"), `NCD-RisC, 20+` = b1(OBF_NCDRisC), `Calibrated, 20–49` = b1(tsa_kalibre_2049), `NCD-RisC, 20–49` = b1(OBF2049_NCDRisC),
                Fruit = b1(100 * meyve_gunluk), Vegetables = b1(100 * sebze_gunluk), `FAO supply (g/capita/day)` = fifelse(is.na(FV), "", bicim_sayi(FV, 0)))]
  e_ek <- e08[grup == "eksik"]; e_tam <- e08[grup == "tam"]
  tablo_cikar(ts1, ek_ad("tsa"), paste0(ek("tsa"), ". Türkiye Health Survey (THS): flow of women aged 15–49 years, obesity before and after calibration, daily fruit and vegetable consumption, calibration anchors and coefficients."), sol = 1, yatay = TRUE,
              ust = list(degerler = c("", "Women aged 15–49 years", "Obesity, age-standardized (%)", "Self-reported daily consumption (%)", "Fruit and vegetables"), genislik = c(1, 5, 5, 2, 1)),
              notlar = c("Obesity: THS self-reported and calibrated prevalence (BMI ≥ 30 kg/m²), women 15–49 years, directly standardized to the WHO standard population; 95% CI (calibration bootstrap), from resampling the two anchor years, which reflects only the difference between the two anchors and is a lower bound of the calibration uncertainty; NCD-RisC, 20+, women aged 20 years or older, age-standardized (series OBF); calibrated, 20–49, and NCD-RisC, 20–49, the same prevalences for women aged 20–49 years standardized with the WHO weights of these age groups (NCD-RisC 20–49 is series OBF2049, point estimates; columns added in a correction round). Self-reported daily consumption: share of women who report eating fruit or vegetables every day (asked from 2014 with the same question wording and the same five response options in every wave; the options were recoded from 2022, daily consumption coded 7 instead of 1). FAO supply, fruit and vegetable supply in the survey year (series FV).",
                         sprintf("In 2008, women with missing height or weight (n = %s) were older (mean age %s vs %s years) and more often had primary school education or less (%s%% vs %s%%) than women with complete data.", bicim_sayi(e_ek$n, 0), bicim_sayi(e_ek$yas_ort, 1), bicim_sayi(e_tam$yas_ort, 1), bicim_sayi(100 * e_ek$egitim_ilkokul_ve_alti, 1), bicim_sayi(100 * e_tam$egitim_ilkokul_ve_alti, 1)),
                         sprintf("Audit against measured obesity in the Türkiye Nutrition and Health Survey (TNHS; approximate age bands, not used for calibration): %s.", paste(tbd[, sprintf("TNHS %s, %s years, %s%% vs calibrated %s%% (self-reported %s%%)", sub("^TBSA ", "", arastirma), yas_grubu, b1(olculmus_yuzde), b1(tsa_kalibre_yuzde), b1(tsa_oz_bildirim_yuzde))], collapse = "; ")),
                         sprintf("Calibration anchors (measured obesity in the TDHS, all women, vs self-reported obesity in the THS): %s.", paste(cp[, sprintf("%s %s: %s%% vs %s%%", sub("^TNSA", "TDHS", capa), bant, bicim_sayi(100 * p_olc, 1), bicim_sayi(100 * p_oz, 1))], collapse = "; ")),
                         sprintf("Calibration offsets ξ (logit scale, φ = 1): %s; free-slope φ = %s.", paste(KOPRU$kal$theta[, sprintf("%s %s", bant, f3(theta))], collapse = "; "), f3(KOPRU$kal$phi)),
                         "Out of range: height outside 130–200 cm, weight outside 30–200 kg or BMI outside 12–60 kg/m². The small-cell rule applies to estimation cells: age-group cells with fewer than 20 women are suppressed and cells of 20–50 flagged (tsa_yas_hucreleri.csv); exclusion counts are shown as counted."))
  lbk <- fread(file.path(EKSONUC, "canli_dogum_wpp_tuik.csv"))
  lbg <- function(y) lbk[yil == y, fark_yuzde]
  lbd <- function(a, b) { x <- lbk[yil %in% a:b, fark_yuzde]; paste0(bicim_sayi(min(x), 1), ENDASH, bicim_sayi(max(x), 1), "%") }
  ilk_kesin <- lbk[LB_TUIK %% 1000 != 0, min(yil)]
  son <- lbk[.N]; once <- lbk[.N - 1L]
  tablo_cikar(lbk[, .(Year = yil, `UN WPP 2024` = bicim_sayi(LB_WPP, 0), TurkStat = bicim_sayi(LB_TUIK, 0), `Difference (%)` = bicim_sayi(fark_yuzde, 1))], ek_ad("dogum"),
              paste0(ek("dogum"), ". Live births: UN WPP 2024 estimates (denominator of the outcome series per live birth) and TurkStat registered births."), sol = 1, genislik = c(0.7, 1.3, 1.3, 1.2),
              notlar = sprintf("Difference, 100 × (WPP − TurkStat)/TurkStat. TurkStat registered births via Eurostat (demo_gind), available from %s; values before %s are rounded to thousands in the source. The gap was %s in 2002–2006, fell to %s%% in 2011, rose to %s%% in 2018 and was %s%% in %s and %s%% in %s, when TurkStat births fell by %s%% and WPP births by %s%%. With the WPP denominator, outcome rates are lower than with registered births (by about %s%% in %s), a common downward component in every GBD outcome series per live birth. Analysis L1 (Table S9) uses TurkStat births as the denominator over 1995–2023.", min(lbk$yil), ilk_kesin, lbd(2002, 2006), bicim_sayi(lbg(2011), 1), bicim_sayi(lbg(2018), 1), bicim_sayi(once$fark_yuzde, 1), once$yil, bicim_sayi(son$fark_yuzde, 1), son$yil, bicim_sayi(100 * (1 - son$LB_TUIK / once$LB_TUIK), 1), bicim_sayi(100 * (1 - son$LB_WPP / once$LB_WPP), 1), bicim_sayi(100 * (1 - 1 / (1 + son$fark_yuzde / 100)), 0), son$yil))
  pz0 <- copy(KOPRU$ozet)
  pz0[, kod := fifelse(grepl("fwildclusterboot", analiz), "FWB", fifelse(grepl("^J[0-9]", analiz), sub("^(J[0-9]).*$", "\\1", analiz), "Ana"))]
  PANEL_EN <- c(Ana = "Main: calibrated (φ = 1), inverse-variance weights", J1 = "J1: uncalibrated self-report", J2 = "J2: free-slope calibration", J3 = "J3: measurement-error corrected (Deaton)^{a}",
                J4 = "J4: excluding the 2008 wave", J5 = "J5: adding the TDHS 2008 mothers anchor", J6 = "J6: weighted by UN WPP live births^{b}", FWB = "Main, comparison with fwildclusterboot^{c}")
  if (!all(pz0$kod %in% names(PANEL_EN))) stop("S12: İngilizce karşılığı olmayan panel analizi: ", paste(setdiff(pz0$kod, names(PANEL_EN)), collapse = ", "))
  pz <- pz0[, .(Analysis = unname(PANEL_EN[kod]), `β` = fifelse(kod == "J3" & is.na(beta), "Not identified", f3(beta)), SE = f3(se), `Wild cluster bootstrap p` = fp(p_wild), `95% CI` = fga(ga_alt, ga_ust), `Clusters (cohorts)` = G, Cells = n, B = bicim_sayi(B, 0))]
  dz_pay <- if ("duzeltme_payi" %in% names(pz0)) pz0[kod == "J3", duzeltme_payi][1] else NA_real_
  s13_pay <- function() {
    pv <- KOPRU$panel
    lb <- LBA[yil %in% unique(pv$dalga), .(dogum = sum(dogum)), by = yas]
    w <- pv[, .(w = sum(w_kal)), by = yas]
    k <- merge(w, lb, by = "yas")
    if (nrow(k) != uniqueN(pv$yas)) stop("S13: yaş grupları doğum verisiyle eşleşmedi")
    k[, `:=`(wp = 100 * w / sum(w), dp = 100 * dogum / sum(dogum))]
    ileri <- k[yas %in% c("40-44", "45-49")]; genc <- k[yas %in% c("20-24", "25-29")]
    if (nrow(ileri) != 2L || nrow(genc) != 2L) stop("S13: yaş grubu adları beklenenden farklı")
    sprintf("The weights, the inverse sampling variance of the calibrated logit prevalence, are largest at older ages, where prevalence is highest: women aged 40–49 years carry %s%% of the total weight and account for %s%% of live births in the panel waves; women aged 20–29 years carry %s%% of the weight and account for %s%% of births.", bicim_sayi(sum(ileri$wp), 1), bicim_sayi(sum(ileri$dp), 1), bicim_sayi(sum(genc$wp), 1), bicim_sayi(sum(genc$dp), 1))
  }
  tablo_cikar(pz, ek_ad("panel"), paste0(ek("panel"), ". H6 age–period panel: association between calibrated obesity and age-specific maternal hypertensive disorders per 1000 live births (M18, exploratory)."), sol = 1,
              genislik = c(1.9, 0.6, 0.55, 0.85, 1.2, 0.8, 0.45, 0.35),
              notlar = c("ln h_{at} = α_{a} + λ_{t} + β logit(p_{at}) + ε_{at}, with age-group and wave fixed effects; seven age groups × seven waves (2008–2022; the 2025 wave falls after the last GBD year). Inference by wild cluster bootstrap (Webb weights) clustered on five-year birth cohorts, with the null imposed; 95% CI by test inversion, the set of β_{0} not rejected at the 5% level by the same bootstrap test of β = β_{0}, using the same draws for every β_{0} (end points to 10^{−6}; corrected in a correction round from a symmetric bootstrap-t interval). Ecological and exploratory; the GBD age pattern is modeled. With φ = 1 the calibration offset is constant within an age band and is absorbed by the age-group fixed effects, so J1 and J5 differ from the main estimate only through the weights; J2 rescales β and its SE by 1/φ and leaves the ~{t} statistic and bootstrap ~{p} unchanged (same bootstrap draws).", s13_pay(),
                         paste0("^{a} Errors-in-variables correction of Deaton for sampling error in the cell prevalences; point estimate only, defined when the sampling-error variance is smaller than the variance of logit(p_{at}) net of the fixed effects",
                                if (is.finite(dz_pay)) paste0(" (here ", bicim_sayi(100 * dz_pay, 1), "%", if (dz_pay >= 1) ", so the corrected slope is not identified" else "", ")") else "", "."),
                         "^{b} Cell weight, UN WPP live births to women of the age group in the wave year; added after the results were seen (correction round).",
                         "^{c} boottest() of fwildclusterboot (Webb weights, null imposed, interval by test inversion), with age-group and wave dummies because boottest() does not support weighted fixed-effects estimates; its own random draws."))
  pk <- c(urca = "Unit root and stationarity tests", vars = "VAR estimation, lag selection and diagnostics", strucchange = "Bai–Perron, sup-F, Chow, CUSUM", ARDL = "ARDL estimation and bounds tests",
          survey = "Survey-weighted prevalence and age standardization", fixest = "Age–period panel", fwildclusterboot = "Comparison of the wild cluster bootstrap (Table S13)", lmtest = "ARDL diagnostics", sandwich = "Newey–West standard errors", data.table = "Data management", flextable = "Tables")
  sw <- data.table(Software = c(R.version.string, paste(names(pk), vapply(names(pk), function(p) utils::packageDescription(p)$Version, ""))), Role = c("Analyses", unname(pk)))
  po <- file.path(SONUC, "python_ortam.txt")
  py <- "Python 3 with matplotlib"
  if (!file.exists(po)) warning("Results/python_ortam.txt yok: Table S14'te Python ve matplotlib sürümü yazılamadı; önce Codes/python_ortam.py koşulmalı.")
  if (file.exists(po)) {
    pl <- readLines(po, encoding = "UTF-8", warn = FALSE)
    pv <- sub("^Python ([0-9.]+).*$", "\\1", grep("^Python ", pl, value = TRUE)[1])
    mv <- sub("^matplotlib ", "", grep("^matplotlib ", pl, value = TRUE)[1])
    if (!is.na(pv) && !is.na(mv)) py <- paste0("Python ", pv, " with matplotlib ", mv)
  }
  sw <- rbind(sw, data.table(Software = c("Own functions (Codes/r_ty.R, r_ardl.R, r_birimkok.R, r_kopru.R)", py), Role = c("Toda–Yamamoto bootstrap, bootstrap ARDL bounds test, Lee–Strazicich and Gregory–Hansen tests with simulated critical values, wild cluster bootstrap", "Figures")))
  tablo_cikar(sw, ek_ad("yazilim"), paste0(ek("yazilim"), ". Software and packages."), sol = 1:2)
}

tablolari_yaz <- function() {
  if (!exists("TY")) { a <- readRDS(file.path(VERI, "analiz_sonuclari.rds")); list2env(a, globalenv()); b <- readRDS(file.path(VERI, "belirlemeler.rds")); list2env(b, globalenv()) }
  tablo1(); tablo2(); tablo3(); tablo4(); ek_tablolar()
  xl <- file.path(SONUC, "tablolar_tumu.xlsx")
  snm <- names(XL)
  sira <- ifelse(grepl("^TableS[0-9]", snm), 100 + suppressWarnings(as.numeric(sub("^TableS([0-9]+).*$", "\\1", snm))), suppressWarnings(as.numeric(sub("^Table([0-9]+).*$", "\\1", snm))))
  if (anyNA(sira)) stop("tablolar_tumu.xlsx: sayfa adı sıralanamadı: ", paste(snm[is.na(sira)], collapse = ", "))
  worksheetOrder(XL) <- order(sira)
  saveWorkbook(XL, xl, overwrite = TRUE)
  py <- Sys.getenv("PYTHON")
  if (!nzchar(py)) py <- Sys.which("python")
  if (!nzchar(py)) stop("xlsx_simge.py için python bulunamadı")
  cik <- suppressWarnings(system2(py, c(shQuote(file.path(KOK, "Codes", "xlsx_simge.py")), shQuote(xl)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(cik, "status")) && attr(cik, "status") != 0) stop("xlsx_simge.py hata: ", paste(cik, collapse = " "))
  if (any(grepl(SIMGE, unlist(lapply(openxlsx::getSheetNames(xl), function(s) unlist(openxlsx::read.xlsx(xl, sheet = s, colNames = FALSE, skipEmptyRows = TRUE))))))) stop("tablolar_tumu.xlsx içinde işlenmemiş alt/üst simge işareti kaldı")
  invisible(TRUE)
}

figur_verilerini_yaz <- function() {
  fwrite(S, file.path(FIGVERI, "seriler.csv"), bom = FALSE)
  fwrite(LBA, file.path(FIGVERI, "yasa_ozgu_hdp.csv"))
  fwrite(EST$std, file.path(FIGVERI, "tsa_std.csv"))
  fwrite(KOPRU$kal$std, file.path(FIGVERI, "tsa_kal_std.csv"))
  fwrite(KOPRU$kal$hucre[, .(dalga, yas_grup, n, obez, p_kal, p_kal_alt, p_kal_ust, isaret)], file.path(FIGVERI, "tsa_kal_hucre.csv"))
  fwrite(KOPRU$panel[, .(dalga, yas, kohort, n, h_ort, p_kal, obez)], file.path(FIGVERI, "panel.csv"))
  fwrite(KOPRU$ozet, file.path(FIGVERI, "panel_ozet.csv"))
  fwrite(unique(BK[, .(seri, karar_I, bp_kirilmalar)]), file.path(FIGVERI, "kirilmalar.csv"))
  fwrite(TY, file.path(FIGVERI, "ty.csv"))
  fwrite(ARDL_OZ, file.path(FIGVERI, "ardl.csv"))
  fwrite(HS, file.path(FIGVERI, "hipotez.csv"))
  fwrite(EST$kohort, file.path(FIGVERI, "kohort.csv"))
  ko <- copy(EST$kohort)
  ko[, bant := as.character(cut(yas_ort, c(-Inf, 20, 30, 40, Inf), right = FALSE, labels = BANTLAR))]
  ko <- merge(ko, KOPRU$kal$theta[, .(bant, theta)], by = "bant", all.x = TRUE)
  ko[, `:=`(lg = qlogis(obez), se_lg = se / (obez * (1 - obez)))]
  ko[, `:=`(p_kal = plogis(theta + lg), p_kal_alt = plogis(theta + lg - qnorm(0.975) * se_lg), p_kal_ust = plogis(theta + lg + qnorm(0.975) * se_lg))]
  fwrite(ko[order(kohort, dalga), .(kohort, dalga, yas_ort, n, bant, obez, p_kal, p_kal_alt, p_kal_ust, isaret)], file.path(FIGVERI, "kohort_kal.csv"))
  pv <- copy(KOPRU$panel)
  rx <- resid(feols(x_kal ~ 1 | yas + dalga, data = pv, weights = ~w_kal))
  ry <- resid(feols(lnh ~ 1 | yas + dalga, data = pv, weights = ~w_kal))
  fwrite(data.table(dalga = pv$dalga, yas = pv$yas, kohort = pv$kohort, x = rx, y = ry, w = pv$w_kal), file.path(FIGVERI, "panel_av.csv"))
  sev <- S[, .(yil, SEV_BMI, SEV_FE)]
  fwrite(sev, file.path(FIGVERI, "sev.csv"))
  byd <- file.path(EKSONUC, "m3_bitis_yili.csv")
  if (file.exists(byd)) fwrite(fread(byd, encoding = "UTF-8"), file.path(FIGVERI, "bitis_yili.csv"))
  invisible(TRUE)
}
