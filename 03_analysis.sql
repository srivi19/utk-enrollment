-- ============================================================
-- UTK Enrollment Trends Analysis
-- 03_analysis.sql — Analytical queries with business insights
-- ============================================================


-- ============================================================
-- QUERY 1: Enrollment Growth Overview
-- How fast is total UG enrollment growing year over year?
-- ============================================================
SELECT
    term,
    total_headcount,
    headcount_change,
    COALESCE(pct_growth::TEXT || '%', 'baseline') AS yoy_growth
FROM v_yoy_growth;

/*
INSIGHT: UTK grew from 24,254 to 30,564 students — a 26% increase in 4 years.
The biggest single-year jump was Fall 2022 (+2,172 students, +8.7%),
likely reflecting post-pandemic rebound and growing out-of-state recruitment.
*/


-- ============================================================
-- QUERY 2: The Out-of-State Shift
-- UTK is becoming significantly less of a state school.
-- ============================================================
SELECT
    term,
    in_state,
    out_of_state,
    ROUND(in_state       * 100.0 / total_headcount, 1) AS pct_in_state,
    ROUND(out_of_state   * 100.0 / total_headcount, 1) AS pct_out_of_state,
    ROUND(international  * 100.0 / total_headcount, 1) AS pct_international
FROM enrollment_totals
ORDER BY term_year;

/*
INSIGHT: Out-of-state share nearly doubled — from 21.1% (Fall 2020)
to 35.6% (Fall 2024) — while in-state share dropped from 78% to 63%.
In raw numbers, out-of-state enrollment more than doubled (+5,764 students).
*/


-- ============================================================
-- QUERY 3: Freshman Academic Profile Trends
-- Is the incoming class getting stronger academically?
-- ============================================================
SELECT
    term,
    avg_hs_gpa,
    pct_above_4_gpa                                    AS pct_above_4_gpa,
    avg_act,
    avg_sat,
    -- Rank each year by GPA (1 = highest)
    RANK() OVER (ORDER BY avg_hs_gpa DESC)             AS gpa_rank,
    RANK() OVER (ORDER BY avg_sat DESC)                AS sat_rank
FROM first_year_enrollment
ORDER BY term_year;

/*
INSIGHT: Average HS GPA rose from 3.93 to 4.17, and the share of students
with a GPA above 4.0 jumped from 51.5% to 72.1% — a clear upward selectivity trend.
SAT scores also climbed from 1218 to 1283. UTK is attracting a stronger academic profile.
*/


-- ============================================================
-- QUERY 4: Diversity Trends (URM)
-- Are underrepresented minority students growing in absolute
-- AND relative terms?
-- ============================================================
WITH urm_trend AS (
    SELECT
        term,
        term_year,
        urm,
        total_headcount,
        ROUND(urm * 100.0 / total_headcount, 1)             AS pct_urm,
        LAG(urm) OVER (ORDER BY term_year)                  AS prev_urm,
        urm - LAG(urm) OVER (ORDER BY term_year)            AS urm_change
    FROM enrollment_totals
)
SELECT
    term,
    urm,
    pct_urm,
    urm_change,
    CASE
        WHEN pct_urm > LAG(pct_urm) OVER (ORDER BY term_year) THEN '▲ improving'
        WHEN pct_urm < LAG(pct_urm) OVER (ORDER BY term_year) THEN '▼ declining'
        ELSE '— flat'
    END AS relative_trend
FROM urm_trend
ORDER BY term_year;

/*
INSIGHT: URM headcount has grown every year (+1,220 students over 4 years).
As a percentage of enrollment, URM dipped slightly from 2021–2023 as overall
growth outpaced diversity gains, but rebounded to 16.3% in Fall 2024 —
the highest in this dataset.
*/


-- ============================================================
-- QUERY 5: Freshman vs. Transfer Comparison
-- How does the composition of new students differ?
-- ============================================================
SELECT
    f.term,
    f.headcount                                            AS freshmen,
    t.headcount                                            AS transfers,
    ROUND(f.headcount * 100.0 / (f.headcount + t.headcount), 1) AS pct_freshmen,
    ROUND(t.headcount * 100.0 / (f.headcount + t.headcount), 1) AS pct_transfers,
    ROUND(f.avg_hs_gpa, 2)                                AS freshman_gpa,
    ROUND(t.avg_transfer_gpa, 2)                          AS transfer_gpa
FROM first_year_enrollment f
JOIN transfer_enrollment   t USING (term)
ORDER BY f.term_year;

/*
INSIGHT: Freshman intake has grown much faster than transfers (23.4% vs 8.3% over 4 years).
Transfer students consistently arrive with lower GPAs (3.13–3.24) than incoming freshmen (3.93–4.17),
but transfer GPA is also trending upward, suggesting stronger transfer pipeline quality.
*/


-- ============================================================
-- QUERY 6: Freshman Out-of-State Recruitment Volatility
-- The out-of-state freshman pipeline fluctuates significantly.
-- ============================================================
SELECT
    term,
    out_of_state                                           AS oos_freshmen,
    ROUND(out_of_state * 100.0 / headcount, 1)            AS pct_oos,
    LAG(out_of_state) OVER (ORDER BY term_year)            AS prev_oos,
    out_of_state
        - LAG(out_of_state) OVER (ORDER BY term_year)      AS oos_change,
    ROUND(
        (out_of_state - LAG(out_of_state) OVER (ORDER BY term_year))
        * 100.0
        / NULLIF(LAG(out_of_state) OVER (ORDER BY term_year), 0),
        1
    )                                                      AS oos_pct_change
FROM first_year_enrollment
ORDER BY term_year;

/*
INSIGHT: Out-of-state freshman enrollment peaked at 45% in Fall 2022 (3,078 students)
but declined in 2023 and 2024. Despite this, total OOS headcount keeps rising —
meaning prior cohorts are being retained. Monitoring this pipeline is critical
for tuition revenue forecasting.
*/


-- ============================================================
-- QUERY 7: Full Summary Dashboard (v_enrollment_summary view)
-- The one query to rule them all — useful for a quick briefing.
-- ============================================================
SELECT
    term,
    total_ug,
    new_freshmen,
    new_transfers,
    pct_out_of_state  AS "OOS %",
    pct_urm           AS "URM %",
    avg_hs_gpa        AS "Frosh GPA",
    avg_act           AS "Frosh ACT",
    avg_sat           AS "Frosh SAT",
    avg_transfer_gpa  AS "Transfer GPA"
FROM v_enrollment_summary;
