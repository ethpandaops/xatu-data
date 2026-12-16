CREATE TABLE sepolia.fct_block_arrival_by_node_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(ZSTD(1)),
    `slot` UInt32 COMMENT 'Beacon slot' CODEC(ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Start of the slot in UTC' CODEC(ZSTD(1)),
    `epoch` UInt32 COMMENT 'Epoch containing the slot' CODEC(ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Start of the epoch in UTC' CODEC(ZSTD(1)),
    `block_root` String COMMENT 'Observed beacon block root' CODEC(ZSTD(1)),
    `meta_client_name` LowCardinality(String) COMMENT 'Sentry observing the events' CODEC(ZSTD(1)),
    `source` LowCardinality(String) COMMENT 'gossipsub or beacon_api' CODEC(ZSTD(1)),
    `block_seen_ms` Nullable(Int64) COMMENT 'First block gossip in milliseconds from slot start' CODEC(ZSTD(1)),
    `payload_seen_ms` Nullable(Int64) COMMENT 'First envelope gossip in milliseconds from slot start' CODEC(ZSTD(1)),
    `first_column_seen_ms` Nullable(Int64) COMMENT 'First observed full column sidecar in milliseconds from slot start' CODEC(ZSTD(1)),
    `last_column_seen_ms` Nullable(Int64) COMMENT 'Latest first observation among distinct full sidecars in milliseconds from slot start' CODEC(ZSTD(1)),
    `column_count` UInt64 COMMENT 'Distinct column indices observed' CODEC(ZSTD(1)),
    `payload_available_ms` Nullable(Int64) COMMENT 'Beacon API payload availability time in milliseconds from slot start' CODEC(ZSTD(1)),
    `payload_minus_block_ms` Nullable(Int64) COMMENT 'Envelope minus block arrival in milliseconds, negative when the envelope arrived first' CODEC(ZSTD(1)),
    `first_column_minus_block_ms` Nullable(Int64) COMMENT 'First full column minus block arrival in milliseconds, negative when the column arrived first' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_arrival_by_node_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY (slot_start_date_time, block_root, meta_client_name, source)
SETTINGS index_granularity = 8192
COMMENT 'First observations per block root, sentry and source family. Missing events have null times'
