-- Snapshot cutoff is exclusive. D7 is NULL until that UTC day is complete.
WITH toDate('2026-09-10') AS observed_until,
events AS (
 SELECT * FROM VALUES('id String, event String, time DateTime64(3, \'UTC\')',
  ('u1','signup','2026-09-01 23:59:00'),
  ('u1','session','2026-09-02 00:01:00'),
  ('u1','session','2026-09-02 12:00:00'),
  ('u1','session','2026-09-08 12:00:00'),
  ('u2','signup','2026-09-01 10:00:00'),
  ('u3','signup','2026-09-08 10:00:00'),
  ('u3','session','2026-09-09 10:00:00'),
  ('u3','session','2026-09-15 10:00:00')
 )
), cohorts AS (
 SELECT id, min(toDate(time, 'UTC')) AS cohort_day
 FROM events WHERE event='signup' AND toDate(time, 'UTC') < observed_until GROUP BY id
), activity AS (
 SELECT DISTINCT id, toDate(time, 'UTC') AS active_day FROM events
 WHERE event='session' AND toDate(time, 'UTC') < observed_until
), per_user AS (
 SELECT c.id, c.cohort_day,
 groupUniqArray(dateDiff('day', c.cohort_day, a.active_day)) AS offsets
 FROM cohorts c LEFT JOIN activity a USING (id) GROUP BY c.id, c.cohort_day
)
SELECT cohort_day, count() AS cohort_size,
 countIf(has(offsets, 1)) AS d1_users,
 if(cohort_day + 7 < observed_until, toNullable(countIf(has(offsets,7))), NULL) AS d7_users
FROM per_user GROUP BY cohort_day ORDER BY cohort_day;
