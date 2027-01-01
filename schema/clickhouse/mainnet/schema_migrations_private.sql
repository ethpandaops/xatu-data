CREATE TABLE mainnet.schema_migrations_private
(
    `version` Int64,
    `dirty` UInt8,
    `sequence` UInt64
)
ENGINE = Distributed('{cluster}', 'mainnet', 'schema_migrations_private_local', cityHash64(version))
