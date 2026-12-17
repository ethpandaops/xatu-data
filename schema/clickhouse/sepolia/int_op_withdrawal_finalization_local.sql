CREATE TABLE sepolia.int_op_withdrawal_finalization_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the WithdrawalFinalized event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that finalized the withdrawal' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the WithdrawalFinalized event in the block' CODEC(ZSTD(1)),
    `portal` String COMMENT 'OptimismPortal proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_hash` FixedString(66) COMMENT 'Withdrawal hash, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `success` Bool COMMENT 'Whether the withdrawal call succeeded' CODEC(ZSTD(1)),
    `caller` Nullable(String) COMMENT 'Account that called the portal, from the call trace' CODEC(ZSTD(1)),
    `proof_submitter` Nullable(String) COMMENT 'Submitter whose proof the finalization used: the caller, or the address passed to finalizeWithdrawalTransactionExternalProof' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_withdrawal_finalization_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every withdrawal finalization on an OP Stack portal, with the proof submitter it used from the call that made it'
