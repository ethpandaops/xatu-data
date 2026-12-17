CREATE TABLE holesky.dim_stakalytics_entity
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `entity` String COMMENT 'Stakalytics entity id, such as coinbase/prime, stable across releases' CODEC(ZSTD(1)),
    `name` String COMMENT 'Display name' CODEC(ZSTD(1)),
    `kind` LowCardinality(String) COMMENT 'Kind of entity, such as exchange, node_operator or liquid_staking_protocol',
    `parent` String COMMENT 'Parent entity id, empty for an organisation' CODEC(ZSTD(1)),
    `organisation` String COMMENT 'Top of the entity chain of parents' CODEC(ZSTD(1)),
    `owner` String COMMENT 'Ultimate owner of an operator organisation, where a Stakalytics decision records one' CODEC(ZSTD(1)),
    `url` String COMMENT 'Website' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'holesky', 'dim_stakalytics_entity_local', cityHash64(entity))
COMMENT 'Entities named by Stakalytics (pintail.xyz/staking, CC BY 4.0). Mainnet only'
