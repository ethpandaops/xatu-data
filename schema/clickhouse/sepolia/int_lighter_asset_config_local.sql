CREATE TABLE sepolia.int_lighter_asset_config_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain of the asset: lighter' CODEC(ZSTD(1)),
    `asset_index` UInt16 COMMENT 'Lighter asset index: 1 is ETH, 3 is USDC' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'ERC-20 token of the asset, null for ETH' CODEC(ZSTD(1)),
    `tick_size` UInt128 COMMENT 'Smallest units of the token, or wei for ETH, in one tick of the asset' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the RegisterAssetConfig event' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that registered the asset' CODEC(ZSTD(1)),
    `rollup` String COMMENT 'Lighter rollup contract that registered it, lowercase 0x-prefixed' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lighter_asset_config_local', '{replica}', updated_date_time)
ORDER BY (chain, asset_index)
SETTINGS index_granularity = 8192
COMMENT 'Every asset registered on the Lighter rollup contract, with its token and tick size'
