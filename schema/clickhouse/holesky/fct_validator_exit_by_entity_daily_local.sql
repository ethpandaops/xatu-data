CREATE TABLE holesky.fct_validator_exit_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) of the blocks that included the exits' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` String COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `voluntary_exit_count` UInt32 COMMENT 'Validators whose exit a signed voluntary exit started' CODEC(ZSTD(1)),
    `voluntary_exit_effective_balance` UInt64 COMMENT 'Their effective balance in Gwei in the epoch of the block' CODEC(ZSTD(1)),
    `exit_request_count` UInt32 COMMENT 'Validators whose exit a request from their withdrawal address started' CODEC(ZSTD(1)),
    `exit_request_effective_balance` UInt64 COMMENT 'Their effective balance in Gwei in the epoch of the block' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_exit_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, organisation, operator_organisation)
SETTINGS index_granularity = 8192
COMMENT 'Validators that started to exit each day and their stake, by organisation and operator organisation, split by how the exit was started. Consolidation sources and slashed validators are not counted. An entity a recount drops keeps a row of zeros. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
