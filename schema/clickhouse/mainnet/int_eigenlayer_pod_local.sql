CREATE TABLE mainnet.int_eigenlayer_pod_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `pod_address` String COMMENT 'The EigenPod contract address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `pod_owner` String COMMENT 'The address that owns the EigenPod, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_eigenlayer_pod_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY pod_address
SETTINGS index_granularity = 8192
COMMENT 'EigenLayer EigenPods deployed by the mainnet EigenPodManager, one row per pod with its owner'
