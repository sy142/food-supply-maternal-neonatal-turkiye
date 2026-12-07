<!-- model_belirlemeleri.csv md5 44b3f5d15f7d15984b55dc18e565c542; r_denklem.R üretti; elle düzenlenmez -->

*M1, S3 (S1 terms, d_max = 2) (lnDES → lgOBF): p = 3, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\operatorname{logit} \mathrm{OBF}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2009}\, DU_{2009,t} + \sum_{i=1}^{5} a_{YY,i}\, \operatorname{logit} \mathrm{OBF}_{t-i} + \sum_{i=1}^{5} a_{YX,i}\, \ln \mathrm{DES}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M2, S3 (S1 terms, d_max = 2) (SFE → lgOBF): p = 3, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\operatorname{logit} \mathrm{OBF}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DP}}_{2017}\, DP_{2017,t} + \sum_{i=1}^{5} a_{YY,i}\, \operatorname{logit} \mathrm{OBF}_{t-i} + \sum_{i=1}^{5} a_{YX,i}\, \mathrm{SFE}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M3, S3 (S1 terms, d_max = 2) (lgOBF → lnHDP): p = 3, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{HDP}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2011}\, DU_{2011,t} + \sum_{i=1}^{5} a_{YY,i}\, \ln \mathrm{HDP}_{t-i} + \sum_{i=1}^{5} a_{YX,i}\, \operatorname{logit} \mathrm{OBF}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M4, S1 (lnDES → lnHDP): p = 3, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{HDP}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{HDP}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{DES}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M5, S1 (SFE → lnHDP): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{HDP}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{HDP}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \mathrm{SFE}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M7, S1 (lnASP → lnNEO): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{NEO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{NEO}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M8, S1 (lnFV → lnNEO): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{NEO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DU}}_{2017}\, DU_{2017,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{NEO}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{FV}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M9, S1 (lnASP → lnPTB): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PTB}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{PTB}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M10, S1 (lnFV → lnPTB): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PTB}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DU}}_{2017}\, DU_{2017,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{PTB}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{FV}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M11, S1 (lnASP → lnNEO | lnGDP): p = 3, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{NEO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2009}\, DU_{2009,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{NEO}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + \sum_{i=1}^{4} a_{YW,i}\, \ln \mathrm{GDP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M12, S1 (lnFV → lnNEO | lnGDP): p = 3, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{NEO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2009}\, DU_{2009,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{NEO}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{FV}_{t-i} + \sum_{i=1}^{4} a_{YW,i}\, \ln \mathrm{GDP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*M13, S1 (lnASP → lnPTB | lnGDP): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PTB}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \Phi^{\mathrm{DU}}_{2017}\, DU_{2017,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{PTB}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + \sum_{i=1}^{3} a_{YW,i}\, \ln \mathrm{GDP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M14, S1 (lnFV → lnPTB | lnGDP): p = 2, d_max = 1, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PTB}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2012}\, DU_{2012,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \Phi^{\mathrm{DP}}_{2013}\, DP_{2013,t} + \sum_{i=1}^{3} a_{YY,i}\, \ln \mathrm{PTB}_{t-i} + \sum_{i=1}^{3} a_{YX,i}\, \ln \mathrm{FV}_{t-i} + \sum_{i=1}^{3} a_{YW,i}\, \ln \mathrm{GDP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M15, S1 (lnASP → lgANE): p = 2, d_max = 2, T = 24 (2000–2023)*

$$
\begin{gathered}
\operatorname{logit} \mathrm{ANE}_{t} = \mu_{Y} + \delta_{Y} t + \sum_{i=1}^{4} a_{YY,i}\, \operatorname{logit} \mathrm{ANE}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M16, S1 (lgANE → lnMH): p = 2, d_max = 2, T = 24 (2000–2023)*

$$
\begin{gathered}
\ln \mathrm{MH}_{t} = \mu_{Y} + \delta_{Y} t + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{MH}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \operatorname{logit} \mathrm{ANE}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M17, S1 (lgANE → lnPTB): p = 2, d_max = 2, T = 24 (2000–2023)*

$$
\begin{gathered}
\ln \mathrm{PTB}_{t} = \mu_{Y} + \delta_{Y} t + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{PTB}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \operatorname{logit} \mathrm{ANE}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M19, S3 (S1 terms, d_max = 2) (lnDES → lnPRO): p = 2, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PRO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2013}\, DU_{2013,t} + \Phi^{\mathrm{DP}}_{2021}\, DP_{2021,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{PRO}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{DES}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*M20, S3 (S1 terms, d_max = 2) (lnASP → lnPRO): p = 2, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PRO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2011}\, DU_{2011,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{PRO}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \ln \mathrm{ASP}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*NK3, S3 (S1 terms, d_max = 2) (SFE → lnPRO): p = 2, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PRO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2011}\, DU_{2011,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \Phi^{\mathrm{DP}}_{2021}\, DP_{2021,t} + \sum_{i=1}^{4} a_{YY,i}\, \ln \mathrm{PRO}_{t-i} + \sum_{i=1}^{4} a_{YX,i}\, \mathrm{SFE}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,2} = 0
\end{gathered}
$$

*NK4, S3 (S1 terms, d_max = 2) (lnFV → lnPRO): p = 3, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PRO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2011}\, DU_{2011,t} + \Phi^{\mathrm{DU}}_{2010}\, DU_{2010,t} + \sum_{i=1}^{5} a_{YY,i}\, \ln \mathrm{PRO}_{t-i} + \sum_{i=1}^{5} a_{YX,i}\, \ln \mathrm{FV}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

*NK5, S3 (S1 terms, d_max = 2) (lgOBF → lnPRO): p = 3, d_max = 2, T = 34 (1990–2023)*

$$
\begin{gathered}
\ln \mathrm{PRO}_{t} = \mu_{Y} + \delta_{Y} t + \Phi^{\mathrm{DU}}_{2011}\, DU_{2011,t} + \Phi^{\mathrm{DP}}_{2021}\, DP_{2021,t} + \sum_{i=1}^{5} a_{YY,i}\, \ln \mathrm{PRO}_{t-i} + \sum_{i=1}^{5} a_{YX,i}\, \operatorname{logit} \mathrm{OBF}_{t-i} + u_{Y,t},\\
 H_0\colon a_{YX,1} = \cdots = a_{YX,3} = 0
\end{gathered}
$$

