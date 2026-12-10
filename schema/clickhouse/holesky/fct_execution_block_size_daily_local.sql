CREATE TABLE holesky.fct_execution_block_size_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `block_count` UInt32 COMMENT 'Blocks with a size' CODEC(ZSTD(1)),
    `total_size` UInt64 COMMENT 'Bytes across the blocks' CODEC(ZSTD(1)),
    `avg_size` UInt64 COMMENT 'Average block size in bytes' CODEC(ZSTD(1)),
    `p50_size` UInt64 COMMENT 'Median block size in bytes' CODEC(ZSTD(1)),
    `p95_size` UInt64 COMMENT '95th percentile block size in bytes' CODEC(ZSTD(1)),
    `max_size` UInt64 COMMENT 'Largest block in bytes' CODEC(ZSTD(1)),
    `max_size_cap_share` Float64 COMMENT 'Largest block / 8,388,608, the EIP-7934 MAX_RLP_BLOCK_SIZE' CODEC(ZSTD(1)),
    `bytes_per_mgas` Float64 COMMENT 'Bytes per million gas used' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_block_size_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily RLP size of execution blocks against the EIP-7934 cap'
