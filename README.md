# Checkout A/B Test Analysis

Does a new one-page checkout increase purchases? Analysis of an e-commerce A/B test using SQL (Postgres), Excel, and Tableau.

Dataset: Orion Shop Experiments (orionstats.com/datasets/shop), synthetic data for a fictional online shop. Not included in this repo.

## Summary

**Recommendation: ship variant B.** The one-page checkout increased user conversion from 10.0% to 11.1% (+1.14 pts, +11.4% relative, p = 0.024) and revenue per user from $5.76 to $6.66 (+$0.90, p = 0.012). Estimated extra revenue: about $13.3k over the two-month test traffic (range $2.9k to $23.7k).

## Dashboard

[View on Tableau Public](https://public.tableau.com/app/profile/nata.ananidze/viz/checkout_ab_testing/Dashboard1)

![Dashboard](checkout_dashboard.PNG)

## 1. Context

A fictional online shop ran a two-month A/B test (Sep 1 to Oct 31, 2025).

- A (control): existing checkout
- B (treatment): new one-page checkout

## 2. Hypothesis

- H0: B has the same purchase conversion rate as A.
- H1: B has a different purchase conversion rate than A.

## 3. Metrics

- Primary: user conversion rate (share of users with at least one purchase)
- Secondary: revenue per user, average order value, funnel step rates
- Guardrail: session duration (planned, not analyzed)

## 4. Unit of Analysis

User, not session. Users were assigned to variants and some have multiple sessions. Device and traffic source use each user's first session.

## 5. Decision Rule

Ship B if conversion is significantly higher (p < 0.05) and revenue per user does not get worse.

## 6. Data Quality Notes

All checks passed. No cleaning needed.

- No duplicate users or sessions, no nulls in key columns
- No users in both variants; session labels match assignments
- No sessions before assignment date
- Funnel order and revenue logic consistent
- Category values clean; dates and ranges plausible
- SRM check passed (A: 7,393 users, B: 7,437 users, chi-square p = 0.72)
- 5,973 users used more than one device and 8,134 more than one traffic source, so first-touch was used

## 7. Results

### Conversion

| | A | B |
|---|---|---|
| Users | 7,393 | 7,437 |
| Converted | 737 | 826 |
| Conversion rate | 10.0% | 11.1% |

Difference: +1.14 pts (95% CI: +0.15 to +2.13 pts), relative lift +11.4%, z = 2.26, p = 0.024.

**Revenue per user:** A $5.76, B $6.66. Difference +$0.90 (95% CI: +$0.20 to +$1.60), p = 0.012.

**Average order value:** A $55.48, B $57.59 (+3.8%). Not tested for significance.

**Funnel:** early steps are identical (viewed product 80% vs 80%, added to cart 35% vs 35%). The gain is at the last step: checkout to purchase, 60% (A) vs 66% (B).

### Segments (directional, not significance-tested)

- Device: mobile +1.3 pts, tablet +4.2 pts (small sample), desktop flat
- Traffic source: email +2.6, paid search +2.6, social +1.1, organic +0.3, direct -0.5
- B does not clearly hurt any segment

**Over time:** weekly cohorts show no novelty effect; B's lead holds through the test.

## 8. Recommendation

Ship B. It significantly improves both conversion and revenue per user, the funnel shows where it works (fewer drop-offs at checkout), and no segment is clearly hurt.

Expected impact: about $13.3k extra revenue per two months of similar traffic (range $2.9k to $23.7k).

### Risks and limitations

- The lower CI bound is small, so the true lift could be modest
- Segment and weekly cuts are directional only
- AOV difference not tested
- Later cohorts had less time to convert before the data ended
- Synthetic data

**Next steps:** roll out B gradually and monitor conversion and revenue per user after launch.

## Repository contents

- `sql/01_create_tables.sql`: creates the tables
- `sql/02_data_checks.sql`: data quality checks
- `sql/03_user_level_table.sql`: builds the user-level table
- `ab_test_analysis.xlsx`: z-test, confidence intervals, funnel, segments, business impact
- `checkout_dashboard.PNG`: dashboard screenshot
