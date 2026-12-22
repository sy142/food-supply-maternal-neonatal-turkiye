# Analysis plan: missing height and weight, and additional survey estimates

Dated 23 December 2026. Written before the analyses below were run on the microdata. The counts under "Known beforehand" and the main estimates of the article were already available.

## Question 1. Do women without height or weight change obesity per 100 live births?

**Known beforehand.** Height or weight is missing for 1016 of 5732 women in 2008 (17.7%), 671 of 5598 in 2010 (12.0%) and 822 of 10,245 in 2012 (8.0%), and for none from 2014. In 2008–2012 the questionnaire accepted "do not know" and "prefer not to answer"; the later questionnaires print neither option. In 2008, 81.7% of the women with missing values had primary education or less, against 53.3% of the others. The 2012 survey is also part of the calibration to 2013, so its missing values can reach the estimates of every year.

**Main estimate.** Women with both values (as in the article).

**Analyses** (`Codes/eksik_veri.R`)

1. Description: women without height, without weight and without both; weighted share by age group and education; share of heights and weights ending in 0 or 5, by survey and education.
2. Who is missing: survey-weighted logistic regression in 2008, 2010 and 2012 (age group, education, marital status, work, urban or rural residence, self-rated health, long-standing health problem, region).
3. Multiple imputation within each survey (missing at random): predictive mean matching (5 donors) on log height and log weight, 50 imputations, 20 iterations. Predictors: age, age group × education, marital status, work, hypertension, diabetes, self-rated health, long-standing health problem, urban or rural residence, 12 regions, log survey weight, and the other of height and weight. "Do not know" and refusals in the predictors are imputed in the same chain. Body mass index is derived afterwards. Age-group and age-band prevalences are combined with Rubin's rules on the logit scale; the combined values and total variances replace those of 2008–2012 in the calibration (cells and the 2012 part of the 2013 anchor) and in its 5000 bootstrap replications (same seed). Check: bootstrap within each imputation, draws pooled.
4. Not missing at random: the odds of obesity among women with missing values are 0.5, 2 and 3 times the imputed odds, in all three surveys at once. Tipping points: the multiplier at which (a) the lower limit of the rise 2008–2025, (b) the rise 2008–2022 and (c) the lower limit of the age-specific part of the rise 2008–2025 reach zero. Benchmark for a plausible multiplier: the age-adjusted odds ratio of obesity between the lowest and the highest education among women with both values.
5. Calibration to 2013 with the 2014 survey alone; calibration with a free slope; standard errors inflated for a design effect of 1.5 and 2; weights from the births registered by the Turkish Statistical Institute by age of mother (`Girdi/dogum_tuik_yas.csv`) in place of the United Nations estimates.

**Reported.** Obesity per 100 live births in each survey; change and its two components for 2008–2025, 2008–2022, 2014–2025 and 2022–2025; obesity at ages 20–34 years with the births of 2025 as weights.

**Rule.** The estimate from women with both values remains the main one. The imputed estimate for 2008 and for the rise since 2008 is given in the text whatever it is. If imputation moves the level of 2008, the rise 2008–2025, its age-specific part or the rise 2008–2022 by more than 1.0 percentage point, every sentence that starts from 2008 gives both values. If it moves the level of 2014, 2022 or 2025 by more than 0.5 percentage points, the choice of anchor is stated wherever these levels are given.

## Question 2. Did daily vegetable and fruit consumption fall more among women who work?

**Analyses** (`Codes/ek_tuketim.R`)

1. The model of the article (survey year × group, age group; survey-weighted logistic regression, age-standardized) with work status: in work, student, other; at ages 15–49 and, for in work against not in work and employees against others, 25–49 years. Changes 2019–2025 and 2022–2025, their difference and the ratio of the ratios.
2. The same contrasts by education for 2022–2025.
3. Daily consumption in 2008, 2010 and 2012, with the two upper options of the six-option question ("twice a day or more", "once a day") combined.
4. Portions among women who eat vegetables or fruit every day, 2014–2025.
5. Share of women eating vegetables, and fruit, on at least four days a week, 2008–2025.
6. Characteristics of the women in each survey.

These are descriptive; no adjustment for multiple comparisons is made.
