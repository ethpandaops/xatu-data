CREATE TABLE sepolia.int_eigenlayer_slashing_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'operator_slashed, operator_shares_slashed, beacon_chain_slashing_factor_decreased, burn_or_redistributable_shares_increased, burn_or_redistributable_shares_decreased, burnable_shares_decreased or burnable_eth_shares_increased. beacon_chain_slashing_factor_decreased follows any net balance decrease a pod checkpoint proves, not only beacon chain slashings',
    `operator` String COMMENT 'The slashed operator, lowercase 0x-prefixed, empty when the event has none' CODEC(ZSTD(1)),
    `staker` String COMMENT 'The pod owner for beacon_chain_slashing_factor_decreased, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `avs` String COMMENT 'The AVS of the slashing operator set, lowercase 0x-prefixed, empty when the event has none' CODEC(ZSTD(1)),
    `operator_set_id` Nullable(UInt32) COMMENT 'The slashing operator set id within the AVS' CODEC(ZSTD(1)),
    `slash_id` Nullable(UInt64) COMMENT 'The slash id within the operator set, for burn or redistribution events' CODEC(ZSTD(1)),
    `strategy` String COMMENT 'The slashed strategy, lowercase 0x-prefixed. The native ETH placeholder 0xbeac0eeeeeeeeeeeeeeeeeeeeeeeeeeeeeebeac0 for burnable_eth_shares_increased. Empty for beacon_chain_slashing_factor_decreased and for an operator_slashed event that lists no strategies' CODEC(ZSTD(1)),
    `wad_slashed` Nullable(UInt256) COMMENT 'The fraction of the whole stake of the operator in the strategy that was slashed, where 1e18 is all of it, for operator_slashed' CODEC(ZSTD(1)),
    `shares` Nullable(UInt256) COMMENT 'Shares slashed from the operator and its queued withdrawals for operator_shares_slashed, or shares marked for or cleared from burning or redistribution' CODEC(ZSTD(1)),
    `slashing_factor_before` Nullable(UInt64) COMMENT 'The beacon chain slashing factor of the pod owner before the decrease, where 1e18 is unslashed' CODEC(ZSTD(1)),
    `slashing_factor_after` Nullable(UInt64) COMMENT 'The beacon chain slashing factor of the pod owner after the decrease, where 1e18 is unslashed' CODEC(ZSTD(1)),
    `description` String COMMENT 'The description the AVS gave for the slashing, for operator_slashed' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_eigenlayer_slashing_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_date_time, event_block_number, log_index, strategy)
SETTINGS index_granularity = 8192
COMMENT 'EigenLayer slashing events: operators slashed by AVS operator sets (one row per strategy), slashed operator shares, beacon chain slashing factor decreases and burn or redistribution of slashed shares'
