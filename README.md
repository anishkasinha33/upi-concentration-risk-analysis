# Is UPI Too Big to Fail?

### A concentration and operational risk assessment of India's UPI payments ecosystem

**Author:** Anishka Sinha &nbsp;|&nbsp; **Data:** NPCI public statistics, Apr 2024 to Nov 2026 &nbsp;|&nbsp; **Tools:** Excel · Python (pandas) · PostgreSQL · Power BI

![Power BI dashboard](outputs/dashboard_preview.png)

*The Power BI dashboard built for this project. Open `data/processed/5_powerbi/UPI risk dashboard.pbix` in Power BI Desktop to explore it.*

---

## Why this project

UPI now moves about **24.7 billion payments a month**. Almost 8 in 10 of them go through just two apps, and a small group of banks carries most of the load. When something that big fails, a lot of people can't pay at the same time.

NPCI, the body that runs UPI, has a rule that no single third-party app should handle more than **30%** of the volume. The deadline to meet it is **31 December 2026**. So the question this project answers is a real policy decision:

> **Should NPCI enforce the 30% cap, delay it again, or redesign it?**

To answer it I tried to measure four things:

1. How concentrated is UPI across apps?
2. How reliable are the banks behind it?
3. What would a serious outage cost?
4. How much would the cap actually help?

## The answer in 30 seconds

**Rework the cap.** Keep 30% as the target, but phase it in over 2 to 3 years, and add uptime and failover rules for the biggest apps and banks.

- Enforcing it on the deadline would force two apps to give up share very quickly.
- Delaying it again changes nothing unless something new is attached to the delay.
- And the cap on its own only cuts the damage of an outage by about **a third**. It does nothing about failures at the bank end.

The full argument is in [`outputs/findings_memo.md`](outputs/findings_memo.md).

## Key numbers

| | |
|---|---|
| **45.3%** | PhonePe's share of UPI volume, Oct 2026 |
| **32.1%** | Google Pay's share, Oct 2026 |
| **77.4%** | Share of the top two apps together |
| **24 of 24** | Months in which both were above the 30% cap |
| **61.7 Mn** | Payments stuck in a 4-hour PhonePe outage |
| **40.8 Mn** | Same outage if PhonePe were held at 30% (33.8% fewer) |
| **25.4 Mn** | Average failed payments a month at State Bank of India, about 5x the next bank |
| **+86%** | Growth in monthly UPI volume, Apr 2024 to Nov 2026 |

## What I found

1. **UPI is growing fast.** Monthly volume went from 13,304 Mn (Apr 2024) to 24,715 Mn (Nov 2026).
2. **Two apps dominate.** PhonePe and Google Pay were each above 30% in every one of the 24 months studied.
3. **The shares are falling, slowly.** PhonePe loses about 1.6 points a year, so on a straight line it would take 9 to 10 years to reach 30%. Google Pay loses about 3 points a year and could be under 30% within a year. In practice the cap bites on PhonePe.
4. **The cap only helps a bit.** In a 4 hour outage, holding PhonePe at 30% leaves 33.8% fewer payments stuck. The rest of the damage remains.
5. **Bank failures matter too.** State Bank of India has by far the most failed payments. Its technical decline rate is usually low (0.46% on average) but hit **1.09% in Oct 2026**, its worst month in the data and the latest one.
6. **The weakest banks are small ones.** Among banks with at least 10 months of data, Andhra Pragathi Grameena, Baroda U.P. and NSDL Payments Bank have the highest technical decline rates. Large private banks are very reliable (HDFC averages 0.04%).

| | |
|---|---|
| ![App share vs cap](outputs/charts/2_app_share_vs_cap.png) | ![Outage test](outputs/charts/4_outage_test.png) |

## How I did it, step by step

| Step | What I did | Tool | Where to look |
|---|---|---|---|
| 1 | Collected three sets of public NPCI files: total volume, volume per app, and bank performance | NPCI website | [`data/raw/`](data/raw) |
| 2 | Cleaned and merged the monthly totals (32 months, no gaps, no duplicates) | Python, pandas | [`notebooks/1_product_stats_cleaning.ipynb`](notebooks/1_product_stats_cleaning.ipynb) |
| 3 | Cleaned the app files (month taken from file name, `Paytm (OCL)` merged into `Paytm`, coverage check against NPCI totals) | Python, pandas | [`notebooks/2_app_data_cleaning.ipynb`](notebooks/2_app_data_cleaning.ipynb) |
| 4 | Built one bank table: 24 months x 50 banks | Python, Excel | [`data/processed/3_banks/bank_clean.csv`](data/processed/3_banks/bank_clean.csv) |
| 5 | Calculated app shares and compared them with the 30% cap | Excel (SUMIFS, pivots) | [`data/processed/2_apps/`](data/processed/2_apps) |
| 6 | Analysed bank reliability with SQL queries | PostgreSQL, pgAdmin | [`sql/bank_queries.sql`](sql/bank_queries.sql) |
| 7 | Automated the monthly cap check | Python | [`notebooks/3_cap_check_automation.ipynb`](notebooks/3_cap_check_automation.ipynb) |
| 8 | Built an outage simulator | Excel formulas | [`data/processed/4_outage_simulation/outage_test.xlsx`](data/processed/4_outage_simulation/outage_test.xlsx) |
| 9 | Made six charts and an interactive dashboard | Python, Power BI | [`outputs/charts/`](outputs/charts), [`data/processed/5_powerbi/`](data/processed/5_powerbi) |
| 10 | Wrote the findings and recommendation | Markdown | [`outputs/findings_memo.md`](outputs/findings_memo.md) |

### The details

**Data cleaning.** NPCI publishes one Excel file per month, and each has its own layout quirks. The notebooks read every file, find the right "Total" column, take the month from the file name, stack everything into one table, and run checks (right number of months, no duplicates, app totals compared with NPCI's own totals).

**App concentration.** App share = an app's volume divided by the total volume of all apps that month. I compared each share with the 30% cap for all 24 months.

**Bank risk with SQL.** Every payment attempt at a bank ends as approved, a *business decline* (e.g. not enough balance) or a *technical decline* (a failure on the bank's side). Technical declines are the real operational risk, so I focused on them. Failed payments = total volume x technical decline % / 100. The queries find the weakest banks, the biggest banks, the average failed payments per bank, and an SBI month-by-month view with best month, worst month, standard deviation and the number of "bad months" (technical decline above 1%). Weakest-bank rankings only include banks with at least 10 months of data, so banks with 2 or 3 months don't distort the list.

**Outage simulator.** For an outage of H hours at one app: stuck payments = daily payments x app share x (H / 24). The "with cap" version limits the app's share to 30% using `MIN(share, 30%)`. The workbook compares outages from 1 to 24 hours, today versus with the cap.

## Automation

The monthly check is automated in [`notebooks/3_cap_check_automation.ipynb`](notebooks/3_cap_check_automation.ipynb). When NPCI publishes a new month, I change the settings at the top of the notebook and run it:

```python
MONTH  = "2026-10"   # which month to check
CAP    = 30          # NPCI cap, in %
TOP_N  = 10          # how many apps to show
```

It then does the following without any manual work in Excel:

1. Calculates every app's market share for that month.
2. Flags every app that is over the cap.
3. Writes an Excel report to `outputs/upi_cap_report_<month>.xlsx` (examples: [`2025-10`](outputs/upi_cap_report_2025-10.xlsx) and [`2026-10`](outputs/upi_cap_report_2026-10.xlsx)).
4. Scans all months in the data and shows which apps were over the cap and when.
5. Runs the outage test for any app and any number of hours (default: PhonePe, 4 hours), with and without the cap.

The same logic runs on every month, so the check doesn't depend on rebuilding pivots by hand each time.

## Limits and assumptions

I'd rather be clear about what this analysis can and can't say:

- The outage test spreads payments **evenly through the day**. Real traffic peaks, so a bad hour could be worse. It also ignores people retrying a failed payment.
- The "with 30% cap" case is **hypothetical**. No app is actually held at 30% today.
- App shares use the total of the apps in my data as the base. This is about 0.3 points higher than shares measured against NPCI's own total.
- The "9 to 10 years" figure is a straight-line extrapolation, not a forecast.
- A "bad month" (technical decline above 1%) is my own threshold.
- The phased step-down is my recommendation. The data supports the direction but does not prove the details.
- News reports in December 2026 suggested the deadline could be extended because of uncertainty over payment fees. I could not confirm this.

## Skills shown in this project

Data cleaning and validation (pandas) · Excel modelling (SUMIFS, pivots, formula-driven simulation) · SQL on PostgreSQL (aggregation, filtering with `HAVING` and `FILTER`, standard deviation) · Python automation and Excel report generation · Data visualisation and dashboard design (Power BI) · Turning analysis into a policy recommendation

## Repository layout

```
data/
  raw/           NPCI files exactly as downloaded
  processed/     cleaned CSVs, Excel master sheet, outage simulator, Power BI file
notebooks/       1 product stats cleaning, 2 app data cleaning, 3 cap check automation
sql/             bank_queries.sql (PostgreSQL)
outputs/         dashboard preview, six charts, findings memo, Excel reports
```

## Data source

NPCI (National Payments Corporation of India), UPI ecosystem statistics: *Product Statistics*, *UPI Applications* and *Top 50 member performance (remitter banks)*.
