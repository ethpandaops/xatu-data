CREATE TABLE holesky.int_lighter_batch_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain of the batch: lighter' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Lighter rollup contract that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'commit, verification, execution, revert or state_root_update' CODEC(ZSTD(1)),
    `batch_number` UInt64 COMMENT 'Batch committed, verified or given a new state root, the last batch executed, or for revert the number of batches left committed. A revert frees the later numbers for new batches' CODEC(ZSTD(1)),
    `batch_size` Nullable(UInt32) COMMENT 'Number of Lighter blocks in the batch, for commit and verification' CODEC(ZSTD(1)),
    `end_block_number` Nullable(UInt64) COMMENT 'Last Lighter block in the batch, for commit, verification and execution' CODEC(ZSTD(1)),
    `old_state_root` Nullable(FixedString(66)) COMMENT 'State root replaced, for state_root_update' CODEC(ZSTD(1)),
    `new_state_root` Nullable(FixedString(66)) COMMENT 'State root that replaced it, for state_root_update' CODEC(ZSTD(1)),
    `executed_priority_request_count` Nullable(UInt64) COMMENT 'Priority requests executed after the transaction, for execution, or null when it did not change. Requests with a serial_id at least the latest count are still open' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_batch_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every batch commit, verification, execution, revert and state root replacement on the Lighter rollup contract'
