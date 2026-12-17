CREATE TABLE sepolia.fct_validator_count_by_entity_by_status_daily
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Start of the day period' CODEC(DoubleDelta, ZSTD(1)),
    `entity` LowCardinality(String) COMMENT 'Organisation from dim_validator_attribution as of the day, unknown when not attributed' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'Validator status (active_ongoing, pending_queued, etc)' CODEC(ZSTD(1)),
    `validator_count` UInt32 COMMENT 'Number of validators with this status for this entity on this day' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'fct_validator_count_by_entity_by_status_daily_local', cityHash64(day_start_date, entity))
COMMENT 'Daily validator count by organisation and status, from canonical_beacon_validators and dim_validator_attribution. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
