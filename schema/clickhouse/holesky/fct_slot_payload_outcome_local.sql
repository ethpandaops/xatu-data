CREATE TABLE holesky.fct_slot_payload_outcome_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(ZSTD(1)),
    `slot` UInt32 COMMENT 'Beacon slot' CODEC(ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Start of the slot in UTC' CODEC(ZSTD(1)),
    `epoch` UInt32 COMMENT 'Epoch containing the slot' CODEC(ZSTD(1)),
    `epoch_start_date_time` DateTime COMMENT 'Start of the epoch in UTC' CODEC(ZSTD(1)),
    `slot_in_epoch` UInt8 COMMENT 'Zero-based slot offset within the epoch' CODEC(ZSTD(1)),
    `proposer_validator_index` UInt32 COMMENT 'Scheduled proposer validator index' CODEC(ZSTD(1)),
    `block_root` Nullable(String) COMMENT 'Canonical or orphaned beacon root, null for missed proposals' CODEC(ZSTD(1)),
    `proposal_status` LowCardinality(String) COMMENT 'canonical, orphaned or missed' CODEC(ZSTD(1)),
    `payload_outcome` LowCardinality(String) COMMENT 'full, empty, missed (including orphaned) or unknown if either canonical bid is missing' CODEC(ZSTD(1)),
    `builder_index` Nullable(UInt64) COMMENT 'Winning builder index, null without a canonical bid. Self-builds store 0, which is also a real builder, so check is_self_build' CODEC(ZSTD(1)),
    `is_self_build` Nullable(Bool) COMMENT 'True for a self-build, null without a canonical bid' CODEC(ZSTD(1)),
    `ptc_validators` Nullable(UInt32) COMMENT 'Included PTC votes, zero when none were included and null without a PTC record' CODEC(ZSTD(1)),
    `payload_present_votes` Nullable(UInt32) COMMENT 'Included PTC votes for payload presence' CODEC(ZSTD(1)),
    `blob_data_available_votes` Nullable(UInt32) COMMENT 'Included PTC votes for blob availability' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_slot_payload_outcome_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY slot_start_date_time
SETTINGS index_granularity = 8192
COMMENT 'Canonical execution outcome for each scheduled proposal, independent of the PTC verdict'
