CREATE TABLE default.canonical_execution_transaction_structlog_agg_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash' CODEC(ZSTD(1)),
    `transaction_index` UInt64 COMMENT 'The transaction position in the block' CODEC(DoubleDelta, ZSTD(1)),
    `call_frame_id` UInt32 COMMENT 'Sequential frame ID within the transaction (0=root)' CODEC(DoubleDelta, ZSTD(1)),
    `parent_call_frame_id` Nullable(UInt32) COMMENT 'Parent frame ID (NULL for root frame)' CODEC(ZSTD(1)),
    `call_frame_path` Array(UInt32) COMMENT 'Path of frame IDs from root to current frame' CODEC(ZSTD(1)),
    `depth` UInt32 COMMENT 'Call nesting depth (0=root)' CODEC(DoubleDelta, ZSTD(1)),
    `target_address` Nullable(String) COMMENT 'Contract address being called' CODEC(ZSTD(1)),
    `call_type` LowCardinality(String) COMMENT 'Call type: CALL/DELEGATECALL/STATICCALL/CALLCODE/CREATE/CREATE2 (empty for root)',
    `operation` LowCardinality(String) COMMENT 'Opcode name for per-opcode rows, empty string for frame summary rows',
    `opcode_count` UInt64 COMMENT 'Number of opcodes (total for summary row, count for per-opcode row)' CODEC(ZSTD(1)),
    `error_count` UInt64 COMMENT 'Number of errors' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas consumed: SUM(gas_self) for per-opcode, frame self gas for summary' CODEC(ZSTD(1)),
    `gas_cumulative` UInt64 COMMENT 'Cumulative gas: SUM(gas_used) for per-opcode, frame total for summary' CODEC(ZSTD(1)),
    `min_depth` UInt32 COMMENT 'Minimum depth where opcode appeared (per-opcode rows)' CODEC(DoubleDelta, ZSTD(1)),
    `max_depth` UInt32 COMMENT 'Maximum depth where opcode appeared (per-opcode rows)' CODEC(DoubleDelta, ZSTD(1)),
    `memory_words_sum_before` UInt64 DEFAULT 0 COMMENT 'SUM(ceil(memory_bytes/32)) before each opcode executes. Used with sq_sum to compute memory expansion gas.' CODEC(ZSTD(1)),
    `memory_words_sum_after` UInt64 DEFAULT 0 COMMENT 'SUM(ceil(memory_bytes/32)) after each opcode executes.' CODEC(ZSTD(1)),
    `memory_words_sq_sum_before` UInt64 DEFAULT 0 COMMENT 'SUM(words_before²). With sum_before, enables exact memory gas via E[cost(after)] - E[cost(before)].' CODEC(ZSTD(1)),
    `memory_words_sq_sum_after` UInt64 DEFAULT 0 COMMENT 'SUM(words_after²). With sum_after, enables exact memory gas via E[cost(after)] - E[cost(before)].' CODEC(ZSTD(1)),
    `memory_expansion_gas` UInt64 DEFAULT 0 COMMENT 'SUM(memory_expansion_gas). Exact per-opcode memory expansion cost, pre-computed to avoid intDiv rounding in SQL reconstruction.' CODEC(ZSTD(1)),
    `cold_access_count` UInt64 DEFAULT 0 COMMENT 'Number of cold storage/account accesses (EIP-2929). cold_gas = cold_count * (cold_cost - warm_cost).' CODEC(ZSTD(1)),
    `gas_refund` Nullable(UInt64) COMMENT 'Gas refund (root summary row only)' CODEC(ZSTD(1)),
    `intrinsic_gas` Nullable(UInt64) COMMENT 'Intrinsic gas (root summary row only, computed)' CODEC(ZSTD(1)),
    `meta_network_name` LowCardinality(String) COMMENT 'Ethereum network name',
    `precompile_success` Nullable(Bool) COMMENT 'The precompile\\'s own outcome: false when it failed (malformed input, out of gas) or the call failed before it ran (call depth, insufficient balance). A caller that later reverts does not change it. Not whether a check passed: ecrecover (0x01) and P256VERIFY (0x100) succeed with empty output on an invalid signature, the bn254 (0x08) and BLS12-381 (0x0f) pairings succeed with a zero word when the check fails, and KZG point evaluation (0x0a) fails on an invalid proof. Set on the summary row of a precompile frame, or the root row of a transaction sent straight to a precompile, when the trace reported the call. NULL elsewhere, on rows written by an execution-processor before v0.7.1 (erigone before v0.1.3, including rows written after this column was added), and on frames of RPC traces without stacks. A processor tracing over RPC decides precompiles by address, so it also sets it for a call to a precompile address before its fork, and sets it on the root row of a transaction sent to a precompile address from the transaction\\'s outcome' CODEC(ZSTD(1)),
    `precompile_input_size` Nullable(UInt32) COMMENT 'Length of the input of the call into the precompile, in bytes. Set and NULL exactly as precompile_success' CODEC(ZSTD(1)),
    `precompile_input` Nullable(String) COMMENT 'The bytes a call into modexp (0x05) reads, as 0x-prefixed hex: its input cut after the 96 bytes of base, exponent and modulus lengths and the base, exponent and modulus they declare, each counted as at most 1024 bytes (3168 bytes at most). An input shorter than that is stored whole and unpadded, so pad it with zeros past its end, including inside the 96-byte header, before reading the modulus. An empty input is stored as 0x. A length above 1024 fails from Osaka (EIP-7823), and before Osaka such a call keeps only part of what follows. NULL for other precompiles, on rows that are not a precompile call, on rows written by an execution-processor before v0.7.1 (erigone before v0.1.3) and on rows from a processor tracing over RPC' CODEC(ZSTD(1)),
    `state_gas` Nullable(UInt64) COMMENT 'The state gas (EIP-8037) in gas, so execution gas is gas less state_gas. The root summary row\\'s gas, gas_cumulative and state_gas also include what a transaction pays outside its opcodes from Glamsterdam: its EIP-7702 authorizations, the account it creates, loading a delegated recipient\\'s code, its code deposit, and a precompile it calls directly. NULL before Glamsterdam, on rows written by an execution-processor before v0.7.6, and on rows from a processor tracing over RPC' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/default/canonical_execution_transaction_structlog_agg_local', '{replica}', updated_date_time)
PARTITION BY (meta_network_name, intDiv(block_number, 201600))
ORDER BY (meta_network_name, block_number, transaction_hash, call_frame_id, operation)
SETTINGS index_granularity = 8192
COMMENT 'Aggregated EVM execution data. Summary rows (operation="") contain frame metadata. Per-opcode rows contain aggregated gas/count per (frame, opcode).'
