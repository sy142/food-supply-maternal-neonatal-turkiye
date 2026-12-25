if (basename(getwd()) == "Codes") setwd("..")
for (f in file.path("Codes", c("r_yardimci.R", "r_tsa.R"))) source(f, encoding = "UTF-8")
if (nzchar(Sys.getenv("TSA_KLASOR"))) TSA_KLASOR <- Sys.getenv("TSA_KLASOR")

GK_SONUC <- file.path(SONUC, "ek_gyka")
GK_RDS <- Sys.getenv("GYKA_RDS", file.path(VERI, "gyka_2023_2025.rds"))
GK_CSV <- Sys.getenv("GYKA_CSV", file.path(VERI, "GYKA_2023_2025_veri.csv"))
GK_G <- "GYKA 2025"
GK_T <- "TSA 2025"
GK_BESIN <- c("sebze", "meyve")
GK_EGITIM <- c("ilkokul ve altı", "ortaokul ve lise", "yükseköğretim")
GK_KADIN <- "Kadın 15–49"
GK_YETISKIN <- "Yetişkin 18+"
GK_HAM <- "ağırlıklı ham"
GK_STD <- "standardize"
GK_GUN <- "her gün"
GK_DORT <- "haftada en az dört gün"
Z <- qnorm(0.975)
dir.create(GK_SONUC, showWarnings = FALSE, recursive = TRUE)
SAKLA <- new.env()

gk_yaz <- function(d, ad) fwrite(d, file.path(GK_SONUC, ad), bom = TRUE)

gk_dur <- function(neden) {
  writeLines(c("# GYKA 2025 ile TSA 2025 karşılaştırması", "", paste0("Analiz durdu: ", neden, ".")), file.path(GK_SONUC, "ozet.md"))
  stop(neden, call. = FALSE)
}

gk_grup <- function(yas) {
  g <- rep(NA_character_, length(yas))
  i <- !is.na(yas) & yas >= 15L & yas <= 49L
  g[i] <- YAS_GRUP[(yas[i] - 15L) %/% 5L + 1L]
  g
}

gk_gosterge_gyka <- function(s) {
  s <- as.integer(s)
  list("her gün" = as.integer(s >= 4L), "haftada en az dört gün" = as.integer(s >= 3L),
       "günde iki ve daha çok" = as.integer(s == 5L), "günde bir" = as.integer(s == 4L),
       "haftada 4–6 kez" = as.integer(s == 3L), "haftada 1–3 kez" = as.integer(s == 2L),
       "haftada birden az" = as.integer(s == 1L), "hiç" = as.integer(s == 0L))
}

gk_gosterge_tsa <- function(k) {
  k <- suppressWarnings(as.integer(k))
  k[!k %in% 3:7] <- NA_integer_
  list("her gün" = as.integer(k == 7L), "haftada en az dört gün" = fifelse(is.na(k), NA_integer_, as.integer(k %in% c(7L, 3L))),
       "haftada 4–6 kez" = as.integer(k == 3L), "haftada 1–3 kez" = as.integer(k == 4L),
       "haftada birden az" = as.integer(k == 5L), "hiç" = as.integer(k == 6L))
}

gk_gyka_oku <- function() {
  g <- if (file.exists(GK_RDS)) as.data.table(readRDS(GK_RDS)) else if (file.exists(GK_CSV)) fread(GK_CSV, showProgress = FALSE) else gk_dur("GYKA dosyası bulunamadı")
  gerek <- c("yil", "f_kayit", "FB030", "hane_kimlik", "FK070", "FK090", "FE030", "MODUL1_F_8", "MODUL1_F_9", "gunluk_meyve", "gunluk_sebze", "meyve_siklik", "sebze_siklik")
  if (!all(gerek %in% names(g))) gk_dur(paste0("GYKA dosyasında eksik sütun: ", paste(setdiff(gerek, names(g)), collapse = ", ")))
  g <- g[yil == 2025 & f_kayit == 1, ..gerek]
  esle <- c("6" = 0L, "15" = 1L, "14" = 2L, "13" = 3L, "12" = 4L, "11" = 5L)
  tutarli <- isTRUE(all(g$meyve_siklik == esle[as.character(g$MODUL1_F_8)], g$sebze_siklik == esle[as.character(g$MODUL1_F_9)],
                        g$gunluk_meyve == as.integer(g$MODUL1_F_8 %in% 11:12), g$gunluk_sebze == as.integer(g$MODUL1_F_9 %in% 11:12)))
  d <- g[, .(hane = as.character(hane_kimlik), w = as.numeric(FB030), yas = as.integer(FK070), kadin = FK090 == 2,
             egitim = fcase(FE030 %in% 0:2, 1L, FE030 %in% 3:6, 2L, FE030 %in% 7:10, 3L),
             sebze = as.integer(sebze_siklik), meyve = as.integer(meyve_siklik))]
  w_na <- sum(is.na(d$w))
  d <- d[!is.na(w)]
  d[, yas_grup := gk_grup(yas)]
  list(d = d, n = nrow(g), gm = sum(g$gunluk_meyve == 1, na.rm = TRUE), gs = sum(g$gunluk_sebze == 1, na.rm = TRUE), tutarli = tutarli, w_na = w_na,
       egitim_bos = d[kadin & !is.na(yas_grup), sum(is.na(egitim))])
}

gk_tsa_oku <- function() {
  i <- which(TSA_DALGA$dalga == 2025L)
  o <- tsa_dalga_oku(i)
  x <- o$veri
  kod <- unique(c(x$sebze, x$meyve))
  kod_tamam <- all(kod[!is.na(kod)] %in% c(as.character(3:7), "9", "99"))
  if (!kod_tamam) gk_dur(paste0("TSA 2025 sıklık kodları beklenen gibi değil: ", paste(sort(unique(kod)), collapse = " ")))
  e <- EGITIM_ESLEME[dalga == 2025L]
  xk <- x[cins == "2" & !is.na(yas) & yas >= 15L & yas <= 49L]
  v <- readRDS(file.path(VERI, "tsa_kadin_1549.rds"))[dalga == 2025L]
  ayni <- nrow(v) == nrow(xk) && identical(v$sebze_gunluk, gk_gosterge_tsa(xk$sebze)[[GK_GUN]]) && identical(v$meyve_gunluk, gk_gosterge_tsa(xk$meyve)[[GK_GUN]])
  w_na <- sum(is.na(x$w))
  d <- x[!is.na(w), .(hane = as.character(hane), w, yas, kadin = cins == "2", egitim = e$duzey[match(egitim_kod, e$kod)],
                      sebze = suppressWarnings(as.integer(sebze)), meyve = suppressWarnings(as.integer(meyve)))]
  d[, yas_grup := gk_grup(yas)]
  list(d = d, md5 = o$bilgi$md5, n_kadin = nrow(xk), kod_tamam = kod_tamam, ayni = ayni, w_na = w_na,
       egitim_bos = d[kadin & !is.na(yas_grup), sum(is.na(egitim))])
}

gk_tah <- function(d, yv, D, tur) {
  ok <- D & !is.na(yv) & !is.na(d$w)
  y0 <- fifelse(is.na(yv), 0L, yv)
  bir <- function(o) {
    s <- sum(d$w[o]); r <- sum(d$w[o] * y0[o]) / s
    list(r = r, z = fifelse(o, d$w * (y0 - r) / s, 0))
  }
  n <- sum(ok); k <- sum(ok & y0 == 1L)
  if (tur == GK_HAM) {
    b <- bir(ok)
    return(list(est = 100 * b$r, z = 100 * b$z, n = n, k = k))
  }
  cc <- WHO_STD / sum(WHO_STD)
  na <- vapply(names(cc), function(a) sum(ok & d$yas_grup %in% a), numeric(1))
  if (any(na < 20)) return(list(est = NA_real_, z = NULL, n = n, k = k))
  est <- 0; z <- numeric(nrow(d))
  for (a in names(cc)) {
    b <- bir(ok & d$yas_grup %in% a)
    est <- est + cc[[a]] * b$r; z <- z + cc[[a]] * b$z
  }
  list(est = 100 * est, z = 100 * z, n = n, k = k)
}

gk_v <- function(d, z) {
  zc <- rowsum(z, d$hane, reorder = FALSE)
  m <- nrow(zc)
  sum((zc - mean(zc))^2) * m / (m - 1)
}

gk_anahtar <- function(ar, gr, b, ol) paste(ar, gr, b, ol, sep = "|")

gk_kestir <- function(ar, d, gfun) {
  grp <- list(d$kadin & !is.na(d$yas_grup), !is.na(d$yas) & d$yas >= 18L)
  names(grp) <- c(GK_KADIN, GK_YETISKIN)
  for (e in seq_along(GK_EGITIM)) grp[[paste0(GK_KADIN, ", ", GK_EGITIM[e])]] <- d$kadin & !is.na(d$yas_grup) & d$egitim %in% e
  out <- list()
  for (b in GK_BESIN) {
    gs <- gfun(d[[b]])
    for (gr in names(grp)) {
      olc <- if (gr == GK_KADIN) names(gs) else c(GK_GUN, GK_DORT)
      turler <- if (gr == GK_KADIN) c(GK_HAM, GK_STD) else GK_HAM
      for (o in olc) for (tu in turler) {
        r <- gk_tah(d, gs[[o]], grp[[gr]], tu)
        ol <- paste0(o, ", ", tu)
        gizli <- is.na(r$est) || r$n < 20 || r$k < 20
        se <- if (gizli) NA_real_ else sqrt(gk_v(d, r$z))
        if (!gizli) assign(gk_anahtar(ar, gr, b, ol), r$z, envir = SAKLA)
        out[[length(out) + 1L]] <- data.table(arastirma = ar, grup = gr, besin = b, olcu = ol, tahmin = if (gizli) NA_real_ else r$est, se = se, n = r$n)
      }
    }
  }
  rbindlist(out)[, `:=`(alt = tahmin - Z * se, ust = tahmin + Z * se)]
}

gk_denetim <- function(d, yv, D) {
  dd <- copy(d)[, yy := yv]
  ok <- D & !is.na(yv)
  ds <- svydesign(ids = ~hane, weights = ~w, data = dd)
  m <- svymean(~yy, subset(ds, ok))
  a <- svyby(~yy, ~yas_grup, subset(ds, ok), svymean, covmat = TRUE)
  cc <- WHO_STD / sum(WHO_STD)
  s <- svycontrast(a, unname(cc[names(coef(a))]))
  r1 <- gk_tah(d, yv, D, GK_HAM); r2 <- gk_tah(d, yv, D, GK_STD)
  max(abs(c(100 * coef(m)[[1]] - r1$est, 100 * SE(m)[[1]] - sqrt(gk_v(d, r1$z)), 100 * coef(s)[[1]] - r2$est, 100 * SE(s)[[1]] - sqrt(gk_v(d, r2$z)))))
}

GY <- gk_gyka_oku()
TS <- gk_tsa_oku()
DV <- setNames(list(GY$d, TS$d), c(GK_G, GK_T))
SN <- rbind(gk_kestir(GK_G, GY$d, gk_gosterge_gyka), gk_kestir(GK_T, TS$d, gk_gosterge_tsa))
SN[, anahtar := gk_anahtar(arastirma, grup, besin, olcu)]
al <- function(ar, gr, b, ol) SN[anahtar == gk_anahtar(ar, gr, b, ol)]

KP <- list()
kekle <- function(ad, bek, bul, tuttu = if (is.numeric(bek)) isTRUE(abs(bul - bek) < 1e-9) else identical(as.character(bek), as.character(bul))) {
  KP[[length(KP) + 1L]] <<- data.table(buyukluk = ad, beklenen = as.character(bek), bulunan = as.character(bul), tuttu = tuttu)
}
kekle("GYKA 2025, f_kayit == 1, kişi", 61812, GY$n)
kekle("GYKA 2025, gunluk_meyve == 1, ağırlıksız", 22527, GY$gm)
kekle("GYKA 2025, gunluk_sebze == 1, ağırlıksız", 27222, GY$gs)
kekle("GYKA 2025, 18 yaş ve üstü, her gün sebze, ağırlıklı %", 45.4, round(al(GK_G, GK_YETISKIN, "sebze", paste0(GK_GUN, ", ", GK_HAM))$tahmin, 1))
kekle("GYKA 2025, 18 yaş ve üstü, her gün meyve, ağırlıklı %", 36.8, round(al(GK_G, GK_YETISKIN, "meyve", paste0(GK_GUN, ", ", GK_HAM))$tahmin, 1))
kekle("TSA 2025, kadın 15–49, kişi", 6917, TS$n_kadin)
kekle("TSA 2025, kadın 15–49, her gün sebze, yaşa standardize %", 32.5, round(al(GK_T, GK_KADIN, "sebze", paste0(GK_GUN, ", ", GK_STD))$tahmin, 1))
kekle("TSA 2025, kadın 15–49, her gün meyve, yaşa standardize %", 26.5, round(al(GK_T, GK_KADIN, "meyve", paste0(GK_GUN, ", ", GK_STD))$tahmin, 1))
kekle("TSA 2025 dosyası md5", TSA_DALGA[dalga == 2025L]$md5, TS$md5)
kekle("GYKA gunluk_* ve *_siklik, MODUL1_F_8 ve MODUL1_F_9 kodlarıyla tutarlı", "TRUE", as.character(GY$tutarli))
kekle("TSA 2025 sıklık kodları yalnız 3–7, 9 ve 99", "TRUE", as.character(TS$kod_tamam))
kekle("TSA 2025 her gün göstergesi = r_tsa.R sebze_gunluk ve meyve_gunluk", "TRUE", as.character(TS$ayni))
kekle("Ağırlığı eksik kişi, GYKA ve TSA", "0 ve 0", paste(GY$w_na, "ve", TS$w_na))
kekle("Eğitimi eşlenmeyen kadın 15–49, GYKA ve TSA", "0 ve 0", paste(GY$egitim_bos, "ve", TS$egitim_bos))
for (ar in c(GK_G, GK_T)) {
  d <- DV[[ar]]
  yv <- (if (ar == GK_G) gk_gosterge_gyka else gk_gosterge_tsa)(d$sebze)[[GK_GUN]]
  fk <- gk_denetim(d, yv, d$kadin & !is.na(d$yas_grup))
  kekle(paste0("Elle hesap = survey paketi, ", ar, ", kadın 15–49, her gün sebze (ham ve standardize; tahmin ve SE), en büyük fark"), "< 1e-8", signif(fk, 3), fk < 1e-8)
}
KP <- rbindlist(KP)
gk_yaz(KP, "kapi.csv")
if (!all(KP$tuttu)) gk_dur(paste0("kapı tutmadı: ", paste(KP[tuttu == FALSE, buyukluk], collapse = "; ")))

gk_z <- function(k) if (exists(k, envir = SAKLA, inherits = FALSE)) get(k, envir = SAKLA, inherits = FALSE) else NULL
gk_ic <- function(ar, k1, k2) {
  z1 <- gk_z(k1); z2 <- gk_z(k2)
  if (is.null(z1) || is.null(z2)) return(c(est = NA_real_, v = NA_real_))
  c(est = SN[anahtar == k1, tahmin] - SN[anahtar == k2, tahmin], v = gk_v(DV[[ar]], z1 - z2))
}
gk_satir <- function(gr, b, ol, est, v) data.table(grup = gr, besin = b, olcu = ol, fark = est, alt = est - Z * sqrt(v), ust = est + Z * sqrt(v))

FR <- list()
for (i in which(SN$arastirma == GK_G)) {
  g1 <- SN[i]; t1 <- SN[arastirma == GK_T & grup == g1$grup & besin == g1$besin & olcu == g1$olcu]
  if (nrow(t1) == 1L) FR[[length(FR) + 1L]] <- gk_satir(g1$grup, g1$besin, g1$olcu, g1$tahmin - t1$tahmin, g1$se^2 + t1$se^2)
}
GUN_H <- paste0(GK_GUN, ", ", GK_HAM); GUN_S <- paste0(GK_GUN, ", ", GK_STD); DORT_S <- paste0(GK_DORT, ", ", GK_STD)
for (b in GK_BESIN) {
  yg <- gk_ic(GK_G, gk_anahtar(GK_G, GK_YETISKIN, b, GUN_H), gk_anahtar(GK_G, GK_KADIN, b, GUN_S))
  yt <- gk_ic(GK_T, gk_anahtar(GK_T, GK_YETISKIN, b, GUN_H), gk_anahtar(GK_T, GK_KADIN, b, GUN_S))
  a1 <- al(GK_G, GK_YETISKIN, b, GUN_H); a2 <- al(GK_T, GK_KADIN, b, GUN_S)
  sg <- gk_ic(GK_G, gk_anahtar(GK_G, GK_KADIN, b, GUN_S), gk_anahtar(GK_G, GK_KADIN, b, DORT_S))
  st <- gk_ic(GK_T, gk_anahtar(GK_T, GK_KADIN, b, GUN_S), gk_anahtar(GK_T, GK_KADIN, b, DORT_S))
  eg <- gk_ic(GK_G, gk_anahtar(GK_G, paste0(GK_KADIN, ", ", GK_EGITIM[3]), b, GUN_H), gk_anahtar(GK_G, paste0(GK_KADIN, ", ", GK_EGITIM[1]), b, GUN_H))
  et <- gk_ic(GK_T, gk_anahtar(GK_T, paste0(GK_KADIN, ", ", GK_EGITIM[3]), b, GUN_H), gk_anahtar(GK_T, paste0(GK_KADIN, ", ", GK_EGITIM[1]), b, GUN_H))
  FR[[length(FR) + 1L]] <- rbind(
    gk_satir("İki araştırma: GYKA yetişkin 18+ (ağırlıklı ham) eksi TSA kadın 15–49 (standardize)", b, GK_GUN, a1$tahmin - a2$tahmin, a1$se^2 + a2$se^2),
    gk_satir("Yaş ve cinsiyet payı, GYKA: yetişkin 18+ (ağırlıklı ham) eksi kadın 15–49 (standardize)", b, GK_GUN, yg[["est"]], yg[["v"]]),
    gk_satir("Yaş ve cinsiyet payı, TSA: yetişkin 18+ (ağırlıklı ham) eksi kadın 15–49 (standardize)", b, GK_GUN, yt[["est"]], yt[["v"]]),
    gk_satir("Yanıt sınırı payı, kadın 15–49 (standardize): her gün farkı eksi haftada en az dört gün farkı", b, GK_GUN, sg[["est"]] - st[["est"]], sg[["v"]] + st[["v"]]),
    gk_satir("Eğitim eğimi, GYKA: yükseköğretim eksi ilkokul ve altı (ağırlıklı ham)", b, GK_GUN, eg[["est"]], eg[["v"]]),
    gk_satir("Eğitim eğimi, TSA: yükseköğretim eksi ilkokul ve altı (ağırlıklı ham)", b, GK_GUN, et[["est"]], et[["v"]]),
    gk_satir("Eğitim eğimi farkı: GYKA eğimi eksi TSA eğimi", b, GK_GUN, eg[["est"]] - et[["est"]], eg[["v"]] + et[["v"]]))
}
FR <- rbindlist(FR)

gk_yaz(SN[, .(arastirma, grup, besin, olcu, tahmin, alt, ust, n = fifelse(n < 20, "<20", as.character(n)))], "gyka_tsa_2025.csv")
gk_yaz(FR, "fark.csv")

tr <- function(x, d = 1) {
  r <- round(x, d)
  s <- sub(".", ",", formatC(abs(r), format = "f", digits = d), fixed = TRUE)
  ifelse(r < 0, paste0("−", s), s)
}
ga <- function(a, u) paste0("%95 GA ", tr(a), if (a < 0) " ile " else "–", tr(u))
fr <- function(gr, b, ol = GK_GUN) FR[grup == gr & besin == b & olcu == ol]
frg <- function(x) paste0(tr(x$fark), " (", ga(x$alt, x$ust), ")")
sng <- function(x) paste0(tr(x$tahmin), " (", ga(x$alt, x$ust), ")")
oran <- function(a, b) { x <- round(100 * a / b); paste0(if (x < 0) "−" else "", "%", tr(abs(x), 0)) }
OZ <- lapply(setNames(GK_BESIN, GK_BESIN), function(b) list(
  g = al(GK_G, GK_KADIN, b, GUN_S), t = al(GK_T, GK_KADIN, b, GUN_S), f = fr(GK_KADIN, b, GUN_S),
  top = fr("İki araştırma: GYKA yetişkin 18+ (ağırlıklı ham) eksi TSA kadın 15–49 (standardize)", b),
  yg = fr("Yaş ve cinsiyet payı, GYKA: yetişkin 18+ (ağırlıklı ham) eksi kadın 15–49 (standardize)", b),
  yt = fr("Yaş ve cinsiyet payı, TSA: yetişkin 18+ (ağırlıklı ham) eksi kadın 15–49 (standardize)", b),
  d4 = fr(GK_KADIN, b, DORT_S),
  sn = fr("Yanıt sınırı payı, kadın 15–49 (standardize): her gün farkı eksi haftada en az dört gün farkı", b),
  g2 = al(GK_G, GK_KADIN, b, paste0("günde iki ve daha çok, ", GK_STD)), g1 = al(GK_G, GK_KADIN, b, paste0("günde bir, ", GK_STD)),
  eg = fr("Eğitim eğimi, GYKA: yükseköğretim eksi ilkokul ve altı (ağırlıklı ham)", b),
  et = fr("Eğitim eğimi, TSA: yükseköğretim eksi ilkokul ve altı (ağırlıklı ham)", b),
  ef = fr("Eğitim eğimi farkı: GYKA eğimi eksi TSA eğimi", b),
  a18 = al(GK_G, GK_YETISKIN, b, GUN_H)))
s <- OZ$sebze; m <- OZ$meyve
ozet <- c(
  "# GYKA 2025 ile TSA 2025: her gün sebze ve meyve",
  "",
  "15–49 yaş kadınlar, DSÖ standart nüfusuna göre yaşa standardize yüzde; %95 GA hane kümelemesiyle, iki araştırma bağımsız sayıldı.",
  "",
  "| | Sebze | Meyve |",
  "|---|---|---|",
  paste0("| GYKA 2025 | ", sng(s$g), " | ", sng(m$g), " |"),
  paste0("| TSA 2025 | ", sng(s$t), " | ", sng(m$t), " |"),
  paste0("| GYKA eksi TSA, yüzde puan | ", frg(s$f), " | ", frg(m$f), " |"),
  "",
  paste0("İki araştırmanın farkı (GYKA yetişkin 18+ %", tr(s$a18$tahmin), " ve %", tr(m$a18$tahmin), "; TSA kadın 15–49 %", tr(s$t$tahmin), " ve %", tr(m$t$tahmin), "): sebze ", tr(s$top$fark), ", meyve ", tr(m$top$fark), " puan. Bu fark iki parçaya ayrılır:"),
  paste0("- Yaş ve cinsiyet (GYKA'da 18+ yetişkin eksi 15–49 yaş kadın): sebze ", frg(s$yg), ", meyve ", frg(m$yg), " puan; toplam farka oranı sebzede ", oran(s$yg$fark, s$top$fark), ", meyvede ", oran(m$yg$fark, m$top$fark), ". TSA'da aynı fark: sebze ", frg(s$yt), ", meyve ", frg(m$yt), " puan."),
  paste0("- Aynı grupta iki araştırmanın farkı (tablonun son satırı): toplam farka oranı sebzede ", oran(s$f$fark, s$top$fark), ", meyvede ", oran(m$f$fark, m$top$fark), "."),
  paste0("- Yanıt sınırı: haftada en az dört gün yiyenlerde GYKA eksi TSA sebze ", frg(s$d4), ", meyve ", frg(m$d4), " puan. Her gün farkının bu sınırda kaybolan kısmı sebze ", frg(s$sn), ", meyve ", frg(m$sn), " puan; aynı grup farkına oranı sebzede ", oran(s$sn$fark, s$f$fark), ", meyvede ", oran(m$sn$fark, m$f$fark), "."),
  paste0("- GYKA'da her gün yiyenlerin ayrımı: günde iki ve daha çok sebze %", tr(s$g2$tahmin), ", meyve %", tr(m$g2$tahmin), "; günde bir sebze %", tr(s$g1$tahmin), ", meyve %", tr(m$g1$tahmin), "."),
  paste0("- Eğitim (ağırlıklı ham, yükseköğretim eksi ilkokul ve altı): GYKA sebze ", tr(s$eg$fark), ", meyve ", tr(m$eg$fark), " puan; TSA sebze ", tr(s$et$fark), ", meyve ", tr(m$et$fark), " puan; eğim farkı sebze ", frg(s$ef), ", meyve ", frg(m$ef), " puan."),
  "",
  "Hesaplanamayanlar: mevsim payı (saha GYKA'da Şubat–Haziran, TSA'da Eylül–Aralık; görüşme ayı GYKA dosyasında yok). Eğilim (beslenme sorusu GYKA dosyasında yalnız 2025'te var). GYKA'da yaş 31 Aralık 2024'teki yaştır (FK070); bu tanım farkının etkisi hesaplanmadı.",
  "",
  "Ayrıntı: gyka_tsa_2025.csv, fark.csv, kapi.csv.")
writeLines(ozet, file.path(GK_SONUC, "ozet.md"))
