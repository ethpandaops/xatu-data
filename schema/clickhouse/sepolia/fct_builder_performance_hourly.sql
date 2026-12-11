CREATE TABLE sepolia.fct_builder_performance_hourly
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The hour (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `builder_index` UInt64 COMMENT 'The builder\\'s index, 0 for self-builds (see is_self_build)' CODEC(ZSTD(1)),
    `is_self_build` Bool COMMENT 'The row counts self-builds' CODEC(ZSTD(1)),
    `blocks_won` UInt32 COMMENT 'Canonical blocks whose winning bid was the builder\\'s' CODEC(ZSTD(1)),
    `delivered_count` UInt32 COMMENT 'Won blocks whose payload became canonical' CODEC(ZSTD(1)),
    `withheld_count` UInt32 COMMENT 'Won blocks whose payload did not become canonical' CODEC(ZSTD(1)),
    `paid_count` UInt32 COMMENT 'Non-zero bids a builder withdrawal paid' CODEC(ZSTD(1)),
    `unpaid_count` UInt32 COMMENT 'Non-zero bids no builder withdrawal paid within 96 slots' CODEC(ZSTD(1)),
    `value` UInt128 COMMENT 'Sum of the won bids, in wei' CODEC(ZSTD(1)),
    `paid_value` UInt128 COMMENT 'Sum of the paid bids, in wei' CODEC(ZSTD(1)),
    `unpaid_value` UInt128 COMMENT 'Sum of the unpaid bids, in wei' CODEC(ZSTD(1)),
    `execution_payment` UInt128 COMMENT 'Sum of the promised in-payload payments, in wei' CODEC(ZSTD(1)),
    `avg_settlement_delay_slots` Nullable(Float64) COMMENT 'Average slots from bid to payment over the paid bids' CODEC(ZSTD(1)),
    `max_settlement_delay_slots` Nullable(UInt32) COMMENT 'Longest slots from bid to payment over the paid bids' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'fct_builder_performance_hourly_local', cityHash64(hour_start_date_time, builder_index))
COMMENT 'Gloas (ePBS): per hour and builder, blocks won, payloads delivered and bids paid'
