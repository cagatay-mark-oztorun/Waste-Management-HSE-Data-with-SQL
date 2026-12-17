# Waste Management – QHSE Analysis in SQL (SQLite)

SQL practice on an anonymised waste management safety dataset, obtained from a notable, multinational waste management company as part of a personal project.
Run in DB Browser for SQLite.

**Context:** The company's top management and the HSE department have decided to set a new LTI goal — an annual LTIR of < 0.5%. In this case, the company calculates the LTIR as follows: (Number of Lost-Time Incidents) / (Total Number of Deliveries), expressed as a percentage. For example, if a dataset has 1000 deliveries and 10 lost-time incidents, the LTIR is 10/1000 = 0.01 = 1%.

## Tasks

**Q1) Estimate the present monthly and yearly LTIR, using the provided estimation method:**

- Does the company overall achieve the goal of LTIR \<0.5% (both in terms of monthly and yearly)?

- A lost-time incident (LTI) is any of the following three incident categories:

  - Incident with hospital treatment (\>= 1 day lost)

  - Incident with external nursing (\< 1 day lost)

  - Incident with local nursing (\< 1 day lost)

**Q2) If the answer to the Q1 is *NO*, then:**

- Why not, and how confident are you that the company will be able to achieve this goal in 2026?

- Present your recommendations to the management about which things to adapt and with reasoning.

**Q3) The company started accepting waste (waste ID: 0000305) from a new customer (CUS) that is on probation:**

- Does the new customer CUS achieve the LTIR \<0.5%?

- If not, then present your recommendations to the management.

## Answers

### Q1 – Monthly and yearly LTIR

The table below answers Q1:
- The LTIR was 1.12 % in 2025 and 0.68 % in 2026 so far (January–February).
- The year-to-date rate never got below the 0.5 % goal; only two single months did:
  - October 2025 (0.44 %),
  - February 2026 (0.38 %).

| Month | Deliveries | LTI | LTIR Month (%) | LTIR YTD (%) | Month Below Goal | YTD Below Goal |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| 2025-01 | 834 | 11 | 1.32 | 1.32 | no | no |
| 2025-02 | 700 | 4 | 0.57 | 0.98 | no | no |
| 2025-03 | 776 | 11 | 1.42 | 1.13 | no | no |
| 2025-04 | 564 | 14 | 2.48 | 1.39 | no | no |
| 2025-05 | 642 | 8 | 1.25 | 1.37 | no | no |
| 2025-06 | 547 | 5 | 0.91 | 1.30 | no | no |
| 2025-07 | 664 | 8 | 1.20 | 1.29 | no | no |
| 2025-08 | 830 | 12 | 1.45 | 1.31 | no | no |
| 2025-09 | 771 | 9 | 1.17 | 1.30 | no | no |
| 2025-10 | 899 | 4 | 0.44 | 1.19 | yes | no |
| 2025-11 | 659 | 6 | 0.91 | 1.17 | no | no |
| 2025-12 | 769 | 5 | 0.65 | 1.12 | no | no |
| 2026-01 | 804 | 7 | 0.87 | 0.87 | no | no |
| 2026-02 | 529 | 2 | 0.38 | 0.68 | yes | no |

*Source: [sql/q1-lti-ltir-alt.sql](sql/q1-lti-ltir-alt.sql) → [results/q1-monthly-deliveries-LTI-ALT.csv](results/q1-monthly-deliveries-LTI-ALT.csv)*

![Monthly and YTD LTIR](images/q1-monthly-deliveries-LTI.png)

**Answer: NO, the company does not achieve the goal.**

### Q2 – Why not, and the outlook for 2026

#### Where the LTIs come from

- Customer 022 and NC deliveries from other customers make up 6 % of deliveries but 78 % of LTIs.
- About 25 % of NC deliveries end in an LTI.
- Everything else runs at 0.25 %, half the goal.

| Group | Deliveries | LTI | LTIR (%) | Share of Deliveries (%) | Share of LTIs (%) |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1. Customer 022 | 428 | 37 | 8.64 | 4.29 | 34.91 |
| 2. Other customers, NC delivery | 182 | 46 | 25.27 | 1.82 | 43.40 |
| 3. Everything else | 9378 | 23 | 0.25 | 93.89 | 21.70 |

*Source: [sql/q2-c022-culprit.sql](sql/q2-c022-culprit.sql) → [results/q2-c022-culprit.csv](results/q2-c022-culprit.csv)*

#### Customer 022 against all other customers

- Customer 022 is 4 % of deliveries but 35 % of LTIs, with an LTIR of 8.64 %.
- The other 123 customers together run at 0.72 %, still above the goal.
- Without their NC deliveries they are at 0.25 %, so their excess comes from NC handling. The test below checks whether any single customer stands out.

| Customer Group | Customers | Deliveries | LTI | LTIR (%) | LTIR without NC (%) | Share of LTIs (%) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Customer 022 | 1 | 428 | 37 | 8.64 | 7.91 | 34.91 |
| All other customers | 123 | 9560 | 69 | 0.72 | 0.25 | 65.09 |

*Source: [sql/q2-customer-LTI-link-subtle.sql](sql/q2-customer-LTI-link-subtle.sql) → [results/q2-customer-LTI-link-subtle.csv](results/q2-customer-LTI-link-subtle.csv)*

#### Do the other customers differ from each other?

After setting Customer 022 aside, a chi-square test checks whether the remaining 123 customers have different LTI rates, or whether the differences between them are no bigger than chance would produce if they all shared one rate.

| Measure | Value |
| --- | ---: |
| Customers Compared | 123 |
| Combined LTIR (%) | 0.72 |
| Chi-Square | 75.7 |
| Degrees of Freedom | 122 |
| p-Value, Approximate | 1.000 |
| p-Value, Simulated | 0.964 |
| Verdict | Differences look like chance |

*Source: [python/q2-py-other-customers.ipynb](python/q2-py-other-customers.ipynb), using the per-customer counts in [results/q2-other-customers.csv](results/q2-other-customers.csv)*

- The test gives a chi-square of 75.7 with 122 degrees of freedom.
- Most customers have too few deliveries for the classic test to be exact, so it was also checked by repeating the data period (January 2025 – February 2026) 10,000 times with every customer at the same rate: chance alone produced a result at least this large 96 % of the time (p = 0.96).
- A p-value above 0.05 means there is no evidence that customers differ. In short, no other customer stands out the way Customer 022 does.

This does not mean the other customers are fine: together they still run at 0.72 %, above the goal.
That excess comes from NC deliveries, which occur across all customers rather than at a few of them.

#### How confident can we be about 2026?

Confidence is low on the current trajectory.

| Max LTIs for Goal (2026) | LTIs Left | Deliveries Left | Required LTIR, Mar–Dec (%) |
| ---: | ---: | ---: | ---: |
| 43 | 34 | 7322 | 0.46 |

*Source: [sql/q2-supportive-a31.sql](sql/q2-supportive-a31.sql)*

| Months | Months at or Below 0.46 % | Best Month (%) |
| ---: | ---: | ---: |
| 14 | 2 | 0.38 |

*Source: [sql/q2-supportive-a32.sql](sql/q2-supportive-a32.sql)*

| Year | Deliveries | LTI | LTIR (%) | Lower 95 % (%) | Upper 95 % (%) |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2025 | 8655 | 97 | 1.12 | 0.92 | 1.37 |
| 2026 | 1333 | 9 | 0.68 | 0.36 | 1.28 |

*Source: [sql/q2-supportive-a41.sql](sql/q2-supportive-a41.sql) (Wilson 95 % interval)*

- March–December must run at 0.46 % or better, assuming the same volume as 2025 (8,655 deliveries).
- Only 2 of the 14 months so far reached that level.
- The 2025 range (0.92–1.37 %) lies entirely above the goal, so the miss is not bad luck.
- Two months of 2026 are too few to show a real improvement: the range around the 0.68 % year-to-date rate is 0.36–1.28 %, which includes the goal.
- The lever is clear: without Customer 022 and NC deliveries, the LTIR would have been 0.26 % in 2025 and 0.16 % in 2026. The goal is reachable only if both are tackled early in 2026.

#### Recommendations to management

The first two actions decide whether 2026 meets the goal; together they address 78 % of the LTIs.

| # | Recommendation | Reasoning |
| ---: | --- | --- |
| 1 | **Customer 022 improvement plan:** joint audit of packaging, declarations and driver behaviour; supervised unloading until the plan is in place; suspend acceptance if its LTIR does not fall within an agreed period. | 4 % of deliveries, 35 % of LTIs, LTIR 8.64 %. |
| 2 | **Stop and reassess every NC load:** quarantine it before unloading, re-assess the hazard, then upgrade PPE, add a second person, or reject the load. | About 1 in 4 NC deliveries ends in an LTI; NC deliveries explain the other customers' excess. |
| 3 | **Monthly target of 0.46 %:** report the YTD LTIR against it every month, not only at year end. | The yearly goal is reachable only at 0.46 % or better for March–December. |
| 4 | **One controlled waste profile:** re-sample streams where the gate practice and the approved profile disagree, and issue one version-controlled profile to the gate. | The new customer's deliveries match their approved profile on none of the items checked (see Q3). |
| 5 | **Mandatory, consistent NC fields** in the gate log (drop-down lists). | The NC name fields contradict the NC flag in hundreds of rows, which weakens any analysis of NCs. |
| 6 | **Keep near-miss reporting going** and track it as a leading indicator next to the LTIR. | Reported near misses and unsafe situations rose from 8 to 48 per 1,000 deliveries from 2025 to 2026, a sign of better reporting. |

Reporting should not be cut back to improve the figures: under-reporting would lower the LTIR on paper without making anyone safer.

### Q3 – New customer CUS (waste 0000305)

**Answer: NO, it cannot be claimed that CUS achieves the goal.**

CUS had no LTI in its 6 pilot deliveries, but 6 deliveries are far too few to show it meets the goal:
- The true rate could still be as high as 39 %.
- Showing a rate below 0.5 % takes about 598 incident-free deliveries, more than 11 years at CUS's pace of one delivery a week.

| Period | Deliveries | LTI | Near Misses / Unsafe | NC Deliveries | Upper 95 % LTIR (%) | Incident-Free Deliveries Needed |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 2026-01-02 to 2026-02-06 | 6 | 0 | 0 | 0 | 39.30 | 598 |

*Source: [sql/q3_cus_overview.sql](sql/q3_cus_overview.sql) → [results/q3-cus-overview.csv](results/q3-cus-overview.csv)*

The pilot does reveal problems that matter more than the zero:
- The approved profile describes solid waste going to the Bunker, but the waste arrived packaged and went to the Barrel Feeder.
- The PPE used differed from the approved PPE on every delivery: standard gloves instead of base-resistant gloves, and a face shield instead of an ABEK filter.
- All six deliveries came on a Friday, the site's exceptional low-volume day.

#### Recommendations to management

1. **Do not sign off CUS as meeting the goal.** Give a conditional go-ahead for an extended, documented pilot.
2. **Correct the waste profile first:** packaged waste to the Barrel Feeder, with the gloves and respiratory protection the hazard needs. The gate can then check every delivery against it.
3. **Judge the pilot on leading indicators:** near misses, NCs, and whether PPE matches the corrected profile on every delivery. The LTIR cannot be proven within any reasonable time.
4. **Move deliveries off Friday**, or staff Friday fully.
5. **Set stop criteria in advance:** for example, any LTI or a repeated NC stops the pilot for review.
6. **Assess drum handling at the Barrel Feeder:** packaged waste there runs at 1.77 %, above the goal, so this helps CUS and every other customer using it.

## How to run

1. **Database:** open `waste_processing.db` in DB Browser for SQLite **3.13 or newer**; older versions lack the maths functions some queries use (`sqrt`, `power`, `ln`). The database is not included in this repository, as the dataset is not public.
2. **SQL:** in the Execute SQL tab, open a file from the `sql/` folder and press Ctrl+Return (Cmd+Return on a Mac) to run it.
3. **Python (Q2 chi-square test only):** needs Python 3 with pandas, NumPy and SciPy (`pip install pandas numpy scipy`). Open `python/q2-py-other-customers.ipynb` in JupyterLab and run all cells; it reads `results/q2-other-customers.csv`.
