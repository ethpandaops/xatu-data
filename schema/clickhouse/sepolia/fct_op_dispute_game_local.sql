CREATE TABLE sepolia.fct_op_dispute_game_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain of the factory, such as op_mainnet or base' CODEC(ZSTD(1)),
    `shared_with` Array(LowCardinality(String)) COMMENT 'Other chains whose withdrawals the factory games secure' CODEC(ZSTD(1)),
    `factory` String COMMENT 'DisputeGameFactory proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `game_index` UInt64 COMMENT 'Position of the game in the factory' CODEC(ZSTD(1)),
    `game_address` String COMMENT 'Dispute game proxy, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `game_type` UInt32 COMMENT 'Game type' CODEC(ZSTD(1)),
    `root_claim` FixedString(66) COMMENT 'Root claim the game was created with' CODEC(ZSTD(1)),
    `l2_sequence_number` Nullable(UInt64) COMMENT 'L2 block number, or L2 timestamp for super-root games' CODEC(ZSTD(1)),
    `creator` Nullable(String) COMMENT 'Account that called the factory' CODEC(ZSTD(1)),
    `bond` Nullable(UInt256) COMMENT 'Bond paid to create the game, in wei' CODEC(ZSTD(1)),
    `created_block_number` UInt32 COMMENT 'Block the game was created in' CODEC(DoubleDelta, ZSTD(1)),
    `created_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(DoubleDelta, ZSTD(1)),
    `move_count` UInt32 COMMENT 'Counter-claims posted against the root claim and later claims' CODEC(ZSTD(1)),
    `last_move_date_time` Nullable(DateTime) COMMENT 'Timestamp of the block of the latest move' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'in_progress, challenger_wins or defender_wins' CODEC(ZSTD(1)),
    `resolved_block_number` Nullable(UInt32) COMMENT 'Block the game resolved in' CODEC(ZSTD(1)),
    `resolved_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    PROJECTION p_by_created_date_time
    (
        SELECT *
        ORDER BY created_date_time
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_op_dispute_game_local', '{replica}', updated_date_time)
ORDER BY (factory, game_address)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', lightweight_mutation_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Current state of every dispute game of the OP Stack chains in dim_bridge_contract: one row per game'
