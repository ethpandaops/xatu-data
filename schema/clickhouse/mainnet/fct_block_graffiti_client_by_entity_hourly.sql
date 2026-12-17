CREATE TABLE mainnet.fct_block_graffiti_client_by_entity_hourly
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The wall clock time at the start of the hour' CODEC(DoubleDelta, ZSTD(1)),
    `organisation` LowCardinality(String) COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, unknown when not attributed',
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed',
    `entity` LowCardinality(String) ALIAS organisation COMMENT 'The organisation, under the column name readers used before the attribution roles',
    `consensus_client` LowCardinality(String) COMMENT 'Consensus client named by the block graffiti, or unknown' CODEC(ZSTD(1)),
    `execution_client` LowCardinality(String) COMMENT 'Execution client named by the block graffiti, or unknown' CODEC(ZSTD(1)),
    `block_count` UInt32 COMMENT 'Number of canonical blocks in the hour from this entity with this consensus and execution client pair' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'mainnet', 'fct_block_graffiti_client_by_entity_hourly_local', cityHash64(hour_start_date_time, organisation, operator_organisation, consensus_client, execution_client))
COMMENT 'Hourly canonical block counts per proposer organisation and operator organisation and consensus and execution client pair named by block graffiti. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
