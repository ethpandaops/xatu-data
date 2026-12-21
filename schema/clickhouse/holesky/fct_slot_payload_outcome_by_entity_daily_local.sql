CREATE TABLE holesky.fct_slot_payload_outcome_by_entity_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Start of the UTC day' CODEC(DoubleDelta, ZSTD(1)),
    `slot_in_epoch_group` LowCardinality(String) COMMENT 'Slot position within the epoch: 0, 1 or 2-31',
    `organisation` LowCardinality(String) COMMENT 'Organisation whose staking product holds the stake, from dim_validator_attribution as of the epoch, unknown when not attributed',
    `operator_organisation` LowCardinality(String) COMMENT 'Organisation that runs the validator keys, from dim_validator_attribution as of the epoch, unknown when not attributed',
    `slot_count` UInt32 COMMENT 'Scheduled proposals: block_count + orphaned_block_count + missed_slot_count' CODEC(ZSTD(1)),
    `block_count` UInt32 COMMENT 'Proposals whose block made the finalized chain' CODEC(ZSTD(1)),
    `orphaned_block_count` UInt32 COMMENT 'Proposals whose block was seen but did not make the finalized chain' CODEC(ZSTD(1)),
    `missed_slot_count` UInt32 COMMENT 'Proposals where no block was seen' CODEC(ZSTD(1)),
    `full_payload_count` UInt32 COMMENT 'Canonical blocks whose execution payload was delivered. Every canonical block before Gloas is full' CODEC(ZSTD(1)),
    `empty_payload_count` UInt32 COMMENT 'Canonical blocks the next canonical block built on without their payload. Gloas (ePBS) only' CODEC(ZSTD(1)),
    `unknown_payload_count` UInt32 COMMENT 'Canonical Gloas blocks without a canonical bid or successor to judge them by' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_slot_payload_outcome_by_entity_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(day_start_date)
ORDER BY (day_start_date, slot_in_epoch_group, organisation, operator_organisation)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', index_granularity = 8192
COMMENT 'Daily outcomes of scheduled block proposals per staking organisation and operator organisation, at slot 0, slot 1 and slots 2-31 of the epoch, from fct_slot_payload_outcome. Validators map to their organisation and operator organisation in dim_validator_attribution as of the epoch, and validators it does not name are unknown, so the rows of a day sum to fct_slot_payload_outcome_by_slot_in_epoch_daily. A key that no longer has proposals on a day keeps a row of zeros. Attribution includes Stakalytics data (pintail.xyz/staking, CC BY 4.0)'
