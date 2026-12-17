CREATE TABLE holesky.fct_eigenlayer_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The UTC day' CODEC(DoubleDelta, ZSTD(1)),
    `restaked_validator_count` UInt32 COMMENT 'Validators a pod has proved and not proved fully withdrawn, at the end of the day' CODEC(ZSTD(1)),
    `restaked_balance_gwei` UInt64 COMMENT 'Sum of the latest balance each pod proved for its restaked validators, in gwei. Capped at 32 ETH per validator before checkpoints, and checkpoints emit a balance only when it changed' CODEC(ZSTD(1)),
    `pod_count` UInt32 COMMENT 'EigenPods deployed by the end of the day' CODEC(ZSTD(1)),
    `delegated_staker_count` UInt32 COMMENT 'Stakers delegated to an operator at the end of the day, not counting operators delegated to themselves' CODEC(ZSTD(1)),
    `operator_count` UInt32 COMMENT 'Operators registered by the end of the day' CODEC(ZSTD(1)),
    `slashing_count` UInt32 COMMENT 'OperatorSlashed events during the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_eigenlayer_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'EigenLayer totals at the end of each UTC day: restaked validators and their proven balance, pods, delegated stakers and operators, with the slashings of the day'
