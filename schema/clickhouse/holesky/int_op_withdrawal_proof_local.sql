CREATE TABLE holesky.int_op_withdrawal_proof_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the WithdrawalProven event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that proved the withdrawal' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the WithdrawalProven event in the block' CODEC(ZSTD(1)),
    `portal` String COMMENT 'OptimismPortal proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_hash` FixedString(66) COMMENT 'Withdrawal hash, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_sender` String COMMENT 'L2 sender of the withdrawal, from the event' CODEC(ZSTD(1)),
    `withdrawal_target` String COMMENT 'L1 target of the withdrawal, from the event' CODEC(ZSTD(1)),
    `proof_submitter` Nullable(String) COMMENT 'Submitter from WithdrawalProvenExtension1, null before portals emitted it' CODEC(ZSTD(1)),
    `caller` Nullable(String) COMMENT 'Account that called the portal, from the call trace' CODEC(ZSTD(1)),
    `decoded` Bool COMMENT 'Whether a proveWithdrawalTransaction call for this withdrawal was found and decoded' CODEC(ZSTD(1)),
    `hash_matches` Bool COMMENT 'Whether the decoded withdrawal re-hashes to withdrawal_hash' CODEC(ZSTD(1)),
    `withdrawal_nonce` Nullable(UInt256) COMMENT 'Withdrawal nonce from the calldata, with its version in the top two bytes' CODEC(ZSTD(1)),
    `nonce_version` Nullable(UInt16) COMMENT 'Version in the top two bytes of the nonce: 1 for messages from L2ToL1MessagePasser' CODEC(ZSTD(1)),
    `withdrawal_value` Nullable(UInt256) COMMENT 'ETH value of the withdrawal in wei' CODEC(ZSTD(1)),
    `withdrawal_gas_limit` Nullable(UInt256) COMMENT 'Gas limit of the withdrawal call' CODEC(ZSTD(1)),
    `withdrawal_data_size` Nullable(UInt32) COMMENT 'Length of the withdrawal calldata in bytes' CODEC(ZSTD(1)),
    `withdrawal_data_selector` Nullable(String) COMMENT 'First four bytes of the withdrawal calldata, when it has them' CODEC(ZSTD(1)),
    `proof_index` Nullable(UInt64) COMMENT 'Second argument of the call: the dispute game index with fault proofs, the L2OutputOracle output index before' CODEC(ZSTD(1)),
    `dispute_game_factory` Nullable(String) COMMENT 'DisputeGameFactory the portal looked the game up in, from the call trace' CODEC(ZSTD(1)),
    `dispute_game_address` Nullable(String) COMMENT 'Dispute game the proof used, as gameAtIndex returned it to the portal' CODEC(ZSTD(1)),
    `l2_output_oracle` Nullable(String) COMMENT 'L2OutputOracle the portal read the output from, for proofs before fault proofs' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_withdrawal_proof_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every withdrawal proof on an OP Stack portal, with the withdrawal decoded from the call that proved it'
