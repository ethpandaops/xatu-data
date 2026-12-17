CREATE TABLE sepolia.int_lighter_proof_verification_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain of the proof: lighter' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the transaction' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that checked the proof' CODEC(ZSTD(1)),
    `internal_index` UInt32 COMMENT 'Position of the verifier call among the transaction\\'s traces' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Lighter rollup contract that called the verifier, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `purpose` LowCardinality(String) COMMENT 'batch, state_root_upgrade, escape_hatch (a desert exit) or other' CODEC(ZSTD(1)),
    `batch_number` Nullable(UInt64) COMMENT 'Batch the proof verified, for batch proofs' CODEC(ZSTD(1)),
    `verifier` String COMMENT 'Contract the rollup called, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `verifier_implementation` String COMMENT 'Code that checked the proof: the implementation behind a verifier proxy, or the verifier itself' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_proof_verification_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, internal_index)
SETTINGS index_granularity = 8192
COMMENT 'Every proof the Lighter rollup contract checked, with the verifier that checked it'
