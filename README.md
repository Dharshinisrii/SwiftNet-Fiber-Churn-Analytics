# SwiftNet Fiber – Customer Churn Analytics & Retention Intelligence

End-to-end business analytics Final Project (GUVI | HCL Data Analytics program) for **SwiftNet Fiber**, a fictional fiber broadband provider operating in six Tamil Nadu cities. The project explains why customers leave, predicts who is likely to leave next, and recommends retention actions to **cut monthly churn by 20% within two quarters**.

> All data is synthetic and was provided with the project brief. Business rules (KPI definitions, ticket SLAs, approved retention offers) follow the *SwiftNet Customer and Operations Policy Handbook*.

---

## Key results at a glance

| Area | Result |
|---|---|
| Overall churn | **3,826 of 12,798 subscriptions churned (29.9%)**; churned customers stayed **16.8 months** on average |
| July 2025 price revision | Monthly churn rose from **2.47% → 3.20%** (+0.73 pp, ~30% relative); two-proportion z-test **z = 4.496, p < 0.0001** |
| Churn model (Random Forest) | **Recall 0.740, AUC 0.772**, precision 0.479, F1 0.582 |
| Customers scored | **8,174** Active + Suspended → **634 High**, 3,757 Medium, 3,783 Low risk |
| Customer voice | **NPS −44.5**; **43.0%** of online reviews negative (VADER) |
| Hotspots | City churn highest in **Coimbatore 31.9%**, lowest in **Tiruchirappalli 26.5%**; worst node **CHN-N12 at 45.6%** |
| Top end reasons | **Poor Support (960)** and **Price (695)** |
| Recommendations | 4 retention actions saving **≈250 churners in 6 months (≈19%)** for **≈₹11.3 lakh** plus network capex |

---

## Business problem

SwiftNet Fiber is seeing rising churn together with complaints about slow speed, network outages and billing. Leadership wants to know:

1. How big is churn, and where is it concentrated (city, node, plan)?
2. What drives it (price, support quality, network reliability, billing)?
3. Which active customers are most likely to leave next?
4. What retention actions, within Handbook-approved offers, will reduce churn by 20%?

---

## Tools & tech stack

| Phase | Tools |
|---|---|
| Data cleaning | Microsoft Excel, Power Query |
| Database & SQL | MySQL 8, MySQL Workbench (star schema, joins, CTEs, window functions) |
| Statistics | Python (Google Colab): pandas, SciPy / statsmodels |
| Predictive model | Python (Google Colab): scikit-learn (Logistic Regression, Random Forest) |
| Text analytics | Python (Google Colab): VADER sentiment, keyword-based theme tagging |
| Automation | n8n Cloud, Google Gemini (AI node), Google Sheets, Gmail |
| Dashboard | Microsoft Power BI (DAX measures) |

---

## Dataset

| File | Description |
|---|---|
| customers | Customer profile: city, segment, activation details |
| subscriptions | Plan, status (Active / Suspended / Terminated / Disconnected), start & end dates, end reason |
| plans_catalog | Plan IDs, speeds and monthly prices (incl. July 2025 revision) |
| invoices | Monthly billing, payments, discounts, unpaid bills |
| usage | Monthly data usage and speed delivered |
| support_tickets | Category, priority, resolution hours, CSAT |
| outage_log / network_node | Node-level outages and downtime |
| nps_survey_response, online_review | Customer feedback text and scores |
| retention_desk_case, agents | Retention desk cases and agents |

**Churn definition:** a subscription with status *Terminated* or *Disconnected* (`churn_flag = 1`).
**Monthly churn rate (Handbook):** customers churned in the month ÷ customers active at the start of the month.

---

## Project phases

### Phase 1 – Data understanding & cleaning (Excel / Power Query)
- Profiled every source file (row counts, data types, nulls, duplicates, invalid values) and recorded each fix in a **profiling & cleaning log**.
- Standardised dates, city names and categories; flagged missing values as `Null` instead of guessing, so **no original values were changed or invented**.
- Exported cleaned CSVs for MySQL and Python.

### Phase 2 – SQL database & business analysis (MySQL Workbench)
- Designed and built (in MySQL Workbench) schema `swiftnet_fiber` as a **star schema with 9 tables**:
  - Facts: `fact_invoices`, `fact_usage`, `fact_tickets`, `fact_outages`
  - Dimensions: `dim_customer`, `dim_subscription`, `dim_plan`, `dim_node`, `dim_date` (Oct 2024 – Sep 2026)
- Wrote **16 business queries** (`phase2_sql/task_1.sql` … `task_16.sql`) using joins, CTEs and window functions: churn by city/plan/node, revenue and ARPU, SLA breaches, repeat complainers, outage impact.

### Phase 3 – Statistical analysis (Python, Google Colab)
- Descriptive statistics of churned vs retained customers (tenure, bills, tickets, downtime).
- **Hypothesis test – did the July 2025 price revision (SF-HOME-40/100/200) raise churn?**
  - Jan–Jun 2025: 472 churned / 19,121 customer-months = **2.47%**
  - Jul–Dec 2025: 739 churned / 23,075 customer-months = **3.20%**
  - z = 4.496, p < 0.0001 → **significant**: the price revision is linked to ~30% higher monthly churn.

### Phase 4 – Predictive churn model (Python, scikit-learn, Google Colab)
- 27 numeric features + city and segment (e.g. tenure, unpaid bills, ticket count, avg resolution hours, avg CSAT, uptime/downtime, node outages, plan price revised, discount %, speed ratio).
- Compared models on a held-out test set:

| Model | Precision | Recall | F1 | AUC |
|---|---|---|---|---|
| Logistic Regression | 0.519 | 0.675 | 0.586 | 0.762 |
| **Random Forest (final)** | 0.479 | **0.740** | 0.582 | **0.772** |

- Random Forest chosen because it **catches 74% of real churners** (recall matters more than precision: missing a churner costs more than a retention call).
- Top drivers: **tenure, unpaid bills, ticket count, resolution hours, uptime/downtime, node outages**.
- Output `swiftnet_churn_risk_scores.csv`: churn probability and risk tier for 8,174 Active + Suspended customers (634 High / 3,757 Medium / 3,783 Low).

### Phase 5 – Text analytics (Python, Google Colab)
- **NPS = −44.5** → far more detractors than promoters.
- VADER sentiment on online reviews: **43.0% negative**.
- Main complaint themes: **speed, outages, support, router**.

### Phase 6 – Automation (n8n + Gemini)
Two workflows (exported JSON in `n8n_workflows/`; email and Sheet ID replaced with placeholders):

| Workflow | What it does |
|---|---|
| **WF1 – Daily KPI Digest** | Runs every day at 9 AM → reads `kpi_summary` from Google Sheets → Gemini writes a short executive summary → sends it by Gmail |
| **WF2 – At-Risk Alert** | Reads High-risk customers from `at_risk` → Gemini drafts a retention suggestion using only Handbook-approved offers → sends a Gmail approval request → logs the decision in `retention_log` |

*Note:* n8n Cloud cannot connect to a local MySQL server, so the KPI results are published to a Google Sheet that the workflows read.

### Phase 7 – Power BI dashboard & recommendations
Two pages:
- **Executive Dashboard** – KPI cards (Active subscriptions 8,174, churn rate 29.9%, High-risk 634, NPS −44.5, % negative reviews), monthly churn-rate trend, churn by end reason and by city.
- **Hotspots & At-Risk** – top-10 nodes by churn rate, churn by plan, NPS and review-rating trends, and a **call list of the 634 High-risk customers** sorted by churn probability.

---

## Recommendations

Baseline (Apr–Sep 2026): **2.92% monthly churn (~219 churners/month)**. Target −20% = 2.34%, i.e. ~263 fewer churners in 6 months. ARPU ≈ ₹1,123/month.

| # | Action (Handbook-approved offers) | Expected churners saved (6 mo) | Est. cost |
|---|---|---|---|
| R1 | Call all **634 High-risk** customers; offer **20% discount for 6 months** | ≈73 | ≈₹4.1 lakh |
| R2 | Fix **Poor Support** churn: 24h callback + **one month free rental** when the ticket SLA is breached | ≈92 | ≈₹6.7 lakh |
| R3 | Fix the **top 5 churn nodes** (CHN-N12, CHN-N10, MDU-N03, TEN-N06, CBE-N04) + **free speed upgrade for 3 months** to affected customers | ≈42 | network capex (not in data) |
| R4 | At cancellation calls on **price-revised plans**, offer **20% discount for 6 months** | ≈43 | ≈₹0.43 lakh |
| | **Total** | **≈250 (≈19% reduction)** | **≈₹11.3 lakh + capex** |

The four actions get close to the 20% target; tightening support SLAs further or extending R1 to Medium-risk customers would close the remaining gap.

---

## Repository structure

```
SwiftNet-Fiber-Churn-Analytics/
├── README.md
├── .gitignore
├── docs/                     # project documentation (DOCX/PDF)
├── phase1_data_cleaning/     # profiling & cleaning log (small xlsx)
├── phase2_sql/               # creating_table.sql, counts_of_table.sql, task_1..16.sql, ER diagram
├── phase3_statistics/        # Google Colab notebook (.ipynb)
├── phase4_predictive_model/  # Google Colab notebook, churn risk scores CSV
├── phase5_text_analytics/    # Google Colab notebook, sentiment output CSV
├── n8n_workflows/            # WF1, WF2 JSON + screenshots
├── phase7_dashboard/         # Power BI .pbix + dashboard screenshots
└── presentation/             # final slide deck (PPTX/PDF)
```

Large raw files (original data zip and the 37–57 MB Excel workbooks) are **not** stored in this repository.

---

## How to reproduce

1. Open **MySQL Workbench**, run `phase2_sql/creating_table.sql`, then load the cleaned CSVs into the 9 tables (Table Data Import Wizard).
2. Run `task_1.sql` … `task_16.sql` in MySQL Workbench for the business analysis.
3. All Python work was done in **Google Colab**: open each notebook (Phase 3 → 4 → 5) at colab.research.google.com via File → Upload notebook, upload the cleaned CSVs to the Colab Files panel, then Runtime → Run all. No local Python install is needed.
4. Import the n8n JSON files into n8n, connect your own Google Sheets / Gmail accounts, and replace `YOUR_EMAIL@example.com` and `YOUR_GOOGLE_SHEET_ID`.
5. Open `phase7_dashboard/*.pbix` in Power BI Desktop (update the file paths in Power Query if prompted).

---

## Author

**Dharshinisrii** ([GitHub](https://github.com/Dharshinisrii))  
Final Project 
