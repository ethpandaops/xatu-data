CREATE TABLE holesky.fct_execution_gas_dimension_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `block_count` UInt32 COMMENT 'Blocks in the period' CODEC(ZSTD(1)),
    `no_split_block_count` UInt32 COMMENT 'Blocks whose transactions reported no EIP-8037 gas split. When it equals block_count, the utilisation and state figures are 0 for want of data, not measured zeros' CODEC(ZSTD(1)),
    `state_bottleneck_block_count` UInt32 COMMENT 'Blocks whose state gas exceeded their execution gas, so state set gas_used and the base fee' CODEC(ZSTD(1)),
    `incomplete_split_block_count` UInt32 COMMENT 'Blocks where some transactions had no gas split, so their sums are short' CODEC(ZSTD(1)),
    `unreconciled_block_count` UInt32 COMMENT 'Blocks with a complete split whose gas_used is not max(execution gas, state gas)' CODEC(ZSTD(1)),
    `avg_gas_limit` UInt64 COMMENT 'Average block gas limit' CODEC(ZSTD(1)),
    `gas_used` UInt64 COMMENT 'Sum of the blocks\\' gas_used, max(execution gas, state gas) per block once split' CODEC(ZSTD(1)),
    `execution_gas_used` UInt64 COMMENT 'Sum of the execution dimension over the blocks, before refunds' CODEC(ZSTD(1)),
    `state_gas_used` UInt64 COMMENT 'Sum of the state dimension over the blocks' CODEC(ZSTD(1)),
    `avg_execution_target_utilisation` Float64 COMMENT 'Average of execution gas / (gas_limit / 2) per block, 1 being at the gas target' CODEC(ZSTD(1)),
    `p50_execution_target_utilisation` Float64 COMMENT 'Median of execution gas / (gas_limit / 2) per block' CODEC(ZSTD(1)),
    `p95_execution_target_utilisation` Float64 COMMENT '95th percentile of execution gas / (gas_limit / 2) per block' CODEC(ZSTD(1)),
    `avg_state_target_utilisation` Float64 COMMENT 'Average of state gas / (gas_limit / 2) per block, 1 being at the gas target' CODEC(ZSTD(1)),
    `p50_state_target_utilisation` Float64 COMMENT 'Median of state gas / (gas_limit / 2) per block' CODEC(ZSTD(1)),
    `p95_state_target_utilisation` Float64 COMMENT '95th percentile of state gas / (gas_limit / 2) per block' CODEC(ZSTD(1)),
    `state_bytes` UInt64 COMMENT 'New state bytes the split blocks paid for: state gas / 1530, the EIP-8037 cost per state byte' CODEC(ZSTD(1)),
    `annualised_state_bytes` UInt64 COMMENT 'Average state bytes of a split block x the day\\'s blocks x a year over the day\\'s elapsed time: the yearly state growth at the split blocks\\' rate. EIP-8037 derived its cost per state byte for 120 GiB a year' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_gas_dimension_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily EIP-8037 execution and state gas against the gas target, and the state growth paid for against the 120 GiB a year target'
