# Is UPI Too Big to Fail?

**A concentration and operational risk assessment of India's UPI ecosystem**

Author: Anishka Sinha · Tools: Excel, Python (pandas), PostgreSQL, Power BI · Data: NPCI public statistics, Nov 2024 to Oct 2026 (volume up to Nov 2026)

---

## The question

UPI now handles about **24.7 billion payments a month**. Most of that goes through two apps and a handful of banks. This project asks:

1. How concentrated is UPI at the **app layer** (PhonePe, Google Pay, Paytm, ...)?
2. How fragile is it at the **bank layer** (which banks fail the most payments)?
3. What would a severe outage cost, and does NPCI's **30% market share cap** on a single app help?
4. Should NPCI **enforce, delay or rework** the cap (deadline: 31 Dec 2026)?

## Short answer

NPCI should **rework** the cap rather than enforce it on the deadline or push it back again: keep 30% as the target, phase it in over 2 to 3 years, and add uptime and failover rules for the biggest apps and banks. The cap alone cuts the damage of an outage by only about a third, and does nothing about bank-side failures. The full reasoning is in [`outputs/findings_memo.md`](outputs/findings_memo.md).

## Key findings

| # | Finding |
|---|---|
| 1 | UPI volume grew from 13,304 Mn payments (Apr 2024) to 24,715 Mn (Nov 2026), about +86%. |
| 2 | In Oct 2026 PhonePe had **45.3%** and Google Pay **32.1%** of volume (together 77.4%). Both were above 30% in all 24 months studied. |
| 3 | Shares are falling slowly. PhonePe loses about 1.6 points a year (roughly 9 to 10 years to reach 30% on a straight line). Google Pay loses about 3 points a year. |
| 4 | A 4 hour PhonePe outage strands about **61.7 Mn** payments. With PhonePe held at 30% it would be **40.8 Mn**, which is 33.8% fewer. |
| 5 | State Bank of India has the most failed payments (about 25.4 Mn a month, about 5x India Post Payments Bank). Its technical decline rate hit 1.09% in Oct 2026, its worst month in the data. |
| 6 | The weakest banks by technical decline rate are small ones (with at least 10 months of data: Andhra Pragathi Grameena, Baroda U.P., NSDL Payments Bank). Large private banks are very reliable (HDFC averages 0.04%). |

![App share vs the 30% cap](outputs/charts/2_app_share_vs_cap.png)

## How I did it, step by step

**Step 1: Collect the data.** I downloaded three sets of public files from NPCI's UPI statistics pages, saved unchanged in [`data/raw/`](data/raw):

- `1_product_stats`: total UPI volume and value per month (3 yearly files).
- `2_apps`: payments per UPI app per month (one file per month).
- `3_banks`: Top-50 remitter bank performance per month (approved %, business decline %, technical decline %).

**Step 2: Clean the monthly totals** ([`notebooks/1_product_stats_cleaning.ipynb`](notebooks/1_product_stats_cleaning.ipynb)). Merged the three yearly files, renamed the columns to `month, banks_live, volume_mn, value_cr`, converted the numbers, and checked that there are 32 months with no gaps or duplicates. Output: `data/processed/1_product_stats/product_stats_clean.csv`.

**Step 3: Clean the app data** ([`notebooks/2_app_data_cleaning.ipynb`](notebooks/2_app_data_cleaning.ipynb)). Each NPCI file covers one month, so the month is taken from the file name. The notebook finds the "Total" column, stacks all months into one table, merges `Paytm (OCL)` into `Paytm`, and compares the app totals with NPCI's overall totals as a coverage check. Output: `data/processed/2_apps/apps_clean_fixed.csv`.

**Step 4: Bank table.** The 24 monthly bank files were combined into one table of 24 months x 50 banks (`data/processed/3_banks/bank_clean.csv`) with volume, approved %, business decline (BD) %, technical decline (TD) % and debit reversals.

**Step 5: App concentration in Excel.** Built a master sheet with `SUMIFS` and pivots (`data/processed/2_apps/UPI app market share master.xlsx`). App share = app volume / total volume of all apps that month. Then compared each share with the 30% cap.

**Step 6: Bank risk in PostgreSQL.** Loaded `bank_clean.csv` into a table `banks` (database `upi_risk`) using pgAdmin, and wrote the queries in [`sql/bank_queries.sql`](sql/bank_queries.sql): weakest banks by average TD, biggest banks by volume, average failed payments per bank, and an SBI month by month view with best, worst, standard deviation and "bad months". Failed payments = total volume x TD% / 100. I called a month "bad" when TD is above 1% (my own cut-off). Weakest-bank rankings only include banks with at least 10 months of data, so banks with 2 or 3 months do not distort the list.

**Step 7: Automate the monthly check** ([`notebooks/3_cap_check_automation.ipynb`](notebooks/3_cap_check_automation.ipynb)). A Python notebook where you set the month, the cap (30) and the top N, and it calculates each app's share, flags apps over the cap, writes an Excel report ([`outputs/upi_cap_report_2026-10.xlsx`](outputs/upi_cap_report_2026-10.xlsx)), scans all months, and runs the outage test.

**Step 8: Outage test** ([`data/processed/4_outage_simulation/outage_test.xlsx`](data/processed/4_outage_simulation/outage_test.xlsx), Excel formulas). Stuck payments = daily payments x app share x (outage hours / 24). The "with cap" case uses `MIN(share, 30%)`.

**Step 9: Charts and dashboard.** Six charts in [`outputs/charts`](outputs/charts) and an interactive Power BI dashboard: [`data/processed/5_powerbi/UPI risk dashboard.pbix`](data/processed/5_powerbi/) (KPI cards, volume trend, app share vs cap, Oct 2026 shares, outage columns, bank table, SBI technical decline trend). Open the `.pbix` with Power BI Desktop.

**Step 10: Write up.** The findings, the enforce/delay/rework discussion and the limits are in [`outputs/findings_memo.md`](outputs/findings_memo.md).

## More charts

| | |
|---|---|
| ![](outputs/charts/1_upi_volume_growth.png) | ![](outputs/charts/3_app_share_oct2026.png) |
| ![](outputs/charts/4_outage_test.png) | ![](outputs/charts/5_bank_failed_payments.png) |

![SBI technical decline trend](outputs/charts/6_sbi_td_trend.png)

## Limits and assumptions

- The outage test assumes payments are spread **evenly through the day**. Real traffic peaks, so a bad hour could be worse. Retries are ignored.
- The "with 30% cap" case is hypothetical. No app is actually held at 30% today.
- App shares use the total of the apps in the data as the denominator. This is about 0.3 points higher than shares measured against NPCI's own total.
- The "9 to 10 years" figure is a straight-line extrapolation. The phased step-down is my recommendation and is not proven by the data.
- A "bad month" (TD above 1%) is my own threshold.
- Reports of a likely extension of the 31 Dec 2026 deadline (linked to fee uncertainty) were seen in news in December 2026 but not confirmed.

## Folder guide

```
data/
  raw/         NPCI files, unchanged (product stats, apps, banks)
  processed/   cleaned CSVs, Excel master sheet, outage workbook, Power BI file
notebooks/     1 product stats cleaning, 2 app data cleaning, 3 cap check automation
sql/           bank_queries.sql (PostgreSQL)
outputs/       charts, findings memo, Excel reports
```

## Data source

NPCI (National Payments Corporation of India), UPI ecosystem statistics: Product Statistics, UPI Applications, and Top-50 member performance (remitter banks).
