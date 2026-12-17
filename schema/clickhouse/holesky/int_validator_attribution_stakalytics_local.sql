CREATE TABLE holesky.int_validator_attribution_stakalytics_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `validator_index` UInt32 COMMENT 'The index of the validator' CODEC(ZSTD(1)),
    `from_epoch` UInt32 COMMENT 'First epoch of the interval the validator kept this attribution' CODEC(ZSTD(1)),
    `to_epoch` Nullable(UInt32) COMMENT 'Epoch the interval ended, NULL while it is open' CODEC(ZSTD(1)),
    `organisation` LowCardinality(String) COMMENT 'Organisation behind the allocator, a Stakalytics entity id such as coinbase or lido, empty when unattributed',
    `allocator` LowCardinality(String) COMMENT 'Staking product or protocol module that chose the operator, such as coinbase/prime or lido/1, empty when unattributed',
    `allocator_basis` LowCardinality(String) COMMENT 'How the allocator is known: derived (read from protocol contracts), asserted (a recorded decision) or inferred (a heuristic)',
    `allocator_method` LowCardinality(String) COMMENT 'Stakalytics method behind the allocator, such as lido.signing_key or decision.attribute',
    `operator` String COMMENT 'Who runs the keys, such as a Lido node operator lido/1/10. Set on the interval holding snapshot_epoch, and on earlier intervals when every current validator of the box shares it or the validator kept its allocator, empty otherwise' CODEC(ZSTD(1)),
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation running the operator, set as operator is',
    `operator_basis` LowCardinality(String) COMMENT 'How the operator is known: derived, asserted or inferred',
    `operator_method` LowCardinality(String) COMMENT 'Stakalytics method behind the operator',
    `operator_owner` LowCardinality(String) COMMENT 'Ultimate owner of the operator organisation, where a Stakalytics decision records one',
    `principal` LowCardinality(String) COMMENT 'Whose ETH it is, where that differs from the allocator and a Stakalytics decision establishes it, on the interval holding snapshot_epoch only',
    `custodian` LowCardinality(String) COMMENT 'Who holds the withdrawal address for another, where a Stakalytics decision establishes it, on the interval holding snapshot_epoch only',
    `snapshot_epoch` UInt32 COMMENT 'Last epoch the loaded Stakalytics dataset covers' CODEC(ZSTD(1)),
    `load_rows` UInt32 COMMENT 'Rows in the load this row came from, so a reader can tell a load every shard has fully received' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_validator_attribution_stakalytics_local', '{replica}', updated_date_time)
ORDER BY (validator_index, from_epoch, updated_date_time)
SETTINGS index_granularity = 8192
COMMENT 'Validator attributions from Stakalytics (pintail.xyz/staking, CC BY 4.0): one row per validator per interval it kept one attribution, per load. Loads stay separate until the loader removes earlier ones. Mainnet only'
