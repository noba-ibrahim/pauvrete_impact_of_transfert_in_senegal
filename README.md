# Impact of Cash Transfers on Poverty and Inequality in Senegal

**Author:** Poko Ibrahim NOBA — Student Statistical Analyst, ENSAE Pierre NDIAYE  
**Supervisor:** Mr. SENE — Statistician-Economist Engineer  
**Academic Year:** 2024–2025  
**Date:** June 2025

---

## Overview

This project analyzes the impact of eight cash transfer scenarios on poverty and inequality in Senegal. Using data from the 2018 Harmonized Survey on Household Living Conditions (EHCVM), aged to 2023 macroeconomic conditions, it simulates the effect of allocating 100,000 FCFA per household per year across different targeting strategies.

The central question: **which cash transfer policy is the most effective and efficient in reducing poverty and inequality in Senegal by 2025?**

---

## Data

The analysis is based on two datasets from the EHCVM 2018 survey, coordinated by the WAEMU Commission with support from the World Bank:

- `Ehcvm_welfare_SEN2018.dta` — household consumption and welfare indicators
- `Ehcvm_individu_SEN2018.dta` — individual-level sociodemographic information

### Data Aging

Since the data dates from 2018, a data aging process was applied to project it to 2023 conditions using official ANSD statistics:

| Adjustment | Factor | Source |
|---|---|---|
| Per capita expenditure | x 1.258 (GDP/capita growth) | ANSD |
| Poverty line | x 1.235 (cumulative inflation) | ANSD |
| Sampling weights | x 1.153 (demographic growth) | ANSD |

---

## The 8 Transfer Scenarios

All scenarios allocate **100,000 FCFA per eligible household per year**.

| Scenario | Target Population | Cost (FCFA) | % of GDP |
|---|---|---|---|
| S1 — Universal | All households | 206,581,530,624 | 1.11% |
| S2 — Rural Universal | Rural households | 96,149,929,984 | 0.52% |
| S3 — Children < 2 | HH with child under 2 | 79,166,627,840 | 0.43% |
| S4 — Rural + Child < 2 | Rural HH with child under 2 | 45,833,060,352 | 0.25% |
| S5 — Children < 5 | HH with child under 5 | 132,564,426,752 | 0.71% |
| S6 — Children < 18 | HH with child under 18 | 182,663,299,072 | 0.98% |
| S7 — Elderly (65+) | HH with member aged 65+ | 61,841,682,432 | 0.33% |
| S8 — Disability | HH with disabled member | 103,488,651,264 | 0.56% |

---

## Methodology

### Poverty Indicators — FGT Indices

**P0 (Headcount ratio):** proportion of the population below the poverty line

$$P_0 = \frac{q}{N}$$

**P1 (Poverty gap):** average shortfall from the poverty line

$$P_1 = \frac{1}{N} \sum_{i=1}^{q} \frac{z - y_i}{z}$$

**P2 (Poverty severity):** gives more weight to the poorest among the poor

$$P_2 = \frac{1}{N} \sum_{i=1}^{q} \left(\frac{z - y_i}{z}\right)^2$$

### Inequality Indicator — Gini Index

$$G = \frac{1}{2n^2\mu} \sum_{i=1}^{n} \sum_{j=1}^{n} |y_i - y_j|$$

### Efficiency Score

$$\text{Efficiency} = \frac{P_1^{\text{baseline}} - P_1^{\text{endline}}}{\text{Total transfers (in billions FCFA)}}$$

### Transfer Simulation Formula

$$\text{pcexp\_tran}_i = \text{pcexp\_23} + \frac{100{,}000}{\text{hhsize} \times \text{def\_temp} \times \text{def\_spa}}$$

---

## Key Results

### Poverty Trends (2018 → 2023)

| Indicator | 2018 | 2023 | Change |
|---|---|---|---|
| P0 — Headcount (%) | 37.67 | 36.29 | -3.7% |
| P1 — Poverty gap (%) | 10.32 | 9.82 | -4.9% |
| P2 — Severity (%) | 3.94 | 3.70 | -6.1% |
| Gini index | 0.35 | 0.35 | 0.0% |

Poverty slightly improved between 2018 and 2023, but **inequality did not change**.

### Impact of Transfer Scenarios (2023 baseline)

| Scenario | P0 change | P1 change | P2 change | Gini change |
|---|---|---|---|---|
| S1 — Universal | -4.16% | -7.36% | -9.69% | -0.90% |
| S2 — Rural Universal | -2.77% | -5.74% | -7.71% | -1.08% |
| S3 — Children < 2 | -1.99% | -4.32% | -5.84% | -0.79% |
| S4 — Rural + Child < 2 | -1.53% | -3.47% | -4.83% | -0.70% |
| S5 — Children < 5 | -2.83% | -6.37% | -8.58% | -1.14% |
| S6 — Children < 18 | -4.13% | -7.33% | -9.67% | -1.16% |
| S7 — Elderly (65+) | -1.31% | -2.45% | -3.37% | -0.36% |
| S8 — Disability | -1.89% | -3.96% | -5.27% | -0.54% |

### Efficiency Ranking (P1 reduction per billion FCFA)

| Rank | Scenario | Efficiency Score |
|---|---|---|
| 1 | S4 — Rural + Child < 2 | 0.00743 |
| 2 | S2 — Rural Universal | 0.00587 |
| 3 | S3 — Children < 2 | 0.00535 |
| 4 | S5 — Children < 5 | 0.00472 |
| 5 | S6 — Children < 18 | 0.00394 |
| 6 | S7 — Elderly (65+) | 0.00389 |
| 7 | S1 — Universal | 0.00350 |
| 8 | S8 — Disability | 0.00375 |

**S4 (Rural + Child < 2) is more than 2x as efficient as the universal transfer.**

---

## Policy Recommendations

1. **Prioritize child-focused transfers** — Scenarios targeting households with children under 18 or under 5 deliver the strongest impact on poverty reduction and redistribution.
2. **Optimize for efficiency** — In constrained fiscal environments, targeted interventions (S4, S2) offer the best return per franc spent.
3. **Geographic targeting is essential** — Rural poverty (52.2%) is nearly 3x higher than urban poverty (18.3%). Place-based policies are critical.
4. **Maintain equity-based support** — Transfers to elderly and disabled households are socially justified but should complement, not replace, broader strategies.

---

## Repository Structure

```
pauvrete_impact_of_transfert_in_senegal/
│
├── README.md
├── poverty_projet_Ibrahim_NOBA_AS2.do       # Stata do-file (full analysis)
└── poverty_projet_Ibrahim_NOBA_AS2.pdf      # Final report
```

---

## Tools Used

- **Stata** — data aging, simulation, FGT and Gini computation
- **EHCVM 2018** — base dataset
- **ANSD** — official adjustment statistics

---

*ENSAE Pierre NDIAYE — Household Living Conditions Development Module — 2024/2025*
