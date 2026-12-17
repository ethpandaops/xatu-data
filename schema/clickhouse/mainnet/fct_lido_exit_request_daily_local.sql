CREATE TABLE mainnet.fct_lido_exit_request_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'Start of the day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `staking_module_id` UInt32 COMMENT 'Lido staking module from the exit requests' CODEC(ZSTD(1)),
    `node_operator_id` UInt64 COMMENT 'Node operator ID within the module' CODEC(ZSTD(1)),
    `exit_requests` UInt32 COMMENT 'Exit requests Lido made on the day' CODEC(ZSTD(1)),
    `exits` UInt32 COMMENT 'Requested validators whose exit started on the day' CODEC(ZSTD(1)),
    `open_requests` UInt32 COMMENT 'Requested validators whose exit had not started by the end of the day' CODEC(ZSTD(1)),
    `request_to_exit_seconds_p50` Nullable(Int64) COMMENT 'Median seconds from the first request to the exit, for exits on the day that followed their request. NULL without one' CODEC(ZSTD(1)),
    `request_to_exit_seconds_max` Nullable(Int64) COMMENT 'Longest seconds from the first request to the exit, for exits on the day that followed their request. NULL without one' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_lido_exit_request_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, staking_module_id, node_operator_id)
SETTINGS index_granularity = 8192
COMMENT 'Lido exit requests per day, staking module and node operator: requests made, requested validators that started exiting, those still waiting at the end of the day, and how long exits took after the request. Exits Lido never requested have no module and are only in fct_lido_validator_exit'
