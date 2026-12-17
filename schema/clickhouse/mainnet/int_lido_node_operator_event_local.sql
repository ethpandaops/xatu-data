CREATE TABLE mainnet.int_lido_node_operator_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `staking_module_id` UInt32 COMMENT 'Lido staking module: 1 (curated) or 2 (simple DVT)' CODEC(ZSTD(1)),
    `node_operator_id` UInt64 COMMENT 'Node operator ID within the module' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'added (NodeOperatorAdded) or name_set (NodeOperatorNameSet)',
    `name` String COMMENT 'The operator name the event set' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lido_node_operator_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Lido node operator names, from the NodeOperatorAdded and NodeOperatorNameSet events of the curated and simple DVT node operator registries'
