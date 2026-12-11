CREATE TABLE mainnet.fct_transaction_failure_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The hour (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_count` UInt64 COMMENT 'Canonical transactions' CODEC(ZSTD(1)),
    `failed_count` UInt64 COMMENT 'Failed transactions' CODEC(ZSTD(1)),
    `out_of_gas_count` UInt64 COMMENT 'Failed transactions that used at least 98% of the gas they could spend, as in fct_transaction_out_of_gas_by_address_daily' CODEC(ZSTD(1)),
    `gas_limit_21000_count` UInt64 COMMENT 'Transactions with a gas limit of exactly 21,000' CODEC(ZSTD(1)),
    `gas_limit_21000_failed_count` UInt64 COMMENT 'Transactions with a gas limit of exactly 21,000 that failed' CODEC(ZSTD(1)),
    `failed_rate` Float64 COMMENT 'failed_count / transaction_count' CODEC(ZSTD(1)),
    `out_of_gas_rate` Float64 COMMENT 'out_of_gas_count / transaction_count' CODEC(ZSTD(1)),
    `gas_limit_21000_failed_rate` Float64 COMMENT 'gas_limit_21000_failed_count / gas_limit_21000_count' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_transaction_failure_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(hour_start_date_time)
ORDER BY hour_start_date_time
SETTINGS index_granularity = 8192
COMMENT 'Hourly failed and out-of-gas transactions across the network, with the 21,000-gas transfers'
