CREATE TABLE holesky.int_arbitrum_config_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the contract, such as arbitrum_one or robinhood_chain' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `item_index` UInt16 COMMENT 'Position in the event\\'s address list, for validators_set and stakers_force_refunded, which have one row per address, and 0 otherwise' CODEC(ZSTD(1)),
    `contract` String COMMENT 'Contract that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'Decoded event, such as validators_set, base_stake_set, allow_list_enabled_updated, batch_poster_set, inbox_toggle, assertion_force_confirmed, gateway_set or target_call_executed' CODEC(ZSTD(1)),
    `subject_address` Nullable(String) COMMENT 'Address the event is about: the validator, staker, batch poster, allowlisted user, inbox, outbox, challenge manager, L1 token, new secondary implementation or call target' CODEC(ZSTD(1)),
    `related_address` Nullable(String) COMMENT 'Second address: the gateway for gateway_set, the L2 token for token_set, the withdrawal address for user_stake_updated' CODEC(ZSTD(1)),
    `enabled` Nullable(Bool) COMMENT 'The bool the event emits: true enables the validator, batch poster, sequencer, inbox, outbox, allowlist or allowlisted user, but means the whitelist is off for validator_whitelist_disabled_set and the inbox is paused for pause_toggled' CODEC(ZSTD(1)),
    `value` Nullable(UInt256) COMMENT 'Number the event sets: base stake or final stake in wei, a period in blocks, a call value, a chain id, or the owner function id, whose meaning depends on the contract' CODEC(ZSTD(1)),
    `value_bytes32` Nullable(FixedString(66)) COMMENT 'Hash the event carries: the wasm module root, keyset hash or forced assertion hash, 0x-prefixed' CODEC(ZSTD(1)),
    `topic0` String COMMENT 'Event signature hash' CODEC(ZSTD(1)),
    `data` Nullable(String) COMMENT 'Event data as emitted, 0x-prefixed hex, for fields not decoded above such as call data and time bounds' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_arbitrum_config_event_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index, item_index)
SETTINGS index_granularity = 8192
COMMENT 'Governance and permission changes on Arbitrum bridge contracts: validators, stakes, rollup settings, forced assertions, allowlists, batch posters, inbox and outbox changes, gateway registrations and UpgradeExecutor calls'
