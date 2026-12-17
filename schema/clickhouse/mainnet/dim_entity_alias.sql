CREATE TABLE mainnet.dim_entity_alias
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `name` String COMMENT 'A retired MigaLabs entity label' CODEC(ZSTD(1)),
    `organisation` String COMMENT 'Organisation the label maps to: a Stakalytics entity id, or our own id where Stakalytics names none' CODEC(ZSTD(1)),
    `operator_organisation` String COMMENT 'Operator organisation the label maps to, empty when it does not name one' CODEC(ZSTD(1)),
    `method` LowCardinality(String) COMMENT 'How the label was mapped: stakalytics_majority (at least 90% of its stake), stakalytics_name (same name), lido_operator (a Lido node operator label), hand, own, whale_majority (an old whale_<prefix> name whose stake Stakalytics mostly attributes to one organisation) or whale_address (the whale cluster of its largest unattributed withdrawal address)'
)
ENGINE = Distributed('{cluster}', 'mainnet', 'dim_entity_alias_local', cityHash64(name))
COMMENT 'Crosswalk from the retired MigaLabs entity labels to organisations'
