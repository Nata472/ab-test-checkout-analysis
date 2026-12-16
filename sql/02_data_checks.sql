-- check 1: duplicate users in assignments (expect 0 rows)
SELECT user_id, COUNT(*) AS n
FROM ab_assignments
GROUP BY user_id
HAVING COUNT(*) > 1;

-- check 2: nulls in key session columns (expect all 0)
SELECT
    COUNT(*) FILTER (WHERE user_id IS NULL)          AS null_user,
    COUNT(*) FILTER (WHERE session_date IS NULL)     AS null_date,
    COUNT(*) FILTER (WHERE device IS NULL)           AS null_device,
    COUNT(*) FILTER (WHERE traffic_source IS NULL)   AS null_source,
    COUNT(*) FILTER (WHERE checkout_variant IS NULL) AS null_variant,
    COUNT(*) FILTER (WHERE purchased IS NULL)        AS null_purchased
FROM sessions;

-- check 3: session users missing from assignments (expect 0)
SELECT COUNT(DISTINCT s.user_id) AS orphan_users
FROM sessions s
LEFT JOIN ab_assignments a ON s.user_id = a.user_id
WHERE a.user_id IS NULL;

-- check 4: users with sessions in both variants (expect 0 rows)
SELECT user_id
FROM sessions
GROUP BY user_id
HAVING COUNT(DISTINCT checkout_variant) > 1;

-- check 5: session variant differs from assigned variant (expect 0)
SELECT COUNT(*) AS mismatches
FROM sessions s
JOIN ab_assignments a ON s.user_id = a.user_id
WHERE s.checkout_variant <> a.variant;


-- check 6: sessions dated before the user's assignment (expect 0)
SELECT COUNT(*) AS early_sessions
FROM sessions s
JOIN ab_assignments a ON s.user_id = a.user_id
WHERE s.session_date < a.assigned_date;


-- check 7: funnel/revenue logic errors (expect all 0)
SELECT
    COUNT(*) FILTER (WHERE purchased = 1 AND started_checkout = 0)           AS purchase_no_checkout,
    COUNT(*) FILTER (WHERE purchased = 0 AND revenue > 0)                    AS revenue_no_purchase,
    COUNT(*) FILTER (WHERE purchased = 1 AND (revenue IS NULL OR revenue = 0)) AS purchase_no_revenue
FROM sessions;


-- check 8: duplicate session ids (expect 0 rows)
SELECT session_id, COUNT(*) AS n
FROM sessions
GROUP BY session_id
HAVING COUNT(*) > 1;


-- check 9: funnel steps out of order (expect all 0)
SELECT
    COUNT(*) FILTER (WHERE added_to_cart = 1 AND viewed_product = 0)    AS cart_no_view,
    COUNT(*) FILTER (WHERE started_checkout = 1 AND added_to_cart = 0)  AS checkout_no_cart,
    COUNT(*) FILTER (WHERE purchased = 1 AND started_checkout = 0)      AS purchase_no_checkout
FROM sessions;


-- check 10a: distinct values in category columns
SELECT 'device' AS col, device AS value, COUNT(*) AS n FROM sessions GROUP BY device
UNION ALL
SELECT 'traffic_source', traffic_source, COUNT(*) FROM sessions GROUP BY traffic_source
UNION ALL
SELECT 'variant', variant, COUNT(*) FROM ab_assignments GROUP BY variant
ORDER BY col, value;

-- check 11: users with more than one device or traffic source (shows counts)
SELECT
    COUNT(*) FILTER (WHERE n_device > 1) AS multi_device_users,
    COUNT(*) FILTER (WHERE n_source > 1) AS multi_source_users
FROM (
    SELECT user_id,
           COUNT(DISTINCT device)         AS n_device,
           COUNT(DISTINCT traffic_source) AS n_source
    FROM sessions
    GROUP BY user_id
) t;

-- check 10b: ranges of numeric and date columns
SELECT
    MIN(session_date)  AS first_date,
    MAX(session_date)  AS last_date,
    MIN(duration_sec)  AS min_duration,
    MAX(duration_sec)  AS max_duration,
    MIN(revenue) FILTER (WHERE purchased = 1) AS min_revenue,
    MAX(revenue) FILTER (WHERE purchased = 1) AS max_revenue
FROM sessions;
