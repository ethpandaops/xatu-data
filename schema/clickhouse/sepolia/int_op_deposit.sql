CREATE TABLE sepolia.int_op_deposit
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the TransactionDeposited event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the deposit' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `portal` String COMMENT 'OptimismPortal proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `from_address` String COMMENT 'Sender of the L2 transaction, aliased when a contract sent it' CODEC(ZSTD(1)),
    `to_address` String COMMENT 'Recipient of the L2 transaction' CODEC(ZSTD(1)),
    `version` UInt64 COMMENT 'Deposit encoding version' CODEC(ZSTD(1)),
    `mint` Nullable(UInt256) COMMENT 'ETH minted on L2 in wei, for version 0' CODEC(ZSTD(1)),
    `value` Nullable(UInt256) COMMENT 'ETH value of the L2 call in wei, for version 0' CODEC(ZSTD(1)),
    `gas_limit` Nullable(UInt64) COMMENT 'L2 gas limit, for version 0' CODEC(ZSTD(1)),
    `is_creation` Nullable(Bool) COMMENT 'Whether the L2 transaction creates a contract, for version 0' CODEC(ZSTD(1)),
    `data_size` Nullable(UInt32) COMMENT 'Length of the L2 calldata in bytes, for version 0' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_op_deposit_local', cityHash64(block_number))
COMMENT 'Every deposit into an OP Stack chain through its portal on L1'
