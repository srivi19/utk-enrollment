-- ============================================================
-- UTK Enrollment Trends Analysis
-- 02_seed_data.sql — Orange Report data, Fall 2020–2024
-- Source: https://data.utk.edu/enrollmentmanagement/orange/
-- ============================================================

-- ------------------------------------------------------------
-- enrollment_totals
-- Total undergraduate headcount as of census date each fall
-- ------------------------------------------------------------
INSERT INTO enrollment_totals
    (term, term_year, total_headcount, in_state, out_of_state, international, minority, urm)
VALUES
    ('Fall 2020', 2020, 24254, 18906, 5128,  316, 4612, 3651),
    ('Fall 2021', 2021, 25067, 18452, 6405,  220, 4771, 3809),
    ('Fall 2022', 2022, 27039, 18262, 8561,  216, 5189, 4184),
    ('Fall 2023', 2023, 28883, 18510, 10114, 259, 5422, 4378),
    ('Fall 2024', 2024, 30564, 19383, 10892, 289, 6023, 4871);

-- ------------------------------------------------------------
-- first_year_enrollment
-- New freshman cohort each fall — includes academic profile
-- ------------------------------------------------------------
INSERT INTO first_year_enrollment
    (term, term_year, headcount, in_state, out_of_state, international,
     minority, avg_hs_gpa, pct_above_4_gpa, avg_act, avg_sat)
VALUES
    ('Fall 2020', 2020, 5512, 3828, 1654, 30, 1027, 3.93, 51.5, 27.7, 1218),
    ('Fall 2021', 2021, 5948, 3683, 2228, 37, 1147, 4.05, 59.2, 28.2, 1260),
    ('Fall 2022', 2022, 6846, 3715, 3078, 53, 1253, 4.07, 61.7, 28.1, 1251),
    ('Fall 2023', 2023, 6694, 3859, 2773, 62, 1215, 4.19, 74.4, 27.9, 1266),
    ('Fall 2024', 2024, 6804, 4348, 2409, 47, 1490, 4.17, 72.1, 27.9, 1283);

-- ------------------------------------------------------------
-- transfer_enrollment
-- New undergraduate transfers each fall
-- ------------------------------------------------------------
INSERT INTO transfer_enrollment
    (term, term_year, headcount, in_state, out_of_state, international, minority, avg_transfer_gpa)
VALUES
    ('Fall 2020', 2020, 1479, 1257, 213, 9,  308, 3.13),
    ('Fall 2021', 2021, 1483, 1151, 324, 8,  397, 3.20),
    ('Fall 2022', 2022, 1616, 1182, 424, 10, 316, 3.18),
    ('Fall 2023', 2023, 1559, 1089, 450, 20, 301, 3.21),
    ('Fall 2024', 2024, 1602, 1169, 406, 27, 388, 3.24);

-- Quick sanity check
SELECT 'enrollment_totals' AS tbl, COUNT(*) AS rows FROM enrollment_totals
UNION ALL
SELECT 'first_year_enrollment',   COUNT(*) FROM first_year_enrollment
UNION ALL
SELECT 'transfer_enrollment',     COUNT(*) FROM transfer_enrollment;
