# Daily vegetable and fruit consumption, food supply, and obesity in women in Türkiye, 1990–2025: implications for preconception nutrition

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24949638.svg)](https://doi.org/10.5281/zenodo.24949638)

This repository contains the analysis code and aggregated outputs of a study of Türkiye that asks how often women aged 15–49 years ate vegetables and fruit, what changed inside a national food supply whose total energy hardly changed, and how common obesity is at the ages at which women give birth.

The analysis comprises:

- energy supply by food group, 1990–2023 (FAO food balance sheets, with the values of the previous methodology rescaled to the current one), set beside age-standardized obesity in women aged 20 years or older (NCD Risk Factor Collaboration);
- supply of vegetables and of fruit by weight, 2014–2024 (FAO food balance sheets), set beside the share of women eating them every day;
- the frequency of eating vegetables or salad and fruit among women aged 15–49 years in five waves of the Türkiye Health Survey (2014–2025), by age, education, household income position and work status, with survey-weighted logistic models, age-standardized predictions and delta-method intervals;
- a comparison of daily consumption in 2025 with a second national survey, the Income and Living Conditions Survey;
- consumer prices of fruit, vegetables and all items during the months of fieldwork (Eurostat HICP);
- obesity of women aged 15–49 years in eight waves of the survey (2008–2025), calibrated to obesity measured in the 2013 and 2018 Türkiye Demographic and Health Surveys, weighted by births by age of mother (UN World Population Prospects 2024), and a Kitagawa decomposition of its change;
- multiple imputation of missing height and weight in the surveys of 2008, 2010 and 2012, with assumptions of data missing not at random, registered births as weights, alternative calibrations and larger sampling variances;
- tests of the order of the series in time, 1990–2023: Toda–Yamamoto modified Wald tests with bootstrap inference, ARDL bounds tests, Gregory–Hansen tests, a negative control outcome, Monte Carlo estimates of size and power, and an age–period panel. The outcomes are obesity in women and maternal hypertensive disorders, maternal hemorrhage, neonatal deaths and deaths due to preterm birth from Global Burden of Disease (GBD) 2023.

## Tables and figures of the article

| Item | Files |
|---|---|
| Table 1, energy supply by food group | `Results/article/Table1.*` |
| Table 2, daily consumption by education and household income | `Results/article/Table2.*` |
| Figures 1–3 | `Figures/article/Figure1.*`–`Figure3.*`; data in `Figures/figur_verileri/article/` |
| Tables S1–S14 | `Results/article/Supplementary/TableS1.*`–`TableS14.*` |
| Missing height and weight (Tables S13 and S14) | `Results/eksik_veri/` |
| Consumption by work status, on at least four days a week, in 2008–2012 and portions (notes to Tables S6 and S11) | `Results/ek_tuketim/` |
| Comparison with the Income and Living Conditions Survey of 2025 (note to Table S6) | `Results/ek_gyka/` |
| All numbers of the descriptive analysis | `Results/article/sayilar_article.json` (key `article` in `Results/sayilar.json`) |
| Reported height and weight, 2019–2025 | `Results/article/boy_kilo_2019_2025.csv` |
| Full output of the tests of the order of the series, condensed in Table S4 | `Results/Table1`–`Table4`, `Results/Supplementary/TableS1`–`TableS15`, `Figures/Figure1`–`Figure4`, `Figures/Supplementary/` |

`Results/article/Supplementary/` holds the tables as printed in the supplement; Table S4 condenses the tests of the order of the series, and Tables S6, S11 and S12 combine the output of `article.R` with that of `ek_tuketim.R`. The files in the last row carry the numbering of that analysis and not the numbering of the article.

## Data

- **Public aggregate data.** FAOSTAT Food Balances (2010 methodology and historic series), NCD-RisC 2026 adult body-mass index estimates, World Bank World Development Indicators (anemia, GDP, health expenditure, total fertility, UN IGME neonatal mortality, MMEIG maternal mortality), WHO Global Health Observatory, UN World Population Prospects 2024 (births by age of mother) and Eurostat (TurkStat registered live births). `Codes/indir.R` downloads them to `Girdi/indirilen/`; URLs, access dates, versions, licenses and MD5 checksums are listed in `Girdi/indirme_kaydi.csv`. The downloaded files are not included. The monthly consumer price indices used in Table S8 (Eurostat, prc_hicp_midx, 2015 = 100, accessed 22 December 2026) are in `Girdi/hicp_eurostat.csv`.
- **GBD 2023.** Files were downloaded manually from the GBD Results Tool (https://vizhub.healthdata.org/gbd-results/; GBD 2023). National files: all 204 countries and territories (only Türkiye, `location_id` 155, is used), years 1990–2023, metrics Number and Rate, ages All ages, Age-standardized and 15–49 years; female for maternal causes and genital prolapse, both sexes for neonatal causes; incidence and prevalence (`*_pi.csv`) or deaths and DALYs (`*_dd.csv`). Türkiye-only files: incidence of maternal disorders, maternal hypertensive disorders and maternal hemorrhage by five-year age group 15–49 (female); deaths due to neonatal disorders and neonatal preterm birth at early and late neonatal ages (both sexes); deaths and DALYs of maternal disorders (female); summary exposure values for high body-mass index and iron deficiency (women aged 15–49 years). The code expects the national files in the parent folder of the repository root and the Türkiye-only files in `Girdi/gbd_ek/`; file names, MD5 checksums, expected row counts and check values are given in `Codes/r_dogrulama.R`, and the run stops if a check fails. GBD data are not redistributed here; the derived annual series are in `Results/seriler.csv`.
- **Türkiye Health Survey microdata (2008, 2010, 2012, 2014, 2016, 2019, 2022, 2025).** Obtained from the Turkish Statistical Institute (TurkStat) under its microdata user agreement; under the confidentiality provisions of Statistical Law No. 5429 they cannot be redistributed. This repository contains no microdata and no person-level intermediate files. File names, row and column counts and MD5 checksums of the microdata files used are in `Results/denetim/tsa_dosya_bilgisi.csv`. Researchers can apply for the microdata through TurkStat. No estimate is reported for cells with fewer than 20 unweighted observations.
- **Income and Living Conditions Survey microdata (2025, cross-sectional).** Obtained from TurkStat under the same conditions and not included. `Codes/ek_gyka.R` reads the file named in the environment variable `GYKA_RDS` (or `GYKA_CSV`).
- **Registered births.** Live births by age group of mother from the birth statistics of TurkStat (News Bulletin No. 58018, 21 May 2026) are in `Girdi/dogum_tuik_yas.csv`.
- **Calibration anchors.** Measured obesity by age band from the published reports of the Türkiye Demographic and Health Surveys (2008, 2013, 2018) and the Türkiye Nutrition and Health Surveys (2010, 2017) is transcribed in `Girdi/kalibrasyon_olculmus.csv`; tables, pages and populations are documented in `Girdi/kalibrasyon_kaynak_notu.md` (in Turkish).

## Repository structure

- `Codes/`
  - `analiz.R`: single entry point; runs every stage and writes all tables, machine-readable results and figure data.
  - Modules: `r_yardimci.R` (paths, settings, seeds, helpers), `indir.R` (downloads), `r_dogrulama.R` (input checks), `r_seriler.R` (annual series), `r_tsa.R` and `r_kopru.R` (survey estimates, calibration, age–period panel), `r_birimkok.R` (unit root and break tests), `r_modeller.R` (model specifications and their MD5 checksum), `r_birimtest.R` (size and power simulations), `r_ty.R` (Toda–Yamamoto tests and bootstraps), `r_ardl.R` (ARDL and Gregory–Hansen), `r_tablolar.R` (tables), `r_denklem.R` and `denklemler_genel.txt` (equations), `ciktilari_yenile.R` (rewrites tables and figure data from saved results).
  - Descriptive analysis: `article.R` (entry point, run after `analiz.R`) and `r_article.R` (food groups, survey estimates and models, births, decomposition, tables), `article_ek.py` (Tables S3, S5 and S8), `figurler_article.py` (Figures 1–3) and `renk_denetimi_article.py` (color-vision and contrast checks).
  - Missing data and further consumption results: `eksik_veri.R` (imputation, assumptions, calibrations, Tables S13 and S14) and `ek_tuketim.R` (work status, at least four days a week, surveys of 2008–2012, portions); the analysis plan is `docs/missing_data_plan_EN.md`. `ek_gyka.R` compares the survey of 2025 with the Income and Living Conditions Survey.
  - Python: `figurler.py` and `figur_stili.py` (all figures), `etiketler.json` (labels shared by tables and figures), `altyazi_yaz.py` (figure captions), `kilavuz_metin.py` (question texts from the survey manuals), `xlsx_simge.py` (subscripts and superscripts in `tablolar_tumu.xlsx`), `python_ortam.py` (Python environment), `font_hazirla.py`, `glif_denetimi.py` and `renk_denetimi.py` (fonts, glyph and color-vision checks), `sayilar_karsilastir.py` and `yenileme_karsilastir.py` (comparison of two runs).
  - `fonts/`: typefaces used in the figures (SIL Open Font License 1.1; licenses and sources in `fonts/OFL_*.txt` and `fonts/KAYNAK.txt`).
- `Results/`
  - `article/`: tables of the article (`.docx`, `.csv`), one workbook with Tables 1, 2 and S1–S14 (`tablolar_article.xlsx`), `sayilar_article.json`, `kapi_article.csv` (checks of input and output values) and `sessionInfo_article.txt`.
  - `eksik_veri/` and `ek_tuketim/`: aggregated output of `eksik_veri.R` and `ek_tuketim.R` with their session information; `ek_gyka/`: aggregated output of `ek_gyka.R`.
  - `Table1`–`Table4` (`.docx`, `.csv`) and `tablolar_tumu.xlsx`: tables of the tests of the order of the series.
  - `sayilar.json`: every reported number in machine-readable form.
  - `seriler.csv` (annual series), `toda_yamamoto.csv` (all Toda–Yamamoto tests), `ardl.csv`, `model_belirlemeleri.csv` (model specifications), `hipotez_siniflamasi.csv`, `butunlesme_dereceleri.csv`, `egilimler.csv`, `h6_panel.csv`, `degisken_tanimlari.csv`, `dogrulama_kontrolleri.csv` (checks of input values).
  - `denklemler_*.md` and `.tex`: equations of every procedure.
  - Environment: `sessionInfo.txt`, `python_ortam.txt`, `paket_atiflari.txt` (package citations).
  - `Supplementary/`: Supplementary Tables S1–S15 (`.docx`, `.csv`) and their source files.
  - `denetim/`: aggregated audit files (specification checksums and time stamps, bootstrap unit tests, size simulations of the break and merge tests, GBD series summaries, calibration audit).
  - `log/`: run log and step durations.
- `Figures/`: `article/` (Figures 1–3 of the article with captions), and Figures 1–4 and `Supplementary/` Figures S1–S3 of the tests of the order of the series (PNG and LZW-compressed TIFF at 600 dpi, PDF with embedded fonts); `figur_altyazilari.md` (captions); `figur_verileri/` (aggregated data from which every figure is drawn).
- `docs/`: `veri_sozlugu_EN.md` (data dictionary of the CSV outputs, in English), `missing_data_plan_EN.md` (analysis plan for missing height and weight and for consumption by work status) and `ilk_kilit/` (an earlier version of the specification files with its lock record).
- `Girdi/`: download log, calibration anchors and consumer price indices (see Data).
- `renv.lock`: versions of the R packages; `LICENSE`, `CITATION.cff`, `.zenodo.json`.

Column names and some coded values in the CSV files are in Turkish; `docs/veri_sozlugu_EN.md` translates them.

## How to run

All commands are run from the repository root.

1. Set the location of the Türkiye Health Survey microdata in `Codes/r_yardimci.R` (`TSA_KLASOR`) and in `Codes/kilavuz_metin.py` (`TSA`), and place the GBD files as described under Data.
2. Run:

```
python Codes/python_ortam.py > Results/python_ortam.txt
python Codes/kilavuz_metin.py
Rscript Codes/analiz.R
python Codes/figurler.py
Rscript Codes/article.R
python Codes/article_ek.py
python Codes/figurler_article.py
Rscript Codes/ek_tuketim.R
Rscript Codes/eksik_veri.R
Rscript Codes/ek_gyka.R
```

- `analiz.R` downloads the public data if they are missing, checks the inputs, builds the series and survey estimates, runs the unit root and break tests, writes the model specifications with an MD5 checksum and time stamp before the Toda–Yamamoto step, runs the simulations, the Toda–Yamamoto, ARDL and panel analyses, and writes all outputs to `Results/` and the figure data to `R_Data ve Python Data/figur_verileri/`. Derived data and caches are written to `R_Data ve Python Data/`, which is not part of this repository.
- `article.R` reads the results saved by `analiz.R`, checks them against expected values and writes `Results/article/`; `article_ek.py` is run after it, because `article.R` starts from an empty folder.
- `ek_tuketim.R` and `eksik_veri.R` read the survey microdata and the results saved by `article.R`, check them against expected values (`kapi.csv`) and stop if a value differs; `eksik_veri.R` took about 30 minutes.
- The figures can be redrawn without the microdata: copy `Figures/figur_verileri/` to `R_Data ve Python Data/figur_verileri/` and run `python Codes/figurler.py` (selected figures: `python Codes/figurler.py 2 S1`) or `python Codes/figurler_article.py` (selected figures: `python Codes/figurler_article.py 1 3`). With the package versions in `Results/python_ortam.txt` the figures of the article are reproduced pixel by pixel.
- Settings are environment variables (read in `Codes/r_yardimci.R`, `Codes/analiz.R` and `Codes/r_ardl.R`): `ANALIZ_ISCI` (parallel workers, default 14), `B_ANA` (main bootstrap, 10,000), `B_DUY` (sensitivity analyses, 5000), `B_ARDL` (5000), `B_PANEL` (9999), `ARDL_R` (exact bounds simulation, 40,000), `LS_TEKRAR` (1000), `BT_TEKRAR` (1000), `H_CEKILIS` (1000), `DUZ_TEKRAR` (200).
- A full run took about 35 minutes on Windows 11 with 14 parallel workers (`Results/log/analiz_sureleri.csv`).

## Environment and reproducibility

- R 4.6.1 with urca, vars, strucchange, ARDL, survey, fixest, sandwich, mice and fwildclusterboot, among others; `renv.lock` records the R package versions and `Results/sessionInfo.txt` the session; the versions used for the imputation (mice 3.19.0) are in `Results/eksik_veri/sessionInfo_eksik_veri.txt`. Python 3.13 with matplotlib, numpy, pandas, Pillow, fonttools, colorspacious and PyMuPDF (`Results/python_ortam.txt`).
- The main seed is 20261206 (`TOHUM` in `Codes/r_yardimci.R`); every bootstrap and simulation task derives its seed from it.
- In each run, the model specifications are written to `Results/model_belirlemeleri.csv` with an MD5 checksum and time stamp before the MWALD step (`Results/denetim/belirleme_kilidi.csv`); `docs/ilk_kilit/` holds an earlier version of these files with its lock record.

## Authors

- Sena Sayan, Department of Obstetrics and Gynecology, Prof. Dr. Cemil Taşcıoğlu City Hospital, Istanbul, Türkiye (ORCID [0000-0001-6758-1127](https://orcid.org/0000-0001-6758-1127))
- Salim Yılmaz, Department of Healthcare Management, Faculty of Health Sciences, Acibadem Mehmet Ali Aydinlar University, Istanbul, Türkiye (ORCID [0000-0003-2405-5084](https://orcid.org/0000-0003-2405-5084))
- Ahmet Murat Günal, Department of Nutrition and Dietetics, Faculty of Health Sciences, Haliç University, Istanbul, Türkiye (ORCID [0000-0001-9109-1080](https://orcid.org/0000-0001-9109-1080))

## License

The code is released under the MIT License (`LICENSE`). The aggregated outputs (tables, figures, figure data and results files) are released under the Creative Commons Attribution 4.0 International License (CC BY 4.0). The font files in `Codes/fonts/` are distributed under the SIL Open Font License 1.1.
