CREATE TABLE mainnet.fct_block_access_list_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The hour (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `block_count` UInt32 COMMENT 'Blocks with a block access list' CODEC(ZSTD(1)),
    `transaction_count` UInt64 COMMENT 'Transactions in those blocks' CODEC(ZSTD(1)),
    `avg_bal_items` UInt64 COMMENT 'Average addresses plus storage keys per BAL' CODEC(ZSTD(1)),
    `p50_bal_items` UInt64 COMMENT 'Median addresses plus storage keys per BAL' CODEC(ZSTD(1)),
    `p95_bal_items` UInt64 COMMENT '95th percentile of addresses plus storage keys per BAL' CODEC(ZSTD(1)),
    `max_bal_items` UInt32 COMMENT 'Largest BAL in addresses plus storage keys' CODEC(ZSTD(1)),
    `max_bal_item_limit_used` Float64 COMMENT 'Highest share of the gas_limit / 2000 item cap a block used' CODEC(ZSTD(1)),
    `avg_account_count` UInt64 COMMENT 'Average addresses per BAL' CODEC(ZSTD(1)),
    `avg_storage_slot_changed_count` UInt64 COMMENT 'Average changed storage slots per BAL' CODEC(ZSTD(1)),
    `avg_storage_read_count` UInt64 COMMENT 'Average read-only storage slots per BAL' CODEC(ZSTD(1)),
    `avg_independent_transaction_share` Float64 COMMENT 'Average share of transactions with no write-write conflict with an earlier one' CODEC(ZSTD(1)),
    `p50_independent_transaction_share` Float64 COMMENT 'Median share of transactions with no write-write conflict with an earlier one' CODEC(ZSTD(1)),
    `p05_independent_transaction_share` Float64 COMMENT '5th percentile share of transactions with no write-write conflict with an earlier one' CODEC(ZSTD(1)),
    `p50_cross_sender_independent_transaction_share` Float64 COMMENT 'Median share of transactions with no write-write conflict with an earlier one, own-sender nonce and balance writes left out' CODEC(ZSTD(1)),
    `p50_critical_path_share` Float64 COMMENT 'Median share of block execution gas taken by the largest transaction' CODEC(ZSTD(1)),
    `p95_critical_path_share` Float64 COMMENT '95th percentile share of block execution gas taken by the largest transaction' CODEC(ZSTD(1)),
    `max_hottest_key_writer_count` UInt32 COMMENT 'Most transactions of one block that wrote the same key' CODEC(ZSTD(1)),
    `max_hottest_storage_key_writer_count` UInt32 COMMENT 'Most transactions of one block that wrote the same storage slot' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_access_list_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(hour_start_date_time)
ORDER BY hour_start_date_time
SETTINGS index_granularity = 8192
COMMENT 'Hourly EIP-7928 block access list size against its cap, write conflicts and the critical path'
