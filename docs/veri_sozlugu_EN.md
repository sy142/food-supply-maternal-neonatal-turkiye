# Data dictionary for the aggregated CSV outputs

**What these files are.** This dictionary describes the CSV outputs of the analysis package (food supply, consumption and obesity in women, and maternal and neonatal disease burden, Türkiye, 1990–2025). All files are aggregated outputs: annual national series, test statistics, model specifications, simulation results and survey-weighted estimates for survey waves, age groups or birth cohorts. They contain no individual-level data; person-level survey derivatives are not part of the shared package. Covered: every CSV directly in `Results/`, `Results/Supplementary/` and `Results/denetim/` (audit files), except the article tables `Table*.csv` and `TableS*.csv`, which are already in English. Files are written by R `data.table::fwrite`: UTF-8 with byte-order mark, comma-separated, decimal point, empty field = missing (NA), logical values `TRUE`/`FALSE`. The producing function is given for each file (`Codes/analiz.R` calls all of them).

**How to read the Turkish codes.** Column names and some coded values are Turkish (mostly ASCII spelling; a few keep Turkish letters, e.g. `kpss_durağan`). Every column is translated in the file sections below; coded values are translated in the "Unit / values" column or in the shared code tables (Section A). Recurring words: *seri* series, *yil* year, *dalga* survey wave, *yas* age, *kohort* birth cohort, *fark* difference (or first difference), *alt*/*ust* lower/upper bound, *sayi* count, *oran* ratio, *pay* share, *yuzde* percent, *ort* mean, *toplam* total, *kirilma* break, *sinama* test, *istatistik* statistic, *kritik* critical value, *red* rejected, *gecti* passed, *durum* status, *neden* reason, *senaryo* scenario, *belirleme* specification, *belirleyici* deterministic terms, *tekrar* replications, *tohum* random seed, *ters* reverse direction, *yon* direction, *beklenen* expected, *aile* test family, *hipotez* hypothesis, *kaynak* source, *birim* unit, *eksik* missing, *gecerli* valid, *isaret* flag, *kalibre* calibrated, *oz bildirim* self-reported.

**Glossary of shared abbreviations.**

- **S0, S1, S2, S3** (`belirleme`): Toda–Yamamoto specifications of the same levels VAR. S0: constant and linear trend; lag order p by the Schwarz criterion (SC), raised once by 1 if serial correlation remains. S1 (main): S0 plus break terms admitted by the break-term rule (sup-F of the outcome equation, Chow tests at known event years, Lee–Strazicich breaks with Bai–Perron support, outlying residual years); at most 2 level or trend shifts and 1 pulse; p of S0. S2: constant, trend and one Fourier sine–cosine pair (frequency k ∈ {1, 2, 3} minimizing the residual sum of squares); p of S0. S3: label for S1 models in which d_max was capped at 2 because a modeled series appeared above I(2); with the uncapped d_max these models are not estimable.
- **DU, DT, DP**: level-shift (step) dummy, trend-shift dummy and pulse dummy; suffix = year (Table A4).
- **MWALD**: modified Wald statistic of the Toda–Yamamoto test: the first p lags of X are jointly zero in the Y equation of a VAR(p + d_max) in levels; asymptotically χ² with p × (number of X series) degrees of freedom; inference by bootstrap under the null.
- **d_max**: highest integration order among the series of a model, entered as extra unrestricted lags; capped at 2 (S3).
- **ARDL**: autoregressive distributed lag model in conditional error-correction form with Pesaran–Shin–Smith bounds F and t tests (case III main, case IV sensitivity).
- **Holm**: Holm step-down adjustment over the nine primary tests (M1–M5, M7–M10; S1, forward direction; m = 9).
- **BH**: Benjamini–Hochberg q value (false discovery rate) for the same nine tests (Supplementary only).
- Other abbreviations: TY, Toda–Yamamoto; p_max, maximum lag considered; SC, Schwarz (Bayesian) information criterion; AIC, Akaike information criterion; LB, live births; UI, uncertainty interval; MC SE, Monte Carlo standard error; ECM/UECM, (unrestricted) error-correction model; ADF, PP, KPSS, DF-GLS, ZA, LS, BP, GH: augmented Dickey–Fuller, Phillips–Perron, Kwiatkowski–Phillips–Schmidt–Shin, Dickey–Fuller GLS, Zivot–Andrews, Lee–Strazicich, Bai–Perron, Gregory–Hansen tests; FBS/FBSH, FAO food balance sheets (2010 methodology) and historic food balances; GBD, Global Burden of Disease 2023; WPP, UN World Population Prospects 2024; WDI, World Bank World Development Indicators; GHO, WHO Global Health Observatory; NCD-RisC, NCD Risk Factor Collaboration; UN IGME, UN Inter-agency Group for Child Mortality Estimation; MMEIG, Maternal Mortality Estimation Inter-Agency Group; THS, Türkiye Health Survey (Türkiye Sağlık Araştırması, TurkStat; Turkish abbreviation TSA, kept in file and column names such as `tsa_*`); TDHS (Turkish TNSA), Türkiye Demographic and Health Survey; TNHS (Turkish TBSA, kept in file and column names), Türkiye Nutrition and Health Survey; URB, unit-root-imposed bootstrap (exploratory; `urb_*` files); HTP (Turkish SDP), Health Transformation Program; SEV, summary exposure value; BMI, body-mass index.

---

## A. Shared code tables

### A1. Series codes

Level series (as in `Results/seriler.csv`). Transformed codes: prefix `ln` = natural logarithm (e.g. `lnDES`); prefix `lg` = logit of the percentage divided by 100 (`lgOBF`, `lgOBF2049`, `lgANE`, `lgSFE`). Integration orders are written `series:I(d)`; `I(3)` means "above I(2)" (not stationary even in second differences).

| Code | Meaning | Unit |
|---|---|---|
| DES | Dietary energy supply (FAO; FBSH 1990–2009 scaled by the 2010–2013 overlap ratio, FBS 2010–2023) | kcal/capita/day |
| SFE | Share of dietary energy from sugar and sweeteners, vegetable oils and animal fats | % of DES |
| ASP | Animal protein supply | g/capita/day |
| FV | Fruit and vegetable supply | g/capita/day |
| PUL | Pulse supply (audit only, not modeled) | g/capita/day |
| CER | Share of dietary energy from cereals excluding beer (audit only, not modeled) | % of DES |
| OBF | Obesity prevalence (BMI ≥ 30 kg/m²), women aged 20 years or older, age-standardized (NCD-RisC 2026, modeled) | % |
| OBF2049 | Obesity prevalence, women aged 20–49 years: NCD-RisC 2026 age-specific estimates weighted by the WHO standard population (scenario N) | % |
| ANE | Anemia prevalence, women aged 15–49 years (WHO modeled estimate via WDI) | % |
| HDP | Maternal hypertensive disorders, modeled incident events per 1000 live births (GBD 2023 / UN WPP 2024; not a risk per pregnancy) | per 1000 LB |
| MH | Maternal hemorrhage, modeled incident events per 1000 live births | per 1000 LB |
| NEO | Deaths due to neonatal disorders (all ages) per 1000 live births | per 1000 LB |
| PTB | Deaths due to neonatal preterm birth (all ages) per 1000 live births | per 1000 LB |
| ENC | Deaths due to neonatal encephalopathy (birth asphyxia and trauma) per 1000 live births (not modeled) | per 1000 LB |
| MD | Maternal disorders, modeled incident events per 1000 live births (not modeled) | per 1000 LB |
| HDPd | Maternal hypertensive disorders deaths per 100,000 live births (not modeled) | per 100,000 LB |
| MHd | Maternal hemorrhage deaths per 100,000 live births (not modeled) | per 100,000 LB |
| MDd | Maternal disorders deaths per 100,000 live births (scenario A2) | per 100,000 LB |
| NEO28 | Deaths due to neonatal disorders at age <28 days per 1000 live births (scenario K) | per 1000 LB |
| PTB28 | Deaths due to neonatal preterm birth at age <28 days per 1000 live births (scenario K) | per 1000 LB |
| HDPt, MHt, NEOt, PTBt | HDP, MH, NEO and PTB per 1000 TurkStat registered live births instead of UN WPP live births (scenario L1; 1995–2023) | per 1000 LB |
| PRO | Genital prolapse prevalence, age-standardized (negative control outcome) | per 100,000 women |
| HDPr | Maternal hypertensive disorders incidence, age-standardized (scenario G1) | per 100,000 women |
| MHr | Maternal hemorrhage incidence, age-standardized (not modeled) | per 100,000 women |
| NEOr | Deaths due to neonatal disorders, age-standardized (scenario G1) | per 100,000 population |
| PTBr | Deaths due to neonatal preterm birth, age-standardized (scenario G1) | per 100,000 population |
| GDP | GDP per capita, PPP, constant 2021 international $ (WDI) | international $ |
| TFR | Total fertility rate (WDI) | births per woman |
| CHE | Current health expenditure per capita, PPP, current international $ (WDI) | international $ |
| NMR | Neonatal mortality rate (UN IGME via WDI) | per 1000 LB |
| MMR | Maternal mortality ratio (MMEIG via WDI) | per 100,000 LB |

### A2. Model codes

From `Codes/r_modeller.R`. Direction "X → Y" means that lags of X are tested in the equation of Y; "| Z" marks a conditioning series in a trivariate VAR. Family (`aile`): `birincil` primary, `ikincil` secondary, `keşifsel` exploratory, `negatif` negative control, `negatif ek` additional negative control, `duyarlilik` sensitivity-only model. Expected sign (`beklenen`): `+` positive, `−` negative, `yok` none expected.

| Code | Direction | Hypothesis | Family | Expected sign | Matched negative control |
|---|---|---|---|---|---|
| M1 | lnDES → lgOBF | H1 | birincil | + | M19 |
| M2 | SFE → lgOBF | H1 | birincil | + | NK3 |
| M3 | lgOBF → lnHDP | H2 | birincil | + | NK5 |
| M4 | lnDES → lnHDP | H3 | birincil | + | M19 |
| M5 | SFE → lnHDP | H3 | birincil | + | NK3 |
| M6a | SFE → lnHDP \| lgOBF | H3 | ikincil | + | |
| M6b | SFE, lgOBF → lnHDP (joint test; no reverse test) | H3 | ikincil | + | |
| M7 | lnASP → lnNEO | H4 | birincil | − | M20 |
| M8 | lnFV → lnNEO | H4 | birincil | − | NK4 |
| M9 | lnASP → lnPTB | H4 | birincil | − | M20 |
| M10 | lnFV → lnPTB | H4 | birincil | − | NK4 |
| M11 | lnASP → lnNEO \| lnGDP | H4 | ikincil | − | |
| M12 | lnFV → lnNEO \| lnGDP | H4 | ikincil | − | |
| M13 | lnASP → lnPTB \| lnGDP | H4 | ikincil | − | |
| M14 | lnFV → lnPTB \| lnGDP | H4 | ikincil | − | |
| M15 | lnASP → lgANE (p_max 2, at least 20 years) | H5 | keşifsel | − | |
| M16 | lgANE → lnMH (p_max 2, at least 20 years) | H5 | keşifsel | + | |
| M17 | lgANE → lnPTB (p_max 2, at least 20 years) | H5 | keşifsel | + | |
| M19 | lnDES → lnPRO | NK | negatif | yok | |
| M20 | lnASP → lnPRO | NK | negatif | yok | |
| NK3 | SFE → lnPRO | NK | negatif ek | yok | |
| NK4 | lnFV → lnPRO | NK | negatif ek | yok | |
| NK5 | lgOBF → lnPRO | NK | negatif ek | yok | |
| M3b | lgOBF2049 → lnHDP (scenario N; reverse direction also tested) | H2 | duyarlilik | + | |
| A2_X_Y | Scenario A2 models: X ∈ {lnDES, SFE, lgOBF} → Y ∈ {MDd, MMR} (ln scale), 2000–2023, p_max 2 (e.g. `A2_SFE_MMR` = SFE → lnMMR) | A | duyarlilik | + | |

Hypotheses (`hipotez`): H1 energy-dense food supply precedes obesity in women; H2 obesity in women precedes maternal hypertensive disorders; H3 energy-dense food supply precedes maternal hypertensive disorders; H4 animal protein and fruit and vegetable supply precede deaths due to neonatal disorders and neonatal preterm birth; H5 exploratory (animal protein, anemia and maternal and neonatal outcomes); NK negative controls (food supply and genital prolapse); A sensitivity scenario A2 (no hypothesis). H6 is the bridge panel of `h6_panel.csv` (called M18 in the report); it is not a VAR model and has no model code in the CSVs.

### A3. Scenario codes

`ana` = main analysis. Sensitivity scenarios (`Codes/r_modeller.R`, `duyarlilik_senaryolari`; each uses its own S1 rule and forward direction only):

| Code | English meaning | Models |
|---|---|---|
| A1 | External neonatal series (UN IGME NMR) in place of GBD | M7, M8 with lnNMR as Y |
| A2 | Maternal deaths: GBD MDd and MMEIG MMR as outcomes, 2000–2023, p_max = 2 | A2_X_Y models |
| B1 | Unscaled FAO series (historic values not scaled) with a 2010 level-shift dummy forced into S1 | M1, M2, M4, M5, M7–M10 |
| B2 | Old FBS methodology (FBSH) only, 1990–2013 | M1, M2, M4, M5, M7–M10 |
| B3 | Logit-transformed SFE (lgSFE) | M2, M5 |
| C2 | Maximum lag p_max = 2 | nine primary models |
| C4 | Maximum lag p_max = 4 | nine primary models |
| D | Window 1990–2019 (before COVID-19); every step re-done inside the window (unit roots, series-level breaks, 2010 merged-series test, break rule, lags, bootstrap) | nine primary models |
| E | Fourier Toda–Yamamoto; reported as specification S2 inside the main files, not as a scenario code | |
| F | Conditional on ln GDP | M1–M5 |
| F2 | Conditional on ln CHE, 2000–2022, p_max = 2 (no model estimable) | M1–M5 |
| G1 | Age-standardized GBD rates (lnHDPr, lnNEOr, lnPTBr) as outcomes instead of rates per 1000 live births | M3–M5, M7–M10 |
| G2 | Conditional on ln TFR (no model estimable) | M3–M5, M7–M10 |
| H | GBD uncertainty, bounding analysis (`duyarlilik_H_gbd_belirsizligi.csv`) | M3–M5, M7–M10 |
| I | Trailing three-year moving average of the exposures (current and two previous years; window 1992–2023); every step inside the window | M1, M2, M4, M5, M7–M10 |
| J | Calibration rule and weighting of the H6 panel, J1–J6 (`h6_panel.csv`; J6 weights cells by UN WPP births) | H6 panel |
| K | GBD deaths at age <28 days (lnNEO28, lnPTB28) as outcomes | M7–M10 |
| L1 | TurkStat registered live births as denominator (lnHDPt, lnNEOt, lnPTBt), 1995–2023 | M3–M5, M7–M10 |
| L2 | UN WPP live births as denominator over the same years as L1, 1995–2023 | M3–M5, M7–M10 |
| N | Obesity in women aged 20–49 years (lgOBF2049) in place of OBF; forward and reverse direction | M3b |
| BYa_yyyy, BYb_yyyy | End-year scan of M3 and NK5 (descriptive; `m3_bitis_yili.csv`, Figure S3): window 1990–yyyy, yyyy = 2016–2023; `a` = S1 rule applied anew in each window, `b` = fixed common specification (constant and trend, p = 3, d_max = 2); in `model_belirlemeleri.csv` and `m3_bitis_yili.csv` only | M3, NK5 |

### A4. Deterministic and break terms

Used in `belirleyici`, `belirleyici_S1`, `kirilma_terimleri`, `kuklalar`, `terim`, `dislanan_aday` and `degisken`. Composite values list terms separated by `, ` (or `;` within one `terim` value).

| Token | Meaning |
|---|---|
| `sabit` | Constant (intercept), c |
| `trend` | Linear trend t = 1, 2, …, T |
| `f_sin`, `f_cos` | Fourier terms sin(2πkt/T) and cos(2πkt/T) of specification S2 (k in `fourier_k_S2`) |
| `DUyyyy` | Level-shift dummy: 1 from year yyyy onward, 0 before. Values present: DU1999–DU2017 |
| `DTyyyy` | Trend-shift dummy: max(0, year − yyyy + 1). Values present: DT2003, DT2010 (only as candidates in `terim` and `dislanan_aday`) |
| `DPyyyy` | Pulse dummy: 1 in year yyyy only. Values present: DP2001, DP2012, DP2013, DP2017, DP2018, DP2019, DP2021, DP2022 |
| `DPyyyy_zzzz` | Pulse dummy equal to 1 in years yyyy–zzzz. Values present: DP2020_2021, DP2021_2023 |
| `ΔDUyyyy` | First difference of DUyyyy (a one-year pulse), used in the ARDL model in first differences |
| `Δ…`, `Δ²…` | In `urb_*` files: first or second difference of a deterministic term in the equation of a series differenced once or twice (e.g. `Δ²DU2011` = a pair of pulses, +1 in 2011 and −1 in 2012); `Δsabit`, `Δ²sabit`, `Δ²trend` vanish and are listed in `dusen_terimler` |

Candidate labels (`aday`) and event codes:

| Code | Meaning |
|---|---|
| `SDP2003` | Health Transformation Program, 2003; level and trend shift (DU2003, DT2003); candidate only in models with a maternal or neonatal outcome |
| `FBS2010` | FAO food balance methodology change, 2010; level shift DU2010; candidate in models with a food supply exposure |
| `COVID` | COVID-19, 2020–2021; pulse DP2020_2021; candidate in models with a maternal series |
| `KRIZ2001` | Economic crisis, 2001; pulse DP2001; candidate in models with an exposure or income series |
| `FIYAT2018` | Food price shock, 2018; pulse DP2018 |
| `FIYAT2021` | Food price shock, 2021–2023; pulse DP2021_2023 |
| `supF@yyyy` | Break suggested by the Andrews sup-F test of the Y equation (S0); yyyy = first year of the new regime |
| `LS@yyyy` | Lee–Strazicich break (unit root rejected) supported by a Bai–Perron break within ±1 year, at a year that is not an event year; yyyy = first year of the new regime |
| `aykiri@yyyy` | Outlying year: standardized Y-equation residual with \|z\| > 3 (pulse candidate) |

### A5. Recurring status values

| Column | Value | English |
|---|---|---|
| `durum` (models) | `kestirildi` | estimated |
| | `kestirilemedi` | not estimable |
| `neden` | `parametre / T > 0.45` | parameters per equation divided by T exceed 0.45 |
| | `üç değişkenli p + d_max = 5 > 4` | trivariate model with p + d_max = 5 > 4 |
| | empty | estimated (no reason needed) |
| `bootstrap_turu` | `kalinti` | residual bootstrap (leverage-adjusted, centered residuals resampled by year across equations) |
| | `wild` | wild bootstrap with Rademacher weights (one sign per year, shared across equations); used in S1 when the multivariate ARCH-LM test rejects |
| `d_max_kurali` | `talimat` | d_max set by the decision rule (highest integration order of the model's series) |
| | `S3: d_max 2 ile sınırlandı (<series> I(2) üstü göründü)` | S3: d_max capped at 2 (<series> appeared above I(2)); series named: lgOBF, lgOBF2049, lnHDP, lnNEO, lnPTB, lnPRO |
| | `sabit ortak belirleme (K87b)` | fixed common specification of the end-year scan (`BYb_yyyy`): constant and trend, p = 3, d_max = 2 |
| `karar_belirlemesi` | `S1` | the decision uses specification S1 |
| | `S3 (S1 kestirilemez: I(2) üstü seri)`, `S3 (S1 kestirilemez)` | the decision uses S3 (S1 not estimable: a series above I(2)) |
| `tani_durumu` | `sağlıyor` | S1 meets all eight required diagnostics (Breusch–Godfrey orders 1 and 2, adjusted portmanteau, root modulus, parameters per T, OLS-CUSUM, CUSUMSQ, Andrews sup-F) and p ≥ d_max |
| | `tanıları sağlamıyor` | S1 does not meet the required diagnostics |
| `beklenen` | `+`, `−`, `yok` | expected positive, expected negative, no association expected |
| Any logical column | `TRUE`, `FALSE` | true, false (empty = not applicable or not computed) |

---

## B. Files in `Results/`

### `Results/ardl.csv`

ARDL bounds-test summary for each model and ARDL analysis, including models for which ARDL was not applicable; 54 rows (`Codes/r_ardl.R`, `ardl_tahmin`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M7–M14 |
| `senaryo` | ARDL analysis | `ana` main (case III, maximum lag 2, S1 break dummies of the model); `Durum IV` case IV (unrestricted intercept, restricted trend); `en büyük gecikme 3` maximum lag 3; `kuklasız` without break dummies; `K (NEO28)` scenario K: M7 and M8 with lnNEO28 as outcome |
| `durum` | Status | `kestirildi` estimated; `uygulanamaz (I(2) üstü)` not applicable (a series above I(2)); `uygulanamaz (bağımlı I(0))` not applicable (dependent series I(0)). ARDL requires an I(1) outcome and I(0) or I(1) regressors |
| `I_dereceleri` | Integration orders of the model's series | text `series:I(d)`, comma-separated (Table A1) |
| `T` | Effective number of observations of the selected ARDL model | years |
| `duzen` | ARDL lag order selected by SC: lags of Y, then of each regressor | text, e.g. `(2, 1)` |
| `durum_kodu` | Pesaran–Shin–Smith case | 3 unrestricted intercept, no trend; 4 unrestricted intercept, restricted trend |
| `kuklalar` | Break dummies in the model (the model's S1 terms) | Table A4 names, comma-separated; empty = none |
| `F` | Bounds F statistic | statistic |
| `F_p_kesin` | p value of F from exact small-sample critical values simulated for this model (`ARDL::bounds_f_test`, exact, 40,000 replications) | 0–1 |
| `F_I0_5` | Exact 5% lower critical bound of F (all regressors I(0)) | statistic |
| `F_I1_5` | Exact 5% upper critical bound of F (all regressors I(1)) | statistic |
| `t` | Bounds t statistic on the lagged dependent variable (case III only) | statistic |
| `t_p_kesin` | Exact p value of t | 0–1 |
| `t_I0_5` | Exact 5% lower critical bound of t | statistic |
| `t_I1_5` | Exact 5% upper critical bound of t | statistic |
| `F_boot_gozlem` | Observed F statistic of the unrestricted ECM used in the bootstrap bounds test (own implementation; case III only) | statistic |
| `F_boot_p` | Bootstrap bounds-test p value for F (McNown–Sam–Goh type, null of no level relationship) | 0–1 |
| `t_boot_p` | Bootstrap p value for t (lower tail) | 0–1 |
| `F_boot_kritik95` | 95th percentile of the bootstrap F distribution | statistic |
| `t_boot_kritik05` | 5th percentile of the bootstrap t distribution | statistic |
| `B_boot` | Number of valid bootstrap replications (5000 requested) | count |
| `beta_LR` | Long-run coefficient of the exposure X (−θ/ρ; `ARDL::multipliers`) | ln Y units per unit of X (model scale) |
| `beta_LR_se` | Delta-method standard error of `beta_LR` | as `beta_LR` |
| `rho` | Error-correction (adjustment) coefficient on y(t−1) | coefficient |
| `rho_se` | Standard error of `rho` | coefficient |
| `tanilar_gecti` | All ARDL diagnostics have p > 0.05 | TRUE/FALSE |
| `tani_ozet` | Diagnostic p values, "test p = value", separated by `;` | test names: `Breusch–Godfrey (F), sıra 1` / `sıra 2` Breusch–Godfrey F test, order 1 / 2; `Breusch–Pagan`; `White (özel biçim: ŷ, ŷ²)` White test, special form with ŷ and ŷ²; `Ramsey RESET`; `CUSUM (özyinelemeli)` recursive CUSUM; `CUSUMSQ` CUSUM of squares |
| `beta_LR_alt` | Lower 95% confidence limit, `beta_LR` − 1.96 × SE | as `beta_LR` |
| `beta_LR_ust` | Upper 95% confidence limit, `beta_LR` + 1.96 × SE | as `beta_LR` |
| `F_boot_p_mcse` | Monte Carlo SE of `F_boot_p` | 0–1 |
| `t_boot_p_mcse` | Monte Carlo SE of `t_boot_p` | 0–1 |
| `esb_kaynak` | Basis of the cointegration decision | `kesin sınırlar` exact bounds (models without dummies: F > `F_I1_5`); `bootstrap` bootstrap bounds test (models with dummies: `F_boot_p` < 0.05); empty = not estimated |
| `esbutunlesme` | Level relationship (cointegration) supported | TRUE/FALSE; empty when not estimated or when the deciding test was not computed (case IV has no bootstrap test) |

### `Results/butunlesme_dereceleri.csv`

Integration order assigned to each modeled series by the decision rule, with its reasoning; 27 rows (`Codes/r_birimkok.R`, `kural_karar`).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Series code (Table A1, transformed) | 27 codes, e.g. lnDES, SFE, lgOBF, lgOBF2049, lnHDP, lnHDPt |
| `karar_I` | Assigned integration order d | 0, 1, 2; 3 = above I(2) |
| `karar_gerekce` | Reasoning at each difference level d = 0, 1, 2, separated by ` \| ` (Turkish) | `ADF ve KPSS uyumlu (birim kök)` ADF and KPSS agree (unit root); `ADF ve KPSS uyumlu (durağan)` ADF and KPSS agree (stationary); `ADF/KPSS çelişkili` ADF and KPSS conflict; `ZA=…, DF-GLS=…, LS=…` whether Zivot–Andrews (C), DF-GLS and Lee–Strazicich (one or two breaks) reject a unit root; `çoğunluk k/4` k of ADF, KPSS, Zivot–Andrews and DF-GLS point to stationarity; `-> birim kök (ihtiyatlı yön)` → unit root (conservative direction); `-> durağan (kırılmalı sınamalar da reddediyor)` → stationary (break tests also reject) |
| `bp_kirilmalar` | Bai–Perron break dates of the level series (constant and trend, at most 2 breaks, minimum segment 6 years, number by BIC) | years separated by `;`; each is the last year of the old regime |

### `Results/degisken_tanimlari.csv`

English definitions of the analysis variables; 22 rows (`Codes/analiz.R`, stage 1). Values are already English.

| Column | Meaning | Unit / values |
|---|---|---|
| `kod` | Variable code (Table A1); `HDPr/NEOr/PTBr` groups the three age-standardized outcomes | text |
| `tanim` | Definition | English text |
| `birim` | Unit | `%`, `% of DES`, `births per woman`, `g/capita/day`, `int. $` (international dollars, PPP), `kcal/capita/day`, `per 100,000`, `per 100,000 LB`, `per 100,000 women`, `per 1000 LB` (LB = live births) |
| `kaynak` | Data source | English text |
| `donusum` | Transformation in the models | `ln` natural log; `logit` logit of the proportion; `level (logit in sensitivity)` |
| `rol` | Role in the analysis | `exposure`, `bridge`, `outcome`, `outcome (sensitivity A)`, `outcome (sensitivity G)`, `outcome (sensitivity K)`, `conditioning`, `conditioning (sensitivity)`, `conditioning (sensitivity F2)`, `external outcome`, `negative control` |

### `Results/dogrulama_kontrolleri.csv`

Stage 0 gate checks of the input files and published reference values (all 160 rows passed; the run stops if any fails); `Codes/r_dogrulama.R` (`asama0_gbd`) and `Codes/r_tsa.R` (`tsa_kapi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `buyukluk` | Quantity checked (label; patterns below, YYYY = year or survey wave) | `<file> md5` MD5 checksum of the input file; `<file> satır` number of rows; `<file> \| measure, age, metric, sex \| YYYY` GBD value of that query and year; `gbd_…: <description> \| YYYY` GBD supplementary-file value or sum (English description); `GBD Türkiye serileri: 34 yıl tam olmayan seri sayısı` GBD Türkiye series: number of series without all 34 years; `GBD Türkiye serileri: yinelenen satırlı seri sayısı` number of series with duplicated rows; `GBD Türkiye serileri: lower ≤ val ≤ upper ihlali (satır)` rows violating lower ≤ val ≤ upper; `GBD konum adı (location_id 155)` GBD location name for location_id 155; `GBD yaşa özgü, 15-49 toplamı = gbd_htn_pi 15-49 (1990, Number)` the sum of the age-specific values for 15–49 years equals the 15–49 value of gbd_htn_pi (1990, number); `TSA YYYY md5` / `satır` / `sütun` file checksum / rows / columns; `TSA YYYY kadın 15–49` number of women aged 15–49; `TSA YYYY geçerli BKİ n` / `geçerli BKİ %` number / percent with valid BMI; `TSA YYYY hane sayısı (kadın 15–49)` number of households with a woman aged 15–49; `TSA YYYY ham obezite % (ağırlıklı, geçerli BKİ)` crude weighted obesity % among women with valid BMI; `TSA YYYY FERTFAKTOR toplamı (milyon)` sum of person weights (millions); `TSA YYYY turkce = english md5` Turkish- and English-language files identical; `TSA 2019 turkce/english BKİ dağılımı aynı` BMI distribution identical in the Turkish and English 2019 files |
| `beklenen` | Expected value | text (number, MD5 hash or text) |
| `bulunan` | Value found in this run | text |
| `fark` | Found minus expected (numeric checks only) | unit of the check; empty for text checks |
| `gecti` | Check passed (absolute difference within tolerance: 0.01, or 0.001 for three-decimal GBD values; 0 or 0.05 for THS values; exact match for text) | TRUE |
| `grup` | Data group | `GBD` GBD 2023 files; `TSA` Türkiye Health Survey (THS) files |

### `Results/egilimler.csv`

Descriptive trend of each level series: first and last value, total change and average annual change from a log-linear trend; 17 rows (`Codes/r_birimkok.R`, `betimleyici_egilim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Level series code (Table A1) | ANE, ASP, DES, FV, GDP, HDP, MDd, MH, MMR, NEO, NEO28, NMR, OBF, PRO, PTB, PTB28, SFE |
| `ilk_yil` | First year with data | year |
| `son_yil` | Last year with data | year |
| `ilk` | Value in the first year | series unit (Table A1) |
| `son` | Value in the last year | series unit |
| `toplam_degisim_yuzde` | Total change, 100 × (son / ilk − 1) | % |
| `yillik_ort_degisim_yuzde` | Average annual change, 100 × (exp(b) − 1), b = OLS slope of ln(value) on year | % per year |
| `alt` | Lower 95% confidence limit of the annual change (Newey–West SE) | % per year |
| `ust` | Upper 95% confidence limit of the annual change | % per year |

### `Results/h6_panel.csv`

H6 bridge panel (age group × survey wave cells, 2008–2022): association of calibrated obesity with age-specific maternal hypertensive disorders per 1000 live births; main estimate, sensitivity analyses J1–J6 and an `fwildclusterboot` comparison row; 8 rows (`Codes/r_kopru.R`, `kopru_analizleri`).

| Column | Meaning | Unit / values |
|---|---|---|
| `analiz` | Analysis | `Ana: kalibre (φ = 1), ters varyans ağırlıklı` main: calibrated (φ = 1), inverse-variance weighted; `J1: kalibrasyonsuz öz bildirim` J1: uncalibrated self-report; `J2: serbest φ kalibrasyonu` J2: calibration with free slope φ; `J3: ölçüm hatası düzeltmeli (Deaton)` J3: corrected for cell sampling error (Deaton errors-in-variables); `J4: 2008 dalgası dışlanmış` J4: 2008 wave excluded; `J5: TNSA 2008 (anneler) çapası eklenmiş` J5: TDHS 2008 anchor (mothers) added; `J6: WPP doğum sayısıyla ağırlıklı` J6: cells weighted by UN WPP births; `Ana: fwildclusterboot::boottest() karşılaştırması` main estimate recomputed with `fwildclusterboot::boottest()` (fixed effects as dummies; check of the own implementation) |
| `beta` | Slope β of ln(age-specific HDP per 1000 live births) on logit obesity prevalence, with age-group and wave fixed effects, weighted | change in ln per unit of logit |
| `se` | Cluster-robust standard error (clusters = birth cohorts) | as `beta`; empty for J3 |
| `p_wild` | Wild cluster bootstrap-t p value (Webb six-point weights, restricted model β = 0) | 0–1; empty for J3 |
| `ga_alt` | Lower limit of the 95% confidence interval by test inversion: the set of β₀ with wild cluster bootstrap p(β₀) ≥ 0.05 (same Webb weights and draws for every β₀) | as `beta`; empty for J3 |
| `ga_ust` | Upper limit of the 95% confidence interval | as `beta`; empty for J3 |
| `G` | Number of clusters (five-year birth cohorts) | count |
| `n` | Number of cells | count (42 in J4) |
| `B` | Number of valid bootstrap replications | 9999; empty for J3 |
| `duzeltme_payi` | J3 only: share of the within (fixed-effects) variance of the regressor attributed to cell sampling error | proportion |
| `ga_alt_t` | Lower limit of the symmetric bootstrap-t 95% interval (shown for comparison) | as `beta`; empty for J3 and the comparison row |
| `ga_ust_t` | Upper limit of the symmetric bootstrap-t interval | as `beta` |
| `aralik_yontemi` | Interval method | `test tersine çevirme (wild küme bootstrap, Webb, ortak çekiliş matrisi)` test inversion (wild cluster bootstrap, Webb weights, common draw matrix); for the comparison row the `fwildclusterboot` version and settings |

### `Results/hipotez_siniflamasi.csv`

Classification of the primary hypotheses by criteria (i)–(iv), one row per primary model; 9 rows (`Codes/r_modeller.R`, `hipotez_siniflama`).

| Column | Meaning | Unit / values |
|---|---|---|
| `hipotez` | Hypothesis (Table A2) | H1–H4 |
| `model` | Primary model | M1–M5, M7–M10 |
| `yon` | Tested direction (X → Y; Table A1 codes) | `lnDES → lgOBF`, `SFE → lgOBF`, `lgOBF → lnHDP`, `lnDES → lnHDP`, `SFE → lnHDP`, `lnASP → lnNEO`, `lnFV → lnNEO`, `lnASP → lnPTB`, `lnFV → lnPTB` |
| `bootstrap_p` | Bootstrap p of the main S1 (or S3) test | 0–1 |
| `holm_p` | Holm-adjusted p (m = 9) | 0–1 |
| `d_max_kurali` | d_max rule (Table A5) | `talimat`; `S3: d_max 2 ile sınırlandı (lgOBF I(2) üstü göründü)` S3: d_max capped at 2 (lgOBF appeared above I(2)) |
| `karar_belirlemesi` | Specification used for the decision (Table A5) | `S1`; `S3 (S1 kestirilemez)` S3 (S1 not estimable) |
| `k1_ty` | Criterion (i): Holm-adjusted p < 0.05 | TRUE/FALSE |
| `k2_ardl` | Criterion (ii): ARDL level relationship supported and long-run coefficient of the expected sign | TRUE/FALSE; empty = ARDL not applicable |
| `ardl_durumu` | ARDL status of the main analysis (as `durum` in `ardl.csv`) | `kestirildi`, `uygulanamaz (I(2) üstü)`, `uygulanamaz (bağımlı I(0))` |
| `ardl_esb_kaynak` | Basis of the ARDL decision (as `esb_kaynak` in `ardl.csv`) | `bootstrap`; empty = ARDL not applicable |
| `k3_negatif_kontrol` | Criterion (iii): matched negative control has bootstrap p ≥ 0.05 | TRUE/FALSE |
| `negatif_kontrol_modeli` | Matched negative-control model | M19, M20, NK3, NK4, NK5 |
| `negatif_kontrol_boot_p` | Bootstrap p of the matched negative control (S1) | 0–1 |
| `negatif_kontrol_tanilar` | Matched negative control meets the required diagnostics | TRUE/FALSE |
| `negatif_kontrol_dgp_kok` | Largest root of the bootstrap generating process of the matched negative control | modulus |
| `k3_okuma` | Reading of criterion (iii) | `bilgi verir` informative (control meets the diagnostics and its generating root is at most 1.02); `kural gereği; özgüllük hakkında bilgi vermez` met by rule; uninformative about specificity |
| `k4_tanilar` | Criterion (iv): S1 meets the required diagnostics (`tani_durumu`, Table A5) | TRUE/FALSE |
| `sinif_uygulanabilir_kosullar` | Classification, main reading (criterion ii counted only when ARDL is applicable) | `desteklenmedi` not supported (only value present); the code can also write `desteklendi` supported, `kısmen` partly supported, `test edilemedi` could not be tested |
| `sinif_kati_okuma` | Classification, strict reading (an inapplicable criterion counts as not met) | as above; only `desteklenmedi` present |

### `Results/model_belirlemeleri.csv`

Toda–Yamamoto specifications (S0, S1, S2) of the main models, written with an MD5 checksum before the MWALD step of the run; 55 rows (`Codes/r_ty.R`, `model_belirle` and `belirleme_satiri`; lock record in `denetim/belirleme_kilidi.csv`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M6a, M6b, M7–M17, M19, M20, NK3–NK5 |
| `hipotez` | Hypothesis | H1–H5, NK; empty for models that are not estimable |
| `aile` | Test family (Table A2) | `birincil`, `ikincil`, `keşifsel`, `negatif`, `negatif ek`; empty for models that are not estimable |
| `senaryo` | Scenario | `ana` main; `BYa_yyyy`, `BYb_yyyy` end-year scan windows of M3 and NK5 (Table A3) |
| `durum` | Status (Table A5) | `kestirildi`, `kestirilemedi` |
| `neden` | Reason a model is not estimable (Table A5) | `üç değişkenli p + d_max = 5 > 4` (M6a, M6b); `parametre / T > 0.45` (M15–M17); empty |
| `degiskenler` | Series in the VAR, in the order X, conditioning series, Y | comma-separated Table A1 codes |
| `yon` | Tested direction X → Y | `lnDES → lgOBF`, `SFE → lgOBF`, `lgOBF → lnHDP`, `lnDES → lnHDP`, `SFE → lnHDP`, `lnASP → lnNEO`, `lnFV → lnNEO`, `lnASP → lnPTB`, `lnFV → lnPTB`, `lnDES → lnPRO`, `lnASP → lnPRO`, `SFE → lnPRO`, `lnFV → lnPRO`, `lgOBF → lnPRO`; for M11–M14 the conditioning series lnGDP is not shown; empty when not estimable |
| `T` | Number of years in the model window (before lags) | years |
| `pencere` | Model window | `1990–2023`; empty when not estimable |
| `p_sc` | Lag order selected by SC (`vars::VARselect`, up to p_max) | lags |
| `p_aic` | Lag order selected by AIC (recorded only) | lags |
| `p_S0` | Lag order p of S0 (after the serial-correlation step and p ≥ d_max) | lags |
| `p_S1` | Lag order p of S1 (equals p of S0) | lags |
| `d_max` | d_max used (capped at 2) | 1 or 2 |
| `d_max_kurali` | d_max rule (Table A5) | `talimat`; `S3: d_max 2 ile sınırlandı (lgOBF I(2) üstü göründü)`; `S3: d_max 2 ile sınırlandı (lnPRO I(2) üstü göründü)`; `S3: d_max 2 ile sınırlandı (lgOBF, lnPRO I(2) üstü göründü)`; empty when not estimable |
| `p_max` | Maximum lag considered | lags |
| `I_dereceleri` | Integration orders of the model's series | text `series:I(d)` (Table A1) |
| `belirleyici_S1` | Deterministic terms of S1 | Table A4 tokens, comma-separated |
| `kirilma_terimleri` | Break terms admitted to S1, each with its source in parentheses | `TERM(source)` separated by `; `; sources: `sup-F` Andrews sup-F; `FBS2010` the 2010 FBS methodology event (Chow test at 2010, or Lee–Strazicich with Bai–Perron support at 2010); `LS + Bai–Perron` Lee–Strazicich break with Bai–Perron support; `aykırı yıl \|z\| > 3` outlying year, \|z\| > 3; empty when not estimable |
| `tetikleyen` | Tests that triggered the S1 terms: `candidate: test, statistic, p`, separated by `; ` | candidate codes in Table A4; `Andrews sup-F (Y denklemi)` Andrews sup-F of the Y equation; `Chow (yyyy)` Chow test at year yyyy; `LS + Bai–Perron (<series>)` Lee–Strazicich break with Bai–Perron support in that series; `Standartlaştırılmış kalıntı` standardized residual; `istatistik = x` statistic = x |
| `dislanan_aday` | Candidate terms excluded by the cap of 2 shift terms and 1 pulse | `DU2017`; empty = none |
| `supf_pencere_S0` | Actual search window of the sup-F test in S0 (15% trimming, narrowed when the sample is short) | year range, e.g. `2002–2015` |
| `fourier_k_S2` | Fourier frequency k of S2 | 1, 2, 3; empty = S2 not estimable |
| `bootstrap_turu` | Bootstrap type used for S1 (Table A5) | `kalinti`, `wild` |
| `tekrar_sayisi` | Number of bootstrap replications planned | 10,000 |
| `karar_belirlemesi` | Specification used for the decision (Table A5) | `S1`; `S3 (S1 kestirilemez: I(2) üstü seri)` |
| `tani_durumu` | S1 diagnostics status (Table A5) | `sağlıyor`, `tanıları sağlamıyor` |
| `notlar` | Notes | `S0: ardışık bağımlılık -> p 2'den 3'e` S0: serial correlation, p raised from 2 to 3; `kukla serbestlik sınırı nedeniyle düşürüldü: <term>` dummy dropped because of the degrees-of-freedom limit: <term>; several notes separated by `; `; empty = none |
| `kilit_zamani` | Lock time (local time of the analysis computer) | `2026-12-07 12:48:48` |

### `Results/seriler.csv`

Annual national series for Türkiye, 1990–2023, in levels and in model transformations; one row per year, 34 rows (`Codes/r_seriler.R`, `seri_kur`). GBD rates per live birth are GBD 2023 counts divided by UN WPP 2024 live births (TurkStat registered births for the `…t` series); `_alt` and `_ust` divide the GBD 95% UI bounds of the count by the same births.

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Calendar year | 1990–2023 |
| `DES` | Dietary energy supply (Table A1) | kcal/capita/day |
| `ASP` | Animal protein supply (FAO item Animal Products) | g/capita/day |
| `FV` | Fruit and vegetable supply (fruits excluding wine plus vegetables, kg/capita/year × 1000/365) | g/capita/day |
| `SFE` | Energy share of sugar and sweeteners, vegetable oils and animal fats | % of DES |
| `PUL` | Pulse supply (audit only) | g/capita/day |
| `CER` | Energy share of cereals excluding beer (audit only) | % of DES |
| `LB` | Live births, UN WPP 2024, medium variant | births |
| `TFR_WPP` | Total fertility rate, UN WPP 2024 | births per woman |
| `HDP` | Incident maternal hypertensive disorders (GBD, women, all ages) per 1000 live births | per 1000 LB |
| `HDP_alt` | Lower 95% UI of HDP | per 1000 LB |
| `HDP_ust` | Upper 95% UI of HDP | per 1000 LB |
| `HDP_sayi` | GBD modeled incident events of maternal hypertensive disorders (point estimate) | events |
| `MH` | Incident maternal hemorrhage per 1000 live births | per 1000 LB |
| `MH_alt` | Lower 95% UI of MH | per 1000 LB |
| `MH_ust` | Upper 95% UI of MH | per 1000 LB |
| `MH_sayi` | GBD modeled incident events of maternal hemorrhage | events |
| `NEO` | Deaths due to neonatal disorders (both sexes, all ages) per 1000 live births | per 1000 LB |
| `NEO_alt` | Lower 95% UI of NEO | per 1000 LB |
| `NEO_ust` | Upper 95% UI of NEO | per 1000 LB |
| `NEO_sayi` | GBD deaths due to neonatal disorders | deaths |
| `PTB` | Deaths due to neonatal preterm birth per 1000 live births | per 1000 LB |
| `PTB_alt` | Lower 95% UI of PTB | per 1000 LB |
| `PTB_ust` | Upper 95% UI of PTB | per 1000 LB |
| `PTB_sayi` | GBD deaths due to neonatal preterm birth | deaths |
| `ENC` | Deaths due to neonatal encephalopathy per 1000 live births (not modeled) | per 1000 LB |
| `ENC_alt` | Lower 95% UI of ENC | per 1000 LB |
| `ENC_ust` | Upper 95% UI of ENC | per 1000 LB |
| `ENC_sayi` | GBD deaths due to neonatal encephalopathy | deaths |
| `MD` | Incident maternal disorders per 1000 live births (not modeled) | per 1000 LB |
| `MD_alt` | Lower 95% UI of MD | per 1000 LB |
| `MD_ust` | Upper 95% UI of MD | per 1000 LB |
| `MD_sayi` | GBD modeled incident events of maternal disorders | events |
| `HDPd` | Maternal hypertensive disorders deaths per 100,000 live births (not modeled) | per 100,000 LB |
| `HDPd_alt` | Lower 95% UI of HDPd | per 100,000 LB |
| `HDPd_ust` | Upper 95% UI of HDPd | per 100,000 LB |
| `HDPd_sayi` | GBD deaths due to maternal hypertensive disorders | deaths |
| `MHd` | Maternal hemorrhage deaths per 100,000 live births (not modeled) | per 100,000 LB |
| `MHd_alt` | Lower 95% UI of MHd | per 100,000 LB |
| `MHd_ust` | Upper 95% UI of MHd | per 100,000 LB |
| `MHd_sayi` | GBD deaths due to maternal hemorrhage | deaths |
| `MDd` | Maternal disorders deaths per 100,000 live births (scenario A2) | per 100,000 LB |
| `MDd_alt` | Lower 95% UI of MDd | per 100,000 LB |
| `MDd_ust` | Upper 95% UI of MDd | per 100,000 LB |
| `MDd_sayi` | GBD deaths due to maternal disorders | deaths |
| `NEO28` | Deaths due to neonatal disorders at age <28 days per 1000 live births (scenario K) | per 1000 LB |
| `NEO28_alt` | Lower 95% UI of NEO28 | per 1000 LB |
| `NEO28_ust` | Upper 95% UI of NEO28 | per 1000 LB |
| `NEO28_sayi` | GBD deaths due to neonatal disorders at age <28 days | deaths |
| `PTB28` | Deaths due to neonatal preterm birth at age <28 days per 1000 live births (scenario K) | per 1000 LB |
| `PTB28_alt` | Lower 95% UI of PTB28 | per 1000 LB |
| `PTB28_ust` | Upper 95% UI of PTB28 | per 1000 LB |
| `PTB28_sayi` | GBD deaths due to neonatal preterm birth at age <28 days | deaths |
| `PRO` | Genital prolapse prevalence, age-standardized rate (negative control) | per 100,000 women |
| `PRO_alt` | Lower 95% UI of PRO | per 100,000 women |
| `PRO_ust` | Upper 95% UI of PRO | per 100,000 women |
| `PRO_sayi` | GBD value of the query; for this rate series it equals PRO (no division by births) | per 100,000 women |
| `HDPr` | Maternal hypertensive disorders incidence, age-standardized rate (scenario G1) | per 100,000 women |
| `HDPr_alt` | Lower 95% UI of HDPr | per 100,000 women |
| `HDPr_ust` | Upper 95% UI of HDPr | per 100,000 women |
| `HDPr_sayi` | Equals HDPr (rate series) | per 100,000 women |
| `MHr` | Maternal hemorrhage incidence, age-standardized rate (not modeled) | per 100,000 women |
| `MHr_alt` | Lower 95% UI of MHr | per 100,000 women |
| `MHr_ust` | Upper 95% UI of MHr | per 100,000 women |
| `MHr_sayi` | Equals MHr (rate series) | per 100,000 women |
| `NEOr` | Deaths due to neonatal disorders, age-standardized rate, both sexes (scenario G1) | per 100,000 population |
| `NEOr_alt` | Lower 95% UI of NEOr | per 100,000 population |
| `NEOr_ust` | Upper 95% UI of NEOr | per 100,000 population |
| `NEOr_sayi` | Equals NEOr (rate series) | per 100,000 population |
| `PTBr` | Deaths due to neonatal preterm birth, age-standardized rate (scenario G1) | per 100,000 population |
| `PTBr_alt` | Lower 95% UI of PTBr | per 100,000 population |
| `PTBr_ust` | Upper 95% UI of PTBr | per 100,000 population |
| `PTBr_sayi` | Equals PTBr (rate series) | per 100,000 population |
| `OBF` | Obesity prevalence, women aged 20 years or older, age-standardized (NCD-RisC 2026) | % |
| `OBF_alt` | Lower limit of the NCD-RisC 95% credible interval | % |
| `OBF_ust` | Upper limit of the NCD-RisC 95% credible interval | % |
| `OBF2049` | Obesity prevalence, women aged 20–49 years (NCD-RisC 2026 age-specific estimates, WHO standard weights; scenario N) | % |
| `ANE` | Anemia prevalence, women aged 15–49 years (WDI SH.ANM.ALLW.ZS); 2000–2023 | % |
| `GDP` | GDP per capita, PPP, constant 2021 international $ (WDI NY.GDP.PCAP.PP.KD) | international $ |
| `TFR` | Total fertility rate (WDI SP.DYN.TFRT.IN) | births per woman |
| `CHE` | Current health expenditure per capita, PPP, current international $ (WDI SH.XPD.CHEX.PP.CD); 2000–2023 | international $ |
| `NMR` | Neonatal mortality rate (UN IGME, WDI SH.DYN.NMRT) | per 1000 LB |
| `MMR` | Maternal mortality ratio (MMEIG, WDI SH.STA.MMRT) | per 100,000 LB |
| `LB_TUIK` | Registered live births, TurkStat (via Eurostat demo_gind); 1995–2023 | births |
| `HDPt`, `MHt`, `NEOt`, `PTBt` | HDP, MH, NEO and PTB counts per 1000 TurkStat registered live births (scenario L1) | per 1000 LB; 1995–2023 |
| `OBF_GHO` | Obesity prevalence, women (WHO GHO NCD_BMI_30A; audit only) | % |
| `OBF_GHO_alt` | Lower bound of the WHO GHO estimate | % |
| `OBF_GHO_ust` | Upper bound of the WHO GHO estimate | % |
| `SEV_BMI` | GBD summary exposure value of high body-mass index, women aged 15–49 years | SEV (GBD rate metric, 0–100 scale) |
| `SEV_FE` | GBD summary exposure value of iron deficiency, women aged 15–49 years | SEV (0–100 scale) |
| `lower_SEV_BMI` | Lower 95% UI of SEV_BMI | SEV |
| `lower_SEV_FE` | Lower 95% UI of SEV_FE | SEV |
| `upper_SEV_BMI` | Upper 95% UI of SEV_BMI | SEV |
| `upper_SEV_FE` | Upper 95% UI of SEV_FE | SEV |
| `lnDES` | ln(DES) | log |
| `lnASP` | ln(ASP) | log |
| `lnFV` | ln(FV) | log |
| `lnGDP` | ln(GDP) | log |
| `lnTFR` | ln(TFR) | log |
| `lnCHE` | ln(CHE) | log |
| `lnHDP` | ln(HDP) | log |
| `lnMH` | ln(MH) | log |
| `lnNEO` | ln(NEO) | log |
| `lnPTB` | ln(PTB) | log |
| `lnENC` | ln(ENC) | log |
| `lnMD` | ln(MD) | log |
| `lnHDPd` | ln(HDPd) | log |
| `lnMHd` | ln(MHd) | log |
| `lnMDd` | ln(MDd) | log |
| `lnNEO28` | ln(NEO28) | log |
| `lnPTB28` | ln(PTB28) | log |
| `lnPRO` | ln(PRO) | log |
| `lnHDPr` | ln(HDPr) | log |
| `lnMHr` | ln(MHr) | log |
| `lnNEOr` | ln(NEOr) | log |
| `lnPTBr` | ln(PTBr) | log |
| `lnNMR` | ln(NMR) | log |
| `lnMMR` | ln(MMR) | log |
| `lgOBF` | logit(OBF / 100) | logit |
| `lgOBF2049` | logit(OBF2049 / 100) | logit |
| `lnHDPt`, `lnMHt`, `lnNEOt`, `lnPTBt` | ln of the L1 series | log |
| `lgANE` | logit(ANE / 100); 2000–2023 | logit |
| `lgSFE` | logit(SFE / 100) (scenario B3) | logit |

### `Results/toda_yamamoto.csv`

Toda–Yamamoto MWALD tests of the main analysis: every estimated model × specification (S0, S1, S2) × direction (forward and reverse), with asymptotic and bootstrap p values; Holm and BH for the primary family; 116 rows (`Codes/r_ty.R`, `ty_sinama`; `Codes/r_modeller.R`, `holm_bh`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M7–M17, M19, M20, NK3–NK5 |
| `hipotez` | Hypothesis | H1–H5, NK |
| `aile` | Test family (Table A2) | `birincil`, `ikincil`, `keşifsel`, `negatif`, `negatif ek` |
| `senaryo` | Scenario | `ana` main |
| `belirleme` | Specification (glossary) | `S0`, `S1`, `S2` (S1 rows of S3 models carry the capped d_max) |
| `yon` | Tested direction, X → Y (lags of X in the Y equation); in reverse rows Y → X; conditioning series not shown | `lnDES → lgOBF`, `SFE → lgOBF`, `lgOBF → lnHDP`, `lnDES → lnHDP`, `SFE → lnHDP`, `lnASP → lnNEO`, `lnFV → lnNEO`, `lnASP → lnPTB`, `lnFV → lnPTB`, `lnDES → lnPRO`, `lnASP → lnPRO`, `SFE → lnPRO`, `lnFV → lnPRO`, `lgOBF → lnPRO`, and the reverse directions `lgOBF → lnDES`, `lgOBF → SFE`, `lnHDP → lgOBF`, `lnHDP → lnDES`, `lnHDP → SFE`, `lnNEO → lnASP`, `lnNEO → lnFV`, `lnPTB → lnASP`, `lnPTB → lnFV`, `lnPRO → lnDES`, `lnPRO → lnASP`, `lnPRO → SFE`, `lnPRO → lnFV`, `lnPRO → lgOBF`; H5: `lnASP → lgANE`, `lgANE → lnMH`, `lgANE → lnPTB` and reverse |
| `ters` | Reverse-direction test | TRUE reverse, FALSE forward (hypothesis direction) |
| `T` | Number of years in the model window | years |
| `p` | Lag order p of the specification (the VAR has p + d_max lags) | lags |
| `d_max` | d_max used | 1 or 2 |
| `d_max_kurali` | d_max rule (Table A5) | `talimat` and the three S3 texts listed for `model_belirlemeleri.csv` |
| `MWALD` | Modified Wald statistic | χ² statistic |
| `sd` | Degrees of freedom of the χ² test (p × number of restricted series) | count |
| `asimptotik_p` | Asymptotic χ² p value | 0–1 |
| `bootstrap_p` | Bootstrap p value, (1 + number of bootstrap MWALD ≥ observed) / (B + 1) | 0–1 |
| `B` | Number of valid bootstrap replications | 10,000 |
| `mc_se` | Monte Carlo SE of `bootstrap_p` | 0–1 |
| `bootstrap_turu` | Bootstrap type (Table A5); S0 and S2 always `kalinti`; reverse tests use the forward S1 type | `kalinti`, `wild` |
| `kritik_95` | 95th percentile of the bootstrap MWALD distribution | χ² statistic |
| `belirleyici` | Deterministic terms of the specification (Table A4) | comma-separated tokens, e.g. `sabit, trend, DU2013`; S2: `sabit, trend, f_sin, f_cos` |
| `dgp_kok` | Largest root modulus of the restricted VAR that generates the bootstrap samples (above 1 = explosive) | modulus |
| `aralik_orani_medyan` | Median over bootstrap samples of the largest ratio, across the model's series, of the range of a generated series to its observed range | ratio |
| `aralik_orani_p90` | 90th percentile of the same ratio | ratio |
| `tohum` | Random seed of this bootstrap task (derived from the base seed; `Codes/README_kodlar.md`) | integer |
| `dmax_ham` | Uncapped d_max (highest integration order of the model's series) | 1, 2; 3 = above I(2) |
| `tani_ok` | S1 rows: required diagnostics met (as `tani_durumu`) | TRUE/FALSE; empty for S0 and S2 rows |
| `beklenen` | Expected sign (Table A5) | `+`, `−`, `yok` |
| `holm_p` | Holm-adjusted p (only the nine primary forward S1 rows) | 0–1; empty otherwise |
| `bh_q` | Benjamini–Hochberg q (same nine rows) | 0–1; empty otherwise |

### `Results/tsa_kalibre_yasa_standardize.csv`

Calibrated age-standardized obesity prevalence (BMI ≥ 30 kg/m²) of women aged 15–49 years in each THS wave, with a 95% calibration-bootstrap interval; 8 rows (`Codes/r_kopru.R`, `kalibrasyon_uygula`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS survey wave | 2008, 2010, 2012, 2014, 2016, 2019, 2022, 2025 |
| `obez_std_kal` | Calibrated prevalence, directly standardized to the WHO standard population (seven five-year groups, 15–49 years) | proportion (0–1) |
| `alt` | 2.5th percentile over 5000 calibration-bootstrap draws | proportion |
| `ust` | 97.5th percentile over 5000 draws | proportion |

### `Results/tsa_yasa_standardize.csv`

Self-reported (uncalibrated) age-standardized obesity prevalence of women aged 15–49 years in each THS wave; 8 rows (`Codes/r_tsa.R`, `tsa_kestirim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS survey wave | 2008–2025 (8 waves) |
| `obez_std` | Survey-weighted prevalence of BMI ≥ 30 kg/m² (self-reported height and weight), directly standardized to the WHO standard population | proportion (0–1) |
| `se` | Design-based standard error (households as primary units, person weights) | proportion |
| `n` | Women aged 15–49 years with valid BMI (height 130–200 cm, weight 30–200 kg, BMI 12–60) | count |

---

## C. Files in `Results/Supplementary/`

### `Results/Supplementary/ardl_kisa_donem.csv`

Short-run ARDL coefficients (Table S8 source): conditional ECM when a level relationship is supported, model in first differences otherwise; 24 rows (`Codes/r_ardl.R`, `ardl_kisa_donem`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code | M4, M5 |
| `senaryo` | ARDL analysis (as in `ardl.csv`) | `ana`, `en büyük gecikme 3`, `kuklasız` |
| `tur` | Term type | `sabit` constant; `duzey` lagged level; `kukla` break dummy; `fark` first difference |
| `degisken` | Variable of the term | Table A1 codes (`lnHDP`, `lnDES`, `SFE`), Table A4 dummies (`DU2013`, `ΔDU2010`, `ΔDU2013`); empty for the constant |
| `gecikme` | Lag of the term (0 = current year) | 0 or 1 |
| `model_turu` | Model type | `koşullu ECM` conditional error-correction model; `fark modeli` model in first differences (lagged levels omitted, dummies differenced) |
| `tahmin` | OLS coefficient | model scale |
| `se` | Standard error | model scale |
| `p` | Two-sided t-test p value | 0–1 |
| `T_etkin` | Effective number of observations | years |
| `sd` | Residual degrees of freedom | count |

### `Results/Supplementary/ardl_tanilari.csv`

ARDL residual diagnostics for every estimated ARDL model and analysis; 56 rows (`Codes/r_ardl.R`, `ardl_tanilar`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code | M4, M5 |
| `senaryo` | ARDL analysis (as in `ardl.csv`) | `ana`, `Durum IV`, `en büyük gecikme 3`, `kuklasız` |
| `sinama` | Test | `Breusch–Godfrey (F), sıra 1` / `sıra 2` Breusch–Godfrey F, order 1 / 2; `Breusch–Pagan`; `White (özel biçim: ŷ, ŷ²)` White test, special form with ŷ and ŷ²; `Ramsey RESET` (powers 2 and 3 of fitted values); `CUSUM (özyinelemeli)` recursive CUSUM; `CUSUMSQ` CUSUM of squares (simulated p) |
| `istatistik` | Test statistic | statistic |
| `p` | p value | 0–1 |
| `olcut` | Pass criterion | `p > 0.05` |
| `gecti` | Test passed | TRUE/FALSE |

### `Results/Supplementary/birim_kok.csv`

Full unit-root, stationarity and structural-break results for each modeled series at difference levels 0, 1 and 2 (Table S2 source); 81 rows (`Codes/r_birimkok.R`, `birim_kok_seri`). Rejection flags compare the statistic with the 5% critical value.

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Series code (Table A1) | 27 codes |
| `fark` | Difference level d | 0 level, 1 first, 2 second difference |
| `T` | Observations of the (differenced) series | years |
| `adf` | ADF t statistic with constant and trend | statistic |
| `adf_cv5` | 5% critical value of `adf` | statistic |
| `adf_lag` | ADF augmentation lag chosen by AIC (0–3, common sample); also used for DF-GLS and Zivot–Andrews | lags |
| `adf_red` | ADF rejects the unit root | TRUE/FALSE |
| `adf_sabit` | ADF t statistic with constant only | statistic |
| `adf_sabit_cv5` | 5% critical value of `adf_sabit` | statistic |
| `adf_sabit_red` | Constant-only ADF rejects | TRUE/FALSE |
| `pp` | Phillips–Perron Z-tau with constant and trend | statistic |
| `pp_cv5` | 5% critical value of `pp` | statistic |
| `pp_red` | PP rejects the unit root | TRUE/FALSE |
| `kpss` | KPSS statistic, trend stationarity | statistic |
| `kpss_cv5` | 5% critical value of `kpss` | statistic |
| `kpss_durağan` | KPSS does not reject stationarity (statistic < critical value) | TRUE/FALSE |
| `kpss_mu` | KPSS statistic, level stationarity | statistic |
| `kpss_mu_cv5` | 5% critical value of `kpss_mu` | statistic |
| `kpss_mu_durağan` | Level KPSS does not reject stationarity | TRUE/FALSE |
| `dfgls` | DF-GLS statistic with trend | statistic |
| `dfgls_cv5` | 5% critical value of `dfgls` | statistic |
| `dfgls_red` | DF-GLS rejects the unit root | TRUE/FALSE |
| `za` | Zivot–Andrews statistic, model C (break in intercept and trend) | statistic |
| `za_cv5` | 5% critical value of `za` | statistic |
| `za_red` | Zivot–Andrews (C) rejects the unit root | TRUE/FALSE |
| `za_kirilma` | Estimated break year of Zivot–Andrews (C) (calendar year at the break index returned by `urca::ur.za`) | year |
| `za_A` | Zivot–Andrews statistic, model A (break in intercept) | statistic |
| `za_A_cv5` | 5% critical value of `za_A` | statistic |
| `za_A_red` | Zivot–Andrews (A) rejects | TRUE/FALSE |
| `za_A_kirilma` | Estimated break year of Zivot–Andrews (A) | year |
| `za_B` | Zivot–Andrews statistic, model B (break in trend) | statistic |
| `za_B_cv5` | 5% critical value of `za_B` | statistic |
| `za_B_red` | Zivot–Andrews (B) rejects | TRUE/FALSE |
| `za_B_kirilma` | Estimated break year of Zivot–Andrews (B) | year |
| `ls_model` | Lee–Strazicich model used | `C` level and trend break (levels, d = 0); `A` level break (differences) |
| `ls1` | Lee–Strazicich LM statistic, one break | statistic |
| `ls1_cv5` | 5% critical value of `ls1`, simulated for the sample length (1000 random walks) | statistic |
| `ls1_red` | One-break LS rejects the unit root | TRUE/FALSE |
| `ls1_kirilma` | One-break LS break date | year (last year of the old regime) |
| `ls2` | Lee–Strazicich LM statistic, two breaks | statistic |
| `ls2_cv5` | 5% critical value of `ls2` (simulated) | statistic |
| `ls2_red` | Two-break LS rejects | TRUE/FALSE |
| `ls2_kirilma` | Two-break LS break dates | two years separated by `;` (last years of the old regimes) |
| `karar_I` | Assigned integration order (as in `butunlesme_dereceleri.csv`; same in all three rows of a series) | 0–3; 3 = above I(2) |
| `karar_gerekce` | Reasoning (translated under `butunlesme_dereceleri.csv`) | Turkish text |
| `kirilmali_durağan` | Break-stationary in levels: d = 0 and Zivot–Andrews (C) and at least one LS variant reject | TRUE/FALSE |
| `bp_m` | Number of Bai–Perron breaks in the level series (selected by BIC, at most 2) | 1 or 2 |
| `bp_kirilmalar` | Bai–Perron break dates | years separated by `;` (last years of the old regimes) |
| `bp_supF` | Bai–Perron sup-F statistic (minimum segment 6 years) | statistic |
| `bp_supF_p` | p value of `bp_supF` | 0–1 |

### `Results/Supplementary/birim_kok_pencere.csv`

Unit-root and break tests recomputed inside each window of the windowed scenarios and of the end-year scan (every step inside the window); 201 rows (`Codes/r_ty.R`, `pencere_birim_kok`). Columns `seri` to `hesaplanamadi` as in `birim_kok.csv`.

| Column | Meaning | Unit / values |
|---|---|---|
| `seriler` | Series version | `ana` merged series; `eski` old FBS methodology only (B2); `hareketli` trailing moving average of the exposures (I) |
| `pencere_bas` | First year of the window | 1990, 1992, 1995, 2000 |
| `pencere_son` | Last year of the window | 2013, 2016–2023 |
| other columns | As in `birim_kok.csv` (statistics, 5% critical values, rejection flags, break years, `karar_I` order of integration, `karar_gerekce`, Bai–Perron results) for the window | |

### `Results/Supplementary/canli_dogum_wpp_tuik.csv`

Comparison of the live-birth denominator (UN WPP 2024) with TurkStat registered live births, 1995–2023; 29 rows (`Codes/analiz.R`, stage 1).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Year | 1995–2023 |
| `LB_WPP` | Live births, UN WPP 2024 (used as denominator) | births |
| `LB_TUIK` | Registered live births, TurkStat (via Eurostat demo_gind) | births |
| `fark_yuzde` | 100 × (LB_WPP / LB_TUIK − 1) | % |

### `Results/Supplementary/duyarlilik.csv`

Sensitivity results (forward S1 tests of every scenario row) side by side with the comparable main bootstrap p (Table S9 source); 104 rows (`Codes/r_tablolar.R`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Scenario code (Table A3) | A1, A2, B1, B2, B3, C2, C4, D, F, F2, G1, G2, I, K, L1, L2, N |
| `soru` | Scenario question | English text (15 values; Table A3) |
| `model` | Model code (Table A2) | M1–M5, M3b, M7–M10, A2_SFE_MDd, A2_SFE_MMR, A2_lgOBF_MDd, A2_lgOBF_MMR, A2_lnDES_MDd, A2_lnDES_MMR |
| `yon` | Direction with short series labels (no ln or logit prefix; B3 rows show lgSFE as SFE) | `DES → OBF`, `SFE → OBF`, `OBF → HDP`, `DES → HDP`, `SFE → HDP`, `ASP → NEO`, `FV → NEO`, `ASP → PTB`, `FV → PTB`, `ASP → NMR`, `FV → NMR`, `ASP → NEO28`, `FV → NEO28`, `ASP → PTB28`, `FV → PTB28`, `OBF → HDPr`, `DES → HDPr`, `SFE → HDPr`, `ASP → NEOr`, `FV → NEOr`, `ASP → PTBr`, `FV → PTBr`, `DES → MDd`, `SFE → MDd`, `OBF → MDd`, `DES → MMR`, `SFE → MMR`, `OBF → MMR` |
| `durum` | Status (Table A5) | `kestirildi`, `kestirilemedi` |
| `neden` | Reason not estimable (Table A5) | `parametre / T > 0.45`, `üç değişkenli p + d_max = 5 > 4`, empty |
| `T` | Years in the model window | years |
| `p` | Lag order p of S1 | lags |
| `d_max` | d_max used | 1 or 2 |
| `d_max_kurali` | d_max rule (Table A5) | `talimat`; `S3: d_max 2 ile sınırlandı (lgOBF I(2) üstü göründü)` |
| `MWALD` | Modified Wald statistic | χ² statistic |
| `sd` | Degrees of freedom | count |
| `bootstrap_p` | Bootstrap p value (5000 replications) | 0–1; empty when not estimable |
| `bootstrap_turu` | Bootstrap type (Table A5) | `kalinti`, `wild` |
| `ana_model` | Base model used for the comparison (equals `model` for A2_X_Y rows) | model code |
| `karsilastirma` | Comparison used for `ana_bootstrap_p` | `ana` main S1 result of `ana_model`; `K (NEO28)` for A1 rows: scenario K model with NEO28 (same <28-day window) |
| `ana_bootstrap_p` | Bootstrap p of the comparison model | 0–1; empty for A2_X_Y rows (no main counterpart) |

### `Results/Supplementary/duyarlilik_H_gbd_belirsizligi.csv`

Scenario H, GBD uncertainty bounding analysis: the outcome series is redrawn 1000 times from its GBD 95% UI (log-normal approximation) and the S1 MWALD test is recomputed (Table S10 source); 14 rows (`Codes/r_modeller.R`, `gbd_belirsizlik`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code | M3, M4, M5, M7, M8, M9, M10 |
| `varsayim` | Dependence of the draws across years | `tam bağımlılık` full dependence (one standard normal draw shared by all years); `bağımsızlık` independence (separate draw for each year) |
| `cekilis` | Number of draws | 1000 |
| `p_medyan` | Median asymptotic MWALD p across draws | 0–1 |
| `p_2.5` | 2.5th percentile of the asymptotic p | 0–1 |
| `p_97.5` | 97.5th percentile of the asymptotic p | 0–1 |
| `asimptotik_p_0.05_alti_pay` | Share of draws with asymptotic p < 0.05 | proportion |
| `bootstrap_kritik_ustu_pay` | Share of draws with MWALD ≥ the main bootstrap 95% critical value | proportion |
| `bootstrap_kritik95` | Main S1 bootstrap 95% critical value used (`kritik_95` of `toda_yamamoto.csv`) | χ² statistic |

### `Results/Supplementary/duyarlilik_senaryo_durumu.csv`

Estimability of every sensitivity-scenario model; 104 rows (`Codes/analiz.R`, stage 4c).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | as in `duyarlilik.csv` |
| `senaryo` | Scenario code (Table A3) | A1, A2, B1, B2, B3, C2, C4, D, F, F2, G1, G2, I, K, L1, L2, N |
| `Y` | Outcome series of the scenario model | lgOBF, lnHDP, lnHDPr, lnMMR, lnNEO, lnNEO28, lnNEOr, lnNMR, lnPTB, lnPTB28, lnPTBr; empty when not estimable |
| `soru` | Scenario question | English text (Table A3) |
| `durum` | Status (Table A5) | `kestirildi`, `kestirilemedi` |
| `neden` | Reason not estimable (Table A5) | `parametre / T > 0.45`, `üç değişkenli p + d_max = 5 > 4`, empty |

### `Results/Supplementary/duyarlilik_ty.csv`

Toda–Yamamoto tests of all estimable sensitivity models (S1; forward direction, and the reverse direction in N; 5000 bootstrap replications); 90 rows (`Codes/r_ty.R`, `ty_sinama`). Columns as in `toda_yamamoto.csv`; values specific to this file are listed.

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M3b, M7–M10, A2_SFE_MDd, A2_SFE_MMR, A2_lgOBF_MDd, A2_lgOBF_MMR, A2_lnDES_MDd, A2_lnDES_MMR |
| `hipotez` | Hypothesis | H1–H4, A |
| `aile` | Test family | `birincil`, `duyarlilik` |
| `senaryo` | Scenario code (Table A3) | A1, A2, B1, B2, B3, C2, C4, D, F, G1, G2, I, K, L1, L2, N |
| `belirleme` | Specification | `S1` |
| `yon` | Tested direction X → Y | `lnDES → lgOBF`, `SFE → lgOBF`, `lgSFE → lgOBF`, `lgOBF → lnHDP`, `lgOBF → lnHDPr`, `lnDES → lnHDP`, `lnDES → lnHDPr`, `lnDES → lnMMR`, `SFE → lnHDP`, `SFE → lnHDPr`, `SFE → lnMMR`, `lgSFE → lnHDP`, `lnASP → lnNEO`, `lnASP → lnNEO28`, `lnASP → lnNEOr`, `lnASP → lnNMR`, `lnASP → lnPTB`, `lnASP → lnPTB28`, `lnASP → lnPTBr`, `lnFV → lnNEO`, `lnFV → lnNEO28`, `lnFV → lnNEOr`, `lnFV → lnNMR`, `lnFV → lnPTB`, `lnFV → lnPTB28`, `lnFV → lnPTBr`; L1: the same directions with outcomes `lnHDPt`, `lnNEOt`, `lnPTBt`; N: `lgOBF2049 → lnHDP` and reverse `lnHDP → lgOBF2049`; conditioning series (F) not shown |
| `ters` | Reverse-direction test | FALSE; TRUE only for the reverse test of N |
| `T` | Years in the model window | years |
| `p` | Lag order p | lags |
| `d_max` | d_max used | 0–2 (0 where every series of a window model is I(0)) |
| `d_max_kurali` | d_max rule (Table A5) | `talimat`; S3 texts of Table A5 |
| `MWALD` | Modified Wald statistic | χ² statistic |
| `sd` | Degrees of freedom | count |
| `asimptotik_p` | Asymptotic χ² p | 0–1 |
| `bootstrap_p` | Bootstrap p | 0–1 |
| `B` | Valid bootstrap replications | 5000 |
| `mc_se` | Monte Carlo SE of `bootstrap_p` | 0–1 |
| `bootstrap_turu` | Bootstrap type (Table A5) | `kalinti`, `wild` |
| `kritik_95` | 95th percentile of the bootstrap MWALD | χ² statistic |
| `belirleyici` | Deterministic terms (Table A4) | comma-separated tokens (32 combinations) |
| `dgp_kok` | Largest root modulus of the restricted VAR that generates the bootstrap samples (above 1 = explosive) | modulus |
| `aralik_orani_medyan` | Median over bootstrap samples of the largest ratio, across the model's series, of the range of a generated series to its observed range | ratio |
| `aralik_orani_p90` | 90th percentile of the same ratio | ratio |
| `tohum` | Random seed of the bootstrap task | integer |
| `dmax_ham` | Uncapped d_max | 1, 2, 3 (3 = above I(2)) |
| `tani_ok` | Required S1 diagnostics met | TRUE/FALSE |
| `beklenen` | Expected sign (Table A5) | `+`, `−` |

### `Results/Supplementary/fao_kalem_eslemesi.csv`

Mapping of FAO food balance items and elements to the food supply series, for both FAO methodologies (Table S1 source); 20 rows (`Codes/r_seriler.R`, `fao_seriler`).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Series or component | `DES` dietary energy supply; `ASP` animal protein supply; `FV_meyve` FV, fruit component; `FV_sebze` FV, vegetable component; `SFE_seker` SFE, sugar and sweeteners; `SFE_bitkiselyag` SFE, vegetable oils; `SFE_hayvansalyag` SFE, animal fats; `PUL` pulses; `CER` cereals; `TOPLAM` total energy (Grand Total; denominator of SFE and CER) |
| `item_code` | FAOSTAT item code | 2901, 2905, 2909, 2911, 2914, 2918, 2919, 2941, 2946 |
| `element_code` | FAOSTAT element code | 645 food supply quantity; 664 food supply (energy); 674 protein supply quantity |
| `yontem` | FAO methodology | `FBS` food balances, 2010 methodology (2010 onward); `FBSH` historic food balances (up to 2013) |
| `item` | FAOSTAT item name | English text |
| `element` | FAOSTAT element name | English text |
| `unit` | FAOSTAT unit | `kcal/cap/d`, `g/cap/d`, `kg/cap` |

### `Results/Supplementary/fbs2010_sinamasi.csv`

Test for a level shift at the 2010 junction of the two FAO series, in three candidate forms, for the merged and the unscaled series; 45 rows (`Codes/r_ty.R`, `fbs2010_sinama`).

| Column | Meaning | Unit / values |
|---|---|---|
| `seriler` | Series version | `ana` merged series (historic years scaled); `olceksiz` unscaled series (scenario B1) |
| `seri` | Series (Table A1) | lnDES, SFE, lgSFE, lnASP, lnFV |
| `bicim` | Test form | `karar` decision form (used by the S1 rule); `gecikmeli` lagged form (shown for comparison); `statik` static form |
| `sinama` | Regression of the test | English text: `Δy on constant and 2010 pulse (level shift in y)`; `y on constant, trend, y(t−1), DU2010 (used in the 19:04 run)`; `y on constant, trend, DU2010` |
| `T` | Years | 34 |
| `theta` | Coefficient of the 2010 term (pulse in Δy, or DU2010) | model scale |
| `t` | t statistic of `theta` | statistic |
| `p` | p value | 0–1 |
| `anlamli` | p < 0.05 | TRUE/FALSE |

### `Results/Supplementary/fbs2010_pencere.csv`

The 2010 merged-series test recomputed inside each window that has at least six years on each side of 2010; 75 rows (`Codes/r_ty.R`, `pencere_fbs2010`). Columns `seri` to `anlamli` as in `fbs2010_sinamasi.csv`.

| Column | Meaning | Unit / values |
|---|---|---|
| `seriler` | Series version | `ana` merged series; `hareketli` trailing moving average (I) |
| `pencere` | Window | `1990–2019` (D), `1995–2023` (L1, L2), `2000–2022` (F2), `2000–2023` (A2), `1992–2023` (I) |
| other columns | As in `fbs2010_sinamasi.csv` | |

### `Results/Supplementary/fbs_birlestirme_oranlari.csv`

Mean ratio of new (FBS) to historic (FBSH) values in the overlap years 2010–2013, used to scale the historic years 1990–2009; 6 rows (`Codes/r_seriler.R`, `fao_seriler`).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Level series (Table A1) | ASP, CER, DES, FV, PUL, SFE |
| `r` | Mean ratio FBS / FBSH, 2010–2013 | ratio |
| `r_min` | Smallest yearly ratio | ratio |
| `r_max` | Largest yearly ratio | ratio |
| `ort_fark` | Mean difference FBS − FBSH | series unit (Table A1) |

### `Results/Supplementary/fbs_cakisma_yillari.csv`

Yearly values of the two FAO methodologies in the overlap years 2010–2013; 24 rows (`Codes/r_seriler.R`, `fao_seriler`).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Year | 2010–2013 |
| `yeni` | Value, new methodology (FBS) | series unit |
| `eski` | Value, historic methodology (FBSH) | series unit |
| `seri` | Level series | ASP, CER, DES, FV, PUL, SFE |
| `oran` | yeni / eski | ratio |
| `fark` | yeni − eski | series unit |

### `Results/Supplementary/gregory_hansen.csv`

Gregory–Hansen residual-based cointegration tests with one unknown break for the models in which ARDL was applicable; 4 rows (`Codes/r_ardl.R`, `gregory_hansen`, `gh_kritik`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code | M4, M5 |
| `gh_model` | Gregory–Hansen model | `C` level shift; `CS` regime shift (level and slope) |
| `ADF_min` | Smallest ADF t statistic over candidate break dates (15% trimming; ADF lag by AIC, at most 3) | statistic |
| `kirilma_yili` | Break year at the minimum (first year of the new regime) | year |
| `kritik5` | 5% critical value, simulated (1000 replications) | statistic |
| `kritik10` | 10% critical value, simulated | statistic |

### `Results/Supplementary/h6_panel_hucreleri.csv`

Cells of the H6 panel (7 age groups × 7 THS waves, 2008–2022); 49 rows (`Codes/r_kopru.R`, `panel_kur`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008, 2010, 2012, 2014, 2016, 2019, 2022 |
| `yas` | Five-year age group (written with a hyphen) | `15-19`, `20-24`, `25-29`, `30-34`, `35-39`, `40-44`, `45-49` |
| `kohort` | Birth cohort (cluster): 5 × floor((wave − age-group midpoint) / 5), i.e. the first year of a five-year birth cohort | year |
| `n` | Women aged 15–49 years with valid BMI in the cell | count |
| `h_ort` | Age-specific incident maternal hypertensive disorders per 1000 live births in the wave year (GBD 2023 / UN WPP 2024) | per 1000 LB |
| `p_kal` | Calibrated obesity prevalence | proportion |
| `obez` | Self-reported survey-weighted obesity prevalence | proportion |
| `w_kal` | Regression weight, 1 / bootstrap variance of the calibrated logit prevalence | weight |

### `Results/Supplementary/kalibrasyon_capalari.csv`

Calibration anchors: measured obesity in the Türkiye Demographic and Health Surveys (TDHS) against self-reported THS obesity in the same age bands; 8 rows (`Codes/r_kopru.R`, `kalibrasyon_capalari`).

| Column | Meaning | Unit / values |
|---|---|---|
| `capa_yil` | Anchor year | 2013, 2018 |
| `bant` | Age band | `15–19`, `20–29`, `30–39`, `40–49` |
| `capa` | Anchor survey | `TNSA 2013` TDHS 2013; `TNSA 2018` TDHS 2018 |
| `p_olc` | Measured obesity prevalence (all women) | proportion |
| `n_olc` | Anchor sample size | count |
| `p_oz` | Self-reported THS obesity prevalence in the band (mean of the matched waves) | proportion |
| `se_oz` | Standard error of `p_oz` | proportion |
| `tsa` | Matched THS wave(s) | `TSA 2012 + 2014` mean of the 2012 and 2014 waves; `TSA 2019` |
| `fark` | Calibration offset of the anchor, logit(p_olc) − logit(p_oz) | logit |
| `se_olc_logit` | Binomial standard error of logit(p_olc) | logit |
| `se_oz_logit` | Standard error of logit(p_oz) (delta method) | logit |

### `Results/Supplementary/kalibrasyon_katsayilari.csv`

Calibration offsets by age band; 4 rows (`Codes/r_kopru.R`, `kalibrasyon_uygula`).

| Column | Meaning | Unit / values |
|---|---|---|
| `bant` | Age band | `15–19`, `20–29`, `30–39`, `40–49` |
| `theta` | Calibration offset ξ of the band: mean of `fark` over the anchors (main rule, φ = 1) | logit |
| `k` | Number of anchors in the band | 2 |
| `theta_serbest` | Band intercept of the free-slope calibration, logit(p_olc) = θ + φ × logit(p_oz) (J2); the common slope φ is not stored in this file | logit |

### `Results/Supplementary/kirilma_testleri.csv`

All structural-break evidence in one file: series-level break tests (`duzey` = `seri`) and model-level candidate records of the S1 rule (`duzey` = `model`); 1191 rows (`Codes/analiz.R`, stage 4a). Empty cells mark fields that do not apply to the row type.

| Column | Meaning | Unit / values |
|---|---|---|
| `duzey` | Record level | `seri` series-level test; `model` model-level candidate record |
| `seri` | Series code (series rows) | Table A1 codes; empty in model rows |
| `fark` | Difference level (series rows) | 0, 1, 2 |
| `sinama` | Test | `Zivot–Andrews (A)`, `(B)`, `(C)` intercept, trend, intercept and trend break; `Lee–Strazicich (A, 1 kırılma)` / `(A, 2 kırılma)` / `(C, 1 kırılma)` / `(C, 2 kırılma)` Lee–Strazicich, model A or C, one or two breaks; `Bai–Perron (sup-F; BIC ile kırılma sayısı)` Bai–Perron sup-F, number of breaks by BIC; `Andrews sup-F (Y denklemi)` Andrews sup-F of the Y equation; `Chow (yyyy)` Chow test at year yyyy (2001, 2003, 2010, 2018, 2020, 2021); `LS + Bai–Perron (<series>)` Lee–Strazicich break with Bai–Perron support in that series; `Standartlaştırılmış kalıntı` standardized residual (\|z\| > 3); `merged-series level-shift test (lnASP; t)` 2010 junction test (`fbs2010_sinamasi.csv`) |
| `istatistik` | Test statistic (Chow F at the candidate year for `LS@` records; t for the junction test) | statistic; empty when not computed |
| `kritik5` | 5% critical value (Zivot–Andrews; Lee–Strazicich simulated) | statistic |
| `kirilma` | Break date(s) of series-level tests | year or `;`-separated years (last year of the old regime for LS and Bai–Perron) |
| `model` | Model code (model rows) | M1–M5, M7–M14, M19, M20, NK3–NK5, A2_SFE_MMR, A2_lnDES_MMR; empty in series rows |
| `senaryo` | Scenario (model rows) | `ana`, A1, A2, B1, B2, B3, C2, C4, D, F, G1, I, K |
| `aday` | Candidate label (Table A4) | `SDP2003`, `FBS2010`, `COVID`, `KRIZ2001`, `FIYAT2018`, `FIYAT2021`, `supF@yyyy`, `LS@yyyy`, `aykiri@yyyy` (30 values) |
| `p` | p value of the model-level test | 0–1 |
| `tetik` | Candidate triggered (test rejected at 5%, or Lee–Strazicich with Bai–Perron support); a triggered candidate enters S1 unless excluded by the cap | TRUE/FALSE |
| `terim` | Term the candidate would add (Table A4) | e.g. `DU2013`, `DP2021`, `DP2020_2021`, `DU2003;DT2003` (level shift; trend shift only for the 2003 event with Bai–Perron trend support), `DU2010;DT2010` (only DU2010 can be admitted) |
| `durum` | Computability of event-year Chow tests | `hesaplandı` computed; `hesaplanamaz` not computable (a segment shorter than the number of regressors + 1); empty for other records |

### `Results/Supplementary/kirilma_testleri_model.csv`

Model-level subset of `kirilma_testleri.csv` (candidate records of the S1 rule); 759 rows (`Codes/r_modeller.R`, `kirilma_tablosu`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code | as in `kirilma_testleri.csv` |
| `senaryo` | Scenario | `ana`, A1, A2, B1, B2, B3, C2, C4, D, F, G1, I, K |
| `aday` | Candidate label (Table A4) | as in `kirilma_testleri.csv` |
| `sinama` | Test | model-level values of `sinama` in `kirilma_testleri.csv` |
| `istatistik` | Test statistic | statistic |
| `p` | p value | 0–1 |
| `tetik` | Candidate triggered | TRUE/FALSE |
| `terim` | Term the candidate would add | Table A4 |
| `durum` | Computability of event-year Chow tests | `hesaplandı`, `hesaplanamaz`, empty |

### `Results/Supplementary/kirilma_testleri_seri.csv`

Series-level subset of `kirilma_testleri.csv` (Zivot–Andrews, Lee–Strazicich and Bai–Perron; Table S3 source); 432 rows (`Codes/analiz.R`, stage 3).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Series code | 27 codes (Table A1) |
| `fark` | Difference level | 0, 1, 2 (Bai–Perron only at 0) |
| `sinama` | Test | Zivot–Andrews (A, B, C), Lee–Strazicich (A or C, one or two breaks), Bai–Perron (translations under `kirilma_testleri.csv`) |
| `istatistik` | Test statistic | statistic |
| `kritik5` | 5% critical value | statistic; empty for Bai–Perron |
| `kirilma` | Break date(s) | year or `;`-separated years |

### `Results/Supplementary/m3_bitis_yili.csv`

End-year scan of M3 (both directions) and NK5 (forward), descriptive (Figure S3): windows 1990–yyyy for yyyy = 2016–2023 under (a) the S1 rule applied anew in each window and (b) a fixed common specification; 48 rows (`Codes/analiz.R`, stage 4c). Columns `T`, `p`, `d_max`, `MWALD`, `sd`, `asimptotik_p`, `bootstrap_p`, `B`, `mc_se`, `kritik_95`, `dgp_kok`, `tani_ok`, `bootstrap_turu` and `belirleyici` as in `toda_yamamoto.csv`.

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model | M3, NK5 |
| `senaryo` | Window code (Table A3) | `BYa_2016`–`BYa_2023`, `BYb_2016`–`BYb_2023` |
| `belirleme` | Specification | `a` S1 rule within the window; `b` fixed: constant and trend, p = 3, d_max = 2 |
| `bitis` | Last year of the window | 2016–2023 |
| `durum`, `neden` | Status and reason (Table A5) | `kestirildi`; empty |
| `T_bel` | Years in the window | years |
| `kirilma_terimleri` | Break terms of the specification (Table A4) | comma-separated; `none` |
| `I_dereceleri` | Orders of integration within the window | `series:I(d)` list |
| `ters` | Reverse-direction test | TRUE/FALSE |
| `yon` | Tested direction | `lgOBF → lnHDP`, `lnHDP → lgOBF`, `lgOBF → lnPRO` |
| `oran` | MWALD / bootstrap 95% critical value (`kritik_95`) | ratio; above 1 corresponds to bootstrap p below about 0.05 |

### `Results/Supplementary/model_belirlemeleri_duyarlilik.csv`

Specifications of all sensitivity-scenario models (same structure as `model_belirlemeleri.csv`, 5000 bootstrap replications planned); 104 rows (`Codes/r_ty.R`, `belirleme_satiri`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M3b, M7–M10, A2_SFE_MDd, A2_SFE_MMR, A2_lgOBF_MDd, A2_lgOBF_MMR, A2_lnDES_MDd, A2_lnDES_MMR |
| `hipotez` | Hypothesis | H1–H4, A; empty when not estimable |
| `aile` | Test family | `birincil`, `duyarlilik`; empty when not estimable |
| `senaryo` | Scenario code (Table A3) | A1, A2, B1, B2, B3, C2, C4, D, F, F2, G1, G2, I, K, L1, L2, N |
| `durum` | Status (Table A5) | `kestirildi`, `kestirilemedi` |
| `neden` | Reason not estimable (Table A5) | `parametre / T > 0.45`, `üç değişkenli p + d_max = 5 > 4`, empty |
| `degiskenler` | Series in the VAR (X, conditioning, Y) | comma-separated Table A1 codes |
| `yon` | Tested direction X → Y | the 26 directions listed for `duyarlilik_ty.csv`; empty when not estimable (e.g. all A2 models with lnMDd) |
| `T` | Years in the model window | years |
| `pencere` | Model window | `1990–2013`, `1990–2019`, `1990–2023`, `1991–2022` (moving average, scenario I), `2000–2023`; empty when not estimable |
| `p_sc` | Lag order by SC | lags |
| `p_aic` | Lag order by AIC | lags |
| `p_S0` | Lag order of S0 | lags |
| `p_S1` | Lag order of S1 | lags |
| `d_max` | d_max used | 1 or 2 |
| `d_max_kurali` | d_max rule (Table A5) | `talimat`; `S3: d_max 2 ile sınırlandı (lgOBF I(2) üstü göründü)`; empty |
| `p_max` | Maximum lag considered | 2, 3, 4 |
| `I_dereceleri` | Integration orders of the model's series (scenario series tested separately) | text `series:I(d)` |
| `belirleyici_S1` | Deterministic terms of S1 (Table A4) | comma-separated tokens |
| `kirilma_terimleri` | Break terms of S1 with source | as in `model_belirlemeleri.csv`, plus sources `senaryo` (forced by the scenario, DU2010 in B1) and `SDP2003` (the 2003 Health Transformation Program event); `yok` none |
| `tetikleyen` | Triggering tests | as in `model_belirlemeleri.csv`, plus `merged-series level-shift test (lnASP; t)` |
| `dislanan_aday` | Candidates excluded by the cap | `DT2003`, `DT2003, DU2010`, `DU2000`, `DU2004, DU2017`, `DU2010`, `DU2017`; empty |
| `supf_pencere_S0` | Actual sup-F search window in S0 | year range |
| `fourier_k_S2` | Fourier frequency of S2 | 1, 2, 3; empty |
| `bootstrap_turu` | Bootstrap type for S1 (Table A5) | `kalinti`, `wild`; empty |
| `tekrar_sayisi` | Bootstrap replications planned | 5000 |
| `karar_belirlemesi` | Specification used for the decision (Table A5) | `S1`; `S3 (S1 kestirilemez: I(2) üstü seri)`; empty |
| `tani_durumu` | S1 diagnostics status (Table A5) | `sağlıyor`, `tanıları sağlamıyor`; empty |
| `notlar` | Notes | `S0: ardışık bağımlılık -> p 1'den 2'e` / `2'den 3'e` / `3'den 4'e` S0: serial correlation, p raised from 1 to 2 / 2 to 3 / 3 to 4; `kukla serbestlik sınırı nedeniyle düşürüldü: <term>` dummy dropped because of the degrees-of-freedom limit; several notes separated by `; ` |
| `kilit_zamani` | Lock time | `2026-12-07 12:48:48` |

### `Results/Supplementary/ncd_kadin_20_49_yas.csv`

NCD-RisC 2026 age-specific obesity prevalence of women aged 20–49 years in Türkiye and the weights used to build OBF2049; 204 rows (`Codes/r_seriler.R`, `ncd_kadin_2049`).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Year | 1990–2023 |
| `yas` | Age group | `20-24`, `25-29`, `30-34`, `35-39`, `40-44`, `45-49` |
| `p` | Obesity prevalence (BMI ≥ 30 kg/m²), point estimate | proportion |
| `w` | WHO standard population weight of the age group, rescaled to sum to 1 over 20–49 years | proportion |

### `Results/Supplementary/tsa_egitim_paylari.csv`

Survey-weighted distribution of harmonized education among women aged 15–49 years with valid BMI, by THS wave (descriptive only); 8 rows (`Codes/r_tsa.R`, `tsa_kestirim`). Column names are the raw `survey::svyby` labels; education levels: 1 = primary school or less (no school completed, illiterate, primary school), 2 = primary education (8-year), lower or upper secondary, 3 = higher education (college, faculty, master's, doctorate).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `I(egitim3 == 1)FALSE` | Share not at level 1 | proportion |
| `I(egitim3 == 1)TRUE` | Share at level 1 (primary school or less) | proportion |
| `I(egitim3 == 2)FALSE` | Share not at level 2 | proportion |
| `I(egitim3 == 2)TRUE` | Share at level 2 (secondary) | proportion |
| `I(egitim3 == 3)FALSE` | Share not at level 3 | proportion |
| `I(egitim3 == 3)TRUE` | Share at level 3 (higher education) | proportion |
| `se.I(egitim3 == 1)FALSE` | Standard error of the corresponding share | proportion |
| `se.I(egitim3 == 1)TRUE` | Standard error | proportion |
| `se.I(egitim3 == 2)FALSE` | Standard error | proportion |
| `se.I(egitim3 == 2)TRUE` | Standard error | proportion |
| `se.I(egitim3 == 3)FALSE` | Standard error | proportion |
| `se.I(egitim3 == 3)TRUE` | Standard error | proportion |

### `Results/Supplementary/tsa_evren_akisi.csv`

Analytic population flow of the THS bridge: women aged 15–49 years and exclusions by wave (Table S12 source); 8 rows (`Codes/r_tsa.R`, `eksik_ozet`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `kadin_1549` | Women aged 15–49 years in the file | count |
| `boy_eksik` | Height missing (empty or code 998 or 999) | count |
| `boy_998` | Height recorded as code 998 (treated as missing) | count |
| `boy_999` | Height recorded as code 999 (treated as missing) | count |
| `kilo_eksik` | Weight missing (empty or code 998 or 999) | count |
| `kilo_998` | Weight recorded as code 998 | count |
| `kilo_999` | Weight recorded as code 999 | count |
| `boy_veya_kilo_eksik` | Height or weight missing | count |
| `aralik_disi` | Height and weight present but outside the plausibility limits (height 130–200 cm, weight 30–200 kg, BMI 12–60) | count |
| `gecerli` | Women with valid BMI | count |
| `eksik_pay` | Percentage with height or weight missing | % |
| `egitim_eslenmeyen` | Women whose education code could not be mapped to the three levels | count |

### `Results/Supplementary/tsa_kalibre_hucreler.csv`

Self-reported and calibrated obesity prevalence by THS wave and age group; 56 rows (`Codes/r_kopru.R`, `kalibrasyon_uygula`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `yas_grup` | Five-year age group | `15–19`, `20–24`, `25–29`, `30–34`, `35–39`, `40–44`, `45–49` |
| `n` | Women with valid BMI in the cell | count |
| `obez` | Self-reported survey-weighted obesity prevalence | proportion |
| `p_kal` | Calibrated prevalence, inverse-logit(ξ of the band + logit(obez)) | proportion |
| `p_kal_alt` | 2.5th percentile over 5000 calibration-bootstrap draws | proportion |
| `p_kal_ust` | 97.5th percentile over 5000 draws | proportion |
| `p_kal_serbest` | Calibrated prevalence with free slope φ (J2) | proportion |
| `isaret` | Small-cell flag | empty = no flag (all cells n > 50); the code would write `gizli` suppressed (n < 20) or `işaretli` flagged (20 ≤ n ≤ 50) |

### `Results/Supplementary/tsa_kohort_hucreleri.csv`

Self-reported obesity prevalence by five-year birth cohort and THS wave; 60 rows (`Codes/r_tsa.R`, `tsa_kestirim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `kohort` | Birth cohort (first year of a five-year band; births 1960–2009) | 1960, 1965, …, 2005 |
| `obez` | Survey-weighted obesity prevalence | proportion |
| `se` | Design-based standard error | proportion |
| `n` | Women with valid BMI in the cell | count |
| `yas_ort` | Mean age of the women in the cell (unweighted) | years |
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `isaret` | Small-cell flag | empty = no flag (all cells n > 50); `gizli` / `işaretli` as in `tsa_kalibre_hucreler.csv` (not present) |

### `Results/Supplementary/tsa_meyve_sebze.csv`

Survey-weighted share of women aged 15–49 years eating fruit or vegetables daily, THS 2014–2025 (comparison with FAO FV supply); 5 rows (`Codes/r_tsa.R`, `tsa_kestirim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2014, 2016, 2019, 2022, 2025 |
| `meyve_gunluk` | Share eating fruit every day (frequency code for "every day"; codes 9 and 99 missing) | proportion |
| `meyve_se` | Design-based standard error | proportion |
| `sebze_gunluk` | Share eating vegetables or salad every day | proportion |
| `sebze_se` | Design-based standard error | proportion |
| `n` | Women with both answers non-missing | count |
| `porsiyon_kodu_tutarli` | Share of women for whom the fruit portion item is answered exactly when daily fruit intake is reported (coding consistency check) | proportion (1 = fully consistent) |

### `Results/Supplementary/tsa_sinirsiz_duyarlilik.csv`

Self-reported age-standardized obesity prevalence without the plausibility limits on height, weight and BMI (sensitivity); 8 rows (`Codes/r_tsa.R`, `tsa_kestirim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `obez_std_sinirsiz` | Age-standardized prevalence of BMI ≥ 30 kg/m² among all women with a computable BMI | proportion |
| `se` | Design-based standard error | proportion |
| `n` | Women with a computable BMI | count |

### `Results/Supplementary/tsa_yas_hucreleri.csv`

Self-reported obesity prevalence and mean BMI by THS wave and age group; 56 rows (`Codes/r_tsa.R`, `tsa_kestirim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `yas_grup` | Five-year age group | `15–19`, `20–24`, `25–29`, `30–34`, `35–39`, `40–44`, `45–49` |
| `n` | Women with valid BMI in the cell | count |
| `obez` | Survey-weighted obesity prevalence (BMI ≥ 30 kg/m²) | proportion |
| `se.obez` | Design-based standard error of `obez` | proportion |
| `bki` | Survey-weighted mean BMI | kg/m² |
| `se.bki` | Design-based standard error of `bki` | kg/m² |
| `isaret` | Small-cell flag | empty = no flag (all cells n > 50); `gizli` / `işaretli` as in `tsa_kalibre_hucreler.csv` (not present) |

### `Results/Supplementary/urb_belirlemeleri.csv`

Specification of the unit-root-imposed bootstrap (URB) for M3, NK5 and M10, recorded with the other specifications before the MWALD step of the run: candidate lag orders q = 1–3 of the VAR in differences, with the Schwarz criterion and the largest root of the restricted generating process for each direction; 18 rows (`Codes/r_ty.R`, `urb_belirle`; lock in `denetim/belirleme_kilidi.csv`).

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model | M3, NK5, M10 |
| `fark_dereceleri` | Order of differencing of each series (its order of integration; 2 for a series above I(2), as in S3) | `series:d` list |
| `q` | Candidate lag order of the VAR in differences | 1, 2, 3 |
| `yon` | Direction whose tested lags are excluded from the generating process | `ileri` forward, `ters` reverse |
| `sc` | Schwarz criterion of the VAR(q) in differences | value (smaller is better) |
| `secilen_q` | q chosen by the Schwarz criterion | 1–3 |
| `kisitli_kok` | Largest root modulus of the restricted generating VAR at this q (the test is applied only if below 1) | modulus |
| `terimler` | Deterministic terms of each equation after differencing (Table A4) | text |
| `dusen_terimler` | Terms that vanish after differencing | text |
| `kilit_zamani` | Lock time | date and time |

### `Results/Supplementary/urb_bootstrap.csv`

URB test results: MWALD of the S1 specification in levels, with bootstrap samples generated under the unit-root restriction; 4 rows (`Codes/r_ty.R`, `urb_sinama`; 5000 replications). Columns `T` to `kritik_95` as in `toda_yamamoto.csv`.

| Column | Meaning | Unit / values |
|---|---|---|
| `model`, `ters`, `yon` | Model and direction | M3 (forward and reverse), NK5, M10 |
| `fark_dereceleri`, `q`, `terimler`, `dusen_terimler` | As in `urb_belirlemeleri.csv` for the chosen q | |
| `dgp_kok` | Largest root of the URB generating process | modulus |
| `durum` | Status | `uygulandı` applied; `uygulanamadı (kararsız)` not applied (generating process not stable, root ≥ 1) |
| `bootstrap_p` | URB p value | 0–1; empty when not applied |
| `kritik_chi2_orani` | `kritik_95` over the χ² 95th percentile with the same df | ratio |
| `aralik_orani_medyan`, `aralik_orani_p90` | Range ratio of generated series (as in `toda_yamamoto.csv`) | ratio |
| `tohum` | Random seed | integer |
| `ana_bootstrap_p`, `ana_kritik_95`, `ana_dgp_kok` | Main S1 residual-bootstrap p, critical value and generating root of the same test | as in `toda_yamamoto.csv` |

### `Results/Supplementary/varsayim_sinamalari.csv`

VAR diagnostics of every estimated specification (S0, S1, S2) of the main and sensitivity models (Table S5 source); 5264 rows (`Codes/r_ty.R`, `var_tanilar`; `Codes/r_modeller.R`, `tani_tablosu`). Tests use the VAR(p + d_max) unless stated.

| Column | Meaning | Unit / values |
|---|---|---|
| `model` | Model code (Table A2) | M1–M5, M7–M14, M19, M20, NK3–NK5, A2_SFE_MMR, A2_lnDES_MMR |
| `senaryo` | Scenario | `ana`, A1, A2, B1, B2, B3, C2, C4, D, F, G1, I, K |
| `belirleme` | Specification | `S0`, `S1`, `S2` |
| `p_var` | Lag order p of the specification | lags |
| `d_max` | d_max used | 1 or 2 |
| `belirleyici` | Deterministic terms (Table A4) | comma-separated tokens |
| `sinama` | Diagnostic test | `Breusch–Godfrey LM (Edgerton–Shukur F), sıra 1` / `sıra 2` order 1 / 2; `Portmanteau (düzeltilmiş), h = 7` / `h = 8` adjusted portmanteau with h lags; `ARCH-LM (çok değişkenli, 1. derece)` multivariate ARCH-LM, order 1; `Jarque–Bera (çok değişkenli)` multivariate Jarque–Bera; `Çarpıklık (çok değişkenli)` multivariate skewness; `Basıklık (çok değişkenli)` multivariate kurtosis; `VAR(p) en büyük kök modülü` largest root modulus of the VAR(p); `OLS-CUSUM (en küçük p, denklemler)` OLS-CUSUM, smallest p across equations; `Standartlaştırılmış kalıntı \|z\| > 3 (Y denklemi)` standardized residuals of the Y equation (statistic = largest \|z\|); `CUSUMSQ (Y denklemi)` CUSUM of squares of the Y equation (simulated p); `Andrews sup-F (Y denklemi)` Andrews sup-F of the Y equation (15% trimming); `Parametre sayısı / etkin T` regressors per equation divided by effective observations; `Gecikme yeterliliği: VAR(p + 1) karşısında VAR(p), LR (Sims düzeltmeli)` lag adequacy, VAR(p) against VAR(p + 1), likelihood ratio with Sims correction |
| `istatistik` | Test statistic | statistic; empty for OLS-CUSUM or when not computed |
| `p` | p value | 0–1; empty for root modulus, residual \|z\| and parameter ratio |
| `olcut` | Pass criterion | `p > 0.05`; `raporlanır` reported only (always passes); `\|z\| ≤ 3`; `≤ 0.45`; `≤ 1.02` |
| `gecti` | Criterion met | TRUE/FALSE |

### `Results/Supplementary/yasa_ozgu_hdp_dogum_basina.csv`

Age-specific modeled incident events of maternal hypertensive disorders per 1000 live births, 1990–2023 (H6 outcome and Figure S2); 238 rows (`Codes/r_seriler.R`, `lba_kur`).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Year | 1990–2023 |
| `yas` | Age group of the mother (written with a hyphen) | `15-19`, `20-24`, `25-29`, `30-34`, `35-39`, `40-44`, `45-49` |
| `sayi` | GBD 2023 modeled incident events of maternal hypertensive disorders | events |
| `alt` | Lower 95% UI of `sayi` | events |
| `ust` | Upper 95% UI of `sayi` | events |
| `ASFR` | Age-specific fertility rate, UN WPP 2024 | births per 1000 women |
| `dogum` | Live births to women of the age group, UN WPP 2024 | births |
| `h` | 1000 × sayi / dogum | per 1000 LB |
| `h_alt` | 1000 × alt / dogum | per 1000 LB |
| `h_ust` | 1000 × ust / dogum | per 1000 LB |

---

## D. Files in `Results/denetim/` (audit files)

### `Results/denetim/belirleme_kilidi.csv`

Lock record: MD5 checksums and times of the locked specification files, and the time MWALD computation started; 4 rows (`Codes/r_modeller.R`, `belirleme_kilitle`; `Codes/analiz.R`, stage 4a).

| Column | Meaning | Unit / values |
|---|---|---|
| `etiket` | Record | `ana` main specifications locked; `duyarlılık` sensitivity specifications locked; `birim kökü dayatılmış bootstrap (D1 2.1)` URB specifications locked; `MWALD başladı` MWALD computation started |
| `dosya` | Locked file | `model_belirlemeleri.csv`, `model_belirlemeleri_duyarlilik.csv`, `urb_belirlemeleri.csv`; empty for the MWALD row |
| `md5` | MD5 checksum of the locked file | 32-character hash; empty for the MWALD row |
| `kilit_zamani` | Time of the record (local time) | `2026-12-07 12:48:48`, `2026-12-07 13:00:13` |
| `mwald_hesaplandi_mi` | Had MWALD been computed in this run at the time of the record? | FALSE in the lock rows; TRUE in the MWALD row |

### `Results/denetim/bootstrap_birim_test.csv`

Unit tests of the Toda–Yamamoto implementation: restriction-matrix checks and simulated size and power of the asymptotic, residual-bootstrap and wild-bootstrap tests (Table S11); 10 rows (`Codes/r_birimtest.R`, `kisit_matrisi_testi`, `bootstrap_birim_test`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Check or simulation design | `Kısıt matrisi yalnız X'in ilk p gecikmesini seçiyor` the restriction matrix selects only the first p lags of X; `Fazladan d_max gecikmesi kısıtta değil` the extra d_max lag is not restricted; `MWALD, lm() ile kurulmuş Wald istatistiğine eşit` MWALD equals the Wald statistic built with lm(); `boyut: bağımsız iki rastgele yürüyüş` size: two independent random walks; `boyut: düzey kaymalı bağımsız yürüyüşler, DU2003 modelde` size: independent random walks with a level shift, DU2003 in the model; `boyut: spline ile düzleştirilmiş bağımsız yürüyüşler, d_max = 2` size: spline-smoothed independent random walks, d_max = 2; `boyut: sürüklenmesi 2003'te kırılan bağımsız yürüyüşler, DU2003 modelde` size: independent random walks whose drift breaks in 2003, DU2003 in the model; `güç: x_{t−1} → y_t (gecikmeli bağımlılık)` power: x(t−1) → y(t) (lagged dependence); `güç: M3 yapısı (p = 3, d_max = 2, DU2011)` power under the M3 structure; `güç: M7 yapısı (p = 2, d_max = 1, DU2010, DU2013, DP2013)` power under the M7 structure |
| `sonuc` | Result | `TRUE` check passed; `ret: asimptotik a, bootstrap b, wild c` rejection rates at 5%: asymptotic a, residual bootstrap b, wild bootstrap c |
| `ayrinti` | Detail | `x_l1, x_l2` restricted coefficients; `x_l3, y_l3` extra unrestricted lags; `<a> vs <b>` MWALD versus lm() Wald value; `tekrar 1000, B 499, T 34, MC SE (bootstrap) …, MC SE (wild) …` 1000 simulations, 499 bootstrap replications each, T = 34, Monte Carlo SEs of the bootstrap and wild rejection rates |

### `Results/denetim/bootstrap_birim_test_ayrinti.csv`

Numeric detail of the seven simulation designs of `bootstrap_birim_test.csv` (Table S11 source); 7 rows (`Codes/r_birimtest.R`, `bootstrap_birim_test`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Simulation design | the seven `boyut:`/`güç:` designs translated under `bootstrap_birim_test.csv` |
| `tekrar` | Number of simulated data sets | 1000 |
| `B` | Bootstrap replications per data set | 499 |
| `T` | Series length | 34 |
| `ret_asimptotik` | Rejection rate at 5%, asymptotic χ² test | proportion |
| `ret_bootstrap` | Rejection rate, residual bootstrap | proportion |
| `ret_wild` | Rejection rate, wild bootstrap | proportion |
| `mc_se` | Monte Carlo SE of `ret_bootstrap`, √(r(1 − r) / tekrar) | proportion |
| `mc_se_wild` | Monte Carlo SE of `ret_wild` | proportion |
| `ort_p` | Mean lag order p used across simulations (SC choice, at least d_max) | lags |

### `Results/denetim/chow_boyut_testi.csv`

Size of the Chow test at 2010 used by the break rule, simulated with two independent random walks (T = 34) for VAR lag lengths L = 3–5; 3 rows (`Codes/r_birimtest.R`, `chow_boyut_testi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Design | `Chow boyutu (2010): bağımsız iki rastgele yürüyüş, L = l` Chow test size at 2010, two independent random walks, lag length l |
| `tekrar` | Simulations | 1000 |
| `T` | Series length | 34 |
| `gecerli` | Simulations with a valid test | count |
| `ret` | Rejection rate at 5% | proportion |
| `mc_se` | Monte Carlo SE of `ret` | proportion |

### `Results/denetim/duzlestirme_benzetimi.csv`

Smoothing simulation: how the integration-order rule classifies simulated I(1) and I(2) series with and without spline smoothing (T = 34); 4 rows (`Codes/r_birimkok.R`, `duzlestirme_benzetimi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `surec` | Simulated process | `I(1)` random walk with drift; `I(2)` doubly integrated walk |
| `duzlestirme` | Smoothing | `yok` none; `spline` smoothing spline with 8 degrees of freedom |
| `tekrar` | Number of simulated series | 200 |
| `I0` | Share classified as I(0) | proportion |
| `I1` | Share classified as I(1) | proportion |
| `I2` | Share classified as I(2) | proportion |
| `I2_ustu` | Share classified above I(2) | proportion |

### `Results/denetim/fbs2010_boyut_testi.csv`

Size of the three forms of the 2010 junction test under no break (2000 simulations per process, T = 34); 9 rows (`Codes/r_birimtest.R`, `fbs2010_boyut_testi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `surec` | Simulated process | English text: `Random walk with drift`, `Random walk with AR(0.5) differences`, `Trend-stationary AR(0.6)` |
| `bicim` | Test form (as in `fbs2010_sinamasi.csv`) | `karar` decision form; `gecikmeli` lagged form; `statik` static form |
| `tekrar` | Number of simulations | 2000 |
| `ret` | Rejection rate at 5% | proportion |
| `mc_se` | Monte Carlo SE of `ret` | proportion |

### `Results/denetim/gbd_seri_ozeti.csv`

Completeness check of every GBD Türkiye series (location_id 155) read from the GBD 2023 export files; 152 rows (`Codes/r_dogrulama.R`, `asama0_gbd`). GBD field values are the original English labels.

| Column | Meaning | Unit / values |
|---|---|---|
| `kaynak_dosya` | GBD export file (name given in the project; content identified by the other columns) | `gbd_htn_pi.csv` maternal hypertensive disorders, prevalence and incidence; `gbd_htn_dd.csv` maternal hypertensive disorders, deaths and DALYs; `gbd_hem_pi.csv` / `gbd_hem_dd.csv` maternal hemorrhage; `gbd_matdis_pi.csv` / `gbd_matdis_dd_tr.csv` maternal disorders; `gbd_neonatal_dd.csv` neonatal disorders, deaths and DALYs; `gbd_preterm_dd.csv` neonatal preterm birth, deaths and DALYs; `gbd_enceph-dd.csv` neonatal encephalopathy, deaths and DALYs; `gbd_prolapse_pi.csv` genital prolapse, prevalence and incidence; `gbd_neonatal_yas_tr.csv` deaths due to neonatal disorders and neonatal preterm birth by neonatal age group; `gbd_yas_pi_tr.csv` maternal incidence by five-year age group; `gbd_sev_tr.csv` summary exposure values |
| `measure_name` | GBD measure | `Deaths`, `DALYs (Disability-Adjusted Life Years)`, `Incidence`, `Prevalence`, `Summary exposure value` |
| `sex_name` | GBD sex | `Both`, `Female` |
| `age_name` | GBD age group | `All ages`, `Age-standardized`, `15-49 years`, five-year groups `15-19 years` to `45-49 years`, `0-6 days`, `7-27 days`, `<28 days` |
| `cause_name` | GBD cause or risk | `Genital prolapse`, `High body-mass index`, `Iron deficiency`, `Maternal disorders`, `Maternal hemorrhage`, `Maternal hypertensive disorders`, `Neonatal disorders`, `Neonatal encephalopathy due to birth asphyxia and trauma`, `Neonatal preterm birth` |
| `metric_name` | GBD metric | `Number`, `Rate` |
| `n_yil` | Number of distinct years | 34 |
| `n_satir` | Number of rows | 34 |
| `ilk` | First year | 1990 |
| `son` | Last year | 2023 |
| `sinir_ihlal` | Rows violating lower ≤ val ≤ upper | count (0) |
| `na_val` | Rows with missing point estimate | count (0) |

### `Results/denetim/gho_anemi_boyutlari.csv`

Dimensions of the WHO GHO anemia record for Türkiye (indicator ANAEMIA_WRA), kept as an audit of the alternative anemia source; 3 rows (`Codes/r_seriler.R`, `dis_seriler`).

| Column | Meaning | Unit / values |
|---|---|---|
| `Dim1` | GHO dimension 1 | `SEX_FMLE` female |
| `Dim2` | GHO dimension 2, pregnancy status | `PREGNANCYSTATUS_TOTAL` all women; `PREGNANCYSTATUS_PREGNANT` pregnant; `PREGNANCYSTATUS_NONPREGNANT` non-pregnant |
| `Dim3` | GHO dimension 3 | empty (not used) |
| `N` | Number of yearly records | 24 |

### `Results/denetim/hdp_sicramalar.csv`

Screening for jumps in HDP per 1000 live births (total and age-specific): year-to-year change in ln HDP and its robust z score (descriptive only); 264 rows (`Codes/analiz.R`, stage 1).

| Column | Meaning | Unit / values |
|---|---|---|
| `seri` | Series | English text: `HDP per 1000 live births`; `HDP per 1000 births, age 15-19` … `age 45-49` |
| `yil` | Year of the change (change from the previous year) | 1991–2023 |
| `dln` | ln(value in year) − ln(value in previous year) | log difference |
| `robust_z` | (dln − median) / MAD of the series (R `mad`, consistent with the SD) | z score |
| `sicrama` | Jump: \|robust_z\| > 3 | TRUE/FALSE |

### `Results/denetim/ncd_obf_yas_kontrolu.csv`

Check of the age range of OBF: the published NCD-RisC age-standardized series is reproduced from the age-specific estimates with WHO standard weights over 20 years or older and over 18 years or older; 34 rows (`Codes/r_seriler.R`, `ncd_yas_kontrol`).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | Year | 1990–2023 |
| `OBF` | Published age-standardized obesity prevalence of women (NCD-RisC 2026) | % |
| `std_20arti` | Own age standardization of the age-specific estimates, 20 years or older | % |
| `std_18arti` | Same, 18 years or older (18–19 years with 0.4 of the 15–19 weight) | % |
| `fark_20arti` | std_20arti − OBF | percentage points (about 0: OBF is 20 years or older) |
| `fark_18arti` | std_18arti − OBF | percentage points |

### `Results/denetim/seri_envanteri.csv`

Inventory of the years available for each analysis series; 26 rows (`Codes/analiz.R`, stage 1).

| Column | Meaning | Unit / values |
|---|---|---|
| `kod` | Level series code (Table A1) | ANE, ASP, CHE, DES, FV, GDP, HDP, HDPr, MDd, MH, MMR, NEO, NEO28, NEOr, NMR, OBF, PRO, PTB, PTB28, PTBr, SFE, TFR |
| `ilk_yil` | First year | year |
| `son_yil` | Last year | year |
| `yil_sayisi` | Number of years with data | count |
| `eksik_ic_yillar` | Missing years inside the range | `;`-separated years; empty = none (all series) |
| `birim` | Unit (as in `degisken_tanimlari.csv`) | English text |
| `kaynak` | Source (as in `degisken_tanimlari.csv`) | English text |

### `Results/denetim/supf_boyut_testi.csv`

Size of the asymptotic Andrews sup-F test in the outcome equation under no break (two independent random walks, T = 34, constant and trend); 3 rows (`Codes/r_birimtest.R`, `supf_boyut_testi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Design | `sup-F boyutu: bağımsız iki rastgele yürüyüş, L = 3` / `L = 4` / `L = 5` sup-F size: two independent random walks, VAR lag length L = p + d_max |
| `tekrar` | Number of simulations | 1000 |
| `T` | Series length | 34 |
| `gecerli` | Simulations with a computable test | count |
| `ret` | Rejection rate at 5% | proportion |
| `mc_se` | Monte Carlo SE, √(ret × (1 − ret) / gecerli) | proportion |

### `Results/denetim/tbsa_kalibrasyon_denetimi.csv`

Audit of the calibration against measured obesity in the Türkiye Nutrition and Health Surveys (TNHS) (not used in the calibration); 4 rows (`Codes/r_kopru.R`, `tbsa_denetim`).

| Column | Meaning | Unit / values |
|---|---|---|
| `arastirma` | Survey | `TBSA 2010`, `TBSA 2017` Türkiye Nutrition and Health Survey (TNHS) 2010, 2017 |
| `yas_grubu` | TNHS age band | `19–30`, `31–50` |
| `olculmus_yuzde` | Measured obesity prevalence | % |
| `n_olculmus` | TNHS sample size | count |
| `tsa_dalgalari` | Matched THS wave(s) | `2010`; `2016 + 2019` |
| `tsa_yas_gruplari` | Matched THS age groups | `20–24, 25–29`; `30–34, 35–39, 40–44, 45–49` |
| `tsa_oz_bildirim_yuzde` | Self-reported THS obesity, n-weighted over the matched cells | % |
| `tsa_kalibre_yuzde` | Calibrated THS obesity, n-weighted over the matched cells | % |
| `not` | Note | `yaklaşık eşleşme: TBSA bantları TSA beşer yıllık gruplarıyla tam örtüşmez` approximate match: TNHS bands do not align exactly with the THS five-year groups |

### `Results/denetim/tsa_2008_eksik_karsilastirma.csv`

THS 2008 (17.7% missing height or weight): comparison of women with and without missing height or weight; 2 rows (`Codes/r_tsa.R`, `eksik_karsilastirma_2008`).

| Column | Meaning | Unit / values |
|---|---|---|
| `grup` | Group | `eksik` height or weight missing; `tam` complete |
| `n` | Number of women aged 15–49 years | count |
| `yas_ort` | Survey-weighted mean age | years |
| `egitim_ilkokul_ve_alti` | Weighted share with primary school or less (education level 1) | proportion |
| `egitim_orta` | Weighted share with secondary education (level 2) | proportion |
| `egitim_yuksek` | Weighted share with higher education (level 3) | proportion |

### `Results/denetim/tsa_dosya_bilgisi.csv`

File metadata of the eight THS microdata files read (no microdata content); 8 rows (`Codes/r_tsa.R`, `tsa_dalga_oku`).

| Column | Meaning | Unit / values |
|---|---|---|
| `dalga` | THS wave | 2008–2025 (8 waves) |
| `dosya` | Relative path of the TurkStat microdata file | text; folder words: `Sağlık_YYYY` Health survey YYYY, `turkce` Turkish-language version, `english` English-language version |
| `ayrac` | Field separator | `;` |
| `satir` | Number of data rows in the file | count |
| `sutun` | Number of columns in the file | count |
| `md5` | MD5 checksum of the file | 32-character hash |
| `fertfaktor_virgullu` | Person weights (FERTFAKTOR) written with a decimal comma | count |
| `fertfaktor_noktali` | Person weights written with a decimal point | count |
| `fertfaktor_toplam_milyon` | Sum of person weights | millions |
| `fertfaktor_na` | Missing person weights | count |
| `fertfaktor_medyan` | Median person weight | weight |
| `ikiz_md5_ayni` | Turkish- and English-language versions have the same MD5 | TRUE; empty when no twin file is checked (2019–2025) |

### `Results/denetim/tsa_obf_tutarlilik.csv`

Consistency of THS age-standardized obesity (women 15–49 years, and 20–49 years) with the NCD-RisC series (women aged 20 years or older, and 20–49 years) in the same year; 8 rows (`Codes/analiz.R`, stage 2).

| Column | Meaning | Unit / values |
|---|---|---|
| `yil` | THS wave year | 2008–2025 (8 waves) |
| `tsa_oz_bildirim` | Self-reported age-standardized obesity prevalence | % |
| `tsa_kalibre` | Calibrated age-standardized obesity prevalence | % |
| `tsa_kalibre_alt` | Lower limit of the 95% calibration-bootstrap interval | % |
| `tsa_kalibre_ust` | Upper limit of the interval | % |
| `OBF_NCDRisC` | NCD-RisC obesity prevalence of the same year (OBF) | %; empty for 2025 (series ends in 2023) |
| `fark_kalibre_eksi_OBF` | tsa_kalibre − OBF_NCDRisC | percentage points |
| `fark_oz_bildirim_eksi_OBF` | tsa_oz_bildirim − OBF_NCDRisC | percentage points |
| `tsa_kalibre_2049` | Calibrated obesity prevalence, women aged 20–49 years, WHO standard weights of the NCD-RisC age groups | % |
| `OBF2049_NCDRisC` | OBF2049 of the same year | %; empty for 2025 |
| `fark_kalibre2049_eksi_OBF2049` | tsa_kalibre_2049 − OBF2049_NCDRisC (matched ages) | percentage points |

### `Results/denetim/urb_boyut_testi.csv`

Size of the URB test under the M3 structure: two spline-smoothed independent random walks (orders of integration 2 and 1), p = 3, d_max = 2, DU2011, T = 34; 1 row (`Codes/r_birimtest.R`, `urb_boyut_testi`).

| Column | Meaning | Unit / values |
|---|---|---|
| `senaryo` | Design (Turkish text, translated above) | text |
| `tekrar` | Simulations | 1000 |
| `B` | Bootstrap replications per simulation | 499 |
| `T` | Series length | 34 |
| `ret_asimptotik`, `ret_bootstrap`, `ret_urb` | Rejection rates at 5%: asymptotic χ², main residual bootstrap, URB (URB over the applicable simulations) | proportion |
| `uygulanabilir` | Simulations in which the URB generating process was stable | count |
| `kararsiz_pay` | Share of simulations with an unstable URB generating process | proportion |
| `mc_se_bootstrap`, `mc_se_urb` | Monte Carlo SEs of `ret_bootstrap` and `ret_urb` | proportion |
| `q1`, `q2`, `q3` | Share of simulations in which the Schwarz criterion chose q = 1, 2, 3 | proportion |
| `olcut` | Acceptance criterion | `Bradley serbest ölçütü: 0.025–0.075` Bradley's liberal criterion |
| `urb_olcutte` | `ret_urb` within the criterion | TRUE/FALSE |

### `Results/denetim/urb_boyut_testi_ham.csv`

Per-simulation results of `urb_boyut_testi.csv`; 1000 rows.

| Column | Meaning | Unit / values |
|---|---|---|
| `asim` | Asymptotic χ² p | 0–1 |
| `boot` | Main residual-bootstrap p | 0–1 |
| `urb` | URB p | 0–1; empty when the generating process was unstable |
| `q` | q chosen by the Schwarz criterion | 1–3 |
| `kok` | Largest root of the URB generating process | modulus |

---

## E. Files of the descriptive analysis (`Results/article/`, `Figures/figur_verileri/article/`)

The tables in `Results/article/` (`Table1.csv`, `Table2.csv`, `Supplementary/TableS1.csv`–`TableS12.csv`) have English column names and end with their notes. In the other files these codes are used:

| Code | Meaning |
|---|---|
| `dalga`, `yil` | survey wave; calendar year |
| `besin` | food: `sebze` vegetables or salad, `meyve` fruit |
| `kat` | answer: `her_gun` every day, `h4_6` 4–6 times a week, `h1_3` 1–3 times a week, `h_az` less than once a week, `hic` never |
| `egt` | education: 1 primary or less, 2 secondary, 3 higher |
| `yas_grup` | five-year age group |
| `grup` | food group: `tahil` cereals, `nisastali_kok` starchy roots, `seker` sugar and sweeteners, `baklagil` pulses, `kuruyemis` tree nuts, `yagli_tohum` oil crops, `bitkisel_yag` vegetable oils, `sebze` vegetables, `meyve` fruits, `et` meat, `sakatat` offals, `hayvansal_yag` animal fats, `sut` milk (excluding butter), `yumurta` eggs, `balik` fish and seafood, `diger` other items, `toplam` total |
| `yuzde`, `alt`, `ust` | percentage and the limits of its 95% confidence interval |

| File | Columns |
|---|---|
| `fig1_bilesim_yillik.csv` | `kcal`: energy supply of the food group, kcal/capita/day, by year |
| `fig1_degisim.csv` | `bas`, `orta`, `son`: means of 1990–1992, 2010–2012 and 2021–2023; `d1`, `d2`, `d`: changes between the first and second, second and third, and first and third means (kcal/capita/day) |
| `fig1_obezite_fv.csv` | `OBF`, `OBF_alt`, `OBF_ust`: age-standardized obesity in women aged 20 years or older with 95% credible interval (%); `FV`: fruit and vegetable supply (g/capita/day) |
| `fig2_dagilim.csv` | age-standardized distribution of the answers; `isaret`: `işaretli`, based on 20–50 women |
| `fig2_egitim.csv` | age-standardized percentage eating the food every day by education |
| `fig3_gunluk_std.csv` | age-standardized percentage eating the food every day |
| `fig3_arz.csv` | `sebze`, `meyve`: supply of vegetables and of fruit by weight, 2014–2024 (g/capita/day; FAO element 645 × 1000 / 365) |
| `fig3_dogum_obezite.csv` | obesity per 100 live births: `kal` calibrated, `oz` self-reported, each with `_alt` and `_ust` |
| `fig3_dogum_tuketim.csv` | women eating the food every day per 100 live births |
| `fig3_yas_ozgu.csv` | calibrated obesity by age group (%) |
| `boy_kilo_2019_2025.csv` | `n_kadin` women; `eksik_boy_kilo_yuzde`, `aralik_disi_yuzde` percentage with missing and with out-of-range height or weight (`<20`, fewer than 20 women); `boy_cm` height, `kilo_kg` weight, `bki` body mass index, `obez_oz_yuzde` self-reported obesity (%); `_se` standard error |
| `kapi_article.csv` | check of values: `kaynak` source, `buyukluk` quantity, `beklenen` expected, `bulunan` found, `gecti` passed (`tolerans`, tolerance) |
| `Girdi/hicp_eurostat.csv` | harmonized index of consumer prices, Türkiye: `coicop` item code, `item`, `month`, `index_2015_100` |

---

## F. Missing height and weight, and further consumption results (`Results/eksik_veri/`, `Results/ek_tuketim/`)

Percentages are weighted. `<20` marks counts of fewer than 20 women; percentages based on them, and counts from which they could be derived, are left empty. `dalga` is the survey year, `est` the estimate, `se` its standard error, `alt` and `ust` the limits of its 95% confidence interval. Education is coded 1 primary or less, 2 secondary, 3 higher (0, all women).

| File in `Results/eksik_veri/` | Columns |
|---|---|
| `kapi.csv` | check against the saved results: `kontrol` item, `bulunan` found, `beklenen` expected, `gecti` passed |
| `dokum.csv` | `n` women interviewed; `hane` households; `yalniz_boy`, `yalniz_kilo`, `ikisi`, `biri` women without height only, weight only, both, at least one; `bilmiyor` do not know; `en_az_biri_yanitsiz` at least one refusal; `aralik_disi` implausible value; `analize_giren` women in the main estimates; `biri_yuzde`, `biri_yuzde_agirlikli` percentage with at least one missing value, unweighted and weighted |
| `eksik_paylari.csv` | missing values by age group (`yas_grup`) and education (`egitim3`): `duzey` level, `n` women, `eksik_n` with a missing value, `eksik_yuzde` percentage |
| `eksiklik_modeli_or.csv` | odds ratios of a missing value: `terim` term (`yas` age group, `egitim3` education, `medeni` marital status, `calisma` in work, `kir` rural residence, `saglik` self-rated health, `suregen` long-standing health problem, `bolge` region), `or`, `p` |
| `obezite_egitim_or.csv` | age-adjusted odds ratios of self-reported obesity by education (reference: higher) among women with both values |
| `yigilma.csv` | percentage of heights (`boy_0_5`) and weights (`kilo_0_5`) that end in 0 or 5 |
| `yardimci_degisken_eksik.csv` | women with a missing value in the other variables of the imputation model |
| `kir_kent_kodlari.csv` | codes of urban (`KENT`) and rural (`KIR`) residence |
| `atama_yas_grubu.csv`, `atama_bant.csv` | self-reported obesity by age group and by calibration band: `tam_kayit` women with both values, `atanmis` after imputation, `eksiklerde_atanan` among women with a missing value, `fmi` fraction of missing information |
| `atama_dagilim.csv` | mean height (`boy`, cm), weight (`kilo`, kg), body mass index (`bki`) and obesity (`obez_oz_yuzde`) of women with observed (`degeri olan`) and imputed values (`degeri atanan`) |
| `atama_egitim_2014_karsilastirma.csv` | self-reported obesity by education before and after imputation, with the value observed in 2014 |
| `atama_yakinsama.csv` | `rhat` potential scale reduction factor of the imputed means; `uyari` events logged by mice (in 2010 and 2012 one redundant term of the age-by-education interaction is dropped in every iteration, because no woman aged 15–19 years had higher education) |
| `tahminler.csv` | estimates by method (`yontem`): `Tam kayit (ana)` women with height and weight, main estimate; `Coklu atama` multiple imputation; `Eksiklerde odds x …` odds of obesity among women with a missing value multiplied by the factor; `2013 kalibrasyonu yalniz TSA 2014` calibration to 2013 with the 2014 survey alone; `Serbest egimli kalibrasyon` calibration with a free slope; `Kayitli dogumlar (TUIK)` registered births; `Tasarim etkisi …` sampling variances multiplied by the factor; `Denetim: atama basina onyukleme` check with the bootstrap run within imputations. `olcu`: `100 dogumda` per 100 live births; `yasa standart` age-standardized (%); `20-34 yas` women aged 20–34 years (%); `degisim` change, with its parts due to the ages of mothers (`anne yasi`) and to obesity at given ages (`yasa ozgu`), in percentage points |
| `devrilme.csv` | `hedef` target; `k` factor of the imputed odds at which it is reached; obesity in 2008 among women with a missing value at that factor and as imputed (%) |
| `tasarim_esigi.csv` | `esik`: factor of the sampling variances at which the 95% confidence interval of the change reaches zero |
| `serbest_egim.csv` | `phi`: slope of measured on self-reported obesity within calibration bands |

| File in `Results/ek_tuketim/` | Columns |
|---|---|
| `kapi.csv` | check of the percentages eating vegetables (`sebze`) and fruit (`meyve`) every day against the saved results |
| `gunluk_2008_2025.csv` | percentage eating the food every day in all eight surveys, age-standardized (`yaşa standardize`) and per 100 live births (`100 doğumda`); `eksik_n` women without an answer |
| `siklik_2008_2012.csv` | distribution of the six answers in 2008–2012: `kat` 1 twice a day or more, 2 once a day, 3 less than once a day but at least four times a week, 4 less than four times but at least once a week, 5 less than once a week, 6 never |
| `haftada_en_az_dort_gun.csv` | age-standardized percentage eating the food on at least four days a week, and its changes |
| `porsiyon.csv` | portions a day among women who ate the food every day (`her gün yiyenlerde`), the same divided by all women (`bütün kadınlarda`), and percentage eating at least five portions a day |
| `modeller.csv` | predictions of the logistic models by education, work status (`Çalışıyor` in work, `Öğrenci` student, `Diğer` other, `Çalışmıyor` not in work) and employment as an employee (`Ücretli çalışan`): `düzey` level, `değişim` change, `değişim farkı` difference in change (percentage points), `oranların oranı` ratio of ratios, `etkileşim` interaction test (F in `est`, degrees of freedom in `alt` and `ust`) |
| `ozellikler.csv` | women and households by survey, and women by age group, education and work status (1 in work, 2 student, 3 other) |

| File in `Results/ek_gyka/` | Columns |
|---|---|
| `gyka_tsa_2025.csv` | `arastirma` survey: `GYKA 2025` Income and Living Conditions Survey, `TSA 2025` Türkiye Health Survey; `grup` women aged 15–49 years (`Kadın 15–49`), adults aged 18 years or older (`Yetişkin 18+`) and women by education (`ilkokul ve altı` primary or less, `ortaokul ve lise` secondary, `yükseköğretim` higher); `besin` food; `olcu` measure: `her gün` every day, `haftada en az dört gün` at least four days a week, and the single answers, weighted (`ağırlıklı ham`) or age-standardized (`standardize`); `tahmin` estimate (%), `alt` and `ust` 95% confidence limits, `n` persons |
| `fark.csv` | difference between the two surveys for each measure (`fark`, percentage points, with `alt` and `ust`), and its parts: age and sex (`Yaş ve cinsiyet payı`), the border between every day and four to six times a week (`Yanıt sınırı payı`) and the difference between higher and primary education (`Eğitim eğimi`) |
| `kapi.csv` | checks of input values: `beklenen` expected, `bulunan` found, `tuttu` whether they agree |
