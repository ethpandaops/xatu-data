CREATE TABLE mainnet.int_eigenlayer_pod_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'The pod event in snake_case: eigen_pod_staked, restaking_activated, validator_restaked, validator_balance_updated, full_withdrawal_redeemed, partial_withdrawal_redeemed, restaked_beacon_chain_eth_withdrawn, non_beacon_chain_eth_received, checkpoint_created, checkpoint_finalized, validator_checkpointed, validator_withdrawn, switch_to_compounding_requested, consolidation_requested, exit_requested or withdrawal_requested',
    `pod_address` String COMMENT 'The EigenPod that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `validator_index` Nullable(UInt32) COMMENT 'The beacon validator index, for validator events from pods up to v1.5.0, which name validators by index' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'The validator public key for eigen_pod_staked events up to v1.5.0, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `pubkey_hash` String COMMENT 'sha256(pubkey ++ bytes16(0)) of the validator, as pods name validators from v1.6.0 on, also computed for eigen_pod_staked events that carry the full key, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `target_pubkey_hash` String COMMENT 'The pubkey hash of the target validator for consolidation_requested events, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `proof_date_time` Nullable(DateTime) COMMENT 'Beacon chain timestamp the event proves against: the checkpoint timestamp, the balance timestamp, or the withdrawal timestamp. Null when the event has none, or when a balance proof comes from a pod that has never checkpointed' CODEC(ZSTD(1)),
    `amount_gwei` Nullable(UInt64) COMMENT 'The proven validator balance for validator_balance_updated (capped at 32 ETH before checkpoints, and emitted by checkpoints only when it changed), the withdrawn amount for full_withdrawal_redeemed and partial_withdrawal_redeemed, or the requested amount for withdrawal_requested, in gwei' CODEC(ZSTD(1)),
    `amount_wei` Nullable(Int256) COMMENT 'The ETH amount for restaked_beacon_chain_eth_withdrawn and non_beacon_chain_eth_received, or the total share change for checkpoint_finalized, in wei' CODEC(ZSTD(1)),
    `recipient` String COMMENT 'The ETH recipient for withdrawal events, lowercase 0x-prefixed, otherwise empty' CODEC(ZSTD(1)),
    `validator_count` Nullable(UInt32) COMMENT 'The number of active validators a checkpoint_created event will prove' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_eigenlayer_pod_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (pod_address, event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Events emitted by EigenLayer EigenPods: validator restaking proofs, balance updates, checkpoints, withdrawals and execution-layer requests'
