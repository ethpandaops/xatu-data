CREATE TABLE holesky.fct_attestation_liveness_by_entity_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'The slot number' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'The wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `epoch` UInt32 COMMENT 'The epoch number containing the slot' CODEC(DoubleDelta, ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'The wall clock time when the epoch started' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` String COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed' CODEC(ZSTD(1)),
    `entity` String ALIAS organisation COMMENT 'The organisation, under the column name readers used before the attribution roles',
    `attestation_count` UInt32 COMMENT 'Number of attestations for this entity' CODEC(ZSTD(1)),
    `missed_count` UInt32 COMMENT 'Number of missed attestations for this entity' CODEC(ZSTD(1)),
    PROJECTION p_by_slot
    (
        SELECT *
        ORDER BY slot
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_attestation_liveness_by_entity_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY (slot_start_date_time, organisation, operator_organisation)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Attestation liveness aggregated by organisation and operator organisation, preferring settled canonical participation over the real-time head view. One row per (slot, organisation, operator_organisation) with counts for both attested and missed attestations. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
