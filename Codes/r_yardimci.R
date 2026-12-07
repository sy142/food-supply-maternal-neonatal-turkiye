suppressPackageStartupMessages({
  library(data.table)
  library(jsonlite)
  library(digest)
})

KOK <- normalizePath(getwd(), winslash = "/")
GBD_KLASOR <- normalizePath(file.path(KOK, ".."), winslash = "/")
TSA_KLASOR <- "C:/Users/Salim/Desktop/makaleler/TUIK TSA 2008-2025"
VERI <- file.path(KOK, "R_Data ve Python Data")
ONBELLEK <- file.path(VERI, "onbellek")
FIGVERI <- file.path(VERI, "figur_verileri")
SONUC <- file.path(KOK, "Results")
EKSONUC <- file.path(SONUC, "Supplementary")
DENETIM <- file.path(SONUC, "denetim")
LOGK <- file.path(SONUC, "log")
GIRDI <- file.path(KOK, "Girdi")
INDIRILEN <- file.path(GIRDI, "indirilen")
for (d in c(VERI, ONBELLEK, FIGVERI, SONUC, EKSONUC, DENETIM, LOGK, INDIRILEN)) dir.create(d, showWarnings = FALSE, recursive = TRUE)

ISCI <- as.integer(Sys.getenv("ANALIZ_ISCI", "14"))
TOHUM <- 20261206L
YILLAR <- 1990:2023

log_yaz <- function(...) {
  s <- paste0(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), "  ", paste0(..., collapse = ""))
  cat(s, "\n", sep = "")
  cat(s, "\n", sep = "", file = file.path(LOGK, "analiz_log.txt"), append = TRUE)
  invisible(s)
}

SURELER <- new.env()
adim <- function(ad, ifade) {
  t0 <- Sys.time()
  log_yaz("BAŞLADI: ", ad)
  sonuc <- force(ifade)
  sn <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  assign(ad, sn, envir = SURELER)
  log_yaz("BİTTİ: ", ad, " (", round(sn, 1), " sn)")
  dosya <- file.path(LOGK, "analiz_sureleri.csv")
  satir <- data.table(zaman = format(Sys.time(), "%Y-%m-%d %H:%M:%S"), adim = ad, saniye = round(sn, 1))
  fwrite(satir, dosya, append = file.exists(dosya))
  invisible(sonuc)
}

md5_dosya <- function(f) unname(tools::md5sum(f))

onbellek <- function(ad, anahtar, ifade) {
  h <- digest(anahtar, algo = "xxhash64")
  f <- file.path(ONBELLEK, paste0(ad, "_", h, ".rds"))
  if (file.exists(f)) return(readRDS(f))
  sonuc <- force(ifade)
  tmp <- paste0(f, ".tmp")
  saveRDS(sonuc, tmp)
  for (k in 1:5) {
    ok <- tryCatch(file.rename(tmp, f), error = function(e) FALSE, warning = function(w) FALSE)
    if (isTRUE(ok)) break
    Sys.sleep(1)
  }
  sonuc
}

EKSI <- "−"
ENDASH <- "–"

bicim_sayi <- function(x, d = 1, binlik = TRUE) {
  out <- rep("", length(x))
  ok <- !is.na(x) & is.finite(x)
  r <- round(x[ok], d)
  s <- formatC(abs(r), format = "f", digits = d, big.mark = "")
  if (binlik) {
    tam <- sub("\\..*$", "", s)
    ond <- ifelse(grepl("\\.", s), sub("^[^.]*", "", s), "")
    uzun <- nchar(tam) >= 5
    tam[uzun] <- vapply(tam[uzun], function(t) {
      n <- nchar(t)
      bas <- n %% 3
      parcalar <- c(if (bas > 0) substr(t, 1, bas), substring(t, seq(bas + 1, n, 3), seq(bas + 3, n, 3)))
      paste(parcalar, collapse = ",")
    }, character(1))
    s <- paste0(tam, ond)
  }
  neg <- r < 0
  s[neg] <- paste0(EKSI, s[neg])
  out[ok] <- s
  out
}

bicim_anlamli <- function(x, n = 3) {
  out <- rep("", length(x))
  ok <- !is.na(x) & is.finite(x)
  if (!any(ok)) return(out)
  v <- x[ok]
  d <- ifelse(v == 0, n, pmax(0, n - 1 - floor(log10(abs(v)))))
  d <- pmin(d, 6)
  out[ok] <- mapply(function(a, b) bicim_sayi(a, b), v, d)
  out
}

bicim_p <- function(p) {
  out <- rep("", length(p))
  ok <- !is.na(p)
  out[ok] <- ifelse(p[ok] < 0.001, "<0.001", formatC(round(p[ok], 3), format = "f", digits = 3))
  out
}

bicim_ga <- function(a, b, d = 2) {
  ifelse(is.na(a) | is.na(b), "", ifelse(a < 0 | b < 0, paste0(bicim_sayi(a, d), " to ", bicim_sayi(b, d)), paste0(bicim_sayi(a, d), ENDASH, bicim_sayi(b, d))))
}

SAYILAR <- new.env()
sayi_ekle <- function(yol, deger) {
  parcalar <- strsplit(yol, ".", fixed = TRUE)[[1]]
  mevcut <- if (exists("kok", envir = SAYILAR)) get("kok", envir = SAYILAR) else list()
  ekle <- function(l, p, v) {
    if (length(p) == 1) { l[[p]] <- v; return(l) }
    alt <- if (is.null(l[[p[1]]])) list() else l[[p[1]]]
    l[[p[1]]] <- ekle(alt, p[-1], v)
    l
  }
  assign("kok", ekle(mevcut, parcalar, deger), envir = SAYILAR)
  invisible(NULL)
}
sayilar_yaz <- function() {
  l <- if (exists("kok", envir = SAYILAR)) get("kok", envir = SAYILAR) else list()
  writeLines(toJSON(l, auto_unbox = TRUE, digits = NA, pretty = TRUE, na = "null"), file.path(SONUC, "sayilar.json"), useBytes = TRUE)
}

etiketler <- fromJSON(file.path(KOK, "Codes", "etiketler.json"), simplifyVector = TRUE)
et <- function(k) {
  v <- etiketler$seri[[k]]
  if (is.null(v)) k else v
}

KUME <- NULL
kume_kur <- function(n = ISCI, dosyalar = character(0)) {
  if (!is.null(KUME)) return(invisible(KUME))
  k <- parallel::makePSOCKcluster(n, master = "127.0.0.1")
  parallel::clusterCall(k, function(kok) { setwd(kok); Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1"); NULL }, KOK)
  for (f in dosyalar) parallel::clusterCall(k, function(f) { source(f, encoding = "UTF-8"); NULL }, f)
  assign("KUME", k, envir = globalenv())
  invisible(k)
}
kume_kapat <- function() {
  if (!is.null(KUME)) try(parallel::stopCluster(KUME), silent = TRUE)
  assign("KUME", NULL, envir = globalenv())
}
