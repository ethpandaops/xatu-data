CREATE TABLE mainnet.int_finalized_checkpoint_by_node_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(ZSTD(1)),
    `epoch` UInt32 COMMENT 'Finalized checkpoint epoch' CODEC(ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Start of the finalized checkpoint epoch in UTC' CODEC(ZSTD(1)),
    `meta_client_name` LowCardinality(String) COMMENT 'Name of the client that generated the event' CODEC(ZSTD(1)),
    `block_root` String COMMENT 'Finalized checkpoint block root the beacon node reported first' CODEC(ZSTD(1)),
    `reported_block_root_count` UInt32 COMMENT 'Distinct finalized checkpoint block roots the beacon node reported for the epoch, more than one when its finalized checkpoint changed' CODEC(ZSTD(1)),
    `first_event_date_time` DateTime64(3) COMMENT 'When the sentry first received the finalized checkpoint event' CODEC(ZSTD(1)),
    `execution_optimistic` Bool COMMENT 'Whether the first event was execution optimistic' CODEC(ZSTD(1)),
    `meta_consensus_implementation` LowCardinality(String) COMMENT 'Consensus client implementation of the beacon node' CODEC(ZSTD(1)),
    `meta_consensus_version` LowCardinality(String) COMMENT 'Consensus client version of the beacon node' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_finalized_checkpoint_by_node_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(epoch_start_date_time)
ORDER BY (epoch_start_date_time, meta_client_name)
SETTINGS index_granularity = 8192
COMMENT 'Finalized checkpoint each sentry beacon node reported per epoch, with client-specific event fields normalized'
