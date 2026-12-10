CREATE TABLE holesky.fct_blob_fee_by_submitter_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `submitter_address` String COMMENT 'The address that sent the blob transactions, lower-case hex' CODEC(ZSTD(1)),
    `blob_transaction_count` UInt32 COMMENT 'Blob transactions' CODEC(ZSTD(1)),
    `blob_count` UInt64 COMMENT 'Blobs' CODEC(ZSTD(1)),
    `blob_fee` UInt256 COMMENT 'Blob fees paid, in wei' CODEC(ZSTD(1)),
    `execution_fee` UInt256 COMMENT 'Execution fees the blob transactions paid, in wei' CODEC(ZSTD(1)),
    `avg_blob_gas_price` UInt64 COMMENT 'Average blob gas price paid, in wei' CODEC(ZSTD(1)),
    `p50_fee_cap_headroom` Nullable(Float64) COMMENT 'Median max_fee_per_blob_gas / blob_gas_price' CODEC(ZSTD(1)),
    `min_fee_cap_headroom` Nullable(Float64) COMMENT 'Lowest max_fee_per_blob_gas / blob_gas_price' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_blob_fee_by_submitter_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, submitter_address)
SETTINGS index_granularity = 8192
COMMENT 'Daily blob fees per blob submitter'
