CREATE TABLE sepolia.int_layerzero_config_change_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `entry_index` UInt32 COMMENT 'Entry within an event that sets defaults for several endpoint IDs, 0 otherwise' CODEC(ZSTD(1)),
    `contract` String COMMENT 'Contract that emitted the event: the endpoint, a message library or the app for peer_set' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'send_library_set, receive_library_set, default_send_library_set, default_receive_library_set, receive_library_timeout_set, default_receive_library_timeout_set, library_registered, delegate_set, uln_config_set, default_uln_config_set, executor_config_set, default_executor_config_set or peer_set' CODEC(ZSTD(1)),
    `oapp` Nullable(String) COMMENT 'App the change applies to, null for defaults and library_registered' CODEC(ZSTD(1)),
    `eid` Nullable(UInt32) COMMENT 'Remote LayerZero endpoint ID the change applies to' CODEC(ZSTD(1)),
    `library` Nullable(String) COMMENT 'Library set or registered, or for timeouts the previous one accepted until expiry. The zero address in an app setting means the default' CODEC(ZSTD(1)),
    `expiry` Nullable(UInt256) COMMENT 'Block until which the previous receive library is accepted, for timeout events' CODEC(ZSTD(1)),
    `delegate` Nullable(String) COMMENT 'Account allowed to configure the app, for delegate_set' CODEC(ZSTD(1)),
    `peer` Nullable(String) COMMENT 'Trusted remote app as 32 bytes, for peer_set' CODEC(ZSTD(1)),
    `executor` Nullable(String) COMMENT 'Executor, for executor config events' CODEC(ZSTD(1)),
    `max_message_size` Nullable(UInt32) COMMENT 'Largest message the executor accepts in bytes, for executor config events' CODEC(ZSTD(1)),
    `confirmations` Nullable(UInt64) COMMENT 'Source block confirmations DVNs wait for, as set. In an app setting 0 uses the default and 18446744073709551615 means none' CODEC(ZSTD(1)),
    `required_dvn_count` Nullable(UInt8) COMMENT 'Number of required DVNs, as set. In an app setting 0 uses the default and 255 means none' CODEC(ZSTD(1)),
    `optional_dvn_count` Nullable(UInt8) COMMENT 'Number of optional DVNs, as set. In an app setting 0 uses the default and 255 means none' CODEC(ZSTD(1)),
    `optional_dvn_threshold` Nullable(UInt8) COMMENT 'Optional DVNs that must verify' CODEC(ZSTD(1)),
    `required_dvns` Array(String) COMMENT 'Required DVNs, for ULN config events' CODEC(ZSTD(1)),
    `optional_dvns` Array(String) COMMENT 'Optional DVNs, for ULN config events' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_config_change_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, log_index, entry_index)
SETTINGS index_granularity = 8192
COMMENT 'Changes to LayerZero libraries, DVN sets, executors, delegates and peers on Ethereum'
