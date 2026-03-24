# Billing Analytics Pipeline

## 📌 Overview

This project implements a complete analytics pipeline to compute billing metrics under a new pricing model.

Using dbt and DuckDB, raw operational data (accounts, locations, memberships, contracts, shifts, and rests) is transformed into structured, business-ready models that accurately capture:

- Billable locations and employees per account per week  
- Expected weekly revenue under a usage-based pricing model  

The pipeline is designed to be modular, testable, and transparent, with strong emphasis on data quality and correctness.

---

## 🧱 Architecture

The project follows a layered dbt architecture:

- **Source (`src`)** → raw tables  
- **Staging (`stg`)** → cleaned and standardized data  
- **Intermediate (`int`)** → business logic and transformations  
- **Mart (`fct`)** → final, business-ready outputs  


---

## ⚙️ Core Models

### Intermediate Models

- `int_all_schedules` → combines shifts and rests  
- `int_employee_activity_daily` → one row per contract per day  
- `int_employee_activity_weekly` → one row per contract per week  
- `int_billable_employees_weekly` → one row per employee-location-week  
- `int_location_metrics_weekly` → employee counts and location size  

### Mart Models

- `fct_location_revenue_weekly` → pricing applied at location level  
- `fct_account_billing_weekly` → final account-level outputs  

---

## 💰 Pricing Logic

Revenue is calculated per location per week:

- Base price by size:
  - Micro (0–5 employees) → 60  
  - Small (6–39 employees) → 80  
  - Large (40+ employees) → 216  

- Additional employee costs:
  - First 6 employees → included  
  - Employees 7–39 → 4 per employee  
  - Employees 40+ → 2.4 per employee  

Account-level revenue is the sum of location-level revenue.

---

## 🧪 Data Quality & Testing

Over 20 tests were implemented using dbt, including:

- `unique`, `not_null`, `relationships`  
- `accepted_values` for categorical fields  
- Custom tests for business logic validation  

### Key Data Issues Handled

- Missing contract references in shifts/rests  
- Missing membership references in contracts  
- Inconsistent boolean values (`true/false`, `1/0`, `Yes/No`)  
- Inconsistent date and numeric formats  
- Duplicate employees due to multiple contracts  

### Approach

- Invalid records excluded via inner joins  
- Data issues surfaced via warning-level tests  
- Grain enforced to prevent double-counting  

---

## ✅ Validation

Sanity checks were implemented in: analyses/billing_sanity_checks.sql


Validation covers:

- Model grain (no duplication)  
- Aggregation consistency across layers  
- Pricing rule correctness  
- Edge cases (archived locations, nulls, negatives)  

All checks return **0 rows**, confirming correctness.

---

## 📊 Final Outputs

The final model: fct_account_billing_weekly

### Key Metrics

- `billable_locations`  
- `billable_employees`  
- `expected_weekly_revenue`  

### Query

```sql
select
    account_id,
    week_start,
    billable_locations,
    billable_employees,
    expected_weekly_revenue
from {{ ref('fct_account_billing_weekly') }}
order by account_id, week_start


