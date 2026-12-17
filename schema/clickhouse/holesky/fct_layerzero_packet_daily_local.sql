CREATE TABLE holesky.fct_layerzero_packet_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC) of the events' CODEC(DoubleDelta, ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source chain' CODEC(ZSTD(1)),
    `committed_count` UInt32 COMMENT 'Packets the endpoint committed during the day, once the DVNs the receiving app requires had verified them' CODEC(ZSTD(1)),
    `delivered_count` UInt32 COMMENT 'Packets the endpoint marked delivered during the day, by executing or clearing them' CODEC(ZSTD(1)),
    `lz_receive_alert_count` UInt32 COMMENT 'LzReceiveAlert events with the committed payload during the day' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_layerzero_packet_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, src_eid)
SETTINGS index_granularity = 8192
COMMENT 'LayerZero packets arriving on Ethereum per day and source chain: committed, delivered and failed delivery alerts'
