-- Modes belong in the first (parameter) argument list.
WITH events AS (
 SELECT * FROM VALUES('id String, event String, time DateTime64(3, \'UTC\')',
  ('equal_time','view','2026-09-01 00:00:00'),
  ('equal_time','cart','2026-09-01 00:00:00'),
  ('equal_time','pay','2026-09-01 00:00:00'),
  ('increasing','view','2026-09-01 00:00:00'),
  ('increasing','cart','2026-09-01 00:00:01'),
  ('increasing','pay','2026-09-01 00:00:02')
 )
)
SELECT id, windowFunnel(3600, 'strict_increase')(toDateTime(time, 'UTC'), event='view', event='cart', event='pay') AS level
FROM events GROUP BY id ORDER BY id;
