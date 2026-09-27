WITH events AS (
  SELECT * FROM VALUES(
    'distinct_id String, event String, time DateTime64(3)',
    ('u1','SignUp',     '2026-09-01 09:00:00.000'),
    ('u1','SessionStart','2026-09-02 08:00:00.000'),
    ('u1','SessionStart','2026-09-08 08:00:00.000'),
    ('u2','SignUp',     '2026-09-01 10:00:00.000'),
    ('u2','SessionStart','2026-09-02 11:00:00.000'),
    ('u3','SignUp',     '2026-09-02 10:00:00.000')
  )
), cohorts AS (
  SELECT distinct_id, min(toDate(time)) AS cohort_day
  FROM events WHERE event='SignUp' GROUP BY distinct_id
), activity AS (
  SELECT DISTINCT distinct_id, toDate(time) AS active_day
  FROM events WHERE event='SessionStart'
)
SELECT cohort_day,
  count() AS cohort_size,
  countIf(has(days, 1)) AS day_1_users,
  countIf(has(days, 7)) AS day_7_users,
  round(100 * day_1_users / cohort_size, 2) AS day_1_pct,
  round(100 * day_7_users / cohort_size, 2) AS day_7_pct
FROM (
  SELECT c.distinct_id, c.cohort_day,
    groupUniqArray(dateDiff('day', c.cohort_day, a.active_day)) AS days
  FROM cohorts c LEFT JOIN activity a USING (distinct_id)
  GROUP BY c.distinct_id, c.cohort_day
)
GROUP BY cohort_day ORDER BY cohort_day;
