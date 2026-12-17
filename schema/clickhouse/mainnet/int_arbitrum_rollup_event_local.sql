CREATE TABLE mainnet.int_arbitrum_rollup_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the contract, such as arbitrum_one' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `contract` String COMMENT 'Rollup or Outbox that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'node_created, node_confirmed, node_rejected, challenge_started (rollups before BoLD), assertion_created, assertion_confirmed (BoLD rollups) or send_root_updated (Outbox)' CODEC(ZSTD(1)),
    `assertion_hash` Nullable(FixedString(66)) COMMENT 'Assertion hash, or the node hash before BoLD. Null for events that name a node by number' CODEC(ZSTD(1)),
    `parent_assertion_hash` Nullable(FixedString(66)) COMMENT 'Assertion or node the new one builds on, for created events' CODEC(ZSTD(1)),
    `node_num` Nullable(UInt64) COMMENT 'Node number, for rollups before BoLD. The challenged node for challenge_started' CODEC(ZSTD(1)),
    `l2_block_hash` Nullable(FixedString(66)) COMMENT 'L2 block hash the assertion claims or confirms' CODEC(ZSTD(1)),
    `send_root` Nullable(FixedString(66)) COMMENT 'Root of L2 to L1 messages the assertion claims or confirms' CODEC(ZSTD(1)),
    `inbox_batch` Nullable(UInt64) COMMENT 'Sequencer batch the claimed state has read up to, for created events' CODEC(ZSTD(1)),
    `inbox_position` Nullable(UInt64) COMMENT 'Position within that batch, for created events' CODEC(ZSTD(1)),
    `machine_status` Nullable(UInt8) COMMENT 'Claimed machine status: 0 running, 1 finished, 2 errored, for created events' CODEC(ZSTD(1)),
    `inbox_max_count` Nullable(UInt64) COMMENT 'Sequencer batches posted when the assertion was made, for created events' CODEC(ZSTD(1)),
    `wasm_module_root` Nullable(FixedString(66)) COMMENT 'WASM module root the assertion is checked against, for created events. For BoLD, the root its parent recorded' CODEC(ZSTD(1)),
    `required_stake` Nullable(UInt256) COMMENT 'Stake required to make the assertion, in the stake token base unit, as its parent recorded, for BoLD assertions' CODEC(ZSTD(1)),
    `challenge_manager` Nullable(String) COMMENT 'Challenge manager that settles rivals of the assertion, as its parent recorded, for BoLD assertions' CODEC(ZSTD(1)),
    `confirm_period_blocks` Nullable(UInt64) COMMENT 'L1 blocks the assertion must wait before it can be confirmed, as its parent recorded, for BoLD assertions' CODEC(ZSTD(1)),
    `challenge_index` Nullable(UInt64) COMMENT 'Challenge number, for challenge_started' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_arbitrum_rollup_event_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Assertion, confirmation and challenge events of Arbitrum rollups, and Outbox send root updates'
