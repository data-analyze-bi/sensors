-- Synthetic data only. No server, credentials, production tables or writes.
WITH events AS (
 SELECT * FROM VALUES('id String, event String, time DateTime64(3, \'UTC\')',
  ('boundary','view','2026-09-01 00:00:00'),
  ('boundary','cart','2026-09-01 00:30:00'),
  ('boundary','pay','2026-09-01 01:00:00'),
  ('outside','view','2026-09-01 00:00:00'),
  ('outside','cart','2026-09-01 00:30:00'),
  ('outside','pay','2026-09-01 01:00:01'),
  ('duplicate','view','2026-09-01 00:00:00'),
  ('duplicate','cart','2026-09-01 00:01:00'),
  ('duplicate','cart','2026-09-01 00:01:00'),
  ('duplicate','pay','2026-09-01 00:02:00'),
  ('unordered_input','pay','2026-09-01 00:02:00'),
  ('unordered_input','view','2026-09-01 00:00:00'),
  ('unordered_input','cart','2026-09-01 00:01:00'),
  ('wrong_order','cart','2026-09-01 00:00:00'),
  ('wrong_order','view','2026-09-01 00:01:00'),
  ('wrong_order','pay','2026-09-01 00:02:00')
 )
)
SELECT id, windowFunnel(3600)(toDateTime(time, 'UTC'), event='view', event='cart', event='pay') AS level
FROM events GROUP BY id ORDER BY id;
