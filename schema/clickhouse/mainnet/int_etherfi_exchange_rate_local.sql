CREATE TABLE mainnet.int_etherfi_exchange_rate_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `total_pooled_ether_wei` UInt256 COMMENT 'ETH backing eETH after the rebase, in wei' CODEC(ZSTD(1)),
    `total_shares` UInt256 COMMENT 'eETH shares outstanding after the rebase' CODEC(ZSTD(1)),
    `share_rate` Float64 COMMENT 'ETH per eETH share, which is also ETH per weETH' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the execution block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_etherfi_exchange_rate_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'ether.fi LiquidityPool rebases (oracle reports) on Ethereum mainnet, with the eETH share rate'
