CREATE TABLE sepolia.fct_execution_block_head_local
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
    `blob_gas_used` Nullable(UInt64) COMMENT 'The blob gas used by the block (EIP-4844). Null before Cancun' CODEC(ZSTD(1)),
    `excess_blob_gas` Nullable(UInt64) COMMENT 'The excess blob gas of the block (EIP-4844). Null before Cancun' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'The number of transactions in the block' CODEC(ZSTD(1)),
    `log_count` Nullable(UInt32) COMMENT 'The number of logs in the block. Null when no collector\\'s node served the block\\'s receipts, which happens for a block none of them adopted' CODEC(ZSTD(1)),
    `collector_count` UInt8 COMMENT 'How many head collectors saw the block' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_block_head_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(block_date_time)
ORDER BY (block_number, block_hash)
SETTINGS index_granularity = 8192
COMMENT 'Execution blocks seen at chain head, one row per block hash, including blocks later orphaned. A contested height has one row per competing block. fct_execution_block says which one became canonical'
