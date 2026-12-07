GBD_ANA <- data.table(
  dosya = c("gbd_htn_pi.csv", "gbd_hem_pi.csv", "gbd_matdis_pi.csv", "gbd_neonatal_dd.csv", "gbd_preterm_dd.csv", "gbd_enceph-dd.csv", "gbd_prolapse_pi.csv", "gbd_htn_dd.csv", "gbd_hem_dd.csv"),
  md5 = c("4fe793b5a36a94c001577075be7be27d", "39eeb7e97559a9cb6b9b8d9e8a3c288a", "9e489827c98ecd052d8b0815b13a8eed", "ba01d8601b8781e02ff63780208577f6", "1e5432aa9ca90a7aa50c3a6ba50a0309", "3ad0c464b28107e717fe44f6cdb6f03a", "65cf82ef695de8d07eb51cb490977241", "4c23be79c7768c7f336ca3ae5363febc", "437b82786a8e261e8a924e918a0219bf"),
  cinsiyet = c("Female", "Female", "Female", "Both", "Both", "Both", "Female", "Female", "Female"))

GBD_EK <- data.table(
  dosya = c("gbd_yas_pi_tr.csv", "gbd_matdis_dd_tr.csv", "gbd_neonatal_yas_tr.csv", "gbd_sev_tr.csv"),
  md5 = c("807e53bc26b83747489d6402ddc90a51", "0776441695ce5f583140e26dceec5482", "fd8c3894a83fe7b2320604e145f0b152", "691727261cd412466c9eeda7286da14c"),
  satir = c(1428L, 340L, 408L, 136L))

KAPI_ANA <- rbindlist(list(
  list("gbd_htn_pi.csv", "Incidence", "All ages", "Number", "Female", NA, 259263.56, 308415.93, 169080.18),
  list("gbd_htn_pi.csv", "Incidence", "Age-standardized", "Rate", "Female", NA, 847.99, 756.57, 389.32),
  list("gbd_hem_pi.csv", "Incidence", "All ages", "Number", "Female", NA, 60955.17, 41233.12, 25314.01),
  list("gbd_matdis_pi.csv", "Incidence", "All ages", "Number", "Female", NA, 741634.41, 741464.78, 586809.64),
  list("gbd_neonatal_dd.csv", "Deaths", "All ages", "Number", "Both", NA, 40475.30, 13491.41, 4795.07),
  list("gbd_preterm_dd.csv", "Deaths", "All ages", "Number", "Both", NA, 28591.48, 8238.00, 2755.38),
  list("gbd_enceph-dd.csv", "Deaths", "All ages", "Number", "Both", NA, 4170.28, 1866.85, 566.05),
  list("gbd_prolapse_pi.csv", "Prevalence", "Age-standardized", "Rate", "Female", NA, 3761.48, 3119.31, 2891.84),
  list("gbd_htn_dd.csv", "Deaths", "All ages", "Number", "Female", NA, 518.80, 86.63, 37.06),
  list("gbd_hem_dd.csv", "Deaths", "All ages", "Number", "Female", NA, 582.51, 68.19, 35.38)
))
setnames(KAPI_ANA, c("dosya", "olcu", "yas", "metrik", "cinsiyet", "neden", "y1990", "y2008", "y2023"))

gbd_oku <- function(yol) {
  x <- fread(yol, encoding = "UTF-8", showProgress = FALSE)
  x <- x[location_id == 155L]
  x[]
}

asama0_gbd <- function() {
  kontrol <- list()
  ekle <- function(buyukluk, beklenen, bulunan, tol = 0.01) {
    fark <- if (is.numeric(beklenen) && is.numeric(bulunan)) bulunan - beklenen else NA_real_
    gecti <- if (is.numeric(beklenen)) isTRUE(abs(fark) <= tol) else identical(as.character(beklenen), as.character(bulunan))
    kontrol[[length(kontrol) + 1L]] <<- data.table(buyukluk = buyukluk, beklenen = as.character(beklenen), bulunan = as.character(bulunan), fark = fark, gecti = gecti)
  }
  tum <- list()
  for (i in seq_len(nrow(GBD_ANA))) {
    f <- file.path(GBD_KLASOR, GBD_ANA$dosya[i])
    ekle(paste0(GBD_ANA$dosya[i], " md5"), GBD_ANA$md5[i], md5_dosya(f))
    x <- gbd_oku(f)
    x[, kaynak_dosya := GBD_ANA$dosya[i]]
    tum[[length(tum) + 1L]] <- x
  }
  for (i in seq_len(nrow(GBD_EK))) {
    f <- file.path(GIRDI, "gbd_ek", GBD_EK$dosya[i])
    if (!file.exists(f)) stop("Eksik dosya: ", f)
    ekle(paste0(GBD_EK$dosya[i], " md5"), GBD_EK$md5[i], md5_dosya(f))
    x <- fread(f, encoding = "UTF-8", showProgress = FALSE)
    ekle(paste0(GBD_EK$dosya[i], " satır"), GBD_EK$satir[i], nrow(x), 0)
    x <- x[location_id == 155L]
    x[, kaynak_dosya := GBD_EK$dosya[i]]
    if ("rei_id" %in% names(x)) { setnames(x, c("rei_id", "rei_name"), c("cause_id", "cause_name")); x[, tur := "rei"] } else x[, tur := "cause"]
    tum[[length(tum) + 1L]] <- x
  }
  g <- rbindlist(tum, fill = TRUE)
  g[is.na(tur), tur := "cause"]
  for (i in seq_len(nrow(KAPI_ANA))) {
    k <- KAPI_ANA[i]
    for (y in c(1990L, 2008L, 2023L)) {
      v <- g[kaynak_dosya == k$dosya & measure_name == k$olcu & age_name == k$yas & metric_name == k$metrik & sex_name == k$cinsiyet & year == y, val]
      ekle(sprintf("%s | %s, %s, %s, %s | %d", k$dosya, k$olcu, k$yas, k$metrik, k$cinsiyet, y), k[[paste0("y", y)]], if (length(v) == 1L) round(v, 2) else NA_real_)
    }
  }
  ek_kapi <- function(ad, dosya, filtre, beklenen, d = 2) {
    for (j in seq_along(beklenen)) {
      y <- c(1990L, 2008L, 2023L)[j]
      v <- g[kaynak_dosya == dosya & year == y][eval(filtre), sum(val)]
      ekle(sprintf("%s | %d", ad, y), beklenen[j], round(v, d), if (d == 3) 0.001 else 0.01)
    }
  }
  yas7 <- c("15-19 years", "20-24 years", "25-29 years", "30-34 years", "35-39 years", "40-44 years", "45-49 years")
  ek_kapi("gbd_yas_pi_tr: HTN incidence, 7 age groups, Number", "gbd_yas_pi_tr.csv", quote(cause_name == "Maternal hypertensive disorders" & metric_name == "Number" & age_name %in% yas7), c(258796.33, 308150.94, 168937.37))
  ek_kapi("gbd_yas_pi_tr: hemorrhage incidence, 7 age groups, Number", "gbd_yas_pi_tr.csv", quote(cause_name == "Maternal hemorrhage" & metric_name == "Number" & age_name %in% yas7), c(60834.74, 41174.76, 25285.36))
  ek_kapi("gbd_yas_pi_tr: maternal disorders incidence, 7 age groups, Number", "gbd_yas_pi_tr.csv", quote(cause_name == "Maternal disorders" & metric_name == "Number" & age_name %in% yas7), c(739585.22, 740262.43, 586093.83))
  ek_kapi("gbd_yas_pi_tr: HTN 25-29 Rate", "gbd_yas_pi_tr.csv", quote(cause_name == "Maternal hypertensive disorders" & metric_name == "Rate" & age_name == "25-29 years"), c(2977.71, 3447.30, 1788.07))
  ek_kapi("gbd_matdis_dd_tr: maternal disorders deaths, All ages, Number", "gbd_matdis_dd_tr.csv", quote(measure_name == "Deaths" & metric_name == "Number" & age_name == "All ages"), c(1719.67, 295.16, 284.24))
  ek_kapi("gbd_matdis_dd_tr: maternal disorders DALYs, Age-standardized, Rate", "gbd_matdis_dd_tr.csv", quote(grepl("^DALYs", measure_name) & metric_name == "Rate" & age_name == "Age-standardized"), c(373.655, 60.519, 50.500), 3)
  ek_kapi("gbd_neonatal_yas_tr: neonatal disorders deaths <28 days, Number", "gbd_neonatal_yas_tr.csv", quote(cause_name == "Neonatal disorders" & metric_name == "Number" & age_name == "<28 days"), c(34523.89, 11190.72, 3900.38))
  ek_kapi("gbd_neonatal_yas_tr: preterm deaths <28 days, Number", "gbd_neonatal_yas_tr.csv", quote(cause_name == "Neonatal preterm birth" & metric_name == "Number" & age_name == "<28 days"), c(24524.55, 7001.21, 2316.61))
  ek_kapi("gbd_sev_tr: High BMI SEV, female 15-49", "gbd_sev_tr.csv", quote(cause_name == "High body-mass index" & age_name == "15-49 years"), c(23.342, 30.163, 42.702), 3)
  ek_kapi("gbd_sev_tr: Iron deficiency SEV, female 15-49", "gbd_sev_tr.csv", quote(cause_name == "Iron deficiency" & age_name == "15-49 years"), c(8.322, 8.143, 7.946), 3)
  seri_anahtar <- c("kaynak_dosya", "measure_name", "sex_name", "age_name", "cause_name", "metric_name")
  ozet <- g[, .(n_yil = uniqueN(year), n_satir = .N, ilk = min(year), son = max(year), sinir_ihlal = sum(!(lower <= val + 1e-9 & val <= upper + 1e-9), na.rm = TRUE), na_val = sum(is.na(val))), by = seri_anahtar]
  ekle("GBD Türkiye serileri: 34 yıl tam olmayan seri sayısı", 0, ozet[n_yil != 34L | ilk != 1990L | son != 2023L, .N], 0)
  ekle("GBD Türkiye serileri: yinelenen satırlı seri sayısı", 0, ozet[n_satir != n_yil, .N], 0)
  ekle("GBD Türkiye serileri: lower ≤ val ≤ upper ihlali (satır)", 0, ozet[, sum(sinir_ihlal)], 0)
  ekle("GBD konum adı (location_id 155)", "Türkiye", paste(unique(g$location_name), collapse = "|"))
  ekle("GBD yaşa özgü, 15-49 toplamı = gbd_htn_pi 15-49 (1990, Number)", round(g[kaynak_dosya == "gbd_htn_pi.csv" & measure_name == "Incidence" & age_name == "15-49 years" & metric_name == "Number" & year == 1990, val], 2), round(g[kaynak_dosya == "gbd_yas_pi_tr.csv" & cause_name == "Maternal hypertensive disorders" & metric_name == "Number" & age_name %in% yas7 & year == 1990, sum(val)], 2))
  fwrite(ozet, file.path(DENETIM, "gbd_seri_ozeti.csv"), bom = TRUE)
  arrow::write_parquet(g, file.path(VERI, "gbd_turkiye.parquet"))
  k <- rbindlist(kontrol)
  k[, grup := "GBD"]
  list(kontrol = k, gbd = g)
}
