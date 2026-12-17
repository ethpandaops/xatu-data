CREATE TABLE mainnet.int_op_dispute_game_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `factory` String COMMENT 'DisputeGameFactory proxy, lowercase 0x-prefixed. dim_bridge_contract names the chain of the factories it lists' CODEC(ZSTD(1)),
    `game_address` String COMMENT 'Dispute game proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `game_type` UInt32 COMMENT 'Game type' CODEC(ZSTD(1)),
    `root_claim` FixedString(66) COMMENT 'Root claim the game was created with' CODEC(ZSTD(1)),
    `l2_sequence_number` Nullable(UInt64) COMMENT 'First word of the game extra data: the L2 block number, or the L2 timestamp for super-root games' CODEC(ZSTD(1)),
    `creator` Nullable(String) COMMENT 'Account that called the factory, from the call trace' CODEC(ZSTD(1)),
    `bond` Nullable(UInt256) COMMENT 'Bond paid to create the game, in wei' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the DisputeGameCreated event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that created the game' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the DisputeGameCreated event in the block' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_op_dispute_game_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (factory, block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every dispute game created by an OP Stack DisputeGameFactory on L1'
