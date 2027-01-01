CREATE TABLE holesky.fct_execution_request_outcome_hourly_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `hour_start_date_time` DateTime COMMENT 'The hour (UTC) the outcome was decided: the hour of the first snapshot after the block for withdrawal and consolidation requests, the hour a deposit left the pending deposit queue' CODEC(DoubleDelta, ZSTD(1)),
    `request_type` LowCardinality(String) COMMENT 'deposit, exit_request, withdrawal_request, switch_to_compounding or consolidation',
    `status` LowCardinality(String) COMMENT 'applied, rejected or unknown',
    `rejection_reason` LowCardinality(String) COMMENT 'Rejection reason as in fct_execution_request_outcome, empty unless rejected',
    `request_count` UInt32 COMMENT 'Requests with this outcome' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_outcome_hourly_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(hour_start_date_time)
ORDER BY (hour_start_date_time, request_type, status, rejection_reason)
SETTINGS index_granularity = 8192
COMMENT 'Hourly execution layer requests by type, outcome and rejection reason, by the hour the outcome was decided (for deposits, the hour they left the pending deposit queue)'
