CREATE TABLE sepolia.fct_block_payload_settlement_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'The slot number' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'The wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'The epoch number' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'The wall clock time when the epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `block_root` String COMMENT 'The beacon block root' CODEC(ZSTD(1)),
    `builder_index` UInt64 COMMENT 'The winning builder\\'s index, 0 for a self-build (see is_self_build)' CODEC(ZSTD(1)),
    `is_self_build` Bool COMMENT 'The proposer built the payload itself' CODEC(ZSTD(1)),
    `block_hash` FixedString(66) COMMENT 'The execution block hash the bid committed to' CODEC(ZSTD(1)),
    `fee_recipient` String COMMENT 'The address the bid pays, lower-case hex' CODEC(ZSTD(1)),
    `value` UInt128 COMMENT 'The bid value in wei' CODEC(ZSTD(1)),
    `execution_payment` UInt128 COMMENT 'The payment the builder promised inside the payload, in wei, which the chain does not enforce' CODEC(ZSTD(1)),
    `payload_delivered` Bool COMMENT 'The next canonical block builds on this payload' CODEC(ZSTD(1)),
    `payment_status` LowCardinality(String) COMMENT 'no_payment for a zero bid, paid when a builder withdrawal paid it within 96 slots, otherwise unpaid',
    `paid_slot` Nullable(UInt32) COMMENT 'The slot whose withdrawals paid the bid' CODEC(ZSTD(1)),
    `settlement_delay_slots` Nullable(UInt32) COMMENT 'Slots from the bid to its payment' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_payload_settlement_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY (slot_start_date_time, block_root)
SETTINGS index_granularity = 8192
COMMENT 'Gloas (ePBS): per canonical block, whether the winning builder delivered its payload and whether the chain paid its bid'
