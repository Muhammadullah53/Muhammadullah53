-- Procurement review analytics | Synthetic example for SQL Server and SQLite
-- Each interval is half-open [start_min, end_min), in minutes after 09:00.
-- Run as one statement. No permanent tables or client data are used.
-- A request may have parallel reviews. Review effort can exceed elapsed time.
-- Only completed, positive-length intervals contribute to the time measures.

;WITH reviews (request_id, review_id, start_min, end_min) AS (
    SELECT 'PR-042', 1, 0, 120
    UNION ALL SELECT 'PR-042', 2, 180, 240
    UNION ALL SELECT 'PR-042', 3, 360, 540
    -- Nested and overlapping intervals. Review 3 overlaps review 1, not 2.
    UNION ALL SELECT 'PR-043', 1, 0, 180
    UNION ALL SELECT 'PR-043', 2, 30, 60
    UNION ALL SELECT 'PR-043', 3, 120, 240
    -- Adjacent intervals, an open review and a reversed interval.
    UNION ALL SELECT 'PR-044', 1, 0, 60
    UNION ALL SELECT 'PR-044', 2, 60, 120
    UNION ALL SELECT 'PR-044', 3, 120, NULL
    UNION ALL SELECT 'PR-044', 4, 200, 170
    -- An open-only request must stay visible with no measured duration.
    UNION ALL SELECT 'PR-045', 1, 0, NULL
),
quality AS (
    SELECT request_id,
           SUM(CASE WHEN end_min IS NULL THEN 1 ELSE 0 END) AS open_reviews,
           SUM(CASE WHEN end_min <= start_min THEN 1 ELSE 0 END) AS invalid_reviews
    FROM reviews
    GROUP BY request_id
),
ordered AS (
    SELECT request_id, review_id, start_min, end_min,
           MAX(end_min) OVER (
               PARTITION BY request_id
               ORDER BY start_min, end_min, review_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
           ) AS prior_max_end
    FROM reviews
    WHERE end_min > start_min
),
coverage AS (
    SELECT request_id, start_min, end_min,
           CASE
             WHEN prior_max_end IS NULL OR start_min >= prior_max_end THEN end_min - start_min
             WHEN end_min > prior_max_end THEN end_min - prior_max_end
             ELSE 0
           END AS new_minutes
    FROM ordered
),
totals AS (
    SELECT request_id,
           COUNT(*) AS completed_reviews,
           SUM(end_min - start_min) AS effort_min,
           SUM(new_minutes) AS covered_min,
           MAX(end_min) - MIN(start_min) AS span_min
    FROM coverage
    GROUP BY request_id
)
SELECT q.request_id, COALESCE(t.completed_reviews, 0) AS completed_reviews,
       q.open_reviews, q.invalid_reviews, t.effort_min, t.covered_min,
       t.span_min - t.covered_min AS gap_min, t.span_min
FROM quality AS q
LEFT JOIN totals AS t ON t.request_id = q.request_id
ORDER BY q.request_id;

-- Expected rows (all durations in minutes)
-- request  completed  open  invalid  effort  covered  gap   span
-- PR-042       3        0      0       360      360    180   540
-- PR-043       3        0      0       330      240      0   240
-- PR-044       2        1      1       120      120      0   120
-- PR-045       0        1      0      NULL     NULL   NULL  NULL
-- A gap is time outside completed reviews, not automatically requester delay.
-- Assign a cause only when event history supports it.
