CREATE TABLE mainnet.int_bridge_contract_implementation_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the write' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that changed the slot' CODEC(ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the contract bridges to, from dim_bridge_contract' CODEC(ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'Role of the contract, from dim_bridge_contract' CODEC(ZSTD(1)),
    `address` String COMMENT 'Proxy whose slot changed, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `slot_name` LowCardinality(String) COMMENT 'EIP-1967 slot: implementation, admin or secondary_implementation' CODEC(ZSTD(1)),
    `previous_address` String COMMENT 'Address in the slot before the transaction, the zero address if unset' CODEC(ZSTD(1)),
    `new_address` String COMMENT 'Address in the slot after the transaction' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_bridge_contract_implementation_local', '{replica}', updated_date_time)
ORDER BY (address, slot_name, block_number, transaction_hash)
SETTINGS index_granularity = 8192
COMMENT 'Implementation and admin changes of the proxies in dim_bridge_contract, from their EIP-1967 storage slots'
