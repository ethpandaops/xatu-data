CREATE TABLE holesky.fct_transaction_access_list_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `typed_transaction_count` UInt32 COMMENT 'Transactions of type 1 and above with an access list count' CODEC(ZSTD(1)),
    `access_list_transaction_count` UInt32 COMMENT 'Transactions with a non-empty access list' CODEC(ZSTD(1)),
    `address_count` UInt64 COMMENT 'Addresses across the access lists' CODEC(ZSTD(1)),
    `storage_key_count` UInt64 COMMENT 'Storage keys across the access lists' CODEC(ZSTD(1)),
    `p50_storage_key_count` UInt32 COMMENT 'Median storage keys per non-empty access list' CODEC(ZSTD(1)),
    `p95_storage_key_count` UInt32 COMMENT '95th percentile storage keys per non-empty access list' CODEC(ZSTD(1)),
    `max_storage_key_count` UInt32 COMMENT 'Most storage keys in one access list' CODEC(ZSTD(1)),
    `eip2930_gas` UInt64 COMMENT 'The warming charge: 2,400 per address plus 1,900 per key (EIP-2930), and from Glamsterdam 2,900 plus 2,000 (EIP-8038)' CODEC(ZSTD(1)),
    `eip7981_data_gas` UInt64 COMMENT '1,280 per address plus 2,048 per key, the EIP-7981 data charge' CODEC(ZSTD(1)),
    `access_list_transaction_gas_used` UInt64 COMMENT 'Gas the transactions with an access list used' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_transaction_access_list_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY day_start_date
SETTINGS index_granularity = 8192
COMMENT 'Daily EIP-2930 access list use and the EIP-7981 data charge on it'
