CREATE TABLE mainnet.dim_lido_node_operator_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `staking_module_id` UInt32 COMMENT 'Lido staking module: 1 (curated) or 2 (simple DVT)' CODEC(ZSTD(1)),
    `node_operator_id` UInt64 COMMENT 'Node operator ID within the module' CODEC(ZSTD(1)),
    `name` String COMMENT 'The operator name, as last set on chain' CODEC(ZSTD(1)),
    `added_date_time` DateTime COMMENT 'Wall clock time of the operator\\'s first event, its NodeOperatorAdded' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_lido_node_operator_local', '{replica}', updated_date_time)
PARTITION BY tuple()
ORDER BY (staking_module_id, node_operator_id)
SETTINGS index_granularity = 8192
COMMENT 'Lido node operators of the curated and simple DVT modules with their current names. Other Lido modules publish no names on chain'
