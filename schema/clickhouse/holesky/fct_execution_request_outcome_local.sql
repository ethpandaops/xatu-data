CREATE TABLE holesky.fct_execution_request_outcome_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `version` UInt64 COMMENT 'ReplacingMergeTree version: rows with an outcome win over pending rows, then the newest row wins' CODEC(ZSTD(1)),
    `slot` UInt32 COMMENT 'Slot of the block that included the request' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'Epoch of the block that included the request' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Wall clock time when the epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `block_root` String COMMENT 'Root of the block that included the request' CODEC(ZSTD(1)),
    `execution_block_number` Nullable(UInt64) COMMENT 'Execution block number of the payload that carried the request. NULL when the block has no payload number' CODEC(ZSTD(1)),
    `request_type` LowCardinality(String) COMMENT 'One of deposit (EIP-6110, including top-ups), exit_request or withdrawal_request (EIP-7002, amount 0 or more), switch_to_compounding or consolidation (EIP-7251, source and target the same or different). Applied ones match the fct_validator_event event types of the same name (consolidation_source for consolidations)',
    `position_in_block` UInt32 COMMENT 'Position of the request among the block\\'s requests of its kind (deposits, withdrawals or consolidations)' CODEC(DoubleDelta, ZSTD(1)),
    `source_address` Nullable(String) COMMENT 'Execution address that sent a withdrawal or consolidation request, lowercase. NULL for deposits' CODEC(ZSTD(1)),
    `validator_pubkey` String COMMENT 'Pubkey the request names: the deposit pubkey, the validator to exit or withdraw from, or the consolidation source' CODEC(ZSTD(1)),
    `validator_index` Nullable(UInt32) COMMENT 'Index of the validator with that pubkey. NULL when no validator has it' CODEC(ZSTD(1)),
    `target_pubkey` Nullable(String) COMMENT 'Consolidation target pubkey. NULL for other types' CODEC(ZSTD(1)),
    `target_validator_index` Nullable(UInt32) COMMENT 'Index of the consolidation target. NULL for other types or when no validator has the target pubkey' CODEC(ZSTD(1)),
    `withdrawal_credentials` Nullable(String) COMMENT 'Withdrawal credentials of a deposit. NULL for other types' CODEC(ZSTD(1)),
    `deposit_index` Nullable(UInt64) COMMENT 'Deposit contract index of a deposit. NULL for other types' CODEC(ZSTD(1)),
    `requested_amount` Nullable(UInt64) COMMENT 'Amount in Gwei the request asked for: the deposit amount, or the partial withdrawal amount (0 for an exit). NULL for consolidations' CODEC(ZSTD(1)),
    `applied_amount` Nullable(UInt64) COMMENT 'Amount in Gwei the chain applied: the deposit amount, or the withdrawal amount it queued (capped at the balance above 32 ETH). NULL for other types and requests not applied' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'applied, rejected, pending (a deposit still in the pending deposit queue, or a request whose state snapshots are missing), or unknown (the snapshots cannot tell whether it applied, such as one of several requests for a validator in one epoch where only some applied)',
    `rejection_reason` LowCardinality(String) COMMENT 'Why the chain ignored a rejected request, empty otherwise: the first failed check in spec order. unknown_validator, unknown_target, source_address_mismatch (the source is not the validator\\'s withdrawal address, or it has no execution address), not_active, target_not_active, already_exiting, target_exiting, not_active_long_enough (under 256 epochs since activation), pending_withdrawals, not_compounding, insufficient_effective_balance, no_excess_balance, already_compounding, target_not_compounding, consolidation_churn_too_low, or invalid_deposit (a deposit for a new validator that the chain dropped)',
    `outcome_epoch` Nullable(UInt32) COMMENT 'First epoch whose state shows the outcome: the first epoch snapshot after the block for withdrawal and consolidation requests, the epoch a deposit left the queue. NULL while pending' CODEC(ZSTD(1)),
    `outcome_epoch_start_date_time` Nullable(DateTime) COMMENT 'Wall clock time when the outcome epoch started. NULL while pending' CODEC(ZSTD(1)),
    INDEX idx_source_address source_address TYPE bloom_filter(0.01) GRANULARITY 1,
    INDEX idx_validator_pubkey validator_pubkey TYPE bloom_filter(0.01) GRANULARITY 1,
    INDEX idx_outcome_epoch_start_date_time outcome_epoch_start_date_time TYPE minmax GRANULARITY 1
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_outcome_local', '{replica}', version)
PARTITION BY toStartOfYear(slot_start_date_time)
ORDER BY (slot_start_date_time, request_type, position_in_block)
SETTINGS index_granularity = 8192
COMMENT 'What the beacon chain did with every EIP-6110 deposit, EIP-7002 withdrawal and exit, and EIP-7251 consolidation request: applied, rejected with the reason, pending, or unknown'
