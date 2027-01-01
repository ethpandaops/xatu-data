CREATE TABLE holesky.schema_migrations_private_local
(
    `version` Int64,
    `dirty` UInt8,
    `sequence` UInt64
)
ENGINE = ReplicatedMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/schema_migrations_private_local', '{replica}')
ORDER BY sequence
SETTINGS index_granularity = 8192
