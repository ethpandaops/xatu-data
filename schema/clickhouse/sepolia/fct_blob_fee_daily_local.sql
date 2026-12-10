CREATE TABLE sepolia.fct_blob_fee_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `block_count` UInt32 COMMENT 'Blocks with blob transactions' CODEC(ZSTD(1)),
    `below_reserve_block_count` UInt32 COMMENT 'Blocks with blob transactions whose blob base fee was below the EIP-7918 reserve price' CODEC(ZSTD(1)),
    `blob_transaction_count` UInt32 COMMENT 'Blob transactions' CODEC(ZSTD(1)),
    `blob_count` UInt64 COMMENT 'Blobs' CODEC(ZSTD(1)),
    `sender_count` UInt32 COMMENT 'Distinct blob senders' CODEC(ZSTD(1)),
    `min_blob_gas_price` UInt64 COMMENT 'Lowest blob gas price paid, in wei' CODEC(ZSTD(1)),
    `p50_blob_gas_price` UInt64 COMMENT 'Median blob gas price paid per transaction, in wei' CODEC(ZSTD(1)),
    `p95_blob_gas_price` UInt64 COMMENT '95th percentile blob gas price paid per transaction, in wei' CODEC(ZSTD(1)),
    `max_blob_gas_price` UInt64 COMMENT 'Highest blob gas price paid, in wei' CODEC(ZSTD(1)),
    `blob_fee` UInt256 COMMENT 'Blob fees paid, in wei' CODEC(ZSTD(1)),
    `execution_fee` UInt256 COMMENT 'Execution fees the blob transactions paid, in wei' CODEC(ZSTD(1)),
    `p50_fee_cap_headroom` Nullable(Float64) COMMENT 'Median max_fee_per_blob_gas / blob_gas_price' CODEC(ZSTD(1)),
    `p05_fee_cap_headroom` Nullable(Float64) COMMENT '5th percentile max_fee_per_blob_gas / blob_gas_price' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_blob_fee_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily blob fees paid, against execution fees, fee-cap headroom and the EIP-7918 reserve price'
