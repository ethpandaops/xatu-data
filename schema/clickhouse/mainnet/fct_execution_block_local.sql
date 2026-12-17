CREATE TABLE mainnet.fct_execution_block_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_hash` FixedString(66) COMMENT 'The block hash' CODEC(ZSTD(1)),
    `parent_hash` FixedString(66) COMMENT 'The parent block hash' CODEC(ZSTD(1)),
    `author` Nullable(String) COMMENT 'The block author' CODEC(ZSTD(1)),
    `gas_used` Nullable(UInt64) COMMENT 'The block gas used' CODEC(ZSTD(1)),
    `gas_limit` UInt64 COMMENT 'The block gas limit' CODEC(ZSTD(1)),
    `base_fee_per_gas` Nullable(UInt64) COMMENT 'The block base fee per gas' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'canonical for the finalized block at its height, orphaned for a block seen at head that lost its height to another' CODEC(ZSTD(1)),
    `collector_count` UInt8 COMMENT 'How many head collectors saw the block, 0 for a canonical block none of them saw' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_block_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(block_date_time)
ORDER BY (block_number, block_hash)
SETTINGS index_granularity = 8192
COMMENT 'Execution blocks from the first head block on, with their status: every finalized block as canonical, and every block seen at head that lost its height to another as orphaned'
