WITH events AS (
  SELECT * FROM VALUES(
    'distinct_id String, event String, time DateTime64(3)',
    ('u1','ProductView','2026-09-19 10:00:00.000'),
    ('u1','AddToCart', '2026-09-19 10:05:00.000'),
    ('u1','Purchase',  '2026-09-19 10:09:00.000'),
    ('u2','ProductView','2026-09-19 11:00:00.000'),
    ('u2','Purchase',  '2026-09-19 11:03:00.000'),
    ('u3','AddToCart', '2026-09-19 12:00:00.000'),
    ('u3','ProductView','2026-09-19 12:01:00.000')
  )
)
SELECT distinct_id,
  windowFunnel(3600)(
    toDateTime(time),
    event = 'ProductView',
    event = 'AddToCart',
    event = 'Purchase'
  ) AS level
FROM events
GROUP BY distinct_id
ORDER BY distinct_id;
