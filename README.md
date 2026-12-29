# RVP Return Abuse & Spike Radar

An end-to-end return abuse monitoring and Root Cause Analysis (RCA) workflow built on a public Kaggle e-commerce returns dataset (~60K records), framed around Customer Experience (CE) and reverse logistics leakage.

![RVP Dashboard](rvp_dashboard.png)

## Problem & Framing
Raw return-abuse tracking often breaks in two ways:
- **Label inflation:** Treating multi-class abuse labels as raw sums distorts abuse rates.
- **Noisy alerts:** Naive daily thresholds trigger false positives on low-volume categories.

This project fixes the abuse flag (`abuse_label > 0`), applies a volume-aware `Baseline + 2σ` spike rule across category-day slices, and quantifies refund exposure so ops/CE teams know where to intervene first.

## Headline Numbers
- **Records audited:** ~60,000 return records (8,298 category-day slices)
- **Abuse rate:** ~29.9%
- **Spike alerts flagged:** 58
- **Total refund exposure:** ~$4.64M

## Key Findings
- **Fraudulent Returns (INR):** ~$2.66M exposure (~6,112 cases, ~3-day cycle), led by *Item Not Received* in Clothing, Electronics, and Shoes.
- **Wardrobing:** ~$1.22M exposure (~4,636 cases, ~40-day cycle), concentrated around *Changed Mind* in Clothing.
- **Policy Abuse:** ~$0.76M exposure (~7,192 cases), spread across repeat multi-category cohorts.

## Recommended Interventions
| Abuse MO | Primary Leak | Recommended Fix | Owner | Target Metric |
| :--- | :--- | :--- | :--- | :--- |
| Fraudulent Return | INR in Clothing, Electronics, Shoes | OTP / POD photo verification on high-value returns | Supply Chain / Ops | INR refund share ↓ |
| Wardrobing | *Changed Mind* (~40-day cycle) | Tighter return windows + intact-tag QC checks | Category / Policy | Avg. days to return ↓ |
| Policy Abuser | Repeat multi-category returns | Soft friction / targeted review for repeat cohorts | Fraud / CE Team | Repeat abuse rate ↓ |

## Repo Structure
- `rvp_radar.ipynb` — Data audit, spike detection logic, RCA aggregations, and chart generation
- `rvp_dashboard.png` — 4-panel executive summary
- `rvp_spike_summary.csv` — Daily category-level spike flags and baselines
- `rvp_rca_by_mo.csv` — Case counts and refund exposure by abuse MO
- `rvp_rca_reason.csv` — Category × return reason breakdown and return cycles
- `sql/01_abuse_audit.sql` — Binary flag fix and MO/reason RCA query
- `sql/02_spike_radar_cte.sql` — Rolling `Baseline + 2σ` spike radar with volume gate
- `sql/03_leakage_pareto.sql` — Top leakage pockets and cumulative 80/20 share
- `sql/04_cohort_cycle_check.sql` — Return-lag buckets and repeat-abuse cohorts

## How to Run
1. Install Python dependencies and run the notebook:
   ```bash
   pip install pandas matplotlib jupyter
   jupyter notebook rvp_radar.ipynb
