CREATE TABLE sepolia.int_op_dispute_game_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `game_address` String COMMENT 'Dispute game proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'move or resolved' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `parent_index` Nullable(UInt64) COMMENT 'Claim a move counters, for moves' CODEC(ZSTD(1)),
    `claim` Nullable(FixedString(66)) COMMENT 'Claim posted, for moves' CODEC(ZSTD(1)),
    `claimant` Nullable(String) COMMENT 'Account that posted the claim, for moves' CODEC(ZSTD(1)),
    `status` Nullable(UInt8) COMMENT 'Resolved status: 1 challenger wins, 2 defender wins' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_dispute_game_event_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (game_address, block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Moves and resolutions of OP Stack dispute games'
