CREATE TABLE holesky.fct_op_withdrawal_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'OP Stack chain, such as op_mainnet, base or unichain' CODEC(ZSTD(1)),
    `withdrawal_hash` FixedString(66) COMMENT 'Withdrawal hash, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_sender` Nullable(String) COMMENT 'L2 sender, from the latest proof' CODEC(ZSTD(1)),
    `withdrawal_target` Nullable(String) COMMENT 'L1 target, from the latest proof' CODEC(ZSTD(1)),
    `withdrawal_value` Nullable(UInt256) COMMENT 'ETH value in wei, from the latest decoded proof' CODEC(ZSTD(1)),
    `withdrawal_gas_limit` Nullable(UInt256) COMMENT 'Gas limit, from the latest decoded proof' CODEC(ZSTD(1)),
    `withdrawal_data_size` Nullable(UInt32) COMMENT 'Calldata length in bytes, from the latest decoded proof' CODEC(ZSTD(1)),
    `nonce_version` Nullable(UInt16) COMMENT 'Nonce version from the latest decoded proof: 1 for messages from L2ToL1MessagePasser' CODEC(ZSTD(1)),
    `hash_matches` Nullable(Bool) COMMENT 'Whether the latest decoded proof re-hashes to withdrawal_hash' CODEC(ZSTD(1)),
    `proof_count` UInt32 COMMENT 'WithdrawalProven events for this withdrawal' CODEC(ZSTD(1)),
    `proof_submitters` Array(String) COMMENT 'Distinct proof submitters, or callers before submitters were emitted' CODEC(ZSTD(1)),
    `first_proven_block_number` Nullable(UInt32) COMMENT 'Block of the first proof' CODEC(ZSTD(1)),
    `first_proven_date_time` Nullable(DateTime) COMMENT 'Timestamp of the first proof' CODEC(ZSTD(1)),
    `last_proven_block_number` Nullable(UInt32) COMMENT 'Block of the latest proof' CODEC(ZSTD(1)),
    `last_proven_date_time` Nullable(DateTime) COMMENT 'Timestamp of the latest proof' CODEC(ZSTD(1)),
    `last_proof_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction of the latest proof' CODEC(ZSTD(1)),
    `dispute_game_address` Nullable(String) COMMENT 'Dispute game of the proof the finalization used once finalized, or of the latest proof before' CODEC(ZSTD(1)),
    `dispute_game_status` Nullable(String) COMMENT 'Status of that game: in_progress, challenger_wins or defender_wins' CODEC(ZSTD(1)),
    `dispute_game_move_count` Nullable(UInt32) COMMENT 'Moves posted in that game' CODEC(ZSTD(1)),
    `latest_proof_dispute_game_address` Nullable(String) COMMENT 'Dispute game of the latest proof' CODEC(ZSTD(1)),
    `latest_proof_dispute_game_status` Nullable(String) COMMENT 'Status of that game: in_progress, challenger_wins or defender_wins' CODEC(ZSTD(1)),
    `finalized` Bool COMMENT 'Whether a WithdrawalFinalized event was emitted' CODEC(ZSTD(1)),
    `finalized_success` Nullable(Bool) COMMENT 'Whether the finalized withdrawal call succeeded' CODEC(ZSTD(1)),
    `finalized_block_number` Nullable(UInt32) COMMENT 'Block of the finalization' CODEC(ZSTD(1)),
    `finalized_date_time` Nullable(DateTime) COMMENT 'Timestamp of the finalization' CODEC(ZSTD(1)),
    `finalized_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction of the finalization' CODEC(ZSTD(1)),
    `finalized_proof_submitter` Nullable(String) COMMENT 'Submitter whose proof the finalization used, on OptimismPortal2' CODEC(ZSTD(1)),
    `l2_sent` Nullable(Bool) COMMENT 'Latest answer from int_op_withdrawal_check on whether L2 sent the withdrawal, NULL when no read has answered yet' CODEC(ZSTD(1)),
    `l2_sent_confirmed_false` Bool COMMENT 'Whether two L2 endpoints agreed the withdrawal was not sent and no read has found it sent' CODEC(ZSTD(1)),
    `needs_reproof` Bool COMMENT 'Not finalized, and its latest proof can no longer finalize it: the chain stopped using its factory or L2OutputOracle, or its game was retired or blacklisted' CODEC(ZSTD(1)),
    `open_past_window` Bool COMMENT 'Not finalized and not needs_reproof, though it could have been: its latest proof is older than the proof maturity delay then in force and its game resolved for the defender more than the finality delay ago' CODEC(ZSTD(1)),
    PROJECTION p_by_last_proven_date_time
    (
        SELECT *
        ORDER BY last_proven_date_time
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_op_withdrawal_local', '{replica}', updated_date_time)
ORDER BY (chain, withdrawal_hash)
SETTINGS allow_nullable_key = 1, deduplicate_merge_projection_mode = 'rebuild', lightweight_mutation_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Current state of every withdrawal of the OP Stack chains in dim_bridge_contract seen on L1: one row per withdrawal hash'
