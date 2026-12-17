CREATE TABLE mainnet.fct_execution_request_outcome_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) the outcome was decided: the day of the first snapshot after the block for withdrawal and consolidation requests, the day a deposit left the pending deposit queue' CODEC(DoubleDelta, ZSTD(1)),
    `request_type` LowCardinality(String) COMMENT 'deposit, exit_request, withdrawal_request, switch_to_compounding or consolidation',
    `status` LowCardinality(String) COMMENT 'applied, rejected or unknown',
    `rejection_reason` LowCardinality(String) COMMENT 'Rejection reason as in fct_execution_request_outcome, empty unless rejected',
    `request_count` UInt32 COMMENT 'Requests with this outcome' CODEC(ZSTD(1)),
    `validator_count` UInt32 COMMENT 'Distinct pubkeys the requests named (consolidation sources)' CODEC(ZSTD(1)),
    `source_address_count` UInt32 COMMENT 'Distinct source addresses of withdrawal and consolidation requests. 0 for deposits' CODEC(ZSTD(1)),
    `applied_amount` UInt64 COMMENT 'Gwei applied: deposits and the partial withdrawals queued. 0 for other types and rejected requests' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_execution_request_outcome_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, request_type, status, rejection_reason)
SETTINGS index_granularity = 8192
COMMENT 'Daily execution layer requests by type, outcome and rejection reason, by the day the outcome was decided (for deposits, the day they left the pending deposit queue)'
