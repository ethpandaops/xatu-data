CREATE TABLE mainnet.dim_validator_attribution_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `validator_index` UInt32 COMMENT 'The index of the validator' CODEC(ZSTD(1)),
    `from_epoch` UInt32 COMMENT 'First epoch this attribution applies to. A validator\\'s first row starts at 0, so it also covers the validator before activation' CODEC(ZSTD(1)),
    `to_epoch` Nullable(UInt32) COMMENT 'from_epoch of the validator\\'s next row, NULL on its current row' CODEC(ZSTD(1)),
    `organisation` LowCardinality(String) COMMENT 'Organisation whose staking product holds the stake, such as lido, coinbase or whale_<withdrawal address>, empty when unattributed',
    `allocator` LowCardinality(String) COMMENT 'Staking product or protocol module that chose the operator, such as coinbase/prime, lido/1 or rocket-pool/reth, empty when unknown',
    `operator` String COMMENT 'The single operator running the keys, such as the Lido node operator lido/1/10 or rocket-pool/node/<address>, empty when unknown' CODEC(ZSTD(1)),
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation behind the operator, such as figment for lido/1/10, empty when unknown. Lido CSM operators and Rocket Pool nodes usually have none',
    `principal` LowCardinality(String) COMMENT 'Whose ETH it is, where Stakalytics establishes that it differs from the allocator, empty otherwise. Current rows only',
    `custodian` LowCardinality(String) COMMENT 'Who holds the withdrawal address for another, where Stakalytics establishes it, empty otherwise. Current rows only',
    `organisation_source` LowCardinality(String) COMMENT 'Source of the organisation: stakalytics, rocketpool, cartographoor, dora, address_seed, address_match or whale_cluster',
    `organisation_basis` LowCardinality(String) COMMENT 'How the organisation is known: derived, asserted or inferred (Stakalytics and our own matching), or legacy (the address seed)',
    `operator_source` LowCardinality(String) COMMENT 'Source of the operator, or of the operator organisation where there is no operator, as organisation_source. Where the Rocket Pool registry names the node, the operator organisation can still come from Stakalytics',
    `operator_basis` LowCardinality(String) COMMENT 'How the operator is known, as organisation_basis'
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_validator_attribution_local', '{replica}', updated_date_time)
ORDER BY (validator_index, from_epoch)
SETTINGS index_granularity = 8192
COMMENT 'Who stands behind each validator as of each epoch: Stakalytics (pintail.xyz/staking, CC BY 4.0), then the Rocket Pool registry, our own validator ranges and names, the address seed, address matching and whale clusters'
