CREATE TABLE holesky.int_eigenlayer_staker_event
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'The event in snake_case: deposit, pod_shares_updated, new_total_shares, staker_delegated, staker_undelegated, staker_force_undelegated, operator_shares_increased or operator_shares_decreased',
    `staker` String COMMENT 'The staker (the pod owner for pod share events), lowercase 0x-prefixed. Empty for operator_shares_decreased events caused by slashing' CODEC(ZSTD(1)),
    `operator` String COMMENT 'The operator for delegation and operator share events, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `strategy` String COMMENT 'The strategy for deposit and share events, lowercase 0x-prefixed. Pod share events use the EigenLayer native ETH placeholder 0xbeac0eeeeeeeeeeeeeeeeeeeeeeeeeeeeeebeac0' CODEC(ZSTD(1)),
    `token` String COMMENT 'The deposited token for deposit events before the slashing upgrade, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `shares` Int256 COMMENT 'Shares deposited or added or removed for the operator, the signed share change for pod_shares_updated, or the new total of the pod owner for new_total_shares. 0 for delegation events. Pod share removals emit only new_total_shares or nothing, so pod_shares_updated does not sum to a balance' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'holesky', 'int_eigenlayer_staker_event_local', cityHash64(staker))
COMMENT 'EigenLayer staker events: deposits into strategies, EigenPod share changes, delegation to and undelegation from operators, and operator share changes'
