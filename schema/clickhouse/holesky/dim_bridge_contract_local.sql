CREATE TABLE holesky.dim_bridge_contract_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the contract bridges to, such as op_mainnet, base, unichain or arbitrum_one' CODEC(ZSTD(1)),
    `protocol` LowCardinality(String) COMMENT 'Bridge protocol family, such as op_stack or arbitrum' CODEC(ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'What the contract does for the bridge, such as portal, eth_lockbox or dispute_game_factory' CODEC(ZSTD(1)),
    `address` String COMMENT 'Contract address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `start_block` UInt32 COMMENT 'First block the contract held this role (inclusive)' CODEC(DoubleDelta, ZSTD(1)),
    `end_block` Nullable(UInt32) COMMENT 'Last block the contract held this role (inclusive), or null while it still does' CODEC(ZSTD(1)),
    `holds_eth` Bool COMMENT 'Whether the contract holds bridged ETH between start_block and end_block' CODEC(ZSTD(1)),
    `holds_tokens` Bool COMMENT 'Whether the contract holds bridged ERC-20 tokens between start_block and end_block' CODEC(ZSTD(1)),
    `shared_with` Array(LowCardinality(String)) COMMENT 'Other chains served by the same contract, which is listed once under chain' CODEC(ZSTD(1)),
    `label` String COMMENT 'Human-readable contract name' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_bridge_contract_local', '{replica}', updated_date_time)
ORDER BY (chain, role, address, start_block)
SETTINGS index_granularity = 8192
COMMENT 'Bridge contracts on this network: one row per contract, role and block range'
