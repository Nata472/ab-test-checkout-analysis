# Checkout A/B Test Analysis

Analysis of an e-commerce A/B test: does a new one-page checkout increase purchases?

**Dataset:** Orion Shop Experiments (orionstats.com/datasets/shop), synthetic data for a fictional online shop.
**Tools:** SQL, Excel, Tableau Public

## 1. Context
A fictional online shop ran a two-month A/B test.
- **A (control):** existing checkout
- **B (treatment):** new one-page checkout

## 2. Hypothesis
- **H0:** B has the same purchase conversion rate as A.
- **H1:** B has a different purchase conversion rate than A.

## 3. Metrics
- **Primary:** user conversion rate (share of users with at least one purchase)
- **Secondary:** revenue per user, average order value, funnel step rates (view, cart, checkout, purchase)
- **Guardrail:** session duration

## 4. Unit of Analysis
User, not session. Users were assigned to variants, and some have multiple sessions.

## 5. Decision Rule
Ship B if conversion is significantly higher (p < 0.05) and guardrail metrics do not get worse.

## 6. Data Quality Notes
All data quality checks passed: no duplicate users or sessions, no nulls, no users in both variants, labels match between tables, no sessions before assignment, and funnel and revenue logic are consistent. No cleaning was needed.

## 7. Results
_To be filled in._

## 8. Recommendation
_To be filled in._

## Project Structure
- `sql/`: data checks and user-level table
- `excel/`: statistical tests
- `dashboard/`: Tableau link and screenshots
