CREATE TABLE mainnet.fct_gossipsub_message_by_node_by_topic_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'Start of the UTC hour' CODEC(ZSTD(1)),
    `meta_client_name` LowCardinality(String) COMMENT 'Sentry observing the events' CODEC(ZSTD(1)),
    `topic_fork_digest_value` LowCardinality(String) COMMENT 'Fork digest in the topic' CODEC(ZSTD(1)),
    `topic_name` LowCardinality(String) COMMENT 'GossipSub topic name' CODEC(ZSTD(1)),
    `delivered_count` UInt64 COMMENT 'Delivered trace events' CODEC(ZSTD(1)),
    `duplicate_count` UInt64 COMMENT 'Duplicate trace events' CODEC(ZSTD(1)),
    `rejected_count` UInt64 COMMENT 'Rejected trace events' CODEC(ZSTD(1)),
    `unique_message_count` UInt64 COMMENT 'Distinct nonempty message IDs across all three event types' CODEC(ZSTD(1)),
    `delivered_bytes` UInt64 COMMENT 'Sum of reported message sizes for delivered events in bytes' CODEC(ZSTD(1)),
    `duplicate_bytes` UInt64 COMMENT 'Sum of reported message sizes for duplicate events in bytes' CODEC(ZSTD(1)),
    `rejected_bytes` UInt64 COMMENT 'Sum of reported message sizes for rejected events in bytes' CODEC(ZSTD(1)),
    `unique_peer_count` UInt64 COMMENT 'Distinct nonzero peer keys across all three event types' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_gossipsub_message_by_node_by_topic_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(hour_start_date_time)
ORDER BY (hour_start_date_time, meta_client_name, topic_fork_digest_value, topic_name)
SETTINGS index_granularity = 8192
COMMENT 'GossipSub remote message observations by UTC hour, sentry, fork digest and topic'
