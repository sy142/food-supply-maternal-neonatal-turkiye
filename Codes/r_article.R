ARTICLE_SONUC <- file.path(SONUC, "article")
ARTICLE_EK <- file.path(ARTICLE_SONUC, "Supplementary")
ARTICLE_FIGVERI <- file.path(FIGVERI, "article")
for (d in c(ARTICLE_SONUC, ARTICLE_EK, ARTICLE_FIGVERI)) dir.create(d, showWarnings = FALSE, recursive = TRUE)
KE <- etiketler$article

ARTICLE_KALEM <- data.table(
  kod = c(2905L, 2907L, 2909L, 2911L, 2912L, 2913L, 2914L, 2918L, 2919L, 2943L, 2945L, 2946L, 2948L, 2949L, 2960L),
  grup = c("tahil", "nisastali_kok", "seker", "baklagil", "kuruyemis", "yagli_tohum", "bitkisel_yag", "sebze", "meyve", "et", "sakatat", "hayvansal_yag", "sut", "yumurta", "balik"),
  hayvansal = c(rep(FALSE, 9L), rep(TRUE, 6L)))
ARTICLE_TOPLAM_KOD <- 2901L
ARTICLE_GRUPLAR <- c(ARTICLE_KALEM$grup, "diger")
ARTICLE_UC <- list(bas = 1990:1992, orta = 2010:2012, son = 2021:2023)
ARTICLE_TEK <- c(bas = 1990L, orta = 2010L, son = 2023L)
ARTICLE_ORTA_ALT <- 2011:2013
ARTICLE_PENCERE <- 1990:2023

ke <- function(...) {
  x <- KE
  for (k in c(...)) { x <- x[[k]]; if (is.null(x)) stop("etiketler.json article: ", paste(c(...), collapse = "$")) }
  x
}
grup_ad <- function(g) vapply(g, function(z) ke("grup", z), "")

article_fao_ham <- function() {
  yeni <- fread(file.path(VERI, "fao_fbs_tr.csv"), encoding = "UTF-8")
  eski <- fread(file.path(VERI, "fao_fbsh_tr.csv"), encoding = "UTF-8")
  kodlar <- c(ARTICLE_KALEM$kod, ARTICLE_TOPLAM_KOD)
  al <- function(d, yontem) d[`Element Code` == 664L & `Item Code` %in% kodlar, .(yontem, kod = `Item Code`, item = Item, unit = Unit, yil = Year, kcal = Value, flag = Flag)]
  k <- rbind(al(yeni, "FBS"), al(eski, "FBSH"))
  if (anyDuplicated(k[, .(yontem, kod, yil)])) stop("FAO: yinelenen kalem-yıl satırı")
  if (!all(k$unit == "kcal/cap/d")) stop("FAO: öge 664 birimi kcal/cap/d değil: ", paste(unique(k$unit), collapse = ", "))
  kap <- k[, .(y0 = min(yil), y1 = max(yil), n = .N), by = .(yontem, kod)]
  if (kap[yontem == "FBSH", any(y0 > 1990L | y1 < 2013L)] || kap[yontem == "FBS", any(y0 > 2010L | y1 < 2023L)]) stop("FAO: kalem yıl kapsamı eksik")
  if (nrow(kap) != 2L * length(kodlar)) stop("FAO: kalem eksik")
  k
}

article_bilesim <- function() {
  k <- article_fao_ham()
  esleme <- unique(k[, .(kod, yontem, item)])
  esleme <- dcast(esleme, kod ~ yontem, value.var = "item")
  esleme <- merge(data.table(kod = c(ARTICLE_KALEM$kod, ARTICLE_TOPLAM_KOD), grup = c(ARTICLE_KALEM$grup, "toplam")), esleme, by = "kod", sort = FALSE)
  cak <- dcast(k[yil %in% 2010:2013], kod + yil ~ yontem, value.var = "kcal")
  cak[, `:=`(oran = FBS / FBSH, fark = FBS - FBSH)]
  oran <- cak[, .(r = mean(oran), r_min = min(oran), r_max = max(oran), ort_fark = mean(fark)), by = kod]
  ham <- dcast(k, yontem + yil ~ kod, value.var = "kcal")
  setnames(ham, as.character(c(ARTICLE_KALEM$kod, ARTICLE_TOPLAM_KOD)), c(ARTICLE_KALEM$grup, "toplam"), skip_absent = TRUE)
  ham[, diger := toplam - rowSums(.SD), .SDcols = ARTICLE_KALEM$grup]
  birles <- rbind(merge(k[yontem == "FBSH" & yil %in% 1990:2009], oran[, .(kod, r)], by = "kod")[, .(kod, yil, kcal = kcal * r)],
                  k[yontem == "FBS" & yil %in% 2010:2023, .(kod, yil, kcal)])
  b <- dcast(birles, yil ~ kod, value.var = "kcal")
  setnames(b, as.character(c(ARTICLE_KALEM$kod, ARTICLE_TOPLAM_KOD)), c(ARTICLE_KALEM$grup, "toplam"))
  b[, diger := toplam - rowSums(.SD), .SDcols = ARTICLE_KALEM$grup]
  setcolorder(b, c("yil", ARTICLE_GRUPLAR, "toplam"))
  if (!identical(b$yil, ARTICLE_PENCERE)) stop("FAO birleşik seri 1990–2023 değil")
  pay <- copy(b)
  for (g in ARTICLE_GRUPLAR) pay[, (g) := 100 * get(g) / toplam]
  pay[, toplam := NULL]
  hay <- ARTICLE_KALEM[hayvansal == TRUE, grup]
  bit <- ARTICLE_KALEM[hayvansal == FALSE, grup]
  b[, `:=`(hayvansal = rowSums(.SD[, hay, with = FALSE]), bitkisel = rowSums(.SD[, bit, with = FALSE]))]
  pay[, `:=`(hayvansal = rowSums(.SD[, hay, with = FALSE]), bitkisel = rowSums(.SD[, bit, with = FALSE]))]
  sut_ <- function(d) intersect(c(ARTICLE_GRUPLAR, "hayvansal", "bitkisel", "toplam"), names(d))
  ort <- function(d, yy) { if (!all(yy %in% d$yil)) stop("FAO: uç yılları eksik"); d[yil %in% yy, lapply(.SD, mean), .SDcols = sut_(d)] }
  tek <- function(d, y) d[yil == y, sut_(d), with = FALSE]
  uzun <- function(x, ad) data.table(grup = names(x), deger = as.numeric(unlist(x)), olcu = ad)
  donem <- function(d_bas, d_orta, d_son, etiket) {
    x <- merge(merge(uzun(d_bas, "bas"), uzun(d_orta, "orta"), by = "grup"), uzun(d_son, "son"), by = "grup")
    x <- x[, .(grup, bas = deger.x, orta = deger.y, son = deger)]
    x[, `:=`(d1 = orta - bas, d2 = son - orta, d = son - bas, analiz = etiket)]
    x[]
  }
  ana <- donem(ort(b, ARTICLE_UC$bas), ort(b, ARTICLE_UC$orta), ort(b, ARTICLE_UC$son), "ana")
  tekyil <- donem(tek(b, ARTICLE_TEK[["bas"]]), tek(b, ARTICLE_TEK[["orta"]]), tek(b, ARTICLE_TEK[["son"]]), "tek_yil")
  hm <- copy(ham)
  hm[, `:=`(hayvansal = rowSums(.SD[, hay, with = FALSE]), bitkisel = rowSums(.SD[, bit, with = FALSE]))]
  eski <- hm[yontem == "FBSH"]; yeni <- hm[yontem == "FBS"]
  ic_eski <- donem(ort(eski, ARTICLE_UC$bas), ort(eski, ARTICLE_UC$orta), ort(eski, ARTICLE_UC$orta), "yontem_ici_eski")
  ic_yeni <- donem(ort(yeni, ARTICLE_UC$orta), ort(yeni, ARTICLE_UC$orta), ort(yeni, ARTICLE_UC$son), "yontem_ici_yeni")
  ic_eski_alt <- donem(ort(eski, ARTICLE_UC$bas), ort(eski, ARTICLE_ORTA_ALT), ort(eski, ARTICLE_ORTA_ALT), "yontem_ici_eski_alt")
  yontem_ici <- merge(ic_eski[, .(grup, eski_bas = bas, eski_orta = orta, d1_eski = d1)], ic_yeni[, .(grup, yeni_orta = orta, yeni_son = son, d2_yeni = d2)], by = "grup")
  yontem_ici <- merge(yontem_ici, ic_eski_alt[, .(grup, d1_eski_alt = d1)], by = "grup")
  pay_ana <- donem(ort(pay, ARTICLE_UC$bas), ort(pay, ARTICLE_UC$orta), ort(pay, ARTICLE_UC$son), "pay")
  pay_tek <- donem(tek(pay, ARTICLE_TEK[["bas"]]), tek(pay, ARTICLE_TEK[["orta"]]), tek(pay, ARTICLE_TEK[["son"]]), "pay_tek_yil")
  hp <- copy(hm)
  for (g in c(ARTICLE_GRUPLAR, "hayvansal", "bitkisel")) hp[, (g) := 100 * get(g) / toplam]
  hp[, toplam := NULL]
  pe <- donem(ort(hp[yontem == "FBSH"], ARTICLE_UC$bas), ort(hp[yontem == "FBSH"], ARTICLE_UC$orta), ort(hp[yontem == "FBSH"], ARTICLE_UC$orta), "pay_eski")
  py <- donem(ort(hp[yontem == "FBS"], ARTICLE_UC$orta), ort(hp[yontem == "FBS"], ARTICLE_UC$orta), ort(hp[yontem == "FBS"], ARTICLE_UC$son), "pay_yeni")
  pay_ic <- merge(pe[, .(grup, eski_bas = bas, eski_orta = orta)], py[, .(grup, yeni_orta = orta, yeni_son = son)], by = "grup")
  dk <- fread(file.path(VERI, "fao_fbs_tr.csv"), encoding = "UTF-8")[`Element Code` == 664L & `Item Code` %in% c(2922L, 2923L, 2924L, 2928L)]
  diger_kalem <- dk[, .(d = mean(Value[Year %in% ARTICLE_UC$son]) - mean(Value[Year %in% ARTICLE_UC$orta])), by = .(kalem = Item)]
  if (nrow(diger_kalem) != 4L) stop("FAO: diğer kalemler eksik")
  list(yillik = b, pay = pay, ham = ham, oran = merge(esleme, oran, by = "kod", sort = FALSE), cakisma = cak, diger_kalem = diger_kalem,
       ana = ana, tek_yil = tekyil, yontem_ici = yontem_ici, pay_ana = pay_ana, pay_tek = pay_tek, pay_ic = pay_ic)
}

isaretli <- function(x, d = 0) {
  s <- bicim_sayi(x, d)
  r <- round(x, d)
  ifelse(!is.na(r) & r > 0, paste0("+", s), ifelse(!is.na(r) & r == 0, bicim_sayi(0, d), s))
}

article_tablo_cikar <- function(disp, ad, baslik, ust = NULL, notlar = character(0), grup = integer(0), girinti = integer(0), yatay = FALSE, genislik = NULL, sol = 1L, birlestir = integer(0), birlestir_j = integer(0), yazi = 9, maks = NULL, kalin = integer(0)) {
  if (!exists("XLK", envir = globalenv()) || is.null(get("XLK", envir = globalenv()))) assign("XLK", createWorkbook(), envir = globalenv())
  xl <- get("XLK", envir = globalenv())
  klasor <- if (grepl("^TableS", ad)) ARTICLE_EK else ARTICLE_SONUC
  disp <- as.data.frame(disp, stringsAsFactors = FALSE, check.names = FALSE)
  tr_denetle(ad, baslik, names(disp), unlist(disp), ust$degerler, notlar)
  k <- ft_kur(disp, ust, notlar, grup, girinti, yatay, genislik, sol, birlestir, birlestir_j, yazi, maks)
  if (length(kalin)) k$ft <- bold(k$ft, i = kalin, part = "body")
  bos <- which(k$et != trimws(k$et) & !grepl(SIMGE, k$et))
  if (length(bos)) k$ft <- set_header_labels(k$ft, values = setNames(as.list(trimws(duz(k$et[bos]))), paste0("s", bos)))
  et <- regmatches(baslik, regexpr("^Table S?[0-9]+\\.", baslik))
  if (length(et) != 1L) stop("article tablo başlığı Table/Table S ile başlamalı: ", baslik)
  doc <- read_docx(path = WORD_SABLON)
  doc <- body_set_default_section(doc, prop_section(page_size = page_size(orient = if (yatay) "landscape" else "portrait"), page_margins = page_mar(top = 0.8, bottom = 0.8, left = 0.8, right = 0.8)))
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
  addWorksheet(xl, sayfa)
  writeData(xl, sayfa, baslik, startRow = 1); addStyle(xl, sayfa, XL_STIL$tbaslik, rows = 1, cols = 1)
  r0 <- 3; nc <- ncol(k$disp)
  if (!is.null(ust)) {
    writeData(xl, sayfa, t(unlist(mapply(function(v, g) c(v, rep("", g - 1)), ust$degerler, ust$genislik))), startRow = r0, colNames = FALSE)
    cc <- 1; for (g in ust$genislik) { if (g > 1) mergeCells(xl, sayfa, cols = cc:(cc + g - 1), rows = r0); cc <- cc + g }
    addStyle(xl, sayfa, XL_STIL$baslik, rows = r0, cols = 1:nc, gridExpand = TRUE); addStyle(xl, sayfa, XL_STIL$ust, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
    r0 <- r0 + 1
  }
  writeData(xl, sayfa, t(trimws(k$et)), startRow = r0, colNames = FALSE)
  addStyle(xl, sayfa, XL_STIL$baslik, rows = r0, cols = 1:nc, gridExpand = TRUE)
  if (is.null(ust)) addStyle(xl, sayfa, XL_STIL$ust, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  addStyle(xl, sayfa, XL_STIL$alt_ince, rows = r0, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  writeData(xl, sayfa, as.data.frame(k$disp), startRow = r0 + 1, colNames = FALSE)
  sat <- (r0 + 1):(r0 + nrow(k$disp))
  addStyle(xl, sayfa, XL_STIL$govde, rows = sat, cols = 1:nc, gridExpand = TRUE)
  if (nc > 1) addStyle(xl, sayfa, XL_STIL$sag, rows = sat, cols = setdiff(1:nc, sol), gridExpand = TRUE, stack = TRUE)
  if (length(grup)) { addStyle(xl, sayfa, XL_STIL$kalin, rows = r0 + grup, cols = 1, stack = TRUE); for (i in grup) mergeCells(xl, sayfa, cols = 1:nc, rows = r0 + i) }
  if (length(kalin)) addStyle(xl, sayfa, XL_STIL$kalin, rows = r0 + kalin, cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  if (length(girinti)) addStyle(xl, sayfa, XL_STIL$girinti, rows = r0 + girinti, cols = 1, stack = TRUE)
  addStyle(xl, sayfa, XL_STIL$alt_kalin, rows = max(sat), cols = 1:nc, gridExpand = TRUE, stack = TRUE)
  if (length(notlar)) { writeData(xl, sayfa, duz(notlar), startRow = max(sat) + 1); addStyle(xl, sayfa, XL_STIL$not, rows = max(sat) + seq_along(notlar), cols = 1) }
  setColWidths(xl, sayfa, cols = 1:nc, widths = c(40, rep(14, nc - 1)))
  invisible(k$ft)
}

article_xlsx_kaydet <- function() {
  xl <- get("XLK", envir = globalenv())
  snm <- names(xl)
  sira <- ifelse(grepl("^TableS", snm), 100 + suppressWarnings(as.numeric(sub("^TableS([0-9]+).*$", "\\1", snm))), suppressWarnings(as.numeric(sub("^Table([0-9]+).*$", "\\1", snm))))
  if (anyNA(sira)) stop("tablolar_article.xlsx: sayfa adı sıralanamadı")
  worksheetOrder(xl) <- order(sira)
  f <- file.path(ARTICLE_SONUC, "tablolar_article.xlsx")
  saveWorkbook(xl, f, overwrite = TRUE)
  py <- Sys.getenv("PYTHON")
  if (!nzchar(py)) py <- Sys.which("python")
  cik <- suppressWarnings(system2(py, c(shQuote(file.path(KOK, "Codes", "xlsx_simge.py")), shQuote(f)), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(cik, "status")) && attr(cik, "status") != 0) stop("xlsx_simge.py hata: ", paste(cik, collapse = " "))
  assign("XLK", NULL, envir = globalenv())
  invisible(f)
}

tablo_a_bilesim <- function(B, ad, baslik) {
  a <- B$ana; p <- B$pay_ana
  satir <- function(g, etiket = grup_ad(g)) {
    r <- a[grup == g]
    s <- if (g == "toplam") data.table(bas = 100, son = 100) else p[grup == g]
    if (nrow(r) != 1L || nrow(s) != 1L) stop("Table 1: satır eksik: ", g)
    data.table(Group = etiket, b = bicim_sayi(r$bas, 0), o = bicim_sayi(r$orta, 0), s = bicim_sayi(r$son, 0), d1 = isaretli(r$d1), d2 = isaretli(r$d2), d = isaretli(r$d), pb = bicim_sayi(s$bas, 1), ps = bicim_sayi(s$son, 1))
  }
  bit <- ARTICLE_KALEM[hayvansal == FALSE, grup]; hay <- ARTICLE_KALEM[hayvansal == TRUE, grup]
  parc <- list(
    list(baslik = ke("tablo", "bitkisel_baslik"), veri = rbind(rbindlist(lapply(bit, satir)), satir("bitkisel", ke("tablo", "bitkisel_toplam"))), girinti_sat = seq_along(bit)),
    list(baslik = ke("tablo", "hayvansal_baslik"), veri = rbind(rbindlist(lapply(hay, satir)), satir("hayvansal", ke("tablo", "hayvansal_toplam"))), girinti_sat = seq_along(hay)),
    list(veri = rbind(satir("diger"), satir("toplam", ke("grup", "toplam")))))
  g <- gruplu(parc)
  setnames(g$disp, c("Food group", "1990–1992", "2010–2012", "2021–2023", "1990–2010", "2010–2023", "1990–2023", "1990–1992 ", "2021–2023 "))
  kalin <- which(g$disp[[1]] %in% c(ke("tablo", "bitkisel_toplam"), ke("tablo", "hayvansal_toplam"), ke("grup", "toplam")))
  ust <- list(degerler = c("", "Mean supply (kcal/capita/day)", "Change (kcal/capita/day)", "Share of total (%)"), genislik = c(1, 3, 3, 2))
  nd <- B$yillik[yil < 2010, max(abs(diger - B$ham[yontem == "FBSH" & yil %in% 1990:2009][order(yil), diger] * B$oran[grup == "toplam", r]))]
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, sol = 1L, kalin = kalin,
    notlar = c("FAO food balance sheets: energy available for consumption per person, not intake; losses and waste at retail and household level are not deducted. Values for 1990–2009 (previous methodology) are rescaled to the current methodology by each item's mean ratio of the two series in 2010–2013 (Table S1). Each end is a three-year mean; changes are computed before rounding.",
               sprintf("Other items, total supply minus the listed groups (alcoholic beverages, spices, stimulants and miscellaneous items, which FAO counts among vegetal products); before 2010 it also carries the difference between item-specific and total rescaling ratios (at most %s kcal/capita/day). Its rise from 2010–2012 to 2021–2023 comes mainly from spices (+%s) and stimulants (+%s kcal/capita/day).", bicim_sayi(nd, 0), bicim_sayi(B$diger_kalem[kalem == "Spices", d], 0), bicim_sayi(B$diger_kalem[kalem == "Stimulants", d], 0))))
}

tablo_as_fao <- function(B, ad, baslik) {
  o <- B$oran; a <- B$ana; t1 <- B$tek_yil; ic <- B$yontem_ici
  sira <- c(ARTICLE_KALEM[hayvansal == FALSE, grup], "bitkisel", ARTICLE_KALEM[hayvansal == TRUE, grup], "hayvansal", "diger", "toplam")
  disp <- rbindlist(lapply(sira, function(g) {
    r <- o[grup == g]
    data.table(Group = if (g %in% c("hayvansal", "bitkisel")) ke("tablo", paste0(g, "_toplam")) else grup_ad(g),
               fbs = if (nrow(r)) r$FBS else "", ratio = if (nrow(r)) bicim_sayi(r$r, 3) else "", rng = if (nrow(r)) article_ga(r$r_min, r$r_max, 3) else "",
               a1 = isaretli(a[grup == g, d1]), a2 = isaretli(a[grup == g, d2]),
               t1 = isaretli(t1[grup == g, d1]), t2 = isaretli(t1[grup == g, d2]),
               e1 = isaretli(ic[grup == g, d1_eski]), e2 = isaretli(ic[grup == g, d2_yeni]))
  }))
  disp[Group == grup_ad("diger"), fbs := "Residual"]
  setnames(disp, c("Food group", "FAO item", "Ratio", "Range", "1990–2010", "2010–2023", "1990–2010 ", "2010–2023 ", "1990–2010  ", "2010–2023  "))
  ust <- list(degerler = c("", "", "Rescaling ratio, 2010–2013", "Spliced series, three-year ends", "Spliced series, single-year ends", "Within each methodology"), genislik = c(1, 1, 2, 2, 2, 2))
  article_tablo_cikar(disp, ad, baslik, ust = ust, yatay = TRUE, sol = 1:2, kalin = which(disp[[1]] %in% c(ke("tablo", "hayvansal_toplam"), ke("tablo", "bitkisel_toplam"), ke("grup", "toplam"))),
    notlar = c("Ratio, mean of current-methodology to previous-methodology supply (kcal/capita/day, FAO element 664) in the overlap years 2010–2013; range, smallest and largest yearly ratio. Changes in kcal/capita/day.",
               "Spliced series, three-year ends: 1990–1992, 2010–2012 and 2021–2023 (main analysis, Table 1). Single-year ends: 1990, 2010 and 2023. Within each methodology: 1990–2010 from the previous methodology alone (1990–1992 to 2010–2012) and 2010–2023 from the current methodology alone (2010–2012 to 2021–2023), without rescaling; the 2010–2023 column equals the spliced series by construction, because the spliced series uses the current methodology from 2010."))
}

tablo_as_eski <- function(ad, baslik) {
  ana <- TY[senaryo == "ana" & belirleme == "S1"]
  ardl <- ARDL_OZ[senaryo == "ana"]
  gruplar <- list(H1 = c("M1", "M2"), H2 = "M3", H3 = c("M4", "M5", "M6a", "M6b"), H4 = c("M7", "M8", "M9", "M10", "M11", "M12", "M13", "M14"), H5 = c("M15", "M16", "M17"), NK = c("M19", "M20", "NK3", "NK4", "NK5"))
  ardl_yaz <- function(mm) {
    r <- ardl[model == mm]
    if (!nrow(r)) return("")
    if (grepl("^uygulanamaz", r$durum)) return("Not applicable")
    if (!grepl("^kestirildi", r$durum)) return("Not estimable")
    if (!isTRUE(r$esbutunlesme)) return("Not reported^{b}")
    paste0(f3(r$beta_LR), " (", fga(r$beta_LR_alt, r$beta_LR_ust, 3), ")")
  }
  parc <- list()
  for (h in names(gruplar)) {
    sat <- list()
    for (mm in gruplar[[h]]) {
      f <- ana[model == mm & ters == FALSE]; t <- ana[model == mm & ters == TRUE]
      yon <- paste0(paste(vapply(MODELLER[[mm]]$X, ks, ""), collapse = ", "), " → ", ks(MODELLER[[mm]]$Y), kosul_yaz(mm))
      if (!nrow(f)) {
        sat[[length(sat) + 1L]] <- data.table(Model = mm, Direction = yon, T = "", p = "", d = "", MW = "Not estimable", pa = "", pb = "", ph = "", pr = "", b = "")
        next
      }
      s3 <- !is.na(f$d_max_kurali) && f$d_max_kurali != "talimat"
      sat[[length(sat) + 1L]] <- data.table(Model = paste0(mm, if (s3) " (S3)" else ""), Direction = yon, T = as.character(f$T), p = as.character(f$p), d = as.character(f$d_max),
                                            MW = paste0(f2(f$MWALD), " (", f$sd, ")"), pa = fp(f$asimptotik_p), pb = paste0(fp(f$bootstrap_p), if (f$bootstrap_turu == "wild") "^{a}" else ""),
                                            ph = if (is.na(f$holm_p)) "" else fp(f$holm_p), pr = if (nrow(t)) fp(t$bootstrap_p) else "", b = ardl_yaz(mm))
    }
    parc[[length(parc) + 1L]] <- list(baslik = etiketler$hipotez[[h]], veri = rbindlist(sat))
  }
  g <- gruplu(parc)
  setnames(g$disp, c("Model", "Direction", "~{T}", "Lags (~{p})", "~{d}_{max}", "MWALD (df)", "Asymptotic ~{p}", "Bootstrap ~{p}", "Holm-adjusted ~{p}", "Bootstrap ~{p}, reverse", "ARDL β_{LR} (95% CI)"))
  ust <- list(degerler = c("", "", "", "", "", "Toda–Yamamoto, hypothesized direction", "", "Long-run"), genislik = c(1, 1, 1, 1, 1, 4, 1, 1))
  pn <- KOPRU$ozet[1]
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, yatay = TRUE, sol = 1:2, genislik = c(0.65, 1.95, 0.35, 0.45, 0.45, 0.85, 0.8, 0.8, 0.85, 0.9, 1.35),
    birlestir = which(g$disp[[6]] == "Not estimable"), birlestir_j = 6:11,
    notlar = c(sprintf("Annual series, 1990–2023. Toda–Yamamoto: vector autoregressions in levels with ~{p} lags (Schwarz criterion, maximum 3) and ~{d}_{max} untested extra lags, break terms by rule (specification S1); S3, ~{d}_{max} capped at 2 where a series was classified above I(2). MWALD, modified Wald statistic. Bootstrap ~{p}, leveraged residual bootstrap under the null (%s replications). Holm adjustment over the primary family (M1–M5, M7–M10). Reverse, the same test from the outcome to the exposure. X → Y | Z, Z in the model as a conditioning variable.", bicim_sayi(max(ana$B, na.rm = TRUE), 0)),
               "ARDL β_{LR}, long-run coefficient with delta-method 95% CI; not applicable where the dependent series was I(0) or a series was above I(2).",
               sprintf("Age–period panel of calibrated obesity and maternal hypertensive disorders per 1000 live births (M18; %s cells, %s birth cohorts): β = %s (95%% CI %s), wild cluster bootstrap ~{p} = %s.", pn$n, pn$G, f3(pn$beta), fga(pn$ga_alt, pn$ga_ust, 3), fp(pn$p_wild)),
               "^{a} Wild bootstrap with Rademacher weights. ^{b} The bootstrap bounds test does not support a level relationship."))
}

ARTICLE_WPP_YAS <- setNames(YAS_GRUP, gsub("–", "-", YAS_GRUP))

article_dogum <- function(yillar) {
  fa <- fread(file.path(VERI, "wpp_fa5_tr.csv"))[Variant == "Medium" & Time %in% yillar & AgeGrp %in% names(ARTICLE_WPP_YAS)]
  fa <- fa[, .(yil = Time, yas_grup = factor(ARTICLE_WPP_YAS[AgeGrp], levels = YAS_GRUP), dogum = Births * 1000)]
  if (fa[, .N, by = yil][N != 7L, .N] > 0 || !setequal(unique(fa$yil), yillar)) stop("WPP: yaşa göre doğum eksik")
  disi <- fread(file.path(VERI, "wpp_fa5_tr.csv"))[Variant == "Medium" & Time %in% yillar & !AgeGrp %in% names(ARTICLE_WPP_YAS), .(disarida = sum(Births * 1000)), by = .(yil = Time)]
  list(dogum = fa[order(yil, yas_grup)], disarida = disi)
}

ARTICLE_KAL_B <- 5000L

article_kal_cekilis <- function() {
  kal <- KOPRU$kal
  h <- copy(kal$hucre); cp <- kal$capalar
  B <- ARTICLE_KAL_B
  set.seed(TOHUM + 21L)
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
  fark <- max(abs(plogis(apply(dr, 2, quantile, 0.025)) - h$p_kal_alt), abs(plogis(apply(dr, 2, quantile, 0.975)) - h$p_kal_ust))
  if (fark > 1e-12) stop("kalibrasyon çekilişleri kayıtlı aralıkları yeniden üretmedi (fark ", fark, ")")
  list(h = h, dr = dr, fark = fark)
}

article_dogum_obezite <- function(kc, dg) {
  h <- kc$h
  out <- rbindlist(lapply(sort(unique(h$dalga)), function(y) {
    j <- which(h$dalga == y)
    d <- dg[yil == y]
    w <- d$dogum[match(as.character(h$yas_grup[j]), as.character(d$yas_grup))]
    if (anyNA(w)) stop("doğum ağırlığı eşleşmedi: ", y)
    w <- w / sum(w)
    cek <- as.vector(plogis(kc$dr[, j, drop = FALSE]) %*% w)
    oz <- sum(h$obez[j] * w)
    oz_se <- sqrt(sum((w * h$se.obez[j])^2))
    data.table(dalga = y, kal = 100 * sum(h$p_kal[j] * w), kal_alt = 100 * quantile(cek, 0.025, names = FALSE), kal_ust = 100 * quantile(cek, 0.975, names = FALSE),
               oz = 100 * oz, oz_alt = 100 * (oz - qnorm(0.975) * oz_se), oz_ust = 100 * (oz + qnorm(0.975) * oz_se), dogum_1549 = sum(d$dogum))
  }))
  std <- KOPRU$kal$std[, .(dalga, kal_std = 100 * obez_std_kal, kal_std_alt = 100 * alt, kal_std_ust = 100 * ust)]
  merge(out, std, by = "dalga")
}

ARTICLE_AYRISTIRMA <- list(c(2008L, 2025L), c(2014L, 2025L), c(2022L, 2025L), c(2008L, 2022L))

article_ayristirma <- function(kc, dg, donemler = ARTICLE_AYRISTIRMA) {
  h <- kc$h
  pay <- function(y) {
    j <- which(h$dalga == y); d <- dg[yil == y]
    w <- d$dogum[match(as.character(h$yas_grup[j]), as.character(d$yas_grup))]
    if (anyNA(w) || length(j) != 7L) stop("ayrıştırma: doğum ağırlığı eşleşmedi: ", y)
    list(j = j, c = w / sum(w), ag = as.character(h$yas_grup[j]))
  }
  rbindlist(lapply(donemler, function(dn) {
    a1 <- pay(dn[1]); a2 <- pay(dn[2])
    if (!identical(a1$ag, a2$ag)) stop("ayrıştırma: yaş grupları eşleşmedi")
    r1 <- h$p_kal[a1$j]; r2 <- h$p_kal[a2$j]
    nokta <- 100 * c(sum(a2$c * r2) - sum(a1$c * r1), sum((a2$c - a1$c) * (r1 + r2) / 2), sum((r2 - r1) * (a1$c + a2$c) / 2))
    if (abs(nokta[1] - nokta[2] - nokta[3]) > 1e-10) stop("ayrıştırma: bileşenler toplamı vermedi")
    P1 <- plogis(kc$dr[, a1$j, drop = FALSE]); P2 <- plogis(kc$dr[, a2$j, drop = FALSE])
    cek <- 100 * cbind(P2 %*% a2$c - P1 %*% a1$c, (P1 + P2) %*% ((a2$c - a1$c) / 2), (P2 - P1) %*% ((a1$c + a2$c) / 2))
    data.table(bas = dn[1], son = dn[2], bilesen = c("toplam", "yas_dagilimi", "yasa_ozgu"), est = nokta,
               alt = apply(cek, 2, quantile, 0.025, names = FALSE), ust = apply(cek, 2, quantile, 0.975, names = FALSE),
               bas_deger = 100 * sum(a1$c * r1), son_deger = 100 * sum(a2$c * r2))
  }))
}

ARTICLE_YAS_OZGU_YIL <- c(2008L, 2014L, 2019L, 2022L, 2025L)

article_yas_ozgu <- function(kc, dg, yillar = ARTICLE_YAS_OZGU_YIL) {
  h <- kc$h[dalga %in% yillar, .(dalga, yas_grup = as.character(yas_grup), p = 100 * p_kal, alt = 100 * p_kal_alt, ust = 100 * p_kal_ust, oz = 100 * obez, n)]
  d <- dg[yil %in% yillar][, .(dalga = yil, yas_grup = as.character(yas_grup), dogum_payi = 100 * dogum / sum(dogum)), by = yil][, yil := NULL]
  r <- merge(h, d, by = c("dalga", "yas_grup"))
  if (nrow(r) != 7L * length(yillar)) stop("yaşa özgü tablo eksik")
  r[, isaret := fifelse(n < 20L, "gizli", fifelse(n <= 50L, "işaretli", ""))]
  if (any(r$isaret == "gizli")) stop("yaşa özgü obezite: n < 20 hücre var")
  r[, yas_grup := factor(yas_grup, levels = YAS_GRUP)][order(dalga, yas_grup)]
}

ARTICLE_BK_YIL <- c(2019L, 2022L, 2025L)

article_boy_kilo <- function(yillar = ARTICLE_BK_YIL) {
  t <- readRDS(file.path(VERI, "tsa_kadin_1549.rds"))[dalga %in% yillar]
  t[, eksik := eksik_boy | eksik_kilo]
  t[, aralik_disi := !eksik & !gecerli]
  ozet <- function(x, grup) {
    e <- x[, .(n = .N, eksik_n = sum(eksik), aralik_disi_n = sum(aralik_disi))]
    xg <- x[gecerli == TRUE]
    ds <- svydesign(ids = ~hane, weights = ~w, data = xg)
    s <- svymean(~boy + kilo + bki + obez, ds)
    cbind(data.table(grup = grup), e, data.table(n_gecerli = nrow(xg), boy = coef(s)[["boy"]], boy_se = SE(s)[["boy"]], kilo = coef(s)[["kilo"]], kilo_se = SE(s)[["kilo"]],
                                                   bki = coef(s)[["bki"]], bki_se = SE(s)[["bki"]], obez = 100 * coef(s)[["obez"]], obez_se = 100 * SE(s)[["obez"]]))
  }
  r <- rbindlist(lapply(yillar, function(y) {
    x <- t[dalga == y]
    rbind(rbindlist(lapply(YAS_GRUP, function(a) ozet(x[yas_grup == a], a))), ozet(x, "15–49"))[, dalga := y]
  }))
  r[, `:=`(eksik_pay = 100 * eksik_n / n, aralik_disi_pay = 100 * aralik_disi_n / n)]
  r[, eksik_gizli := eksik_n < 20L]
  r[, aralik_gizli := aralik_disi_n < 20L]
  if (any(r$n_gecerli < 20L)) stop("boy-kilo: n < 20 hücre var")
  setcolorder(r, c("dalga", "grup"))
  fk <- merge(r[dalga == 2022L, .(grup, k1 = kilo, ks1 = kilo_se, b1 = boy, bs1 = boy_se, o1 = obez, os1 = obez_se)],
              r[dalga == 2025L, .(grup, k2 = kilo, ks2 = kilo_se, b2 = boy, bs2 = boy_se, o2 = obez, os2 = obez_se)], by = "grup")
  fk <- fk[, .(grup, kilo_fark = k2 - k1, kilo_fark_se = sqrt(ks1^2 + ks2^2), boy_fark = b2 - b1, boy_fark_se = sqrt(bs1^2 + bs2^2), obez_fark = o2 - o1, obez_fark_se = sqrt(os1^2 + os2^2))]
  list(ozet = r, fark_2022_2025 = fk[match(c(YAS_GRUP, "15–49"), grup)])
}

article_boy_kilo_yaz <- function(BK) {
  o <- copy(BK$ozet)
  o[eksik_gizli == TRUE, `:=`(eksik_n = NA_integer_, eksik_pay = NA_real_)]
  o[aralik_gizli == TRUE, `:=`(aralik_disi_n = NA_integer_, aralik_disi_pay = NA_real_)]
  o[, `:=`(eksik = fifelse(eksik_gizli, "<20", sprintf("%.1f", eksik_pay)), aralik_disi = fifelse(aralik_gizli, "<20", sprintf("%.1f", aralik_disi_pay)))]
  out <- o[, .(dalga, yas_grup = grup, n_kadin = n, eksik_boy_kilo_yuzde = eksik, aralik_disi_yuzde = aralik_disi,
               boy_cm = round(boy, 2), boy_se = round(boy_se, 3), kilo_kg = round(kilo, 2), kilo_se = round(kilo_se, 3), bki = round(bki, 2), bki_se = round(bki_se, 3),
               obez_oz_yuzde = round(obez, 2), obez_oz_se = round(obez_se, 3))]
  fwrite(out, file.path(ARTICLE_SONUC, "boy_kilo_2019_2025.csv"), bom = TRUE)
  cat(paste0("\"", c("Türkiye Health Survey, women aged 15–49 years. Self-reported height and weight; weighted means among valid records (height 130–200 cm, weight 30–200 kg, body mass index 12–60 kg/m²); obesity, self-reported body mass index of 30 kg/m² or more. Missing: height or weight not given (codes 998, 999 or blank). <20, fewer than 20 women; not shown.",
                     "Standard errors account for clustering of women within households."), "\""), file = file.path(ARTICLE_SONUC, "boy_kilo_2019_2025.csv"), sep = "\n", append = TRUE)
  invisible(out)
}

ARTICLE_TSA_YIL <- c(2014L, 2016L, 2019L, 2022L, 2025L)
ARTICLE_SIKLIK <- c("her_gun", "h4_6", "h1_3", "h_az", "hic")
ARTICLE_SURE_ALT <- c(10, 30, 60, 120, 180)
ARTICLE_GELIR_KAPSAM <- 0.80

siklik_esle <- function(x, y) match(trimws(x), if (y >= 2022L) c("7", "3", "4", "5", "6") else c("1", "2", "3", "4", "5"))
sure_esle <- function(x, y) match(trimws(x), if (y >= 2022L) c("9", "12", "8", "10", "11") else c("1", "2", "3", "4", "5"))
gun_esle <- function(x) {
  g <- as.integer(sayiya(x))
  g[!is.na(g) & (g < 0L | g > 7L)] <- NA_integer_
  g
}

article_tsa_dalga <- function(y) {
  d <- TSA_DALGA[dalga == y]
  f <- file.path(TSA_KLASOR, d$dosya)
  if (md5_dosya(f) != d$md5) stop(y, ": md5 değişmiş")
  bas <- readLines(f, n = 1L, warn = FALSE)
  ayrac <- if (lengths(regmatches(bas, gregexpr(";", bas))) > lengths(regmatches(bas, gregexpr(",", bas)))) ";" else ","
  ad <- sub("^\ufeff", "", strsplit(bas, ayrac, fixed = TRUE)[[1]])
  AD <- toupper(ad)
  gelir <- if (y <= 2016L) "HANE_GELIR" else "HANE_GELIR_GRUP"
  spor <- if (y == 2014L) "SPOR_ZAMAN" else c("SPOR_ZAMAN_SAAT", "SPOR_ZAMAN_DAK")
  ek <- c(if (y >= 2019L) "LIMONATA_KOLA", if (y == 2025L) c("KIRMIZI_ET", "ISLENMIS_ET"))
  gerek <- c(d$cins, d$yas, d$egitim, "FERTFAKTOR", "HANE", "MEYVE_YEMESIKLIK", "SEBZE_SALATA_YEMESIKLIK", gelir,
             "YURUME_10DAK_GUN", "YURUME_ZAMAN", "BISIKLET_GUN", "BISIKLET_ZAMAN", "SPOR_GUN", spor, ek)
  if (!all(gerek %in% AD)) stop(y, ": eksik sütun: ", paste(setdiff(gerek, AD), collapse = ", "))
  x <- fread(f, sep = ayrac, select = ad[match(gerek, AD)], colClasses = "character", encoding = "Latin-1", na.strings = c("", "NA"), showProgress = FALSE)
  setnames(x, toupper(names(x)))
  x[, gelir_ham := trimws(get(gelir))]
  hg <- x[!is.na(gelir_ham), .(gelir_tekil = uniqueN(gelir_ham), gelir_ham = gelir_ham[1]), by = HANE]
  if (hg[gelir_tekil > 1L, .N] > 0L) stop(y, ": hane içinde birden çok gelir değeri")
  if (y == 2019L) {
    g2 <- article_gelir_2019_tr()
    k <- merge(hg, g2, by = "HANE", suffixes = c("_en", "_tr"))
    if (nrow(k) != nrow(hg) || any(k$gelir_ham_en != k$gelir_ham_tr)) stop("2019: İngilizce dosyadaki gelir değerleri Türkçe dosyayla tutmuyor")
    hg <- g2
  }
  v <- x[get(d$cins) == "2"]
  v[, yas := as.integer(sayiya(get(d$yas)))]
  v <- v[!is.na(yas) & yas >= 15L & yas <= 49L]
  v[, gelir_ham := NULL]
  v <- merge(v, hg[, .(HANE, gelir_ham)], by = "HANE", all.x = TRUE, sort = FALSE)
  e <- EGITIM_ESLEME[dalga == y]
  out <- data.table(dalga = y, yas = v$yas, yas_grup = factor(YAS_GRUP[pmin(7L, (v$yas - 15L) %/% 5L + 1L)], levels = YAS_GRUP),
                    egitim3 = e$duzey[match(trimws(v[[d$egitim]]), e$kod)], w = sayiya(v$FERTFAKTOR), hane = v$HANE,
                    sebze_s = siklik_esle(v$SEBZE_SALATA_YEMESIKLIK, y), meyve_s = siklik_esle(v$MEYVE_YEMESIKLIK, y),
                    gelir_grup = as.integer(sayiya(v$gelir_ham)),
                    yurume_gun = gun_esle(v$YURUME_10DAK_GUN), yurume_sure = sure_esle(v$YURUME_ZAMAN, y),
                    bisiklet_gun = gun_esle(v$BISIKLET_GUN), bisiklet_sure = sure_esle(v$BISIKLET_ZAMAN, y),
                    spor_gun = gun_esle(v$SPOR_GUN))
  out[, spor_dk := if (y == 2014L) sayiya(v$SPOR_ZAMAN) else 60 * sayiya(v$SPOR_ZAMAN_SAAT) + sayiya(v$SPOR_ZAMAN_DAK)]
  out[, icecek_s := if (y >= 2019L) siklik_esle(v$LIMONATA_KOLA, y) else NA_integer_]
  out[, kirmizi_s := if (y == 2025L) siklik_esle(v$KIRMIZI_ET, y) else NA_integer_]
  out[, islenmis_s := if (y == 2025L) siklik_esle(v$ISLENMIS_ET, y) else NA_integer_]
  bilgi <- data.table(dalga = y, n = nrow(out), hane_sayisi = uniqueN(x$HANE), gelir_degisken = gelir, gelir_grup_sayisi = max(out$gelir_grup, na.rm = TRUE),
                      gelir_kapsam = mean(!is.na(out$gelir_grup)), egitim_eslenmeyen = sum(is.na(out$egitim3)),
                      sebze_eksik = sum(is.na(out$sebze_s)), meyve_eksik = sum(is.na(out$meyve_s)),
                      yurume_sure_tutarsiz = out[, sum((yurume_gun > 0L) != !is.na(yurume_sure), na.rm = TRUE)],
                      bisiklet_sure_tutarsiz = out[, sum((bisiklet_gun > 0L) != !is.na(bisiklet_sure), na.rm = TRUE)],
                      spor_sure_tutarsiz = out[, sum((spor_gun > 0L) != !is.na(spor_dk), na.rm = TRUE)],
                      spor_dk_sifir = out[spor_gun > 0L, sum(spor_dk <= 0, na.rm = TRUE)])
  list(veri = out, bilgi = bilgi)
}

ARTICLE_TSA2019_TR <- list(dosya = "Sağlık_2019/turkce/TSA_2019_MIKROVERI (2).csv", md5 = "967e4829e3b27ea7b4f6af5357ac7abf")

article_gelir_2019_tr <- function() {
  f <- file.path(TSA_KLASOR, ARTICLE_TSA2019_TR$dosya)
  if (md5_dosya(f) != ARTICLE_TSA2019_TR$md5) stop("2019 Türkçe dosyanın md5'i değişmiş")
  ad <- toupper(sub("^\ufeff", "", strsplit(readLines(f, n = 1L, warn = FALSE), ",", fixed = TRUE)[[1]]))
  x <- fread(f, sep = ",", select = match(c("HANE", "HANE_GELIR_GRUP"), ad), colClasses = "character", na.strings = c("", "NA"), showProgress = FALSE)
  setnames(x, c("HANE", "gelir_ham"))
  x[, gelir_ham := trimws(gelir_ham)]
  g <- x[!is.na(gelir_ham), .(gelir_tekil = uniqueN(gelir_ham), gelir_ham = gelir_ham[1]), by = HANE]
  if (g[gelir_tekil > 1L, .N] > 0L) stop("2019 Türkçe dosya: hane içinde birden çok gelir değeri")
  g[, .(HANE, gelir_tekil, gelir_ham)]
}

article_tsa_oku <- function() {
  anahtar <- list(TSA_DALGA[dalga %in% ARTICLE_TSA_YIL], EGITIM_ESLEME, ARTICLE_SURE_ALT, ARTICLE_TSA2019_TR, "article_v3",
                  lapply(list(article_tsa_dalga, article_gelir_2019_tr, siklik_esle, sure_esle, gun_esle), function(f) paste(deparse(f), collapse = "\n")))
  t <- onbellek("article_tsa", anahtar, {
    p <- lapply(ARTICLE_TSA_YIL, article_tsa_dalga)
    list(veri = rbindlist(lapply(p, `[[`, "veri")), bilgi = rbindlist(lapply(p, `[[`, "bilgi")))
  })
  v <- t$veri
  v[, sebze_gunluk := as.integer(sebze_s == 1L)]
  v[, meyve_gunluk := as.integer(meyve_s == 1L)]
  v[spor_gun == 0L, spor_dk := 0]
  v[, yurume_dk := fifelse(yurume_gun == 0L, 0, yurume_gun * ARTICLE_SURE_ALT[yurume_sure])]
  v[, bisiklet_dk := fifelse(bisiklet_gun == 0L, 0, bisiklet_gun * ARTICLE_SURE_ALT[bisiklet_sure])]
  v[, `:=`(yurume5 = as.integer(yurume_gun >= 5L), bisiklet_var = as.integer(bisiklet_gun >= 1L), spor_var = as.integer(spor_gun >= 1L),
           aerobik150 = as.integer(yurume_dk + bisiklet_dk + spor_dk >= 150))]
  v[, gelir_ridit := NA_real_]
  for (y in ARTICLE_TSA_YIL) {
    g <- v[dalga == y & !is.na(gelir_grup), .(p = sum(w)), keyby = gelir_grup]
    g[, p := p / sum(p)]
    g[, r := cumsum(p) - p / 2]
    v[dalga == y, gelir_ridit := g$r[match(gelir_grup, g$gelir_grup)]]
  }
  v[, yil := factor(dalga, levels = ARTICLE_TSA_YIL)]
  v[, egt := factor(egitim3, levels = 1:3)]
  v[, hid := paste(dalga, hane, sep = "_")]
  fk <- file.path(VERI, "tsa_article_1549.rds")
  if (!file.exists(fk) || !identical(setDT(readRDS(fk)), v)) saveRDS(v, fk)
  list(veri = v, bilgi = t$bilgi)
}

article_tasarim <- function(v) svydesign(ids = ~hid, strata = ~dalga, weights = ~w, data = v, nest = TRUE)

article_kapi_tsa <- function(v) {
  bek <- data.table(dalga = ARTICLE_TSA_YIL, sebze = c(61.7, 62.1, 57.4, 41.8, 33.0), meyve = c(46.4, 50.8, 45.0, 35.2, 26.9), n = c(6826L, 6039L, 5836L, 7486L, 6917L))
  bul <- v[, .(sebze = round(100 * weighted.mean(sebze_gunluk, w), 1), meyve = round(100 * weighted.mean(meyve_gunluk, w), 1), n = .N), keyby = dalga]
  k <- merge(bek, bul, by = "dalga", suffixes = c("_bek", "_bul"))
  k[, gecti := abs(sebze_bek - sebze_bul) < 0.051 & abs(meyve_bek - meyve_bul) < 0.051 & n_bek == n_bul]
  if (!all(k$gecti)) stop("Aşama 0 kapısı (TSA) tutmadı")
  k
}

article_std_ortalama <- function(ds, formul) {
  m <- svymean(formul, svystandardize(ds, by = ~yas_grup, over = ~1, population = WHO_STD), na.rm = TRUE)
  data.table(oge = names(coef(m)), p = unname(coef(m)), se = unname(SE(m)))
}

article_dagilim <- function(v) {
  out <- list()
  for (bes in c("sebze", "meyve")) {
    for (y in ARTICLE_TSA_YIL) {
      vi <- v[dalga == y]
      vi[, kat := factor(ARTICLE_SIKLIK[get(paste0(bes, "_s"))], levels = ARTICLE_SIKLIK)]
      ds <- svydesign(ids = ~hane, weights = ~w, data = vi)
      s <- article_std_ortalama(ds, ~kat)
      s[, `:=`(besin = bes, dalga = y, kat = sub("^kat", "", oge), n_kat = as.integer(table(vi$kat)[sub("^kat", "", oge)]), n = nrow(vi))]
      out[[length(out) + 1L]] <- s[, .(besin, dalga, kat, p, se, n_kat, n)]
    }
  }
  d <- rbindlist(out)
  d[, isaret := fifelse(n_kat < 20L, "gizli", fifelse(n_kat <= 50L, "işaretli", ""))]
  fark <- function(a, b) {
    x <- merge(d[dalga == a, .(besin, kat, p1 = p, se1 = se)], d[dalga == b, .(besin, kat, p2 = p, se2 = se)], by = c("besin", "kat"))
    x[, .(besin, kat, donem = paste0(a, "_", b), fark = p2 - p1, se = sqrt(se1^2 + se2^2))]
  }
  f <- rbind(fark(2014L, 2025L), fark(2019L, 2025L), fark(2014L, 2016L), fark(2016L, 2019L), fark(2019L, 2022L), fark(2022L, 2025L), fark(2014L, 2019L))
  f[, `:=`(alt = fark - qnorm(0.975) * se, ust = fark + qnorm(0.975) * se)]
  list(dagilim = d, fark = f)
}

article_std_p <- function(m, izgara) {
  b <- coef(m)
  if (anyNA(b)) stop("modelde tahmin edilemeyen katsayı var")
  tt <- delete.response(terms(m))
  yg <- m$xlevels$yas_grup
  om <- WHO_STD[yg] / sum(WHO_STD[yg])
  P <- numeric(nrow(izgara)); G <- matrix(0, nrow(izgara), length(b))
  for (a in seq_along(yg)) {
    nd <- copy(izgara)[, yas_grup := factor(yg[a], levels = yg)]
    X <- model.matrix(tt, model.frame(tt, nd, xlev = m$xlevels))
    if (!identical(colnames(X), names(b))) stop("model matrisi sütunları katsayılarla eşleşmedi")
    p <- plogis(drop(X %*% b))
    P <- P + om[a] * p
    G <- G + om[a] * (p * (1 - p)) * X
  }
  list(p = P, G = G, V = vcov(m), izgara = izgara)
}

article_kontrast <- function(s, L, ad) {
  L <- matrix(L, ncol = length(s$p))
  est <- drop(L %*% s$p)
  se <- sqrt(diag(L %*% s$G %*% s$V %*% t(s$G) %*% t(L)))
  data.table(ad = ad, est = est, se = se, alt = est - qnorm(0.975) * se, ust = est + qnorm(0.975) * se, p = 2 * pnorm(-abs(est / se)))
}

article_oran_kontrast <- function(s, L, ad) {
  L <- matrix(L, ncol = length(s$p))
  est <- drop(L %*% log(s$p))
  Lp <- sweep(L, 2, s$p, "/")
  se <- sqrt(diag(Lp %*% s$G %*% s$V %*% t(s$G) %*% t(Lp)))
  data.table(ad = ad, est = exp(est), alt = exp(est - qnorm(0.975) * se), ust = exp(est + qnorm(0.975) * se), p = 2 * pnorm(-abs(est / se)))
}

ARTICLE_DONEM <- list(list(a = 2014L, b = 2025L, ek = ""), list(a = 2019L, b = 2025L, ek = "19"))

article_wald_L <- function(m, L) {
  b <- drop(L %*% coef(m)); V <- L %*% vcov(m) %*% t(L); q <- nrow(L)
  Fs <- drop(crossprod(b, solve(V, b))) / q
  data.table(F = Fs, df1 = q, df2 = m$df.residual, p = pf(Fs, q, m$df.residual, lower.tail = FALSE))
}

article_wald_donem <- function(m, terim, wt, ref, yillar) {
  cf <- names(coef(m))
  tum <- grep(paste0("^yil[0-9]+:", terim), cf)
  Tm <- matrix(0, length(tum), length(cf)); Tm[cbind(seq_along(tum), tum)] <- 1
  w0 <- article_wald_L(m, Tm)
  if (abs(w0$F - unname(wt$Ftest)) > 1e-8 * max(1, abs(w0$F)) || w0$df2 != wt$ddf || w0$df1 != wt$df) stop("elle Wald testi regTermTest sonucunu yeniden üretmedi: ", terim)
  ekler <- unique(sub("^yil[0-9]+:", "", cf[tum]))
  L <- do.call(rbind, lapply(yillar, function(y) do.call(rbind, lapply(ekler, function(e) {
    r <- numeric(length(cf)); r[match(paste0("yil", y, ":", e), cf)] <- 1; r[match(paste0("yil", ref, ":", e), cf)] <- -1; r
  }))))
  article_wald_L(m, L)
}

article_model_egitim <- function(v, yaslar = YAS_GRUP) {
  vv <- v[!is.na(egt) & yas_grup %in% yaslar]
  vv[, yas_grup := factor(as.character(yas_grup), levels = yaslar)]
  ds <- article_tasarim(vv)
  out <- list()
  for (bes in c("sebze", "meyve")) {
    m <- svyglm(as.formula(paste0(bes, "_gunluk ~ yil * egt + yas_grup")), design = ds, family = quasibinomial())
    wt <- regTermTest(m, ~yil:egt, method = "Wald")
    iz <- CJ(yil = factor(ARTICLE_TSA_YIL, levels = ARTICLE_TSA_YIL), egt = factor(1:3, levels = 1:3))
    s <- article_std_p(m, iz)
    tah <- cbind(iz, article_kontrast(s, diag(nrow(iz)), "p")[, .(est, se, alt, ust)])
    k <- function(y, e) which(iz$yil == y & iz$egt == e)
    deg <- rbindlist(lapply(ARTICLE_DONEM, function(dn) rbindlist(lapply(1:3, function(e) {
      L <- numeric(nrow(iz)); L[k(dn$b, e)] <- 1; L[k(dn$a, e)] <- -1
      article_kontrast(s, L, paste0("degisim", dn$ek, "_e", e))
    }))))
    fk <- rbindlist(lapply(ARTICLE_DONEM, function(dn) rbindlist(lapply(2:3, function(e) {
      L <- numeric(nrow(iz)); L[k(dn$b, e)] <- 1; L[k(dn$a, e)] <- -1; L[k(dn$b, 1)] <- L[k(dn$b, 1)] - 1; L[k(dn$a, 1)] <- L[k(dn$a, 1)] + 1
      article_kontrast(s, L, paste0("fark", dn$ek, "_e", e, "_e1"))
    }))))
    oo <- rbindlist(lapply(ARTICLE_DONEM, function(dn) {
      L <- numeric(nrow(iz)); L[k(dn$b, 3)] <- 1; L[k(dn$b, 1)] <- -1; L[k(dn$a, 3)] <- -1; L[k(dn$a, 1)] <- 1
      article_oran_kontrast(s, L, paste0("oran", dn$ek, "_e3_e1"))
    }))
    out[[bes]] <- list(tahmin = tah, degisim = deg, fark = fk, oran = oo, wald = data.table(F = unname(wt$Ftest), df1 = wt$df, df2 = wt$ddf, p = unname(wt$p)),
                       wald19 = article_wald_donem(m, "egt", wt, 2019L, c(2022L, 2025L)),
                       n = nrow(m$model), egitim_dagilim = vv[, .(n = .N, pay = sum(w)), by = .(dalga, egt)][, pay := pay / sum(pay), by = dalga][])
  }
  out
}

article_tasarim_egitim <- function(v, yaslar = YAS_GRUP[3:7]) {
  out <- list()
  for (y in ARTICLE_TSA_YIL) {
    vi <- v[dalga == y & !is.na(egt) & yas_grup %in% yaslar]
    vi[, yas_grup := factor(as.character(yas_grup), levels = yaslar)]
    ds <- svydesign(ids = ~hane, weights = ~w, data = vi)
    for (e in 1:3) {
      dse <- subset(ds, egt == e)
      s <- svymean(~sebze_gunluk + meyve_gunluk, svystandardize(dse, by = ~yas_grup, over = ~1, population = WHO_STD[yaslar]), na.rm = TRUE)
      s <- data.table(oge = names(coef(s)), p = unname(coef(s)), se = unname(SE(s)))
      out[[length(out) + 1L]] <- s[, .(dalga = y, egt = e, besin = sub("_gunluk$", "", oge), p, se, n = vi[egt == e, .N])]
    }
  }
  rbindlist(out)
}

article_model_gelir <- function(v) {
  kap <- v[, .(kapsam = mean(!is.na(gelir_ridit))), by = dalga]
  yillar <- kap[kapsam >= ARTICLE_GELIR_KAPSAM, dalga]
  vv <- v[dalga %in% yillar & !is.na(gelir_ridit)]
  vv[, yil := factor(dalga, levels = yillar)]
  ds <- article_tasarim(vv)
  r <- c(alt = 1 / 6, orta = 1 / 2, ust = 5 / 6)
  out <- list(yillar = yillar, kapsam = kap)
  for (bes in c("sebze", "meyve")) {
    m <- svyglm(as.formula(paste0(bes, "_gunluk ~ yil * gelir_ridit + yas_grup")), design = ds, family = quasibinomial())
    wt <- regTermTest(m, ~yil:gelir_ridit, method = "Wald")
    iz <- CJ(yil = factor(yillar, levels = yillar), gelir_ridit = unname(r))
    iz[, uc := names(r)[match(gelir_ridit, r)]]
    s <- article_std_p(m, iz[, .(yil, gelir_ridit)])
    tah <- cbind(iz, article_kontrast(s, diag(nrow(iz)), "p")[, .(est, se, alt, ust)])
    k <- function(y, u) which(iz$yil == y & iz$uc == u)
    donem <- Filter(function(dn) all(c(dn$a, dn$b) %in% yillar), ARTICLE_DONEM)
    deg <- rbindlist(lapply(donem, function(dn) rbindlist(lapply(names(r), function(u) {
      L <- numeric(nrow(iz)); L[k(dn$b, u)] <- 1; L[k(dn$a, u)] <- -1
      article_kontrast(s, L, paste0("degisim", dn$ek, "_", u))
    }))))
    fk <- rbindlist(lapply(donem, function(dn) rbindlist(lapply(c("orta", "ust"), function(u) {
      L <- numeric(nrow(iz)); L[k(dn$b, u)] <- 1; L[k(dn$a, u)] <- -1; L[k(dn$b, "alt")] <- L[k(dn$b, "alt")] - 1; L[k(dn$a, "alt")] <- L[k(dn$a, "alt")] + 1
      article_kontrast(s, L, paste0("fark", dn$ek, "_", u, "_alt"))
    }))))
    oo <- rbindlist(lapply(donem, function(dn) {
      L <- numeric(nrow(iz)); L[k(dn$b, "ust")] <- 1; L[k(dn$b, "alt")] <- -1; L[k(dn$a, "ust")] <- -1; L[k(dn$a, "alt")] <- 1
      article_oran_kontrast(s, L, paste0("oran", dn$ek, "_ust_alt"))
    }))
    w19 <- if (all(c(2019L, 2022L, 2025L) %in% yillar)) article_wald_donem(m, "gelir_ridit", wt, 2019L, c(2022L, 2025L)) else NULL
    out[[bes]] <- list(tahmin = tah, degisim = deg, fark = fk, oran = oo, wald = data.table(F = unname(wt$Ftest), df1 = wt$df, df2 = wt$ddf, p = unname(wt$p)), wald19 = w19, n = nrow(m$model))
  }
  out
}

article_yas <- function(v) {
  out <- list()
  for (y in ARTICLE_TSA_YIL) {
    ds <- svydesign(ids = ~hane, weights = ~w, data = v[dalga == y])
    a <- as.data.table(svyby(~sebze_gunluk + meyve_gunluk, ~yas_grup, ds, svymean, vartype = "se"))
    setnames(a, c("yas_grup", "sebze", "meyve", "se_sebze", "se_meyve"))
    a <- merge(a, v[dalga == y, .(n = .N), by = yas_grup], by = "yas_grup")
    out[[length(out) + 1L]] <- a[, dalga := y]
  }
  a <- rbindlist(out)
  a[, isaret := fifelse(n < 20L, "gizli", fifelse(n <= 50L, "işaretli", ""))]
  a[n < 20L, `:=`(sebze = NA_real_, meyve = NA_real_)]
  f <- merge(a[dalga == 2014L, .(yas_grup, s1 = sebze, ss1 = se_sebze, m1 = meyve, sm1 = se_meyve)], a[dalga == 2025L, .(yas_grup, s2 = sebze, ss2 = se_sebze, m2 = meyve, sm2 = se_meyve)], by = "yas_grup")
  f[, `:=`(sebze_fark = s2 - s1, sebze_fark_se = sqrt(ss1^2 + ss2^2), meyve_fark = m2 - m1, meyve_fark_se = sqrt(sm1^2 + sm2^2))]
  list(yas = a, fark = f[, .(yas_grup, sebze_fark, sebze_fark_se, meyve_fark, meyve_fark_se)])
}

article_icecek_et <- function(v) {
  out <- list()
  for (deg in c("icecek", "kirmizi", "islenmis")) {
    for (y in ARTICLE_TSA_YIL) {
      vi <- v[dalga == y & !is.na(get(paste0(deg, "_s")))]
      if (!nrow(vi)) next
      vi[, `:=`(gunluk = as.integer(get(paste0(deg, "_s")) == 1L), haftalik = as.integer(get(paste0(deg, "_s")) <= 3L))]
      ds <- svydesign(ids = ~hane, weights = ~w, data = vi)
      s <- article_std_ortalama(ds, ~gunluk + haftalik)
      out[[length(out) + 1L]] <- s[, .(degisken = deg, dalga = y, gosterge = oge, p, se, n = nrow(vi), n_olay = c(sum(vi$gunluk), sum(vi$haftalik)))]
    }
  }
  r <- rbindlist(out)
  r[, isaret := fifelse(n_olay < 20L, "gizli", fifelse(n_olay <= 50L, "işaretli", ""))]
  r
}

article_fiziksel <- function(v) {
  out <- list()
  for (y in ARTICLE_TSA_YIL) {
    ds <- svydesign(ids = ~hane, weights = ~w, data = v[dalga == y])
    s <- article_std_ortalama(ds, ~yurume5 + bisiklet_var + spor_var + aerobik150)
    s[, `:=`(dalga = y, n = v[dalga == y, .N])]
    sp <- v[dalga == y & spor_gun > 0L, .(spor_dk_medyan = as.numeric(svyquantile(~spor_dk, svydesign(ids = ~hane, weights = ~w, data = .SD), 0.5)[[1]][1]), n_spor = .N)]
    out[[length(out) + 1L]] <- cbind(s, sp)
  }
  rbindlist(out)
}

article_dogum_tuketim <- function(v, dg) {
  out <- list()
  for (y in ARTICLE_TSA_YIL) {
    ds <- svydesign(ids = ~hane, weights = ~w, data = v[dalga == y])
    a <- svyby(~sebze_gunluk + meyve_gunluk, ~yas_grup, ds, svymean, covmat = TRUE)
    d <- dg[yil == y]
    om <- d$dogum[match(as.character(a$yas_grup), as.character(d$yas_grup))]
    om <- om / sum(om)
    na <- length(om)
    Ls <- list(sebze = c(om, rep(0, na)), meyve = c(rep(0, na), om))
    cf <- coef(a)
    ord <- c(grep("sebze", names(cf)), grep("meyve", names(cf)))
    for (bes in names(Ls)) {
      L <- numeric(length(cf)); L[ord] <- Ls[[bes]]
      k <- svycontrast(a, L)
      out[[length(out) + 1L]] <- data.table(dalga = y, besin = bes, p = 100 * coef(k)[[1]], se = 100 * SE(k)[[1]])
    }
  }
  r <- rbindlist(out)
  r[, `:=`(alt = p - qnorm(0.975) * se, ust = p + qnorm(0.975) * se)]
  r
}

ARTICLE_EGT_AD <- c("Primary or less", "Secondary", "Higher")
ARTICLE_GELIR_AD <- c(alt = "Bottom-third midpoint", orta = "Median", ust = "Top-third midpoint")
ARTICLE_SIKLIK_AD <- c(her_gun = "Every day", h4_6 = "4–6 times a week", h1_3 = "1–3 times a week", h_az = "Less than once a week", hic = "Never")
ARTICLE_BESIN_AD <- c(sebze = "Vegetables or salad", meyve = "Fruit")

yuzde <- function(x, d = 1) bicim_sayi(100 * x, d)
article_ga <- function(a, b, d = 2) bicim_ga(round(a, d) + 0, round(b, d) + 0, d)
pp_ga <- function(est, alt, ust, d = 1) paste0(isaretli(100 * est, d), " (", article_ga(100 * alt, 100 * ust, d), ")")

article_gelir_notu <- function(MG) {
  dis <- setdiff(ARTICLE_TSA_YIL, MG$yillar)
  paste0(if (2019L %in% MG$yillar) " For 2019, household income is taken from the Turkish-language release of the microdata, which records it for every household member." else "",
         if (length(dis)) sprintf(" Not available: %s, when household income was recorded for fewer than %s%% of women.", paste(dis, collapse = ", "), bicim_sayi(100 * ARTICLE_GELIR_KAPSAM, 0)) else "")
}

ARTICLE_STD_NOT <- "Percentages are age-standardized to the WHO world standard population for ages 15–49 years (seven five-year groups) and weighted with the survey's person weights; 95% CIs account for clustering of women within households."

article_pw <- function(w) { v <- bicim_p(w$p); if (startsWith(v, "<")) paste0("~{p} < ", substring(v, 2)) else paste0("~{p} = ", v) }

tablo_a_egitim_gelir <- function(D, ME, MG, ad, baslik) {
  if (!all(c(2014L, 2019L, 2025L) %in% MG$yillar)) stop("Table 2: gelir modelinde 2014, 2019 ve 2025 gerekli")
  blok <- function(bes) {
    g <- D$dagilim[besin == bes & kat == "her_gun"]
    f19 <- D$fark[besin == bes & kat == "her_gun" & donem == "2019_2025"]; f14 <- D$fark[besin == bes & kat == "her_gun" & donem == "2014_2025"]
    tum <- data.table(Group = "All women", a = yuzde(g[dalga == 2014L, p]), b = yuzde(g[dalga == 2019L, p]), c = yuzde(g[dalga == 2025L, p]),
                      d = pp_ga(f19$fark, f19$alt, f19$ust), e = "", f = pp_ga(f14$fark, f14$alt, f14$ust))
    etiket <- function(x) data.table(Group = x, a = "", b = "", c = "", d = "", e = "", f = "")
    me <- ME[[bes]]
    egt <- rbindlist(lapply(1:3, function(e) {
      d19 <- me$degisim[ad == paste0("degisim19_e", e)]; d14 <- me$degisim[ad == paste0("degisim_e", e)]; fk <- me$fark[ad == paste0("fark19_e", e, "_e1")]
      t <- function(y) yuzde(me$tahmin[yil == y & egt == e, est])
      data.table(Group = ARTICLE_EGT_AD[e], a = t(2014), b = t(2019), c = t(2025), d = pp_ga(d19$est, d19$alt, d19$ust),
                 e = if (e == 1L) "Reference" else pp_ga(fk$est, fk$alt, fk$ust), f = pp_ga(d14$est, d14$alt, d14$ust))
    }))
    mg <- MG[[bes]]
    gel <- rbindlist(lapply(names(ARTICLE_GELIR_AD), function(u) {
      d19 <- mg$degisim[ad == paste0("degisim19_", u)]; d14 <- mg$degisim[ad == paste0("degisim_", u)]; fk <- mg$fark[ad == paste0("fark19_", u, "_alt")]
      t <- function(y) yuzde(mg$tahmin[yil == y & uc == u, est])
      data.table(Group = ARTICLE_GELIR_AD[[u]], a = t(2014), b = t(2019), c = t(2025), d = pp_ga(d19$est, d19$alt, d19$ust),
                 e = if (u == "alt") "Reference" else pp_ga(fk$est, fk$alt, fk$ust), f = pp_ga(d14$est, d14$alt, d14$ust))
    }))
    list(baslik = paste(ARTICLE_BESIN_AD[[bes]], "every day"), veri = rbind(tum, etiket("~{Education}"), egt, etiket("~{Household income position}"), gel), girinti_sat = c(3:5, 7:9))
  }
  g <- gruplu(list(blok("sebze"), blok("meyve")))
  setnames(g$disp, c("Group", "2014", "2019", "2025", "Change", "Difference in change", "Change "))
  ust <- list(degerler = c("", "Percentage eating the food every day", "2019–2025, pp (95% CI)", "2014–2025, pp (95% CI)"), genislik = c(1, 3, 2, 1))
  nn <- unique(D$dagilim[dalga %in% c(2014L, 2019L, 2025L), .(dalga, n)])
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, yatay = TRUE, sol = 1L,
    notlar = c(paste0("Türkiye Health Survey, women aged 15–49 years (", paste0(nn$dalga, ", n = ", nn$n, collapse = "; "), "). Every day, the response once a day or more. ", ARTICLE_STD_NOT, " pp, percentage points; changes are differences in percentage points. 95% CIs reflect sampling error only."),
               "Survey methods differed between years (Table S2): in 2019 the Turkish question text began to exclude fruit juice, vegetable juice and soups explicitly and fieldwork moved from August–October to September–December; in 2022 the response codes were renumbered. 2019–2025 is the main comparison because the question text and fieldwork months were the same; 2014 is shown as the starting level.",
               sprintf("Education and income rows: survey-weighted logistic regression of eating the food every day on survey year, five-year age group, the group and the year × group interaction, pooled over the five surveys 2014–2025; percentages are model predictions standardized to the same age distribution, with delta-method 95%% CIs. Difference in change, change in the group minus change in the reference group. Year × education, joint Wald test of the year × education terms on the logit scale: 2019, 2022 and 2025, 4 df, %s (vegetables) and %s (fruit); all five surveys, 8 df, %s and %s; n = %s.",
                       article_pw(ME$sebze$wald19), article_pw(ME$meyve$wald19), article_pw(ME$sebze$wald), article_pw(ME$meyve$wald), bicim_sayi(ME$sebze$n, 0)),
               sprintf("Household income position: the midpoint of the woman's household income band in the weighted income distribution of women aged 15–49 years in the same survey (0 lowest, 1 highest), entered as one linear term per survey year; the three rows are predictions at 1/6, 1/2 and 5/6 on that line, not separate groups. Income bands in nominal Turkish lira, five in 2014 and 2016 and twenty from 2019.%s Year × income, joint Wald test on the logit scale: 2019, 2022 and 2025, 2 df, %s (vegetables) and %s (fruit); surveys %s, %s df, %s and %s; n = %s.",
                       article_gelir_notu(MG), article_pw(MG$sebze$wald19), article_pw(MG$meyve$wald19), paste(MG$yillar, collapse = ", "), MG$sebze$wald$df1, article_pw(MG$sebze$wald), article_pw(MG$meyve$wald), bicim_sayi(MG$sebze$n, 0))))
}

ARTICLE_KS2_DONEM <- c("2019_2025", "2014_2016", "2016_2019", "2019_2022", "2022_2025")

tablo_as_dagilim <- function(D, ad, baslik) {
  parc <- lapply(c("sebze", "meyve"), function(bes) {
    veri <- rbindlist(lapply(ARTICLE_SIKLIK, function(k) {
      g <- D$dagilim[besin == bes & kat == k]
      gizli <- g$isaret == "gizli"
      deg <- yuzde(g$p); deg[gizli] <- "Suppressed"; deg[g$isaret == "işaretli"] <- paste0(deg[g$isaret == "işaretli"], "^{a}")
      fd <- function(dn) { x <- D$fark[besin == bes & kat == k & donem == dn]; pp_ga(x$fark, x$alt, x$ust) }
      as.data.table(as.list(c(ARTICLE_SIKLIK_AD[[k]], setNames(deg, g$dalga), vapply(ARTICLE_KS2_DONEM, fd, ""))))
    }))
    list(baslik = ARTICLE_BESIN_AD[[bes]], veri = veri, girinti = TRUE)
  })
  g <- gruplu(parc)
  setnames(g$disp, c("Frequency", as.character(ARTICLE_TSA_YIL), sub("_", "–", ARTICLE_KS2_DONEM)))
  ust <- list(degerler = c("", "Age-standardized percentage", "Change, pp (95% CI)"), genislik = c(1, 5, length(ARTICLE_KS2_DONEM)))
  n <- unique(D$dagilim[, .(dalga, n)])
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, yatay = TRUE, sol = 1L,
    notlar = c(paste0("Türkiye Health Survey, women aged 15–49 years (", paste0(n$dalga, ", n = ", n$n, collapse = "; "), "). ", ARTICLE_STD_NOT, " Columns sum to 100 within each food and year. pp, percentage points; changes between surveys treat the samples as independent and reflect sampling error only."),
               "Main comparison, 2019–2025. Survey methods by interval (Table S2): 2014–2016 and 2022–2025, no documented change in question text, response options or fieldwork months; 2016–2019, the Turkish question text began to exclude fruit juice, vegetable juice and soups explicitly and fieldwork moved from August–October to September–December; 2019–2022, the response codes were renumbered. The vegetable question excludes potatoes in all surveys.",
               "^{a} Based on 20–50 women."))
}

tablo_as_yas <- function(Y, ad, baslik) {
  y <- Y$yas; f <- Y$fark
  blok <- function(bes) {
    rbindlist(lapply(YAS_GRUP, function(a) {
      r <- y[yas_grup == a][order(dalga)]; ff <- f[yas_grup == a]
      est <- ff[[paste0(bes, "_fark")]]; se <- ff[[paste0(bes, "_fark_se")]]
      as.data.table(as.list(c(a, setNames(yuzde(r[[bes]]), r$dalga), pp_ga(est, est - qnorm(0.975) * se, est + qnorm(0.975) * se))))
    }))
  }
  nn <- dcast(y[, .(yas_grup, dalga, n = bicim_sayi(n, 0))], yas_grup ~ dalga, value.var = "n")[match(YAS_GRUP, yas_grup)]
  nn[, fark := ""]
  parc <- list(list(baslik = ARTICLE_BESIN_AD[["sebze"]], veri = blok("sebze"), girinti = TRUE),
               list(baslik = ARTICLE_BESIN_AD[["meyve"]], veri = blok("meyve"), girinti = TRUE),
               list(baslik = "Women interviewed (n)", veri = setnames(nn, names(blok("sebze"))), girinti = TRUE))
  g <- gruplu(parc)
  setnames(g$disp, c("Age group (years)", as.character(ARTICLE_TSA_YIL), "Change 2014–2025, pp (95% CI)"))
  ust <- list(degerler = c("", "Percentage eating the food every day", ""), genislik = c(1, 5, 1))
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, yatay = TRUE, sol = 1L,
    notlar = c("Türkiye Health Survey, women aged 15–49 years. Weighted percentages within each age group; 95% CIs account for clustering of women within households. pp, percentage points."))
}

tablo_as_egitim_gelir <- function(ME, MG, ME25, ad, baslik) {
  satir <- function(tah, kosul, etiket) {
    deg <- setNames(rep("Not available", length(ARTICLE_TSA_YIL)), ARTICLE_TSA_YIL)
    r <- tah[eval(kosul)]
    deg[as.character(r$yil)] <- paste0(yuzde(r$est), " (", article_ga(100 * r$alt, 100 * r$ust, 1), ")")
    as.data.table(as.list(c(etiket, deg)))
  }
  blok <- function(bes) {
    list(list(baslik = paste0(ARTICLE_BESIN_AD[[bes]], ", by education"), veri = rbindlist(lapply(1:3, function(e) satir(ME[[bes]]$tahmin, bquote(egt == .(e)), ARTICLE_EGT_AD[e]))), girinti = TRUE),
         list(baslik = paste0(ARTICLE_BESIN_AD[[bes]], ", by education, women aged 25–49 years"), veri = rbindlist(lapply(1:3, function(e) satir(ME25[[bes]]$tahmin, bquote(egt == .(e)), ARTICLE_EGT_AD[e]))), girinti = TRUE),
         list(baslik = paste0(ARTICLE_BESIN_AD[[bes]], ", by household income position"), veri = rbindlist(lapply(names(ARTICLE_GELIR_AD), function(u) satir(MG[[bes]]$tahmin, bquote(uc == .(u)), ARTICLE_GELIR_AD[[u]]))), girinti = TRUE))
  }
  g <- gruplu(c(blok("sebze"), blok("meyve")))
  setnames(g$disp, c("Group", as.character(ARTICLE_TSA_YIL)))
  ust <- list(degerler = c("", "Percentage eating the food every day (95% CI)"), genislik = c(1, 5))
  pw <- function(x) { v <- bicim_p(x$wald$p); if (startsWith(v, "<")) paste0("~{p} < ", substring(v, 2)) else paste0("~{p} = ", v) }
  d25 <- function(bes) paste(vapply(1:3, function(e) { r <- ME25[[bes]]$degisim[ad == paste0("degisim19_e", e)]; paste0(tolower(ARTICLE_EGT_AD[e]), " ", pp_ga(r$est, r$alt, r$ust)) }, ""), collapse = "; ")
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, yatay = TRUE, sol = 1L,
    notlar = c("Model predictions from survey-weighted logistic regressions of eating the food every day on survey year, five-year age group, the group and the year × group interaction (Table 2), standardized to the WHO world standard population for the ages modeled; delta-method 95% CIs.",
               sprintf("Women aged 25–49 years, a check restricted to ages at which most women have completed education: change 2019–2025, pp (95%% CI), in vegetables %s; in fruit %s; year × education, joint Wald test on the logit scale over 2019, 2022 and 2025 (4 df), %s and %s.", d25("sebze"), d25("meyve"), article_pw(ME25$sebze$wald19), article_pw(ME25$meyve$wald19)),
               paste0("Household income position as in Table 2: predictions at 1/6, 1/2 and 5/6 of the income distribution of women aged 15–49 years, from one linear term per survey year.", article_gelir_notu(MG))))
}

tablo_as_icecek_et <- function(IE, ad, baslik) {
  ad_d <- c(icecek = "Sugar-sweetened soft drinks", kirmizi = "Red meat", islenmis = "Processed meat")
  ad_g <- c(gunluk = "Every day", haftalik = "At least once a week")
  yil <- c(2019L, 2022L, 2025L)
  parc <- lapply(names(ad_d), function(dg) {
    veri <- rbindlist(lapply(names(ad_g), function(gs) {
      r <- IE[degisken == dg & gosterge == gs]
      deg <- setNames(rep("Not asked", 3), yil)
      deg[as.character(r$dalga)] <- paste0(yuzde(r$p), " (", article_ga(100 * (r$p - qnorm(0.975) * r$se), 100 * (r$p + qnorm(0.975) * r$se), 1), ")")
      fk <- if (all(c(2019L, 2025L) %in% r$dalga)) { e <- r[dalga == 2025L, p] - r[dalga == 2019L, p]; s <- sqrt(r[dalga == 2025L, se]^2 + r[dalga == 2019L, se]^2); pp_ga(e, e - qnorm(0.975) * s, e + qnorm(0.975) * s) } else "Not applicable"
      as.data.table(as.list(c(ad_g[[gs]], deg, fk)))
    }))
    list(baslik = ad_d[[dg]], veri = veri, girinti = TRUE)
  })
  g <- gruplu(parc)
  setnames(g$disp, c("Frequency", as.character(yil), "Change 2019–2025, pp (95% CI)"))
  ust <- list(degerler = c("", "Age-standardized percentage (95% CI)", ""), genislik = c(1, 3, 1))
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, yatay = FALSE, sol = 1L,
    notlar = c(paste("Türkiye Health Survey, women aged 15–49 years.", ARTICLE_STD_NOT, "pp, percentage points."),
               "Questions: how often do you drink sugar-sweetened soft drinks such as lemonade and cola (asked from 2019); how often do you eat red meat, excluding processed meat products such as sucuk, salami and sausages, and how often do you eat processed meat products (asked in 2025 only). At least once a week, every day, 4–6 times a week or 1–3 times a week. The response codes of the soft-drink question were renumbered in 2022, as for fruit and vegetables (Table S2); the 2019–2022 change may partly reflect this."))
}

tablo_as_fiziksel <- function(FZ, ad, baslik) {
  ad_o <- c(yurume5 = "Walking for transport, at least 10 min on 5 or more days a week", bisiklet_var = "Cycling for transport, at least 10 min on 1 or more days a week",
            spor_var = "Sports, fitness or recreational activity, at least 10 min on 1 or more days a week", aerobik150 = "Walking, cycling and sports, 150 min or more a week (lower-bound estimate)")
  veri <- rbindlist(lapply(names(ad_o), function(o) {
    r <- FZ[oge == o][order(dalga)]
    e <- r[dalga == 2025L, p] - r[dalga == 2014L, p]; s <- sqrt(r[dalga == 2025L, se]^2 + r[dalga == 2014L, se]^2)
    as.data.table(as.list(c(ad_o[[o]], setNames(paste0(yuzde(r$p), " (", article_ga(100 * (r$p - qnorm(0.975) * r$se), 100 * (r$p + qnorm(0.975) * r$se), 1), ")"), r$dalga), pp_ga(e, e - qnorm(0.975) * s, e + qnorm(0.975) * s))))
  }))
  md <- unique(FZ[, .(dalga, spor_dk_medyan, n_spor)])[order(dalga)]
  veri <- rbind(veri, as.data.table(as.list(c("Median weekly sports time among women doing any (min)", setNames(paste0(bicim_sayi(md$spor_dk_medyan, 0), " (n = ", md$n_spor, ")"), md$dalga), ""))), use.names = FALSE)
  setnames(veri, c("Indicator", as.character(ARTICLE_TSA_YIL), "Change 2014–2025, pp (95% CI)"))
  ust <- list(degerler = c("", "Age-standardized percentage (95% CI)", ""), genislik = c(1, 5, 1))
  article_tablo_cikar(veri, ad, baslik, ust = ust, yatay = TRUE, sol = 1L,
    notlar = c(paste("Türkiye Health Survey, women aged 15–49 years; European Health Interview Survey physical activity questions, with the same wording in all five surveys.", ARTICLE_STD_NOT, "pp, percentage points."),
               "Walking and cycling time is asked per day in five bands (10–29 min, 30–59 min, 1 to less than 2 h, 2 to less than 3 h, 3 h or more); the weekly total multiplies days by the lower limit of the band and adds weekly sports time, so it is a lower-bound estimate. Work-related activity is not included."))
}

tablo_as_dogum <- function(DO, DT, dg, AY, YO, ad, baslik) {
  yil <- sort(unique(DO$dalga))
  b <- dg[, .(dogum = sum(dogum)), by = yil]
  veri <- rbindlist(lapply(yil, function(y) {
    o <- DO[dalga == y]
    fv <- function(bes) { r <- DT[dalga == y & besin == bes]; if (!nrow(r)) "Not comparable^{a}" else paste0(bicim_sayi(r$p, 1), " (", article_ga(r$alt, r$ust, 1), ")") }
    data.table(Year = as.character(y), b = bicim_sayi(b[yil == y, dogum] / 1000, 0),
               ob = paste0(bicim_sayi(o$kal, 1), " (", article_ga(o$kal_alt, o$kal_ust, 1), ")"), oz = paste0(bicim_sayi(o$oz, 1), " (", article_ga(o$oz_alt, o$oz_ust, 1), ")"),
               st = bicim_sayi(o$kal_std, 1), s = fv("sebze"), m = fv("meyve"))
  }))
  ad_s <- names(veri)
  yy <- sort(unique(YO$dalga))
  if (length(yy) != 5L) stop("Table S12: yaşa özgü blok beş yıl bekliyor")
  ilk <- min(yy); son <- max(yy)
  yas <- rbindlist(lapply(YAS_GRUP, function(a) {
    r <- YO[yas_grup == a][order(dalga)]
    as.data.table(as.list(c(a, paste0(bicim_sayi(r$p, 1), " (", article_ga(r$alt, r$ust, 1), ")"),
                            paste0(bicim_sayi(r[dalga == ilk, dogum_payi], 1), " / ", bicim_sayi(r[dalga == son, dogum_payi], 1)))))
  }))
  ust_yas <- as.data.table(as.list(c("Age group (years)", as.character(yy), sprintf("Share of live births, %d / %d (%%)", ilk, son))))
  ay <- rbindlist(lapply(seq_len(nrow(unique(AY[, .(bas, son)]))), function(i) {
    dn <- unique(AY[, .(bas, son)])[i]; r <- AY[bas == dn$bas & son == dn$son]
    h <- function(k) { x <- r[bilesen == k]; paste0(isaretli(x$est, 2), " (", article_ga(x$alt, x$ust, 2), ")") }
    as.data.table(as.list(c(paste0(dn$bas, "–", dn$son), bicim_sayi(r$bas_deger[1], 1), bicim_sayi(r$son_deger[1], 1), h("toplam"), h("yas_dagilimi"), h("yasa_ozgu"),
                            bicim_sayi(100 * r[bilesen == "yas_dagilimi", est] / r[bilesen == "toplam", est], 0))))
  }))
  ust_ay <- as.data.table(as.list(c("Period", "Start", "End", "Total change", "Age distribution of births", "Age-specific obesity", "Share due to age distribution (%)")))
  for (x in list(yas, ust_yas, ay, ust_ay)) setnames(x, ad_s)
  g <- gruplu(list(list(veri = veri),
                   list(baslik = "Calibrated obesity by five-year age group of women, % (95% CI)", veri = rbind(ust_yas, yas), girinti_sat = 2:8),
                   list(baslik = "Change in calibrated obesity per 100 live births and its two components, Kitagawa decomposition (95% CI)", veri = rbind(ust_ay, ay), girinti_sat = 1L + seq_len(nrow(ay)))))
  setnames(g$disp, c("Year", "Live births, women 15–49 (thousands)", "Obesity, calibrated (95% CI)", "Obesity, self-reported (95% CI)", "Obesity, calibrated, age-standardized (%)", "Eat vegetables or salad every day (95% CI)", "Eat fruit every day (95% CI)"))
  ust <- list(degerler = c("", "", "Per 100 live births", "", "Per 100 live births"), genislik = c(1, 1, 2, 1, 2))
  article_tablo_cikar(g$disp, ad, baslik, ust = ust, grup = g$grup, girinti = g$girinti, kalin = g$grup + 1L, yatay = TRUE, sol = 1L,
    notlar = c("Per 100 live births: the age-specific percentages of women aged 15–49 years in each survey, weighted by the number of live births in each five-year age group of mothers (United Nations World Population Prospects 2024, medium variant; 2025 is a projection). This assumes that mothers resemble women of the same age group in the same survey year; pregnancy status is not recorded in the surveys. Births to mothers younger than 15 or older than 49 years are not included.",
               "Calibrated obesity, self-reported body mass index of 30 kg/m^{2} or more calibrated by age band to measured surveys, as in the main analysis; 95% CI from the calibration bootstrap (resampling the two anchor years), a lower bound of the calibration uncertainty. Age-standardized column, the same calibrated prevalence weighted by the WHO world standard population, for comparison. Vegetables and fruit, weighted survey estimates with 95% CIs accounting for clustering within households.",
               sprintf("Kitagawa decomposition: the change in obesity per 100 live births between two years is split into a part due to the age distribution of births (the change in each age group's share of births, weighted by the mean age-specific obesity of the two years) and a part due to age-specific obesity (the change in age-specific obesity, weighted by the mean share of births of the two years); the two parts add up to the total change. Start and end, obesity per 100 live births in the two years. 95%% CIs from the %s calibration bootstrap replications, with both years taken from the same replication; the births distribution is treated as fixed.", bicim_sayi(ARTICLE_KAL_B, 0)),
               "^{a} Asked in 2008–2012 with six response options (from twice a day or more to never), not comparable with the five options used from 2014; not analyzed."))
}

article_kapi_fao <- function(B) {
  y <- B$yillik; a <- B$ana
  k <- data.table(buyukluk = c("enerji_1990", "enerji_2010", "enerji_2023", "tahil_d", "bitkisel_yag_d", "sut_d", "et_d"),
                  beklenen = c(3769, 3643, 3875, -421, 163, 152, 106),
                  bulunan = c(y[yil == 1990L, toplam], y[yil == 2010L, toplam], y[yil == 2023L, toplam], a[grup == "tahil", d], a[grup == "bitkisel_yag", d], a[grup == "sut", d], a[grup == "et", d]))
  k[, gecti := round(bulunan) == beklenen]
  if (!all(k$gecti)) stop("Aşama 0 kapısı (FAO) tutmadı: ", paste(k[gecti == FALSE, buyukluk], collapse = ", "))
  k
}

article_kapi_ek <- function(D, ME, MG, AY) {
  dg <- function(M, bes, a) { x <- M[[bes]]$degisim; v <- 100 * x$est[x$ad == a]; if (length(v) != 1L) stop("kapı: ", a); v }
  uc <- c("alt", "orta", "ust")
  tf <- function(bes) { x <- D$fark[besin == bes & kat == "her_gun" & donem == "2019_2025"]; 100 * x$fark }
  ay <- function(b, s_, k) { x <- AY[bas == b & son == s_ & bilesen == k]; if (nrow(x) != 1L) stop("kapı: ayrıştırma ", b, "_", s_); x$est }
  k <- rbind(
    data.table(buyukluk = paste0("egitim 2019–2025, sebze, e", 1:3), beklenen = c(-26.4, -25.2, -25.5), bulunan = sapply(1:3, function(e) dg(ME, "sebze", paste0("degisim19_e", e))), d = 1L),
    data.table(buyukluk = paste0("egitim 2019–2025, meyve, e", 1:3), beklenen = c(-18.5, -20.4, -18.1), bulunan = sapply(1:3, function(e) dg(ME, "meyve", paste0("degisim19_e", e))), d = 1L),
    data.table(buyukluk = paste0("gelir 2019–2025, sebze, ", uc), beklenen = c(-22.7, -24.7, -26.0), bulunan = unname(sapply(uc, function(u) dg(MG, "sebze", paste0("degisim19_", u)))), d = 1L),
    data.table(buyukluk = paste0("gelir 2019–2025, meyve, ", uc), beklenen = c(-17.1, -18.2, -19.1), bulunan = unname(sapply(uc, function(u) dg(MG, "meyve", paste0("degisim19_", u)))), d = 1L),
    data.table(buyukluk = c("tüm kadınlar 2019–2025, sebze", "tüm kadınlar 2019–2025, meyve"), beklenen = c(-24.5, -18.3), bulunan = c(tf("sebze"), tf("meyve")), d = 1L),
    rbindlist(lapply(list(c(2008L, 2025L, 9.40, 3.35, 6.05), c(2014L, 2025L, 5.24, 1.65, 3.59), c(2022L, 2025L, 4.58, 0.41, 4.17), c(2008L, 2022L, 4.82, 2.70, 2.12)), function(z)
      data.table(buyukluk = paste0("100 doğumda obezite ", z[1], "–", z[2], ", ", c("toplam", "yaş dağılımı", "yaşa özgü oran")), beklenen = z[3:5],
                 bulunan = c(ay(z[1], z[2], "toplam"), ay(z[1], z[2], "yas_dagilimi"), ay(z[1], z[2], "yasa_ozgu")), d = 2L))))
  k[, tolerans := fifelse(d == 1L, 0.1, 0.005)]
  k[, gecti := abs(bulunan - beklenen) <= tolerans + 1e-9]
  if (!all(k$gecti)) stop("ek analiz kapısı tutmadı: ", paste(k[gecti == FALSE, sprintf("%s (beklenen %s, bulunan %.3f)", buyukluk, beklenen, bulunan)], collapse = "; "))
  k
}

article_sayilar <- function(B, KF, KT, D, ME, ME25, TE, MG, Y, IE, FZ, DO, DT, dg, S, bilgi, AY, YO, BK, KAE) {
  ek <- function(yol, x) sayi_ekle(paste0("article.", yol), x)
  for (i in seq_len(nrow(KF))) ek(paste0("kapi.fao.", KF$buyukluk[i]), KF$bulunan[i])
  for (i in seq_len(nrow(KT))) {
    ek(paste0("kapi.tsa_kaba.sebze_gunluk.", KT$dalga[i]), KT$sebze_bul[i]); ek(paste0("kapi.tsa_kaba.meyve_gunluk.", KT$dalga[i]), KT$meyve_bul[i]); ek(paste0("kapi.tsa_kaba.n.", KT$dalga[i]), KT$n_bul[i])
  }
  for (g in unique(B$ana$grup)) {
    r <- B$ana[grup == g]; tk <- B$tek_yil[grup == g]; ic <- B$yontem_ici[grup == g]; p <- B$pay_ana[grup == g]
    for (o in c("bas", "orta", "son", "d1", "d2", "d")) ek(paste0("bilesim.", g, ".", o), r[[o]])
    for (o in c("d1", "d2", "d")) ek(paste0("bilesim.", g, ".tek_yil_", o), tk[[o]])
    if (nrow(ic)) { ek(paste0("bilesim.", g, ".yontem_ici_d1"), ic$d1_eski); ek(paste0("bilesim.", g, ".yontem_ici_d2"), ic$d2_yeni); ek(paste0("bilesim.", g, ".yontem_ici_d1_orta_2011_2013"), ic$d1_eski_alt) }
    if (nrow(p)) for (o in c("bas", "orta", "son")) ek(paste0("bilesim.", g, ".pay_", o), p[[o]])
    if (g %in% B$oran$grup) ek(paste0("bilesim.", g, ".oran_2010_2013"), B$oran[grup == g, r])
  }
  ek("bilesim.toplam_yillik.1990", B$yillik[yil == 1990L, toplam]); ek("bilesim.toplam_yillik.2010", B$yillik[yil == 2010L, toplam]); ek("bilesim.toplam_yillik.2023", B$yillik[yil == 2023L, toplam])
  ek("bilesim.diger_2023", B$yillik[yil == 2023L, diger])
  ek("bilesim.diger_toplanmazlik_en_cok", B$yillik[yil < 2010, max(abs(diger - B$ham[yontem == "FBSH" & yil %in% 1990:2009][order(yil), diger] * B$oran[grup == "toplam", r]))])
  for (y in c(1990L, 2010L, 2016L, 2023L)) ek(paste0("obf.", y), S[yil == y, OBF])
  ek("obf.en_yuksek_yil", S[yil %in% ARTICLE_PENCERE][which.max(OBF), yil]); ek("obf.en_yuksek", S[yil %in% ARTICLE_PENCERE, max(OBF)])
  for (y in c(1990L, 2014L, 2023L)) ek(paste0("fv_arz_g.", y), S[yil == y, FV])
  for (i in seq_len(nrow(D$dagilim))) { r <- D$dagilim[i]; ek(sprintf("dagilim.%s.%s.%d", r$besin, r$kat, r$dalga), list(yuzde = 100 * r$p, se = 100 * r$se, n_kat = r$n_kat)) }
  for (i in seq_len(nrow(D$fark))) { r <- D$fark[i]; ek(sprintf("dagilim_fark.%s.%s.%s", r$besin, r$kat, r$donem), list(pp = 100 * r$fark, alt = 100 * r$alt, ust = 100 * r$ust)) }
  esas <- function(M, kok) {
    for (bes in c("sebze", "meyve")) {
      m <- M[[bes]]
      for (i in seq_len(nrow(m$tahmin))) { r <- m$tahmin[i]; ek(sprintf("%s.%s.tahmin.%s.e%s", kok, bes, r$yil, r$egt), list(yuzde = 100 * r$est, alt = 100 * r$alt, ust = 100 * r$ust)) }
      for (x in list(m$degisim, m$fark)) for (i in seq_len(nrow(x))) { r <- x[i]; ek(sprintf("%s.%s.%s", kok, bes, r$ad), list(pp = 100 * r$est, alt = 100 * r$alt, ust = 100 * r$ust, p = r$p)) }
      for (i in seq_len(nrow(m$oran))) { r <- m$oran[i]; ek(sprintf("%s.%s.%s", kok, bes, r$ad), list(oranlarin_orani = r$est, alt = r$alt, ust = r$ust, p = r$p)) }
      ek(sprintf("%s.%s.wald", kok, bes), list(F = m$wald$F, df1 = m$wald$df1, df2 = m$wald$df2, p = m$wald$p)); ek(sprintf("%s.%s.n", kok, bes), m$n)
      ek(sprintf("%s.%s.wald_2019_2025", kok, bes), as.list(m$wald19))
    }
    ed <- M$sebze$egitim_dagilim
    for (i in seq_len(nrow(ed))) ek(sprintf("%s.egitim_payi.%d.e%s", kok, ed$dalga[i], ed$egt[i]), 100 * ed$pay[i])
  }
  esas(ME, "egitim"); esas(ME25, "egitim_25_49")
  for (i in seq_len(nrow(TE))) { r <- TE[i]; ek(sprintf("egitim_tasarim.%s.%d.e%d", r$besin, r$dalga, r$egt), list(yuzde = 100 * r$p, se = 100 * r$se, n = r$n)) }
  ek("gelir.yillar", MG$yillar); for (i in seq_len(nrow(MG$kapsam))) ek(sprintf("gelir.kapsam.%d", MG$kapsam$dalga[i]), 100 * MG$kapsam$kapsam[i])
  for (bes in c("sebze", "meyve")) {
    m <- MG[[bes]]
    for (i in seq_len(nrow(m$tahmin))) { r <- m$tahmin[i]; ek(sprintf("gelir.%s.tahmin.%s.%s", bes, r$yil, r$uc), list(yuzde = 100 * r$est, alt = 100 * r$alt, ust = 100 * r$ust)) }
    for (x in list(m$degisim, m$fark)) for (i in seq_len(nrow(x))) { r <- x[i]; ek(sprintf("gelir.%s.%s", bes, r$ad), list(pp = 100 * r$est, alt = 100 * r$alt, ust = 100 * r$ust, p = r$p)) }
    for (i in seq_len(nrow(m$oran))) { r <- m$oran[i]; ek(sprintf("gelir.%s.%s", bes, r$ad), list(oranlarin_orani = r$est, alt = r$alt, ust = r$ust, p = r$p)) }
    ek(sprintf("gelir.%s.wald", bes), list(F = m$wald$F, df1 = m$wald$df1, df2 = m$wald$df2, p = m$wald$p)); ek(sprintf("gelir.%s.n", bes), m$n)
    if (!is.null(m$wald19)) ek(sprintf("gelir.%s.wald_2019_2025", bes), as.list(m$wald19))
  }
  for (i in seq_len(nrow(Y$yas))) { r <- Y$yas[i]; ek(sprintf("yas.%s.%d", r$yas_grup, r$dalga), list(sebze = 100 * r$sebze, meyve = 100 * r$meyve, n = r$n)) }
  for (i in seq_len(nrow(Y$fark))) { r <- Y$fark[i]; ek(sprintf("yas_fark.%s", r$yas_grup), list(sebze_pp = 100 * r$sebze_fark, meyve_pp = 100 * r$meyve_fark)) }
  for (i in seq_len(nrow(IE))) { r <- IE[i]; ek(sprintf("icecek_et.%s.%s.%d", r$degisken, r$gosterge, r$dalga), list(yuzde = 100 * r$p, se = 100 * r$se, n_olay = r$n_olay)) }
  for (i in seq_len(nrow(FZ))) { r <- FZ[i]; ek(sprintf("fiziksel.%s.%d", r$oge, r$dalga), list(yuzde = 100 * r$p, se = 100 * r$se)); ek(sprintf("fiziksel.spor_dk_medyan.%d", r$dalga), r$spor_dk_medyan) }
  for (i in seq_len(nrow(DO))) { r <- DO[i]; ek(sprintf("dogum.obezite.%d", r$dalga), list(kalibre = r$kal, alt = r$kal_alt, ust = r$kal_ust, oz = r$oz, oz_alt = r$oz_alt, oz_ust = r$oz_ust, kalibre_std = r$kal_std, dogum_1549 = r$dogum_1549)) }
  for (i in seq_len(nrow(DT))) { r <- DT[i]; ek(sprintf("dogum.%s.%d", r$besin, r$dalga), list(yuzde = r$p, alt = r$alt, ust = r$ust)) }
  for (i in seq_len(nrow(dg$disarida))) ek(sprintf("dogum.disarida.%d", dg$disarida$yil[i]), dg$disarida$disarida[i])
  for (i in seq_len(nrow(bilgi))) ek(sprintf("tsa_bilgi.%d", bilgi$dalga[i]), as.list(bilgi[i, !"dalga"]))
  for (i in seq_len(nrow(AY))) { r <- AY[i]; ek(sprintf("dogum.ayristirma.%d_%d.%s", r$bas, r$son, r$bilesen), list(deger = r$est, alt = r$alt, ust = r$ust)) }
  for (i in seq_len(nrow(unique(AY[, .(bas, son)])))) { r <- unique(AY[, .(bas, son, bas_deger, son_deger)])[i]; ek(sprintf("dogum.ayristirma.%d_%d.uclar", r$bas, r$son), list(bas = r$bas_deger, son = r$son_deger)) }
  for (i in seq_len(nrow(YO))) { r <- YO[i]; ek(sprintf("dogum.yas_ozgu.%d.%s", r$dalga, r$yas_grup), list(kalibre = r$p, alt = r$alt, ust = r$ust, oz = r$oz, dogum_payi = r$dogum_payi, n = r$n)) }
  for (i in seq_len(nrow(BK$ozet))) {
    r <- BK$ozet[i]
    ek(sprintf("boy_kilo.%d.%s", r$dalga, r$grup), list(n = r$n, eksik_yuzde = if (r$eksik_gizli) NA_real_ else r$eksik_pay, aralik_disi_yuzde = if (r$aralik_gizli) NA_real_ else r$aralik_disi_pay,
                                                         boy = r$boy, boy_se = r$boy_se, kilo = r$kilo, kilo_se = r$kilo_se, bki = r$bki, bki_se = r$bki_se, obez_oz = r$obez, obez_oz_se = r$obez_se))
  }
  for (i in seq_len(nrow(BK$fark_2022_2025))) { r <- BK$fark_2022_2025[i]; ek(sprintf("boy_kilo_fark_2022_2025.%s", r$grup), as.list(r[, !"grup"])) }
  for (i in seq_len(nrow(KAE))) ek(sprintf("kapi.ek.%d", i), list(buyukluk = KAE$buyukluk[i], beklenen = KAE$beklenen[i], bulunan = KAE$bulunan[i]))
}

article_sayilar_yaz <- function() {
  f <- file.path(SONUC, "sayilar.json")
  if (!file.exists(f)) stop("Results/sayilar.json yok; önce analiz.R")
  metin <- paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  once <- fromJSON(metin, simplifyVector = FALSE)
  k <- regexpr(",\n  \"article\": \\{", metin)
  if (k > 0) metin <- paste0(substr(metin, 1, k - 1), "\n}")
  kg <- get("kok", envir = SAYILAR)$article
  blok <- paste(toJSON(kg, auto_unbox = TRUE, digits = NA, pretty = TRUE, na = "null"), collapse = "\n")
  blok <- gsub("\n", "\n  ", blok, fixed = TRUE)
  yeni <- sub("\n\\}\\s*$", paste0(",\n  \"article\": ", gsub("\\", "\\\\", blok, fixed = TRUE), "\n}"), metin)
  sonra <- fromJSON(yeni, simplifyVector = FALSE)
  once$article <- NULL; kalan <- sonra; kalan$article <- NULL
  if (!identical(once, kalan)) stop("sayilar.json: article dışındaki anahtarlar değişti; yazılmadı")
  if (!identical(names(sonra)[length(sonra)], "article")) stop("sayilar.json: article anahtarı sonda değil")
  gecici <- paste0(f, ".yaziliyor")
  writeLines(enc2utf8(yeni), gecici, useBytes = TRUE)
  if (!identical(fromJSON(paste(readLines(gecici, encoding = "UTF-8", warn = FALSE), collapse = "\n"), simplifyVector = FALSE), sonra)) stop("sayilar.json: geçici dosya doğrulanamadı")
  if (!file.rename(gecici, f)) { unlink(gecici); stop("sayilar.json: yeniden adlandırılamadı") }
  writeLines(toJSON(list(article = kg), auto_unbox = TRUE, digits = NA, pretty = TRUE, na = "null"), file.path(ARTICLE_SONUC, "sayilar_article.json"), useBytes = TRUE)
}

article_figur_verisi <- function(B, S, D, ME, DO, DT, YO) {
  fwrite(melt(B$yillik[, c("yil", ARTICLE_GRUPLAR, "toplam"), with = FALSE], id.vars = "yil", variable.name = "grup", value.name = "kcal"), file.path(ARTICLE_FIGVERI, "fig1_bilesim_yillik.csv"), bom = TRUE)
  fwrite(B$ana[grup %in% c(ARTICLE_GRUPLAR, "toplam"), .(grup, bas, orta, son, d1, d2, d)], file.path(ARTICLE_FIGVERI, "fig1_degisim.csv"), bom = TRUE)
  fwrite(S[yil %in% ARTICLE_PENCERE, .(yil, OBF, OBF_alt, OBF_ust, FV)], file.path(ARTICLE_FIGVERI, "fig1_obezite_fv.csv"), bom = TRUE)
  fwrite(D$dagilim[, .(besin, dalga, kat, yuzde = 100 * p, alt = 100 * (p - qnorm(0.975) * se), ust = 100 * (p + qnorm(0.975) * se), isaret)], file.path(ARTICLE_FIGVERI, "fig2_dagilim.csv"), bom = TRUE)
  fwrite(rbindlist(lapply(c("sebze", "meyve"), function(b) ME[[b]]$tahmin[, .(besin = b, dalga = as.integer(as.character(yil)), egt = as.integer(as.character(egt)), yuzde = 100 * est, alt = 100 * alt, ust = 100 * ust)])), file.path(ARTICLE_FIGVERI, "fig2_egitim.csv"), bom = TRUE)
  fwrite(DO[, .(dalga, kal, kal_alt, kal_ust, oz, oz_alt, oz_ust)], file.path(ARTICLE_FIGVERI, "fig3_dogum_obezite.csv"), bom = TRUE)
  fwrite(DT[, .(dalga, besin, yuzde = p, alt, ust)], file.path(ARTICLE_FIGVERI, "fig3_dogum_tuketim.csv"), bom = TRUE)
  g <- D$dagilim[kat == "her_gun", .(dalga, besin, yuzde = 100 * p)]
  fwrite(g, file.path(ARTICLE_FIGVERI, "fig3_gunluk_std.csv"), bom = TRUE)
  arz <- fread(file.path(VERI, "fao_fbs_tr.csv"), encoding = "UTF-8")[`Element Code` == 645L & `Item Code` %in% c(2918L, 2919L) & Year %in% 2014:2024,
    .(yil = Year, besin = fifelse(`Item Code` == 2918L, "sebze", "meyve"), g = Value * 1000 / 365)]
  if (nrow(arz) != 22L) stop("FAO: sebze ve meyve arzı 2014–2024 eksik")
  fwrite(dcast(arz, yil ~ besin, value.var = "g")[, .(yil, sebze, meyve)], file.path(ARTICLE_FIGVERI, "fig3_arz.csv"), bom = TRUE)
  fwrite(YO[, .(dalga, yas_grup, yuzde = p, alt, ust)], file.path(ARTICLE_FIGVERI, "fig3_yas_ozgu.csv"), bom = TRUE)
}

ARTICLE_YONTEM <- data.table(
  oge = c("Fieldwork", "Interview mode", "Sampled addresses", "Households interviewed", "Women aged 15–49 years interviewed", "Unit nonresponse (%)", "European Health Interview Survey wave",
          "Fruit question", "Vegetable question", "Response options", "Code for every day"),
  y2014 = c("Aug–Oct 2014", "CAPI", "9740", "8634", "6826", "4.7", "Wave 2", "Fruit; juice not mentioned", "Vegetables or salad, excluding potatoes", "Five, from every day to never", "1"),
  y2016 = c("Aug–Oct 2016", "CAPI", "9470", "8325", "6039", "5.0", "None (national)", "Fruit; juice not mentioned", "Vegetables or salad, excluding potatoes", "Five, from every day to never", "1"),
  y2019 = c("Sep–Dec 2019", "CAPI", "9470", "8166", "5836", "5.8", "Wave 3", "Fruit, excluding all fruit juice", "Vegetables or salad, excluding potatoes, vegetable juice and soups", "Five, from every day to never", "1"),
  y2022 = c("Sep–Dec 2022", "CAPI", "11,170", "10,028", "7486", "2.6", "None (national)", "Fruit, excluding all fruit juice", "Vegetables or salad, excluding potatoes, vegetable juice and soups", "Five, from every day to never", "7"),
  y2025 = c("Sep–Dec 2025", "CAPI", "10,800", "9498", "6917", "2.5", "Not stated in the survey documentation", "Fruit, excluding all fruit juice", "Vegetables or salad, excluding potatoes, vegetable juice and soups", "Five, from every day to never", "7"))

tablo_as_yontem <- function(bilgi, ad, baslik) {
  bil <- unique(TSA_DALGA[dalga %in% ARTICLE_TSA_YIL, .(dalga, kadin1549)])
  if (!identical(as.integer(ARTICLE_YONTEM[oge == "Women aged 15–49 years interviewed", unlist(.SD), .SDcols = -1]), bil$kadin1549)) stop("Table S2: kadın sayıları TSA_DALGA ile tutmuyor")
  if (!identical(as.integer(gsub(",", "", ARTICLE_YONTEM[oge == "Households interviewed", unlist(.SD), .SDcols = -1])), as.integer(bilgi$hane_sayisi[match(ARTICLE_TSA_YIL, bilgi$dalga)]))) stop("Table S2: hane sayıları mikro veriyle tutmuyor")
  disp <- copy(ARTICLE_YONTEM)
  setnames(disp, c("Feature", as.character(ARTICLE_TSA_YIL)))
  article_tablo_cikar(disp, ad, baslik, yatay = TRUE, sol = 1:6,
    notlar = c("Sources: TurkStat quality reports for each survey (fieldwork as the data reference period, interview mode, sampled addresses, unit nonresponse among eligible addresses); TurkStat news release No. 18854 for the 2014 fieldwork; the microdata variable guides for question wording and codes; Eurostat metadata for European Health Interview Survey waves. Households and women counted in the microdata. CAPI, computer-assisted personal interview; telephone re-interviews were used only for quality control.",
               "Question wording as printed in the Turkish questionnaire; the English version of the variable guide gives the same wording in all five surveys (fruit and vegetables excluding juice made from concentrate). From 2019 the Turkish fruit question excludes freshly squeezed, concentrated, processed and artificially sweetened fruit juice, and the vegetable question excludes vegetable juice and soups; 100% fruit or vegetable juice is asked separately. The five response options (once a day or more, 4–6 times a week, 1–3 times a week, less than once a week, never) are the same in all surveys; from 2022 the codes were renumbered. Pregnancy and the month of interview are not recorded in the microdata."))
}
