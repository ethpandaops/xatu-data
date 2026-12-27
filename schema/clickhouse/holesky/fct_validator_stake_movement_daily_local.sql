CREATE TABLE holesky.fct_validator_stake_movement_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `active_validator_count` UInt32 COMMENT 'Active validators at the end of the day, exiting and slashed ones included' CODEC(ZSTD(1)),
    `active_effective_balance` UInt64 COMMENT 'Their effective balance in Gwei' CODEC(ZSTD(1)),
    `deposit_amount` UInt64 COMMENT 'Gwei deposited that day, for new validators and top-ups, from fct_validator_operation_daily' CODEC(ZSTD(1)),
    `exit_effective_balance` UInt64 COMMENT 'Effective balance in Gwei of validators that started to exit that day, without consolidation sources and slashed validators' CODEC(ZSTD(1)),
    `requested_consolidation_effective_balance` UInt64 COMMENT 'Effective balance in Gwei of sources under 64 ETH in consolidations asked for that day' CODEC(ZSTD(1)),
    `activated_effective_balances` Array(UInt64) COMMENT 'Effective balance in Gwei at the end of the day of the validators activated that day, then of those activated each of the 14 days before it' CODEC(ZSTD(1)),
    `activated_large_effective_balances` Array(UInt64) COMMENT 'The part of it in validators holding 1,024 ETH or more, in the same order' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_stake_movement_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Active stake at the end of each day, stake deposited, starting to exit and, in validators under 64 ETH, asked to be consolidated that day, and how large the validators activated over the last two weeks have grown. The latest day is still filling'
