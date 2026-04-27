-- ============================================================
-- UTK Enrollment Trends Analysis
-- 01_schema.sql — Table definitions and views
-- Data source: UTK Orange Report (data.utk.edu)
-- ============================================================

-- Drop tables if re-running
DROP TABLE IF EXISTS transfer_enrollment CASCADE;
DROP TABLE IF EXISTS first_year_enrollment CASCADE;
DROP TABLE IF EXISTS enrollment_totals CASCADE;

-- ------------------------------------------------------------
-- Total undergraduate enrollment by term
-- ------------------------------------------------------------
CREATE TABLE enrollment_totals (
    term               VARCHAR(20) PRIMARY KEY,  -- e.g. 'Fall 2024'
    term_year          INT NOT NULL,
    total_headcount    INT NOT NULL,
    in_state           INT NOT NULL,
    out_of_state       INT NOT NULL,
    international      INT NOT NULL,
    minority           INT NOT NULL,             -- Students of Color (SOC)
    urm                INT NOT NULL,             -- Underrepresented Minorities
    CONSTRAINT chk_headcount CHECK (
        in_state + out_of_state + international <= total_headcount + 10
    )
);

COMMENT ON TABLE enrollment_totals IS
    'Total UG headcount enrollment from the UTK Orange Report, Fall 2020–2024.';
COMMENT ON COLUMN enrollment_totals.minority IS
    'Students of Color (SOC): excludes White, Unknown, and International.';
COMMENT ON COLUMN enrollment_totals.urm IS
    'Underrepresented Minorities: excludes Asian, Native Hawaiian/Pacific Islander, White, Unknown, and International.';

-- ------------------------------------------------------------
-- New first-year (freshman) enrollment by term
-- ------------------------------------------------------------
CREATE TABLE first_year_enrollment (
    term               VARCHAR(20) PRIMARY KEY,
    term_year          INT NOT NULL,
    headcount          INT NOT NULL,
    in_state           INT NOT NULL,
    out_of_state       INT NOT NULL,
    international      INT NOT NULL,
    minority           INT NOT NULL,
    avg_hs_gpa         NUMERIC(4, 2) NOT NULL,
    pct_above_4_gpa    NUMERIC(5, 1),            -- % with HS GPA > 4.0
    avg_act            NUMERIC(4, 1) NOT NULL,
    avg_sat            INT NOT NULL
);

COMMENT ON TABLE first_year_enrollment IS
    'New first-year (freshman) enrollment statistics from the UTK Orange Report.';

-- ------------------------------------------------------------
-- Transfer student enrollment by term
-- ------------------------------------------------------------
CREATE TABLE transfer_enrollment (
    term               VARCHAR(20) PRIMARY KEY,
    term_year          INT NOT NULL,
    headcount          INT NOT NULL,
    in_state           INT NOT NULL,
    out_of_state       INT NOT NULL,
    international      INT NOT NULL,
    minority           INT NOT NULL,
    avg_transfer_gpa   NUMERIC(4, 2) NOT NULL
);

COMMENT ON TABLE transfer_enrollment IS
    'New undergraduate transfer enrollment statistics from the UTK Orange Report.';

-- ============================================================
-- VIEWS
-- ============================================================

-- Consolidated view: all three enrollment types side by side
CREATE OR REPLACE VIEW v_enrollment_summary AS
SELECT
    e.term,
    e.term_year,
    e.total_headcount                                      AS total_ug,
    f.headcount                                            AS new_freshmen,
    t.headcount                                            AS new_transfers,
    ROUND(e.out_of_state * 100.0 / e.total_headcount, 1)  AS pct_out_of_state,
    ROUND(e.urm * 100.0 / e.total_headcount, 1)           AS pct_urm,
    f.avg_hs_gpa,
    f.avg_act,
    f.avg_sat,
    t.avg_transfer_gpa
FROM enrollment_totals e
JOIN first_year_enrollment f USING (term)
JOIN transfer_enrollment   t USING (term)
ORDER BY e.term_year;

COMMENT ON VIEW v_enrollment_summary IS
    'One-row-per-term summary joining all three enrollment tables.';

-- Year-over-year growth view using window functions
CREATE OR REPLACE VIEW v_yoy_growth AS
SELECT
    term,
    term_year,
    total_headcount,
    LAG(total_headcount) OVER (ORDER BY term_year)        AS prev_year_headcount,
    total_headcount
        - LAG(total_headcount) OVER (ORDER BY term_year)  AS headcount_change,
    ROUND(
        (total_headcount - LAG(total_headcount) OVER (ORDER BY term_year))
        * 100.0
        / NULLIF(LAG(total_headcount) OVER (ORDER BY term_year), 0),
        1
    )                                                      AS pct_growth
FROM enrollment_totals
ORDER BY term_year;

COMMENT ON VIEW v_yoy_growth IS
    'Year-over-year enrollment change and growth rate using LAG() window function.';
