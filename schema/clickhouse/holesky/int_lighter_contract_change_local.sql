CREATE TABLE holesky.int_lighter_contract_change_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain of the contract: lighter' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the change' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the change' CODEC(ZSTD(1)),
    `contract` String COMMENT 'Contract changed, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `contract_role` LowCardinality(String) COMMENT 'Role of the contract in dim_bridge_contract: rollup, governance or upgrade_gatekeeper' CODEC(ZSTD(1)),
    `change` LowCardinality(String) COMMENT 'verifier, desert_verifier, governance, additional, state_root_verifier, desert_mode, pause_started, pause_extended, pause_ended, pause_guardian, emergency_guardian, governor, validator_added, validator_removed, upgrade_announced, upgrade_cancelled or notice_period' CODEC(ZSTD(1)),
    `previous_value` String COMMENT 'Address before a storage or guardian change, false for desert_mode, empty otherwise' CODEC(ZSTD(1)),
    `new_value` String COMMENT 'Address after a storage, guardian, governor or validator change, true for desert_mode, the pause tier and expiry, the announced targets with version and notice, the cancelled version, or the notice period in seconds' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_contract_change_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, contract, change, new_value)
SETTINGS index_granularity = 8192
COMMENT 'Every change to the verifiers, governance, pauses and upgrade schedule of the Lighter contracts, and desert mode'
