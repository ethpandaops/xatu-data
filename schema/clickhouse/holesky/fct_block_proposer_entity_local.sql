CREATE TABLE holesky.fct_block_proposer_entity_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'The slot number' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'The wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'The epoch number containing the slot' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'The wall clock time when the epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` Nullable(String) COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, NULL when not attributed' CODEC(ZSTD(1)),
    `allocator` Nullable(String) COMMENT 'Staking product or protocol module that chose the operator, such as coinbase/prime or lido/1, from dim_validator_attribution as of the epoch, NULL when not attributed' CODEC(ZSTD(1)),
    `operator_organisation` Nullable(String) COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, NULL when not attributed' CODEC(ZSTD(1)),
    `operator` Nullable(String) COMMENT 'The specific operator, such as a Lido node operator or rocket-pool/node/<address>, from dim_validator_attribution as of the epoch, NULL when not attributed' CODEC(ZSTD(1)),
    `entity` Nullable(String) ALIAS organisation COMMENT 'The organisation, under the column name readers used before the attribution roles',
    PROJECTION p_by_slot
    (
        SELECT *
        ORDER BY slot
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_block_proposer_entity_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY slot_start_date_time
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Block proposer organisation, allocator, operator organisation and operator for the unfinalized chain. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
