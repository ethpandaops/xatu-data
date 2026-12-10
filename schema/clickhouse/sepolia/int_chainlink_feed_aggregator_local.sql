CREATE TABLE sepolia.int_chainlink_feed_aggregator_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `proxy` String COMMENT 'Proxy address of the feed, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block in which the aggregator took over' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of that transaction in the block' CODEC(ZSTD(1)),
    `internal_index` UInt32 COMMENT 'Position of the storage write within the transaction' CODEC(ZSTD(1)),
    `aggregator` String COMMENT 'Aggregator behind the proxy from this block, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `phase_id` UInt16 COMMENT 'Phase the proxy numbers this aggregator by' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_chainlink_feed_aggregator_local', '{replica}', updated_date_time)
ORDER BY (proxy, block_number, transaction_index, internal_index)
SETTINGS index_granularity = 8192
COMMENT 'The aggregator behind each configured Chainlink feed proxy, and the block it took over'
