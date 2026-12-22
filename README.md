# Stable energy supply, rising obesity in women: maternal and neonatal outcomes and nutrition policy for pregnancy in Türkiye, 1990–2023

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24949638.svg)](https://doi.org/10.5281/zenodo.24949638)

This repository contains the analysis code and aggregated outputs of a single-country ecological time-series study of Türkiye, 1990–2023 (34 years), that asks where nutrition policy for pregnancy could act. It tests whether changes in national food supply (FAO food balance sheets) and in obesity among women (NCD Risk Factor Collaboration) preceded changes in the national burden of maternal and neonatal disorders, expressed per live birth from Global Burden of Disease (GBD) 2023 estimates and UN World Population Prospects 2024 births: maternal hypertensive disorders, maternal hemorrhage, deaths due to neonatal disorders and deaths due to neonatal preterm birth.

The analysis comprises:

- unit root, stationarity and structural break tests, with a rule that fixes the order of integration of each series;
- Toda–Yamamoto modified Wald (MWALD) tests in levels VARs with three specifications (S0 without break terms, S1 with rule-based break terms, S2 with Fourier terms), leveraged residual and wild bootstrap inference (B = 10,000) and Holm adjustment over nine primary tests;
- ARDL bounds tests with exact and bootstrap critical values, and Gregory–Hansen tests;
- genital prolapse prevalence as a negative control outcome;
- Monte Carlo estimates of the size and power of the tests for series of the same length and smoothness, including a unit-root-imposed bootstrap;
- sensitivity analyses A–N (external outcome series, FAO series treatment, lag order, window ending in 2019, conditioning variables, age-standardized rates, moving averages, neonatal deaths at age <28 days, GBD uncertainty intervals, an alternative live-birth denominator and obesity in women aged 20–49 years);
- a synthetic-cohort bridge from eight waves of the Türkiye Health Survey (2008–2025): survey-weighted obesity of women aged 15–49 years, calibrated to measured obesity in the 2013 and 2018 Türkiye Demographic and Health Surveys, and an age–period panel against age-specific GBD estimates with wild cluster bootstrap inference.

Exploratory analyses are marked in the table notes.

## Data

- **Public aggregate data.** FAOSTAT Food Balances (2010 methodology and historic series), NCD-RisC 2026 adult body-mass index estimates, World Bank World Development Indicators (anemia, GDP, health expenditure, total fertility, UN IGME neonatal mortality, MMEIG maternal mortality), WHO Global Health Observatory, UN World Population Prospects 2024 and Eurostat (TurkStat registered live births). `Codes/indir.R` downloads them to `Girdi/indirilen/`; URLs, access dates, versions, licenses and MD5 checksums are listed in `Girdi/indirme_kaydi.csv`. The downloaded files are not included.
- **GBD 2023.** Files were downloaded manually from the GBD Results Tool (https://vizhub.healthdata.org/gbd-results/; GBD 2023). National files: all 204 countries and territories (only Türkiye, `location_id` 155, is used), years 1990–2023, metrics Number and Rate, ages All ages, Age-standardized and 15–49 years; female for maternal causes and genital prolapse, both sexes for neonatal causes; incidence and prevalence (`*_pi.csv`) or deaths and DALYs (`*_dd.csv`). Türkiye-only files: incidence of maternal disorders, maternal hypertensive disorders and maternal hemorrhage by five-year age group 15–49 (female); deaths due to neonatal disorders and neonatal preterm birth at early and late neonatal ages (both sexes); deaths and DALYs of maternal disorders (female); summary exposure values for high body-mass index and iron deficiency (women aged 15–49 years). The code expects the national files in the parent folder of the repository root and the Türkiye-only files in `Girdi/gbd_ek/`; file names, MD5 checksums, expected row counts and check values are given in `Codes/r_dogrulama.R`, and the run stops if a check fails. GBD data are not redistributed here; the derived annual series are in `Results/seriler.csv`.
- **Türkiye Health Survey microdata (2008, 2010, 2012, 2014, 2016, 2019, 2022, 2025).** Obtained from the Turkish Statistical Institute (TurkStat) under its microdata user agreement; under the confidentiality provisions of Statistical Law No. 5429 they cannot be redistributed. This repository contains no microdata and no person-level intermediate files. File names, row and column counts and MD5 checksums of the microdata files used are in `Results/denetim/tsa_dosya_bilgisi.csv`. Researchers can apply for the microdata through TurkStat. No estimate is reported for cells with fewer than 20 unweighted observations.
- **Calibration anchors.** Measured obesity by age band from the published reports of the Türkiye Demographic and Health Surveys (2008, 2013, 2018) and the Türkiye Nutrition and Health Surveys (2010, 2017) is transcribed in `Girdi/kalibrasyon_olculmus.csv`; tables, pages and populations are documented in `Girdi/kalibrasyon_kaynak_notu.md` (in Turkish).

## Repository structure

- `Codes/`
  - `analiz.R`: single entry point; runs every stage and writes all tables, machine-readable results and figure data.
  - Modules: `r_yardimci.R` (paths, settings, seeds, helpers), `indir.R` (downloads), `r_dogrulama.R` (input checks), `r_seriler.R` (annual series), `r_tsa.R` and `r_kopru.R` (survey estimates, calibration, age–period panel), `r_birimkok.R` (unit root and break tests), `r_modeller.R` (model specifications and their MD5 checksum), `r_birimtest.R` (size and power simulations), `r_ty.R` (Toda–Yamamoto tests and bootstraps), `r_ardl.R` (ARDL and Gregory–Hansen), `r_tablolar.R` (tables), `r_denklem.R` and `denklemler_genel.txt` (equations), `ciktilari_yenile.R` (rewrites tables and figure data from saved results).
  - Python: `figurler.py` and `figur_stili.py` (all figures), `etiketler.json` (labels shared by tables and figures), `altyazi_yaz.py` (figure captions), `kilavuz_metin.py` (question texts from the survey manuals), `xlsx_simge.py` (subscripts and superscripts in `tablolar_tumu.xlsx`), `python_ortam.py` (Python environment), `font_hazirla.py`, `glif_denetimi.py` and `renk_denetimi.py` (fonts, glyph and color-vision checks), `sayilar_karsilastir.py` and `yenileme_karsilastir.py` (comparison of two runs).
  - `fonts/`: typefaces used in the figures (SIL Open Font License 1.1; licenses and sources in `fonts/OFL_*.txt` and `fonts/KAYNAK.txt`).
- `Results/`
  - `Table1`–`Table4` (`.docx`, `.csv`) and `tablolar_tumu.xlsx` (all tables in one workbook).
  - `sayilar.json`: every reported number in machine-readable form.
  - `seriler.csv` (annual series), `toda_yamamoto.csv` (all Toda–Yamamoto tests), `ardl.csv`, `model_belirlemeleri.csv` (model specifications), `hipotez_siniflamasi.csv`, `butunlesme_dereceleri.csv`, `egilimler.csv`, `h6_panel.csv`, `degisken_tanimlari.csv`, `dogrulama_kontrolleri.csv` (checks of input values).
  - `denklemler_*.md` and `.tex`: equations of every procedure.
  - Environment: `sessionInfo.txt`, `python_ortam.txt`, `paket_atiflari.txt` (package citations).
  - `Supplementary/`: Supplementary Tables S1–S15 (`.docx`, `.csv`) and their source files.
  - `denetim/`: aggregated audit files (specification checksums and time stamps, bootstrap unit tests, size simulations of the break and merge tests, GBD series summaries, calibration audit).
  - `log/`: run log and step durations.
- `Figures/`: Figures 1–4 and `Supplementary/` Figures S1–S3 (PNG and LZW-compressed TIFF at 600 dpi, PDF with embedded fonts); `figur_altyazilari.md` (captions); `figur_verileri/` (aggregated data from which every figure is drawn).
- `docs/`: `veri_sozlugu_EN.md` (data dictionary of the CSV outputs, in English) and `ilk_kilit/` (an earlier version of the specification files with its lock record).
- `Girdi/`: download log and calibration anchors (see Data).
- `renv.lock`: versions of the R packages; `LICENSE`, `CITATION.cff`, `.zenodo.json`.

Column names and some coded values in the CSV files are in Turkish; `docs/veri_sozlugu_EN.md` translates them.

| Item | Files |
|---|---|
| Table 1, data sources and series | `Results/Table1.*` |
| Table 2, unit root and break tests | `Results/Table2.*` |
| Table 3, Toda–Yamamoto tests (S1 and S3) | `Results/Table3.*` |
| ARDL bounds tests of the main models (reported in the text) | `Results/Table4.*` |
| Tables S1–S15 | `Results/Supplementary/TableS*.*` |
| Figures 1–4 | `Figures/Figure*.*` |
| Figures S1–S3 | `Figures/Supplementary/FigureS*.*` |

## How to run

All commands are run from the repository root.

1. Set the location of the Türkiye Health Survey microdata in `Codes/r_yardimci.R` (`TSA_KLASOR`) and in `Codes/kilavuz_metin.py` (`TSA`), and place the GBD files as described under Data.
2. Run:

```
python Codes/python_ortam.py > Results/python_ortam.txt
python Codes/kilavuz_metin.py
Rscript Codes/analiz.R
python Codes/figurler.py
```

- `analiz.R` downloads the public data if they are missing, checks the inputs, builds the series and survey estimates, runs the unit root and break tests, writes the model specifications with an MD5 checksum and time stamp before the Toda–Yamamoto step, runs the simulations, the Toda–Yamamoto, ARDL and panel analyses, and writes all outputs to `Results/` and the figure data to `R_Data ve Python Data/figur_verileri/`. Derived data and caches are written to `R_Data ve Python Data/`, which is not part of this repository.
- The figures can be redrawn without the microdata: copy `Figures/figur_verileri/` to `R_Data ve Python Data/figur_verileri/` and run `python Codes/figurler.py` (selected figures: `python Codes/figurler.py 2 S1`).
- Settings are environment variables (read in `Codes/r_yardimci.R`, `Codes/analiz.R` and `Codes/r_ardl.R`): `ANALIZ_ISCI` (parallel workers, default 14), `B_ANA` (main bootstrap, 10,000), `B_DUY` (sensitivity analyses, 5000), `B_ARDL` (5000), `B_PANEL` (9999), `ARDL_R` (exact bounds simulation, 40,000), `LS_TEKRAR` (1000), `BT_TEKRAR` (1000), `H_CEKILIS` (1000), `DUZ_TEKRAR` (200).
- A full run took about 35 minutes on Windows 11 with 14 parallel workers (`Results/log/analiz_sureleri.csv`).

## Environment and reproducibility

- R 4.6.1 with urca, vars, strucchange, ARDL, survey, fixest, sandwich and fwildclusterboot, among others; `renv.lock` records all R package versions and `Results/sessionInfo.txt` the session. Python 3.13 with matplotlib, numpy, pandas, Pillow, fonttools, colorspacious and PyMuPDF (`Results/python_ortam.txt`).
- The main seed is 20261206 (`TOHUM` in `Codes/r_yardimci.R`); every bootstrap and simulation task derives its seed from it.
- In each run, the model specifications are written to `Results/model_belirlemeleri.csv` with an MD5 checksum and time stamp before the MWALD step (`Results/denetim/belirleme_kilidi.csv`); `docs/ilk_kilit/` holds an earlier version of these files with its lock record.

## Authors

- Sena Sayan, Department of Obstetrics and Gynecology, Prof. Dr. Cemil Taşcıoğlu City Hospital, Istanbul, Türkiye (ORCID [0000-0001-6758-1127](https://orcid.org/0000-0001-6758-1127))
- Salim Yılmaz, Department of Healthcare Management, Faculty of Health Sciences, Acibadem Mehmet Ali Aydinlar University, Istanbul, Türkiye (ORCID [0000-0003-2405-5084](https://orcid.org/0000-0003-2405-5084))
- Ahmet Murat Günal, Department of Nutrition and Dietetics, Faculty of Health Sciences, Haliç University, Istanbul, Türkiye (ORCID [0000-0001-9109-1080](https://orcid.org/0000-0001-9109-1080))

## License

The code is released under the MIT License (`LICENSE`). The aggregated outputs (tables, figures, figure data and results files) are released under the Creative Commons Attribution 4.0 International License (CC BY 4.0). The font files in `Codes/fonts/` are distributed under the SIL Open Font License 1.1.
