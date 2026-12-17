-- Add a `speed` dimension (ultrabullet / bullet / blitz / rapid / classical /
-- correspondence / unknown) to the aggregates table.
--
-- Speed is derived from the PGN TimeControl header (base + 40 * increment,
-- the same rule Lichess uses), so `speed` is now part of the primary key.
--
-- Existing aggregate rows cannot be split by speed after the fact, so they
-- are NOT converted. Instead the old data is preserved:
--   aggregates  -> renamed to aggregates_legacy (kept as a backup)
--   ingestions  -> copied to ingestions_legacy, then cleared so every dump
--                  is re-ingested into the new aggregates table
--
-- Once you've verified the re-ingested data, you can drop both *_legacy tables.

ALTER TABLE aggregates RENAME TO aggregates_legacy;

CREATE TABLE aggregates (
    month        VARCHAR(7)  NOT NULL,
    eco_group    VARCHAR(16) NOT NULL,
    speed        VARCHAR(16) NOT NULL,
    white_bucket INTEGER     NOT NULL,
    black_bucket INTEGER     NOT NULL,
    games        BIGINT      NOT NULL DEFAULT 0,
    white_wins   BIGINT      NOT NULL DEFAULT 0,
    black_wins   BIGINT      NOT NULL DEFAULT 0,
    draws        BIGINT      NOT NULL DEFAULT 0,
    -- explicit name: in Postgres the renamed table keeps its old
    -- "aggregates_pkey" index, so reusing that name would fail
    CONSTRAINT aggregates_speed_pkey
        PRIMARY KEY (month, eco_group, speed, white_bucket, black_bucket)
);

CREATE TABLE ingestions_legacy AS SELECT * FROM ingestions;

DELETE FROM ingestions;