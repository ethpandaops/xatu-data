CREATE TABLE mainnet.dim_entity_address_seed_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `withdrawal_address` String COMMENT 'Withdrawal address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `organisation` String COMMENT 'Organisation the address maps to' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Operator organisation the address maps to, empty when the labels did not say' CODEC(ZSTD(1)),
    `migalabs_name` String COMMENT 'The retired MigaLabs label the address was seeded from' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/dim_entity_address_seed_local', '{replica}', updated_date_time)
ORDER BY withdrawal_address
SETTINGS index_granularity = 8192
COMMENT 'Withdrawal addresses whose validators Stakalytics leaves unattributed and the retired MigaLabs labels named one way (at least 90% of their stake), mapped once to organisations through dim_entity_alias'
