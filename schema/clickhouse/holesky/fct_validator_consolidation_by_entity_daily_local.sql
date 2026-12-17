CREATE TABLE holesky.fct_validator_consolidation_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` String COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `entity` String ALIAS organisation COMMENT 'The organisation, under the column name readers used before the attribution roles',
    `consolidated_count` UInt32 COMMENT 'Consolidations the queue processed during the day whose source had 0x01 credentials' CODEC(ZSTD(1)),
    `consolidated_effective_balance` UInt64 COMMENT 'Effective balance those sources moved onto 0x02 targets, in Gwei, excluding slashed sources' CODEC(ZSTD(1)),
    `merged_count` UInt32 COMMENT 'Consolidations the queue processed during the day whose source already had 0x02 credentials' CODEC(ZSTD(1)),
    `merged_effective_balance` UInt64 COMMENT 'Effective balance those sources merged into other 0x02 validators, in Gwei, excluding slashed sources' CODEC(ZSTD(1)),
    `switched_count` UInt32 COMMENT 'Validators that switched to 0x02 credentials in a block of the day' CODEC(ZSTD(1)),
    `switched_effective_balance` UInt64 COMMENT 'Effective balance of those validators in the epoch they switched, in Gwei' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_consolidation_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, organisation, operator_organisation)
SETTINGS index_granularity = 8192
COMMENT 'Stake each organisation moved onto 0x02 credentials each day, by the organisation and operator organisation of the validator it left: consolidations from 0x01 sources, merges of 0x02 sources, and switches. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
