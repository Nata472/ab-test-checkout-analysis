-- user-level table: one row per assigned user, first-touch device/source
CREATE TABLE user_level AS
WITH first_session AS (
    -- each user's first session (ties broken by session_id)
    SELECT DISTINCT ON (user_id)
           user_id,
           session_date AS first_session_date,
           device,
           traffic_source
    FROM sessions
    ORDER BY user_id, session_date, session_id
),
agg AS (
    -- roll all sessions up to the user
    SELECT user_id,
           COUNT(*)                        AS n_sessions,
           MAX(viewed_product)             AS viewed_product,
           MAX(added_to_cart)              AS added_to_cart,
           MAX(started_checkout)           AS started_checkout,
           MAX(purchased)                  AS converted,
           COALESCE(SUM(revenue), 0)       AS revenue,
           ROUND(AVG(duration_sec), 1)     AS avg_duration_sec
    FROM sessions
    GROUP BY user_id
)
SELECT a.user_id,
       a.variant,
       a.assigned_date,
       f.first_session_date,
       f.device,
       f.traffic_source,
       g.n_sessions,
       g.viewed_product,
       g.added_to_cart,
       g.started_checkout,
       g.converted,
       g.revenue,
       g.avg_duration_sec
FROM ab_assignments a
LEFT JOIN first_session f ON a.user_id = f.user_id
LEFT JOIN agg g           ON a.user_id = g.user_id;

-- verify user_level: rows, users with no sessions, totals vs sessions table
SELECT
    COUNT(*)                                  AS users,
    COUNT(*) FILTER (WHERE n_sessions IS NULL) AS users_no_sessions,
    SUM(n_sessions)                           AS total_sessions,
    SUM(converted)                            AS converted_users,
    SUM(revenue)                              AS total_revenue
FROM user_level;

-- check 12: total revenue in sessions should equal user_level (expect 92133.04)
SELECT SUM(revenue) FROM sessions;

-- add purchase count per user (needed for AOV)
ALTER TABLE user_level ADD COLUMN n_purchases INTEGER;

UPDATE user_level u
SET n_purchases = s.p
FROM (
    SELECT user_id, SUM(purchased) AS p
    FROM sessions
    GROUP BY user_id
) s
WHERE u.user_id = s.user_id;

-- check 13: total purchases should match purchased sessions (expect two equal numbers)
SELECT SUM(n_purchases) AS in_user_level,
       (SELECT SUM(purchased) FROM sessions) AS in_sessions
FROM user_level;

