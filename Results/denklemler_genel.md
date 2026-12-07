<!-- Codes/denklemler_genel.txt dosyasından üretildi (r_denklem.R); elle düzenlenmez -->

**Outcomes per live birth.**

$$
\begin{gathered}
\mathrm{HDP}_t = 1000\,\frac{N^{\mathrm{HDP}}_t}{LB_t},\quad \mathrm{MH}_t = 1000\,\frac{N^{\mathrm{MH}}_t}{LB_t},\\
 \mathrm{NEO}_t = 1000\,\frac{N^{\mathrm{NEO}}_t}{LB_t},\quad \mathrm{PTB}_t = 1000\,\frac{N^{\mathrm{PTB}}_t}{LB_t},\quad \mathrm{MDd}_t = 10^{5}\,\frac{N^{\mathrm{MDd}}_t}{LB_t}
\end{gathered}
$$

Defines the primary outcome series (GBD 2023 all-age modeled incident events or deaths divided by UN WPP 2024 live births); the series enter all models in natural logarithms and are shown in Figure 2 (c) and (d) and Table 1.

**FBS merge ratio and merged exposure series.**

$$
\begin{gathered}
r = \frac{1}{4}\sum_{t=2010}^{2013}\frac{x^{\mathrm{FBS}}_t}{x^{\mathrm{FBSH}}_t},\\
 x^{*}_t = \begin{cases} r\,x^{\mathrm{FBSH}}_t, & t \le 2009 \\ x^{\mathrm{FBS}}_t, & t \ge 2010 \end{cases}
\end{gathered}
$$

Splices the old-methodology food balance series (FBSH) onto the 2010 methodology (FBS) for DES, ASP, FV and SFE; the ratios are in Table S1 and the merged series in Figure 2 (a).

**Augmented Dickey–Fuller regression.**

$$
\begin{gathered}
\Delta y_t = a_0 + a_1 t + \pi\, y_{t-1} + \sum_{i=1}^{\ell} c_i\,\Delta y_{t-i} + \varepsilon_t,\\
 H_0\colon \pi = 0,\quad \ell \le 3\ \text{chosen by AIC}
\end{gathered}
$$

Unit root test with constant and trend applied to levels, first and second differences; statistics in Table 2 and Table S2.

**KPSS statistic.**

$$
\begin{gathered}
\mathrm{KPSS} = \frac{1}{T^{2}\,\hat{\sigma}^{2}_{\mathrm{LR}}}\sum_{t=1}^{T} C_t^{2},\\
 C_t = \sum_{s=1}^{t}\hat{e}_s,\quad \hat{e}_s = y_s - \hat{a}_0 - \hat{a}_1 s
\end{gathered}
$$

Stationarity test (null of trend stationarity; level stationarity in Table S2), used with ADF in the integration-order rule; Table 2 and Table S2.

**Zivot–Andrews regression (model C).**

$$
\begin{gathered}
\Delta y_t = a_0 + b_1\,DU_t(\tau) + a_1 t + b_2\,DT_t(\tau) + \pi\, y_{t-1} + \sum_{i=1}^{\ell} c_i\,\Delta y_{t-i} + \varepsilon_t,\\
 \mathrm{ZA} = \min_{\tau}\, t_{\hat{\pi}}(\tau)
\end{gathered}
$$

Unit root test with one endogenous break in level and trend; model A drops $b_2\,DT_t(\tau)$ and model B drops $b_1\,DU_t(\tau)$; Table 2 (model C) and Table S3 (models A, B, C).

**Lee–Strazicich LM regression.**

$$
\begin{gathered}
\Delta y_t = \mathbf{d}^{\prime}\Delta\mathbf{Q}_t + \varpi\,\tilde{S}_{t-1} + \sum_{i=1}^{\ell} c_i\,\Delta\tilde{S}_{t-i} + \varepsilon_t,\\
 \tilde{S}_t = y_t - \tilde{s}_0 - \mathbf{Q}_t^{\prime}\tilde{\mathbf{d}},\\
 \mathbf{Q}_t = \left[1,\, t,\, DU_{1t},\, DU_{2t},\, DT_{1t},\, DT_{2t}\right]^{\prime},\\
 \mathrm{LM} = \inf_{\tau_1,\tau_2} t_{\hat{\varpi}}(\tau_1,\tau_2)
\end{gathered}
$$

Minimum LM unit root test with one or two breaks in level and trend (model C, levels) or in level only (model A, differences; DT terms dropped); critical values simulated for each sample size; Table 2 and Table S3.

**Bai–Perron segmented trend model.**

$$
\begin{gathered}
y_t = a_{0j} + a_{1j}\, t + \varepsilon_t,\quad t = T_{j-1}+1,\ldots,T_j,\; j = 1,\ldots,n_b+1,\\
 (\hat{T}_1,\ldots,\hat{T}_{n_b}) = \arg\min_{T_1,\ldots,T_{n_b}} \sum_{j=1}^{n_b+1}\sum_{t=T_{j-1}+1}^{T_j} \hat{\varepsilon}_t^{2},\quad n_b \le 2
\end{gathered}
$$

Descriptive break dates for each series on its modeled scale (log, logit or level; minimum segment 6 years; number of breaks by BIC); marked in Figure 2 and listed in Table S3.

**Annual average percentage change.**

$$
\begin{gathered}
\ln y_t = a_0 + a_1 t + \varepsilon_t,\\
 \mathrm{AAPC} = 100\left(e^{\hat{a}_1} - 1\right),\\
 \widehat{\mathrm{Var}}(\hat{a}_1)\ \text{Newey–West}
\end{gathered}
$$

Log-linear average annual change of each series over its observed window with a Newey–West 95% confidence interval; descriptive trends reported in sayilar.json (egilim).

**Level, trend and pulse dummies.**

$$
\begin{gathered}
DU_t(\tau) = \mathbf{1}[t \ge \tau],\\
 DT_t(\tau) = (t-\tau+1)\,\mathbf{1}[t \ge \tau],\\
 DP_t(\tau_1,\tau_2) = \mathbf{1}[\tau_1 \le t \le \tau_2]
\end{gathered}
$$

Break terms admitted to specification S1 by the rule (at most two level or trend shifts and one pulse; when more candidates are triggered, they are ranked by their test statistic, the sup-F date in the Wald scale and event or Lee–Strazicich dates by the Chow F statistic, so that a sup-F date ranks ahead of Chow dates; a level shift required by the 2010 merged-series test ranks first and outlier pulses rank last); listed by model in Table S4 and in the Deterministic terms column of Table 3.

**VAR(p + d_max) in levels with deterministic and break terms.**

$$
\begin{gathered}
\mathbf{y}_t = \boldsymbol{\mu} + \boldsymbol{\delta}\, t + \boldsymbol{\Phi}\,\mathbf{D}_t + \sum_{i=1}^{p} \mathbf{A}_i\, \mathbf{y}_{t-i} + \sum_{i=p+1}^{p+d_{\max}} \mathbf{A}_i\, \mathbf{y}_{t-i} + \mathbf{u}_t,\\
 \mathbf{y}_t = (X_t,\, W_t,\, Y_t)^{\prime},\quad \mathbf{u}_t \sim (\mathbf{0},\, \boldsymbol{\Sigma}_u)
\end{gathered}
$$

Toda–Yamamoto system for each model ($W_t$, ln GDP, only in conditional models; $\mathbf{D}_t$ empty in S0, rule-based break terms in S1); results in Table 3, Table S4 and Table S6.

**Stacked form and OLS estimator.**

$$
\begin{gathered}
\mathcal{Y} = \mathcal{Z}\,\mathbf{B} + \mathcal{U},\\
 \mathcal{Y} = \left[\mathbf{y}_{L+1},\ldots,\mathbf{y}_{T}\right]^{\prime},\quad \mathcal{Z} = \left[\mathbf{z}_{L+1},\ldots,\mathbf{z}_{T}\right]^{\prime},\\
 \mathbf{z}_t = \left(1,\, t,\, \mathbf{D}_t^{\prime},\, \mathbf{y}_{t-1}^{\prime},\ldots,\mathbf{y}_{t-L}^{\prime}\right)^{\prime},\quad L = p + d_{\max},\\
 \hat{\mathbf{B}} = (\mathcal{Z}^{\prime}\mathcal{Z})^{-1}\mathcal{Z}^{\prime}\mathcal{Y}
\end{gathered}
$$

The VAR is estimated equation by equation by OLS on $T^{*} = T - L$ effective observations with $n_Z = 2 + n_D + KL$ regressors per equation ($n_D$ break terms); the ratio $n_Z/T$ is capped at 0.45 (Table S5).

**Outcome equation and null hypothesis of no temporal precedence.**

$$
\begin{gathered}
Y_t = \mu_Y + \delta_Y t + \boldsymbol{\Phi}_Y^{\prime}\mathbf{D}_t + \sum_{i=1}^{L} a_{YY,i}\, Y_{t-i} + \sum_{i=1}^{L} a_{YX,i}\, X_{t-i} + \sum_{i=1}^{L} a_{YW,i}\, W_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,p} = 0
\end{gathered}
$$

The Y equation of the VAR; only the first $p$ lags of $X$ are restricted, the extra $d_{\max}$ lags are left free; Table 3 reports the test of this hypothesis.

**Restriction matrix and modified Wald statistic.**

$$
\begin{gathered}
\mathbf{R} = \left[\mathbf{e}_{a_{YX,1}},\ldots,\mathbf{e}_{a_{YX,p}}\right]^{\prime} \in \{0,1\}^{q_R \times n_Z},\\
 \mathrm{MWALD} = (\mathbf{R}\hat{\mathbf{b}}_Y)^{\prime}\left[\mathbf{R}\,\hat{\mathbf{V}}_Y\,\mathbf{R}^{\prime}\right]^{-1}(\mathbf{R}\hat{\mathbf{b}}_Y),\quad \hat{\mathbf{V}}_Y = s^{2}_Y(\mathcal{Z}^{\prime}\mathcal{Z})^{-1},\quad s^{2}_Y = \frac{\hat{\mathbf{u}}_Y^{\prime}\hat{\mathbf{u}}_Y}{T^{*} - n_Z},\\
 \mathrm{MWALD} \xrightarrow{d} \chi^{2}_{q_R}
\end{gathered}
$$

$\mathbf{e}_{a_{YX,i}}$ is the unit vector that selects $a_{YX,i}$ from $\mathbf{b}_Y$, the outcome-equation column of $\mathbf{B}$; $q_R = p$ for one tested series and $q_R = 2p$ for the joint test of M6b; the asymptotic p value in Table 3 uses this chi-square reference.

**Leverage-adjusted residuals under the null.**

$$
\begin{gathered}
\mathbf{H}_k = \mathcal{Z}^{r}_k\left(\mathcal{Z}^{r\prime}_k\mathcal{Z}^{r}_k\right)^{-1}\mathcal{Z}^{r\prime}_k,\quad h_{k,tt} = [\mathbf{H}_k]_{tt},\\
 \tilde{u}_{k,t} = \frac{\hat{u}^{r}_{k,t}}{\sqrt{1-h_{k,tt}}} - \frac{1}{T^{*}}\sum_{s=L+1}^{T}\frac{\hat{u}^{r}_{k,s}}{\sqrt{1-h_{k,ss}}}
\end{gathered}
$$

For each equation $k$, $\mathcal{Z}^{r}_k$ drops the restricted X-lag columns in the Y equation and equals $\mathcal{Z}$ in the other equations; the centered leverage-adjusted residuals feed the bootstrap behind the bootstrap p value in Table 3.

**Recursive bootstrap data-generating process and bootstrap p value.**

$$
\begin{gathered}
\mathbf{y}^{*}_t = \hat{\boldsymbol{\mu}}^{r} + \hat{\boldsymbol{\delta}}^{r} t + \hat{\boldsymbol{\Phi}}^{r}\mathbf{D}_t + \sum_{i=1}^{L}\hat{\mathbf{A}}^{r}_i\,\mathbf{y}^{*}_{t-i} + \tilde{\mathbf{u}}^{*}_t,\quad \mathbf{y}^{*}_t = \mathbf{y}_t\ (t \le L),\\
 P_{\mathrm{boot}} = \frac{1 + \#\{b\colon \mathrm{MWALD}^{*}_b \ge \mathrm{MWALD}\}}{B+1},\quad \mathrm{SE}_{\mathrm{MC}} = \sqrt{\frac{P_{\mathrm{boot}}(1-P_{\mathrm{boot}})}{B}}
\end{gathered}
$$

Rows of the residual matrix are resampled jointly with replacement and the series rebuilt recursively from the observed initial values with deterministic and break terms held fixed; B = 10,000 in the main analysis (5000 in sensitivity analyses); Table 3.

**Unit-root-imposed bootstrap.**

$$
\begin{gathered}
\mathbf{w}_t = \left(\Delta^{d_Y} y_t,\ \Delta^{d_X} x_t\right)^{\prime},\\
 \mathbf{w}_t = \left(\boldsymbol{\gamma}_Y^{\prime}\Delta^{d_Y}\mathbf{D}^{+}_t,\ \boldsymbol{\gamma}_X^{\prime}\Delta^{d_X}\mathbf{D}^{+}_t\right)^{\prime} + \sum_{i=1}^{q}\mathbf{C}_i\,\mathbf{w}_{t-i} + \boldsymbol{\epsilon}_t,\quad [\mathbf{C}_i]_{YX} = 0,\\
 \mathbf{w}^{*}_t = \left(\hat{\boldsymbol{\gamma}}_Y^{\prime}\Delta^{d_Y}\mathbf{D}^{+}_t,\ \hat{\boldsymbol{\gamma}}_X^{\prime}\Delta^{d_X}\mathbf{D}^{+}_t\right)^{\prime} + \sum_{i=1}^{q}\hat{\mathbf{C}}_i\,\mathbf{w}^{*}_{t-i} + \tilde{\boldsymbol{\epsilon}}^{*}_t,\\
 \left(y^{*}_t,\ x^{*}_t\right)^{\prime} = \left(\Delta^{-d_Y} w^{*}_{Y,t},\ \Delta^{-d_X} w^{*}_{X,t}\right)^{\prime}
\end{gathered}
$$

Sensitivity analysis for M3 (both directions), NK5 and M10: each series is differenced by its decided integration order ($d_j \le 2$), the constant, trend and break terms of each equation, $\mathbf{D}^{+}_t = (1,\ t,\ \mathbf{D}_t^{\prime})^{\prime}$, are differenced by the order of its dependent series ($\Delta^{d_Y}\mathbf{D}^{+}_t$, $\Delta^{d_X}\mathbf{D}^{+}_t$; zero or collinear columns dropped), $q \le 3$ is chosen by the Schwarz criterion on the common sample, the outcome equation excludes the exposure lags, and the bootstrap series are integrated ($\Delta^{-d}$, $d$-fold summation) from the observed initial values; MWALD$^{*}$ uses the locked S1 specification (B = 5000) and the test is not applied when the restricted companion matrix has a root of modulus 1 or more; Table S6.

**Wild bootstrap weights.**

$$
\begin{gathered}
\tilde{\mathbf{u}}^{*}_t = \eta_t\,\tilde{\mathbf{u}}_t,\quad \Pr(\eta_t = 1) = \Pr(\eta_t = -1) = \tfrac{1}{2};\\
 \text{panel: } \tilde{\varepsilon}^{*}_{at} = \upsilon_{g(a,t)}\,\hat{\varepsilon}^{r}_{at},\quad \upsilon_g \in \left\{\pm\sqrt{3/2},\, \pm 1,\, \pm\sqrt{1/2}\right\}\ \text{with equal probability}
\end{gathered}
$$

Rademacher weights (one per year, shared across equations) replace row resampling when the multivariate ARCH-LM test rejects in S1; Webb six-point weights are drawn per birth-cohort cluster in the H6 panel; marked in Table 3, Table S6 and Table S13.

**Fourier terms.**

$$
\begin{gathered}
\mathbf{y}_t = \boldsymbol{\mu} + \boldsymbol{\delta}\, t + \boldsymbol{\zeta}_1 \sin\!\left(\frac{2\pi k t}{T}\right) + \boldsymbol{\zeta}_2 \cos\!\left(\frac{2\pi k t}{T}\right) + \sum_{i=1}^{L} \mathbf{A}_i\, \mathbf{y}_{t-i} + \mathbf{u}_t,\\
 k^{*} = \arg\min_{k \in \{1,2,3\}} \sum_{j=1}^{K} \mathrm{SSR}_j(k)
\end{gathered}
$$

Specification S2 (smooth structural shifts) with a single frequency chosen by the smallest total residual sum of squares; Table S4 and Table S6.

**Andrews sup-F statistic.**

$$
\begin{gathered}
\sup F = \max_{\tau \in \mathcal{T}} \frac{\mathrm{SSR}_{r} - \mathrm{SSR}_{u}(\tau)}{\mathrm{SSR}_{u}(\tau)/(T^{*}-2n_Z)}
\end{gathered}
$$

Test for one unknown break in all coefficients of the S0 outcome equation, in the chi-square (Wald) scale, that is, $n_Z$ times the Chow F statistic; $\mathcal{T}$, candidate break dates, trimmed by 15% at each end and narrowed so that each regime has at least $n_Z + 1$ observations (the resulting window is listed by model in model_belirlemeleri.csv); a significant sup-F proposes a level shift for S1 (Table S3, Table S5).

**Edgerton–Shukur form of the Breusch–Godfrey test.**

$$
\begin{gathered}
\mathrm{LMF}_h = \frac{1-(1-R^{2}_{e})^{1/r_{\mathrm{ES}}}}{(1-R^{2}_{e})^{1/r_{\mathrm{ES}}}}\cdot\frac{N_{\mathrm{ES}}\,r_{\mathrm{ES}}-q_{\mathrm{ES}}}{K^{2}h},\\
 R^{2}_{e} = 1-\frac{|\tilde{\boldsymbol{\Sigma}}_{e}|}{|\tilde{\boldsymbol{\Sigma}}_{R}|},\quad r_{\mathrm{ES}} = \left(\frac{K^{4}h^{2}-4}{K^{2}+K^{2}h^{2}-5}\right)^{1/2},\\
 q_{\mathrm{ES}} = \tfrac{1}{2}K^{2}h-1,\quad N_{\mathrm{ES}} = T^{*}-n_Z-Kh-\tfrac{1}{2}(K-Kh+1)
\end{gathered}
$$

Small-sample F form of the multivariate LM test for residual autocorrelation of order $h = 1, 2$ ($\tilde{\boldsymbol{\Sigma}}_{e}$ and $\tilde{\boldsymbol{\Sigma}}_{R}$, residual covariance matrices of the auxiliary regression with and without lagged residuals); Table S5.

**Holm adjustment and Benjamini–Hochberg q values.**

$$
\begin{gathered}
\tilde{P}_{(j)} = \max_{i \le j}\,\min\left\{1,\,(m-i+1)\,P_{(i)}\right\},\\
 Q^{\mathrm{BH}}_{(j)} = \min_{i \ge j}\,\min\left\{1,\,\frac{m}{i}\,P_{(i)}\right\},\\
 P_{(1)} \le \cdots \le P_{(m)},\; m = 9
\end{gathered}
$$

Applied to the bootstrap p values of the primary family (M1–M5, M7–M10, hypothesized direction, S1); Holm-adjusted p in Table 3, BH q in Table S6.

**ARDL(p, q) and conditional error-correction form.**

$$
\begin{gathered}
y_t = c + \sum_{i=1}^{p} \varrho_i\, y_{t-i} + \sum_{j=0}^{q} \boldsymbol{\varsigma}_j^{\prime}\mathbf{x}_{t-j} + \boldsymbol{\Phi}_A^{\prime}\mathbf{D}_t + \varepsilon_t,\\
 \Delta y_t = c + \rho\, y_{t-1} + \boldsymbol{\theta}^{\prime}\mathbf{x}_{t-1} + \sum_{i=1}^{p-1}\gamma_i\, \Delta y_{t-i} + \sum_{j=0}^{q-1}\boldsymbol{\psi}_j^{\prime}\Delta \mathbf{x}_{t-j} + \boldsymbol{\Phi}_A^{\prime}\mathbf{D}_t + \varepsilon_t,\\
 \rho = \sum_{i=1}^{p}\varrho_i - 1,\quad \boldsymbol{\theta} = \sum_{j=0}^{q}\boldsymbol{\varsigma}_j
\end{gathered}
$$

Case III (unrestricted constant, no trend; case IV adds a trend restricted to the long-run relation); $p$ and $q$ chosen by the Schwarz criterion up to 2; Table 4 and Table S7.

**Bounds tests, long-run coefficient and delta-method variance.**

$$
\begin{gathered}
H^{F}_0\colon \rho = 0,\ \boldsymbol{\theta} = \mathbf{0},\\
 H^{t}_0\colon \rho = 0,\\
 \beta_{\mathrm{LR}} = -\frac{\theta_1}{\rho},\\
 \widehat{\mathrm{Var}}(\hat{\beta}_{\mathrm{LR}}) = \mathbf{g}^{\prime}\hat{\boldsymbol{\Sigma}}_{\rho\theta}\,\mathbf{g},\quad \mathbf{g} = \left(\frac{\partial \beta_{\mathrm{LR}}}{\partial \rho},\, \frac{\partial \beta_{\mathrm{LR}}}{\partial \theta_1}\right)^{\prime} = \left(\frac{\theta_1}{\rho^{2}},\, -\frac{1}{\rho}\right)^{\prime}
\end{gathered}
$$

$\theta_1$ is the coefficient of the food supply exposure; the F and t statistics are compared with exact small-sample bounds (models without break dummies) or bootstrap distributions (models with break dummies); Table 4.

**Bootstrap bounds test (McNown, Sam and Goh).**

$$
\begin{gathered}
\Delta y^{*}_t = \hat{c}^{r} + \sum_{i=1}^{p-1}\hat{\gamma}^{r}_i\,\Delta y^{*}_{t-i} + \sum_{j=0}^{q-1}\hat{\boldsymbol{\psi}}^{r\prime}_j\Delta\mathbf{x}^{*}_{t-j} + \hat{\boldsymbol{\Phi}}^{r\prime}_A\mathbf{D}_t + \epsilon^{*}_{y,t},\\
 \Delta\mathbf{x}^{*}_t = \hat{\mathbf{m}}_0 + \sum_{l=1}^{L_A}\left(\hat{\mathbf{M}}_l\,\Delta\mathbf{x}^{*}_{t-l} + \hat{\mathbf{m}}_l\,\Delta y^{*}_{t-l}\right) + \hat{\mathbf{M}}_D\mathbf{D}_t + \boldsymbol{\epsilon}^{*}_{x,t},\\
 P^{F}_{\mathrm{boot}} = \frac{1 + \#\{b\colon F^{*}_b \ge F\}}{B+1}
\end{gathered}
$$

The conditional model is estimated under $\rho = 0$ and $\boldsymbol{\theta} = \mathbf{0}$, the regressors follow a marginal VAR in differences ($L_A = \max(p, q)$), residual pairs are resampled jointly (B = 5000); bootstrap p of the F test in Table 4, of the t test in Table S7.

**Gregory–Hansen models.**

$$
\begin{gathered}
\mathrm{C}\colon\; y_t = \kappa_0 + \kappa_1\mathbf{1}[t > \tau] + \boldsymbol{\vartheta}_1^{\prime}\mathbf{x}_t + \varepsilon_t;\\
 \mathrm{C/T}\colon\; y_t = \kappa_0 + \kappa_1\mathbf{1}[t > \tau] + \kappa_2 t + \boldsymbol{\vartheta}_1^{\prime}\mathbf{x}_t + \varepsilon_t;\\
 \mathrm{C/S}\colon\; y_t = \kappa_0 + \kappa_1\mathbf{1}[t > \tau] + \boldsymbol{\vartheta}_1^{\prime}\mathbf{x}_t + \boldsymbol{\vartheta}_2^{\prime}\mathbf{x}_t\mathbf{1}[t > \tau] + \varepsilon_t,\\
 \mathrm{ADF}^{*} = \inf_{\tau}\mathrm{ADF}(\hat{\varepsilon}_{\tau})
\end{gathered}
$$

Residual-based cointegration test with one regime shift (15% trimming, critical values simulated for the sample size); models C and C/S are estimated as prespecified, C/T is shown for completeness and not estimated; Table S7.

**Weighted prevalence and direct age standardization.**

$$
\begin{gathered}
\hat{p}_{aw} = \frac{\sum_{i \in (a,w)} w_i\,\mathbf{1}[\mathrm{BMI}_i \ge 30]}{\sum_{i \in (a,w)} w_i},\\
 \hat{p}^{\mathrm{std}}_{w} = \sum_{a=1}^{7} s_a\,\hat{p}_{aw},\quad s_a = \frac{S_a}{\sum_{a^{\prime}} S_{a^{\prime}}}
\end{gathered}
$$

Survey-weighted obesity prevalence of women 15–49 years in age group a and wave w (FERTFAKTOR weights, household clusters) and its direct standardization to the WHO standard population weights $S_a$; Figure 2 (b), Figure 4 and Table S12.

**Aggregate calibration.**

$$
\begin{gathered}
\operatorname{logit} p^{\mathrm{meas}}_{bv} = \xi_b + \phi\,\operatorname{logit} p^{\mathrm{self}}_{bv} + \varepsilon_{bv},\\
 \phi = 1\colon\; \hat{\xi}_b = \frac{1}{V_b}\sum_{v=1}^{V_b}\left(\operatorname{logit} p^{\mathrm{meas}}_{bv} - \operatorname{logit} p^{\mathrm{self}}_{bv}\right),\\
 p^{\mathrm{cal}}_{aw} = \operatorname{logit}^{-1}\!\left(\hat{\xi}_{b(a)} + \operatorname{logit}\hat{p}_{aw}\right)
\end{gathered}
$$

Age-band offsets between measured TDHS obesity and self-reported THS obesity (bands 15–19, 20–29, 30–39, 40–49; anchors TDHS 2013 and 2018), applied to every THS cell; free $\phi$ is sensitivity J2; Table S12, Figure 2 (b) and Figure 4.

**Calibration uncertainty.**

$$
\begin{gathered}
\hat{\xi}^{*}_{b} = \frac{1}{V_b}\sum_{v \in \mathcal{V}^{*}}\left[\left(\operatorname{logit} p^{\mathrm{meas}}_{bv} + e^{\mathrm{meas}*}_{bv}\right) - \left(\operatorname{logit} p^{\mathrm{self}}_{bv} + e^{\mathrm{self}*}_{bv}\right)\right],\\
 e^{\mathrm{meas}*}_{bv} \sim N\!\left(0,\, \left[n_{bv}\, p^{\mathrm{meas}}_{bv}\left(1 - p^{\mathrm{meas}}_{bv}\right)\right]^{-1}\right),\\
 \operatorname{logit} p^{\mathrm{cal}*}_{aw} = \hat{\xi}^{*}_{b(a)} + \operatorname{logit}\hat{p}_{aw} + e^{*}_{aw}
\end{gathered}
$$

Anchor years $\mathcal{V}^{*}$ are resampled with replacement (B = 5000); measured anchors receive binomial sampling noise ($n_{bv}$, anchor sample size) and self-reported anchors and THS cells receive their survey sampling error ($e^{\mathrm{self}*}_{bv}$ and $e^{*}_{aw}$, normal on the logit scale); the 2.5th and 97.5th percentiles give the 95% uncertainty intervals in Figure 2 (b) and Table S12, and the inverse bootstrap variance gives the panel weights $\omega_{at}$.

**Age–period panel (M18).**

$$
\begin{gathered}
\ln h_{at} = \alpha_a + \lambda_t + \beta\, \operatorname{logit}\left(p^{\mathrm{cal}}_{at}\right) + \varepsilon_{at},\\
 h_{at} = 1000\,\frac{N^{\mathrm{HDP}}_{at}}{LB_{at}},\\
 \omega_{at} = \widehat{\mathrm{Var}}\!\left[\operatorname{logit}(p^{\mathrm{cal}}_{at})\right]^{-1}
\end{gathered}
$$

Weighted fixed-effects regression over 7 age groups by 7 waves (2008–2022) with age-specific births from UN WPP 2024 in the denominator; Figure 4 (b) and Table S13.

**Wild cluster bootstrap-t for the panel slope.**

$$
\begin{gathered}
y^{*}_{at}(\beta_0) = \beta_0\,x_{at} + \widehat{\ln h}^{\,r}_{at}(\beta_0) + \upsilon_{g(a,t)}\,\hat{\varepsilon}^{r}_{at}(\beta_0),\\
 P_{\mathrm{wild}}(\beta_0) = \frac{1 + \#\{b\colon |\mathcal{T}^{*}_b(\beta_0)| \ge |\mathcal{T}(\beta_0)|\}}{B+1},\\
 \mathrm{CI}_{95} = \left\{\beta_0\colon P_{\mathrm{wild}}(\beta_0) \ge 0.05\right\}
\end{gathered}
$$

The model restricted to $\beta = \beta_0$ is perturbed with cohort-level Webb weights and the cluster-robust t statistic $\mathcal{T}(\beta_0) = (\hat{\beta} - \beta_0)/\widehat{\mathrm{SE}}$ is recomputed (B = 9999, the same weight draws for every $\beta_0$); the p value is $P_{\mathrm{wild}}(0)$ and the 95% interval collects the values of $\beta_0$ that are not rejected (test inversion); Table S13 and Figure 4 (c).

**Measurement-error correction (Deaton).**

$$
\begin{gathered}
\hat{\beta}_{\mathrm{D}} = \frac{\tilde{\mathbf{x}}^{\prime}\tilde{\mathbf{y}}}{\tilde{\mathbf{x}}^{\prime}\tilde{\mathbf{x}} - \sum_{a,t}\omega_{at}\,\hat{\sigma}^{2}_{at}\,(1 - h^{\mathrm{FE}}_{at})},\\
 \text{defined only if } \tilde{\mathbf{x}}^{\prime}\tilde{\mathbf{x}} > \sum_{a,t}\omega_{at}\,\hat{\sigma}^{2}_{at}\,(1 - h^{\mathrm{FE}}_{at})
\end{gathered}
$$

$\tilde{\mathbf{x}}$ and $\tilde{\mathbf{y}}$ are the weighted within residuals of $\operatorname{logit} p^{\mathrm{cal}}_{at}$ and $\ln h_{at}$ after projecting out age and wave effects, $\hat{\sigma}^{2}_{at}$ is the sampling variance of $\operatorname{logit} p^{\mathrm{cal}}_{at}$ and $h^{\mathrm{FE}}_{at}$ the leverage of that projection; sensitivity J3 in Table S13.

**GBD uncertainty bounding draws.**

$$
\begin{gathered}
\ln Y^{(n)}_t = \ln \hat{Y}_t + \sigma_t\, z^{(n)}_t,\\
 \sigma_t = \frac{\ln Y^{\mathrm{hi}}_t - \ln Y^{\mathrm{lo}}_t}{2 \times 1.96},\\
 z^{(n)}_t = z^{(n)}\ \text{(full dependence)}\ \text{or}\ z^{(n)}_t \overset{\text{iid}}{\sim} N(0,1)\ \text{(independence)},\quad n = 1,\ldots,1000
\end{gathered}
$$

Outcome series redrawn from log-normal distributions matched to the GBD 95% uncertainty intervals under two extreme dependence assumptions; the MWALD statistic is recomputed with the locked S1 specification (sensitivity H, Table S10).

