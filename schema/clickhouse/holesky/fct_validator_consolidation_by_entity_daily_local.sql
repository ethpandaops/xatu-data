CREATE TABLE holesky.fct_validator_consolidation_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `entity` String COMMENT 'Entity of the validator the stake left, from dim_node as it is today, or unknown' CODEC(ZSTD(1)),
    `consolidated_count` UInt32 COMMENT 'Consolidations the queue processed during the day whose source had 0x01 credentials' CODEC(ZSTD(1)),
    `consolidated_effective_balance` UInt64 COMMENT 'Effective balance those sources moved onto 0x02 targets, in Gwei, excluding slashed sources' CODEC(ZSTD(1)),
    `merged_count` UInt32 COMMENT 'Consolidations the queue processed during the day whose source already had 0x02 credentials' CODEC(ZSTD(1)),
    `merged_effective_balance` UInt64 COMMENT 'Effective balance those sources merged into other 0x02 validators, in Gwei, excluding slashed sources' CODEC(ZSTD(1)),
    `switched_count` UInt32 COMMENT 'Validators that switched to 0x02 credentials in a block of the day' CODEC(ZSTD(1)),
    `switched_effective_balance` UInt64 COMMENT 'Effective balance of those validators in the epoch they switched, in Gwei' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_consolidation_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, entity)
SETTINGS index_granularity = 8192
COMMENT 'Stake each entity moved onto 0x02 credentials each day, by the entity of the validator it left: consolidations from 0x01 sources, merges of 0x02 sources, and switches'
