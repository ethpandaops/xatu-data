CREATE TABLE default.canonical_execution_block_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime64(3) COMMENT 'The block timestamp' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `block_hash` FixedString(66) COMMENT 'The block hash' CODEC(ZSTD(1)),
    `author` Nullable(String) COMMENT 'The block author' CODEC(ZSTD(1)),
    `gas_used` Nullable(UInt64) COMMENT 'The block gas used, which after EIP-8037 is max(sum of execution gas, sum of state gas) over the transactions rather than the total of their gas_used. canonical_execution_transaction_gas holds the split' CODEC(DoubleDelta, ZSTD(1)),
    `gas_limit` UInt64 COMMENT 'The block gas limit' CODEC(DoubleDelta, ZSTD(1)),
    `extra_data` Nullable(String) COMMENT 'The block extra data in hex' CODEC(ZSTD(1)),
    `extra_data_string` Nullable(String) COMMENT 'The block extra data in UTF-8 string' CODEC(ZSTD(1)),
    `base_fee_per_gas` Nullable(UInt64) COMMENT 'The block base fee per gas' CODEC(DoubleDelta, ZSTD(1)),
    `meta_network_name` LowCardinality(String) COMMENT 'Ethereum network name',
    `parent_hash` Nullable(FixedString(66)) COMMENT 'The parent block hash' CODEC(ZSTD(1)),
    `state_root` Nullable(FixedString(66)) COMMENT 'The state root after executing the block' CODEC(ZSTD(1)),
    `blob_gas_used` Nullable(UInt64) COMMENT 'The blob gas used by the block (EIP-4844). Null before Cancun' CODEC(ZSTD(1)),
    `excess_blob_gas` Nullable(UInt64) COMMENT 'The excess blob gas of the block (EIP-4844). Null before Cancun' CODEC(ZSTD(1)),
    `parent_beacon_block_root` Nullable(FixedString(66)) COMMENT 'The beacon block root of the parent beacon block (EIP-4788). Null before Cancun, and on rows derived before this column existed' CODEC(ZSTD(1)),
    `requests_hash` Nullable(FixedString(66)) COMMENT 'The hash of the block\\'s execution requests (EIP-7685). Null before Prague, and on rows derived before this column existed' CODEC(ZSTD(1)),
    `block_access_list_hash` Nullable(FixedString(66)) COMMENT 'The hash of the block\\'s access list (EIP-7928). Null before Glamsterdam, and on rows derived before this column existed' CODEC(ZSTD(1)),
    `slot_number` Nullable(UInt64) COMMENT 'The consensus slot the block was proposed for (EIP-7843). Null before Glamsterdam, and on rows derived before this column existed' CODEC(ZSTD(1)),
    `transactions_root` Nullable(FixedString(66)) COMMENT 'The root of the block\\'s transaction trie. Null and on rows derived before this column existed' CODEC(ZSTD(1)),
    `receipts_root` Nullable(FixedString(66)) COMMENT 'The root of the block\\'s receipt trie. Null and on rows derived before this column existed' CODEC(ZSTD(1)),
    `logs_bloom` Nullable(String) COMMENT 'The bloom filter over the logs of the block, in hex. Null and on rows derived before this column existed' CODEC(ZSTD(1)),
    `mix_hash` Nullable(FixedString(66)) COMMENT 'The header\\'s mixHash. After the merge it carries prevRandao, the beacon chain\\'s randomness for the slot, and before it the proof-of-work mix hash. Null and on rows derived before this column existed' CODEC(ZSTD(1)),
    `withdrawals_root` Nullable(FixedString(66)) COMMENT 'The root of the block\\'s withdrawal trie (EIP-4895). Null before Shanghai, and on rows derived before this column existed' CODEC(ZSTD(1)),
    `size` Nullable(UInt64) COMMENT 'The size of the block in bytes, as the node reports it. Null and on rows derived before this column existed' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/default/canonical_execution_block_local', '{replica}', updated_date_time)
PARTITION BY (meta_network_name, intDiv(block_number, 5000000))
ORDER BY (meta_network_name, block_number)
SETTINGS index_granularity = 8192
COMMENT 'Contains canonical execution block data.'
