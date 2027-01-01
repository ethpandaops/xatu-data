CREATE TABLE sepolia.schema_migrations_private
(
    `version` Int64,
    `dirty` UInt8,
    `sequence` UInt64
)
ENGINE = Distributed('{cluster}', 'sepolia', 'schema_migrations_private_local', cityHash64(version))
