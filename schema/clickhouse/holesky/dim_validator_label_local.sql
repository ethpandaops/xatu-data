CREATE TABLE holesky.dim_validator_label_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'Attribution role: organisation (whose staking product holds the stake), allocator (the product or module that chose the operator), operator_organisation (the company running the keys), operator (the single operator, such as a Lido node operator), principal (whose ETH it is, where Stakalytics names it) or custodian (who holds the withdrawal address, where Stakalytics names it)',
    `label` String COMMENT 'The label, as dim_validator_attribution writes it' CODEC(ZSTD(1)),
    `display_name` String COMMENT 'Name to show: the Stakalytics entity name, else for an operator organisation the Stakalytics name of its validators\\' most common operator, else for an organisation its retired MigaLabs name, else the label' CODEC(ZSTD(1)),
    `kind` LowCardinality(String) COMMENT 'Stakalytics entity kind, such as exchange or node_operator, empty when Stakalytics has no entity for the label',
    `url` String COMMENT 'The entity\\'s website, from Stakalytics' CODEC(ZSTD(1)),
    `source` LowCardinality(String) COMMENT 'Source most of its validators take this label from: stakalytics, rocketpool, cartographoor, dora, address_seed, address_match or whale_cluster',
    `basis` LowCardinality(String) COMMENT 'How most of them are known: derived, asserted, inferred or legacy, empty for principal and custodian',
    `method` LowCardinality(String) COMMENT 'Stakalytics method behind most of them, such as lido.signing_key or decision.attribute, empty for other sources',
    `validator_count` UInt32 COMMENT 'Active validators (active_ongoing, active_exiting or active_slashed in dim_validator) currently carrying the label. Labels whose validators have all exited stay with 0' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_validator_label_local', '{replica}', updated_date_time)
ORDER BY (role, label)
SETTINGS index_granularity = 8192
COMMENT 'Every label of each attribution role with its display name and the evidence behind it. Names, kinds and websites come from Stakalytics (pintail.xyz/staking, CC BY 4.0)'
