CREATE TABLE mainnet.fct_arbitrum_assertion_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the rollup, such as arbitrum_one' CODEC(ZSTD(1)),
    `assertion_hash` FixedString(66) COMMENT 'Assertion hash, or the node hash before BoLD' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Rollup contract the assertion was made on, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `node_num` Nullable(UInt64) COMMENT 'Node number, for rollups before BoLD' CODEC(ZSTD(1)),
    `parent_assertion_hash` FixedString(66) COMMENT 'Assertion this one builds on' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block the assertion was made in' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the assertion' CODEC(ZSTD(1)),
    `l2_block_hash` FixedString(66) COMMENT 'L2 block hash the assertion claims' CODEC(ZSTD(1)),
    `send_root` FixedString(66) COMMENT 'Root of L2 to L1 messages the assertion claims' CODEC(ZSTD(1)),
    `inbox_batch` UInt64 COMMENT 'Sequencer batch the claimed state has read up to' CODEC(ZSTD(1)),
    `machine_status` UInt8 COMMENT 'Claimed machine status: 0 running, 1 finished, 2 errored' CODEC(ZSTD(1)),
    `wasm_module_root` FixedString(66) COMMENT 'WASM module root the assertion is checked against' CODEC(ZSTD(1)),
    `required_stake` Nullable(UInt256) COMMENT 'Stake required to make the assertion, in the stake token base unit, for BoLD assertions' CODEC(ZSTD(1)),
    `confirm_period_blocks` Nullable(UInt64) COMMENT 'L1 blocks the assertion must wait before it can be confirmed, for BoLD assertions' CODEC(ZSTD(1)),
    `sibling_count` UInt32 COMMENT 'Other assertions with the same parent. Above zero means rival claims, and so a challenge' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'pending, confirmed, rejected (by a NodeRejected event, or because a later assertion on the rollup was confirmed, which BoLD rollups signal no other way) or superseded (its rollup was replaced first)' CODEC(ZSTD(1)),
    `confirmed_block_number` Nullable(UInt32) COMMENT 'Block the assertion was confirmed in' CODEC(ZSTD(1)),
    `confirmed_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `confirmed_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction that confirmed the assertion' CODEC(ZSTD(1)),
    `confirmation_matches_claim` Nullable(Bool) COMMENT 'Whether the confirmed L2 block hash and send root equal the claimed ones' CODEC(ZSTD(1)),
    `outbox_root_set` Nullable(Bool) COMMENT 'Whether an Outbox recorded the confirmed send root in the confirming transaction' CODEC(ZSTD(1)),
    `rejected_block_number` Nullable(UInt32) COMMENT 'Block of the NodeRejected event, or of the confirmation that made the assertion unconfirmable' CODEC(ZSTD(1)),
    `rejected_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    PROJECTION p_by_block_date_time
    (
        SELECT *
        ORDER BY block_date_time
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_arbitrum_assertion_local', '{replica}', updated_date_time)
ORDER BY (chain, assertion_hash)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'The current state of every Arbitrum rollup assertion, before and after BoLD'
