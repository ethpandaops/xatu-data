CREATE TABLE holesky.fct_transaction_out_of_gas_by_address_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `to_address` String COMMENT 'The transaction recipient, lower-case hex, empty for a contract creation' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Transactions sent to the address' CODEC(ZSTD(1)),
    `failed_count` UInt32 COMMENT 'Transactions sent to the address that failed' CODEC(ZSTD(1)),
    `out_of_gas_count` UInt32 COMMENT 'Failed transactions that used at least 98% of their gas limit' CODEC(ZSTD(1)),
    `sender_count` UInt32 COMMENT 'Distinct senders' CODEC(ZSTD(1)),
    `out_of_gas_sender_count` UInt32 COMMENT 'Distinct senders of out-of-gas transactions' CODEC(ZSTD(1)),
    `gas_limit_21000_count` UInt32 COMMENT 'Transactions with a gas limit of exactly 21,000' CODEC(ZSTD(1)),
    `gas_limit_21000_failed_count` UInt32 COMMENT 'Transactions with a gas limit of exactly 21,000 that failed' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_transaction_out_of_gas_by_address_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, to_address)
SETTINGS index_granularity = 8192
COMMENT 'Daily failed and out-of-gas transactions per recipient address, for addresses with a failed transaction that day'
