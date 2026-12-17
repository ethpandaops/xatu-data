CREATE TABLE sepolia.int_cbeth_exchange_rate_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `oracle` String COMMENT 'The oracle address that set the rate, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `exchange_rate_wei` UInt256 COMMENT 'ETH per cbETH as set on chain, scaled by 1e18' CODEC(ZSTD(1)),
    `share_rate` Float64 COMMENT 'ETH per cbETH' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the execution block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_cbeth_exchange_rate_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Coinbase cbETH exchange rate updates (ExchangeRateUpdated) on Ethereum mainnet'
