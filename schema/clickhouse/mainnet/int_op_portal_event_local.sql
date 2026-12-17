CREATE TABLE mainnet.int_op_portal_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `portal` String COMMENT 'OptimismPortal proxy that emitted the event, lowercase 0x-prefixed. dim_bridge_contract names the chain of the portals it lists' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'transaction_deposited, withdrawal_proven, withdrawal_proven_extension1 or withdrawal_finalized' CODEC(ZSTD(1)),
    `withdrawal_hash` Nullable(FixedString(66)) COMMENT 'Withdrawal hash, for withdrawal events' CODEC(ZSTD(1)),
    `from_address` Nullable(String) COMMENT 'Deposit sender, or the L2 sender of a proven withdrawal' CODEC(ZSTD(1)),
    `to_address` Nullable(String) COMMENT 'Deposit recipient on L2, or the L1 target of a proven withdrawal' CODEC(ZSTD(1)),
    `proof_submitter` Nullable(String) COMMENT 'Account that submitted the proof, for withdrawal_proven_extension1' CODEC(ZSTD(1)),
    `success` Nullable(Bool) COMMENT 'Whether the withdrawal call succeeded, for withdrawal_finalized' CODEC(ZSTD(1)),
    `topic3` Nullable(String) COMMENT 'Fourth topic as emitted, such as the deposit version' CODEC(ZSTD(1)),
    `data` Nullable(String) COMMENT 'Event data as emitted, 0x-prefixed hex' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_portal_event_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Deposit and withdrawal events of every OP Stack OptimismPortal on L1, with their fields decoded'
