CREATE TABLE holesky.int_op_withdrawal_check_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'OP Stack chain whose L2ToL1MessagePasser was read, such as op_mainnet' CODEC(ZSTD(1)),
    `withdrawal_hash` FixedString(66) COMMENT 'Withdrawal hash proven on L1, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `checked_date_time` DateTime COMMENT 'When the read ran' CODEC(DoubleDelta, ZSTD(1)),
    `sent` Nullable(Bool) COMMENT 'L2ToL1MessagePasser.sentMessages(withdrawal_hash) at the L2 finalized block: true when sent, false when two endpoints on different hosts both returned false, NULL when no answer was confirmed' CODEC(ZSTD(1)),
    `rpc_endpoint` String COMMENT 'Host of each endpoint whose answer is recorded, comma separated, empty when sent is NULL' CODEC(ZSTD(1)),
    `l2_block_number` Nullable(UInt64) COMMENT 'L2 finalized block the answering endpoint reported before its reads, the lower of the two when two agreed on false. Reads use the finalized tag, not this number' CODEC(ZSTD(1)),
    `error` String COMMENT 'Why no answer was confirmed, empty when sent is not NULL' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_withdrawal_check_local', '{replica}', updated_date_time)
ORDER BY (chain, withdrawal_hash, checked_date_time)
SETTINGS index_granularity = 8192
COMMENT 'One row per read of OP Stack L2ToL1MessagePasser.sentMessages for a withdrawal proven on L1. A true answer is final, false and NULL answers are read again on later runs.'
