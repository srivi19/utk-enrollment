# UTK Enrollment Trends Analysis (2020–2024)

A SQL portfolio project analyzing publicly available enrollment data from the
University of Tennessee, Knoxville's Office of Institutional Research and
Strategic Analysis (IRSA).

**Data source:** [UTK Orange Report](https://data.utk.edu/enrollmentmanagement/)
— published by the Division of Enrollment Management.

---

## Project Structure

```
utk_enrollment_project/
├── 01_schema.sql       — Create tables and views
├── 02_seed_data.sql    — Load 5 years of Orange Report data
├── 03_analysis.sql     — Analytical queries with business insights
└── README.md
```

## Setup

```bash
# Create the database
createdb utk_enrollment

# Run scripts in order
psql -d utk_enrollment -f 01_schema.sql
psql -d utk_enrollment -f 02_seed_data.sql
psql -d utk_enrollment -f 03_analysis.sql
```

## Key Questions Answered

1. How fast is total undergraduate enrollment growing?
2. Is UTK becoming more of an out-of-state institution?
3. How has the academic profile (GPA, ACT, SAT) of incoming freshmen changed?
4. Is diversity (URM %) improving in absolute and relative terms?
5. How does transfer student enrollment track vs. first-year enrollment?
6. Which year saw the biggest single-year growth jump?

## Skills Demonstrated

- Schema design with constraints
- Multi-table relational data model
- CTEs (WITH clauses) for readable query chains
- Window functions: LAG(), RANK(), ROUND()
- Calculated fields and percentage metrics
- Aggregations and trend analysis
- Reusable SQL views

---

*Data is publicly available and sourced directly from UTK IRSA publications.*
