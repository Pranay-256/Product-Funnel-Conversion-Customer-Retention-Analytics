# NestKart: Product Funnel, Conversion & Customer Retention Analytics

An end-to-end analytics project that finds where users are lost between signup and first purchase, how well signup cohorts are retained, which acquisition channels bring real customer value, and who the most valuable customers are.

> **Project status: in progress.** Data cleaning, SQL analysis and statistical testing are complete or nearly complete. The **Power BI dashboard is the remaining phase** and is not included yet. See [Project Status](#project-status).

---

## Table of Contents

- [Project Status](#project-status)
- [Business Problem](#business-problem)
- [Business Questions](#business-questions)
- [Dataset](#dataset)
- [Workflow](#workflow)
- [Key Definitions](#key-definitions)
- [Findings So Far](#findings-so-far)
- [Tech Stack](#tech-stack)
- [Coming Next](#coming-next)
- [Author](#author)

---

## Project Status

| Phase | Tool | Status |
| --- | --- | --- |
| 1. Data cleaning & EDA | Python | Completed |
| 2. SQL analysis: revenue, funnel, cohort retention & churn, RFM segmentation | PostgreSQL | Completed |
| 3. Hypothesis testing & A/B testing | Python | Core tests completed, a few A/B tests still in progress |
| 4. Interactive dashboard (4 pages) | Power BI | Not started |

This README describes the project **as it stands today** and will be updated as each phase is finished.

---

## Business Problem

NestKart is a simulated online-only, mobile-first retailer of everyday home and lifestyle products. Users register on the platform and arrive through eight acquisition channels: Organic Search, Paid Search, Social Media, Direct, Email, Referral, Affiliate, and Unknown (channel not recorded).

Leadership has no structured, data-driven view of:

- where registered users drop off before a first purchase,
- which customers keep coming back,
- which acquisition channels bring customers who create real value rather than just traffic.

Marketing and product decisions have therefore been reactive, and acquisition spend has been judged on signup volume instead of customer value. Two product changes during the period, an onboarding update (July 2025) and a one-page mobile checkout (February 2026), have also never been measured.

## Business Questions

1. How are revenue, orders and customer value trending over time?
2. At which stage between signup and purchase is the largest share of users lost, and does conversion differ by device and channel?
3. How well do monthly signup cohorts retain, and how quickly do users churn?
4. Which acquisition channels bring customers who generate meaningful revenue and repeat purchases?
5. Who are the most valuable customers, and which customers have gone quiet and are at risk of churning?
6. Which differences across devices, channels and time periods are statistically significant?

---

## Dataset

The data is a **simulated e-commerce dataset** generated with a documented, seeded Python script, so it is fully reproducible. It covers **33 months (January 2024 to September 2026)** and has three related tables:

| Table | Raw rows | Columns |
| --- | --- | --- |
| `users` | 91,710 | `user_id`, `signup_date`, `acquisition_channel`, `device_type` |
| `events` | 1,503,165 | `event_id`, `user_id`, `event_timestamp`, `event_name`, `session_id` |
| `orders` | 359,122 | `order_id`, `user_id`, `order_date`, `order_value` |

The raw files deliberately contain typical data quality problems: duplicate records, inconsistent ID, date and label formats, missing values, implausible order values and gaps in event tracking.

> **Note:** because the data is simulated, the findings demonstrate the analytical method and are **not real business performance**.

---

## Workflow

### 1. Data cleaning & EDA (Python)
Identified and resolved duplicates, inconsistent data types and formats, missing values, orphan records, implausible values and tracking gaps across the users, events and orders tables, then loaded the cleaned data into PostgreSQL.

Business rules applied during cleaning:
- A positive order value is a sale. A negative value is a refund, reported separately and excluded from revenue.
- An order value of 0 or a missing order value is invalid and removed.
- Events or orders dated before a user's signup, or after 30 September 2026, are invalid.
- Missing events caused by tracking gaps are not imputed.

### 2. SQL analysis (PostgreSQL)
- **Revenue analysis:** revenue, orders and AOV trends over time
- **Funnel analysis:** user-based funnel from Signup to Purchase with stage conversion and drop-off
- **Cohort analysis:** monthly signup cohorts with retention and churn
- **RFM segmentation:** Recency, Frequency and Monetary scoring into six customer segments
- **Acquisition channel and customer analysis:** conversion, revenue, AOV and repeat purchase behavior by channel

### 3. Hypothesis testing & A/B testing (Python)
Statistical tests to check whether the differences seen in the SQL analysis are real or just noise (see [results](#statistical-testing)).

### 4. Power BI dashboard (planned)
A four-page interactive dashboard: Business Overview, Cohort Analysis, Funnel Analysis and RFM Analysis.

---

## Key Definitions

| Term | Definition |
| --- | --- |
| **Funnel stages** | Signup → Product View → Add to Cart → Checkout Start → Purchase (user-based, using only stages actually recorded) |
| **Stage conversion** | Users reaching a stage ÷ users who reached the previous stage × 100. Drop-off = 100% − stage conversion |
| **Cohort** | Users who signed up in the same calendar month |
| **Active user** | A user with at least one product view, add to cart, checkout start or purchase in the month (signup alone does not count) |
| **Revenue** | Sum of positive order values |
| **AOV** | Revenue ÷ number of sales orders |
| **Repeat purchase rate** | Share of purchasing customers with more than one valid order |
| **RFM** | Recency (days since last purchase at 30 Sep 2026), Frequency (distinct orders) and Monetary (total revenue) |

**Customer segments:** Champions, Loyal, At Risk, New, Needs Attention, and Lost (no purchase for 90 or more days).

---

## Findings So Far

### Funnel analysis

| Step | Stage | Users | Stage conversion | Drop-off | Cumulative |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | Signup | 89,195 | n/a | n/a | 100.00% |
| 2 | Product view | 81,130 | 90.96% | 9.04% | 90.96% |
| 3 | Add to cart | 38,201 | 47.09% | 52.91% | 42.83% |
| 4 | Checkout start | 27,920 | 73.09% | 26.91% | 31.30% |
| 5 | Purchase | 24,564 | 87.98% | 12.02% | 27.54% |

**Takeaway:** the biggest leak in the funnel is between *Product View* and *Add to Cart*, where **52.91%** of users drop off. Only **27.54%** of signups reach a purchase.

### RFM customer segmentation

| Segment | Customers | Share of customers | Revenue | Share of revenue |
| --- | ---: | ---: | ---: | ---: |
| Lost | 28,972 | 74.00% | 8,878,475 | 46.96% |
| Champions | 4,046 | 10.00% | 8,622,271 | 45.60% |
| Needs Attention | 3,555 | 9.00% | 198,486 | 1.05% |
| At Risk | 885 | 2.00% | 998,010 | 5.28% |
| Loyal | 817 | 2.00% | 182,972 | 0.97% |
| New | 722 | 1.00% | 28,106 | 0.15% |

**Takeaway:** **74%** of customers are Lost, yet they contributed **46.96%** of revenue, so most of the value built up so far has gone inactive. Champions are only **10%** of customers but drive **45.60%** of revenue. The small At Risk group (2% of customers) holds **5.28%** of revenue and is a natural win-back target.

### Acquisition channel analysis

| Channel | Users acquired | Buyer conversion | Revenue per acquired user | AOV | Repeat purchase rate | User share | Revenue share |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Referral | 7,126 | 57.7% | 488.89 | 60.83 | 63.6% | 7.9% | 18.4% |
| Email | 6,918 | 57.0% | 431.80 | 58.34 | 61.5% | 7.7% | 15.8% |
| Direct | 10,328 | 51.0% | 274.62 | 56.45 | 54.3% | 11.5% | 15.0% |
| Organic Search | 23,642 | 46.7% | 251.23 | 55.02 | 53.5% | 26.3% | 31.4% |
| Unknown | 1,073 | 41.0% | 192.43 | 55.08 | 52.3% | 1.2% | 1.1% |
| Paid Search | 18,219 | 37.8% | 107.58 | 48.53 | 42.4% | 20.2% | 10.4% |
| Affiliate | 5,701 | 36.0% | 79.48 | 43.71 | 39.6% | 6.3% | 2.4% |
| Social Media | 16,993 | 30.9% | 61.30 | 44.08 | 37.9% | 18.9% | 5.5% |

**Takeaway:** channel volume and channel value are very different things. Referral and Email convert best and earn the most per acquired user, with Referral earning about **8x** more per user than Social Media. Paid Search, Social Media and Affiliate together bring **45.5%** of users but only **18.3%** of revenue.

### Statistical testing

| # | Question | Test | Result |
| --- | --- | --- | --- |
| 1 | Does conversion differ across acquisition channels? | Chi-square test of independence | Significant (p < 0.05) |
| 2 | Does average order value differ across channels? | One-way ANOVA + Tukey HSD | Significant: F = 835.55, p < 0.05. **25 of 28** channel pairs differ; the exceptions are Affiliate vs Social Media, Direct vs Unknown and Organic Search vs Unknown |
| 3 | Is repeat purchase behavior linked to device type? | Chi-square test of independence | Significant: χ² = 473.73, p < 0.05 |
| 4 | Does conversion differ between Organic Search and Paid Search? | Two-proportion z-test | Significant: z = 18.40, p < 0.05 (Organic Search converts higher) |

A significant result shows that groups differ. It does not by itself prove that a channel, device or product change *caused* the difference.

Remaining A/B tests (such as the effect of the July 2025 onboarding update and the February 2026 one-page mobile checkout) are in progress.

---

## Tech Stack

| Area | Tools |
| --- | --- |
| Data cleaning & EDA | Python (pandas, matplotlib, seaborn) |
| Database & analysis | PostgreSQL (joins, CTEs, window functions), SQLAlchemy / psycopg2 |
| Statistical testing | Python (SciPy, statsmodels) |
| Dashboard | Power BI (planned) |
| Version control | Git, GitHub |

---

## Coming Next

- [ ] Finish the remaining A/B tests
- [ ] Build the four-page Power BI dashboard (Business Overview, Cohort Analysis, Funnel Analysis, RFM Analysis)
- [ ] Add dashboard screenshots to this README
- [ ] Write the summary of findings with recommended actions per customer segment

---

## Author

**Pranay Jha**, Fresher Data Analyst
[LinkedIn](https://www.linkedin.com/in/pranay-jha-6582a937b) · [GitHub](https://github.com/Pranay-256) · pranayjha34@gmail.com
