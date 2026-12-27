CREATE TABLE sepolia.int_bridge_contract_change_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the contract bridges to, from dim_bridge_contract' CODEC(ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'Role of the contract, from dim_bridge_contract' CODEC(ZSTD(1)),
    `address` String COMMENT 'Contract that emitted the event, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'Event name in snake case, such as ownership_transferred, role_granted, paused or config_update' CODEC(ZSTD(1)),
    `change_type` LowCardinality(String) COMMENT 'upgrade, admin, role, pause, initialize, config, custody, verifier or safeguard' CODEC(ZSTD(1)),
    `new_address` String COMMENT 'Address the event sets or names, such as the new owner, account, Safe module, implementation or lockbox, or empty' CODEC(ZSTD(1)),
    `previous_address` String COMMENT 'Address the event replaces or removes, or empty' CODEC(ZSTD(1)),
    `topic0` String COMMENT 'Event signature hash' CODEC(ZSTD(1)),
    `topic1` String COMMENT 'First indexed argument, or empty' CODEC(ZSTD(1)),
    `topic2` String COMMENT 'Second indexed argument, or empty' CODEC(ZSTD(1)),
    `topic3` String COMMENT 'Third indexed argument, or empty' CODEC(ZSTD(1)),
    `data` String COMMENT 'ABI-encoded non-indexed arguments' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_bridge_contract_change_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Ownership, role, pause, Safe, initialization, configuration and custody migration events of the contracts in dim_bridge_contract, one row per event. EIP-1967 proxy upgrades and admin changes are in int_bridge_contract_implementation'
