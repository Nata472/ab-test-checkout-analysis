CREATE TABLE ab_assignments (
    user_id        INTEGER,
    variant        TEXT,
    assigned_date  DATE
);

CREATE TABLE sessions (
    session_id        INTEGER,
    user_id           INTEGER,
    session_date      DATE,
    device            TEXT,
    traffic_source    TEXT,
    checkout_variant  TEXT,
    viewed_product    INTEGER,
    added_to_cart     INTEGER,
    started_checkout  INTEGER,
    purchased         INTEGER,
    revenue           NUMERIC(10,2),
    duration_sec      INTEGER
);
