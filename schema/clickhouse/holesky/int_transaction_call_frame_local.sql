CREATE TABLE holesky.int_transaction_call_frame_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt64 COMMENT 'The block number containing this transaction' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'The transaction hash (hex encoded with 0x prefix)' CODEC(ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of the transaction within the block' CODEC(DoubleDelta, ZSTD(1)),
    `call_frame_id` UInt32 COMMENT 'Sequential frame ID within the transaction (0 = root)' CODEC(DoubleDelta, ZSTD(1)),
    `parent_call_frame_id` Nullable(UInt32) COMMENT 'Parent frame ID (NULL for root frame)' CODEC(ZSTD(1)),
    `depth` UInt32 COMMENT 'Call depth (0 = root transaction execution)' CODEC(DoubleDelta, ZSTD(1)),
    `target_address` Nullable(String) COMMENT 'Contract address being called (hex encoded with 0x prefix)' CODEC(ZSTD(1)),
    `call_type` LowCardinality(String) COMMENT 'Type of call opcode (CALL, DELEGATECALL, STATICCALL, CALLCODE, CREATE, CREATE2)' CODEC(ZSTD(1)),
    `function_selector` Nullable(String) COMMENT 'Function selector (first 4 bytes of call input, hex encoded with 0x prefix). Populated for all frames from traces.' CODEC(ZSTD(1)),
    `opcode_count` UInt64 COMMENT 'Number of opcodes executed in this frame' CODEC(ZSTD(1)),
    `error_count` UInt64 COMMENT 'Number of opcodes that resulted in errors' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas consumed by this frame only, excludes child frames. sum(gas) = EVM execution gas. This is "self" gas in flame graphs.' CODEC(ZSTD(1)),
    `gas_cumulative` UInt64 COMMENT 'Gas consumed by this frame + all descendants. Root frame value = total EVM execution gas.' CODEC(ZSTD(1)),
    `gas_refund` Nullable(UInt64) COMMENT 'Total accumulated refund. Only populated for root frame, only for successful txs (refund not applied on failure).' CODEC(ZSTD(1)),
    `intrinsic_gas` Nullable(UInt64) COMMENT 'Intrinsic tx cost from the transaction, at the prices of its block\\'s fork: base cost + calldata + initcode words + access list + EIP-7702 authorizations. The base is 21000 (53000 for a creation), and from Glamsterdam 12000 to 24000 by what the transaction does (EIP-2780). Excludes refunds and the calldata floor. Only populated for root frame (call_frame_id=0).' CODEC(ZSTD(1)),
    `receipt_gas_used` Nullable(UInt64) COMMENT 'Actual gas used from transaction receipt. Only populated for root frame (call_frame_id=0). Source of truth for total gas display.' CODEC(ZSTD(1)),
    `calldata_floor_gas` Nullable(UInt64) COMMENT 'Calldata floor. Before Glamsterdam 21000 + 10 * (zero input bytes + 4 * non-zero input bytes) (EIP-7623). From Glamsterdam 12000 for a transaction to its sender, 15000 to another account, 21000 with value or 24000 for a creation, + 64 * input bytes + 1280 * access list addresses + 2048 * storage keys (EIP-2780, EIP-7976, EIP-7981). The receipt is max(intrinsic_gas + gas_cumulative - min(gas_refund, (intrinsic_gas + gas_cumulative) / 5), calldata_floor_gas). Only populated for root frame (call_frame_id=0) from Prague, NULL before' CODEC(ZSTD(1)),
    `state_gas` Nullable(UInt64) COMMENT 'The state gas (EIP-8037) in gas. From Glamsterdam the root frame also holds what the transaction pays outside its opcodes: its authorizations, the account it creates, loading a delegated recipient\\'s code, its code deposit, and a precompile it calls directly. NULL before Glamsterdam' CODEC(ZSTD(1)),
    PROJECTION p_by_transaction
    (
        SELECT *
        ORDER BY
            transaction_hash,
            call_frame_id
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_transaction_call_frame_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 201600)
ORDER BY (block_number, transaction_hash, call_frame_id)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Aggregated call frame activity per transaction for call tree analysis'
