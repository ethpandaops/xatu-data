CREATE TABLE holesky.fct_bridge_contract_change_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the change' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the change' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block, 0 for changes read from storage' CODEC(ZSTD(1)),
    `item_index` UInt32 COMMENT 'Entry within an event that sets several values, 0 otherwise' CODEC(ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the contract bridges to, from dim_bridge_contract, such as op_mainnet, arbitrum_one, lighter or layerzero' CODEC(ZSTD(1)),
    `protocol` LowCardinality(String) COMMENT 'Bridge protocol family, from dim_bridge_contract' CODEC(ZSTD(1)),
    `address` String COMMENT 'Contract that changed, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `label` String COMMENT 'Human-readable contract name from dim_bridge_contract' CODEC(ZSTD(1)),
    `shared_with` Array(LowCardinality(String)) COMMENT 'Other chains the contract serves, from dim_bridge_contract at the block of the change' CODEC(ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'Role of the contract in dim_bridge_contract at the block of the change' CODEC(ZSTD(1)),
    `change_type` LowCardinality(String) COMMENT 'upgrade (new code), admin (proxy admin, Safe signers, guards and modules, governance), owner, pause, unpause, permission (roles, allowlists, validators, provers, sequencers, delegates), initialize, custody (moving bridged funds, or authorising the contracts that can move them), verifier, safeguard (a proof check, delay or limit that stands between a claim and its payout), game_type, dvn_config (LayerZero DVNs and confirmations) or config' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'The change as its source model names it, such as implementation_slot_set, ownership_transferred, validators_set or uln_config_set' CODEC(ZSTD(1)),
    `subject` String COMMENT 'What the change applies to when it is not the contract itself: the role hash, validator, prover, game type, proof type or pause type, or LayerZero app and remote endpoint as app@eid. Empty otherwise' CODEC(ZSTD(1)),
    `previous_value` String COMMENT 'Value before the change when the source records it, such as the previous implementation, owner or guardian, otherwise empty' CODEC(ZSTD(1)),
    `new_value` String COMMENT 'Value after the change: an address, a number or a flag as text, or for LayerZero DVN settings the confirmations, required and optional DVNs and threshold, where default means the app inherits the default and none means it has none' CODEC(ZSTD(1)),
    `source` LowCardinality(String) COMMENT 'Model the change comes from' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_bridge_contract_change_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(block_date_time)
ORDER BY (block_date_time, chain, address, transaction_hash, log_index, item_index, event_name, new_value)
SETTINGS index_granularity = 8192
COMMENT 'One timeline of upgrades, admin, owner, pause, permission and configuration changes of every contract in dim_bridge_contract and the LayerZero settings of its apps, from the bridge change models. EIP-1967 upgrades keep one row per proxy and transaction'
