CREATE TABLE mainnet.int_layerzero_packet_inbound_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'packet_verified, packet_delivered, lz_receive_alert, packet_nilified, packet_burnt or inbound_nonce_skipped' CODEC(ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source chain' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Sender on the source chain as 32 bytes, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'Nonce of the packet' CODEC(ZSTD(1)),
    `receiver` String COMMENT 'App on Ethereum the packet is for, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `guid` FixedString(66) COMMENT 'Globally unique packet ID, computed from the origin and receiver' CODEC(ZSTD(1)),
    `payload_hash` Nullable(FixedString(66)) COMMENT 'Payload hash committed, nilified or burnt, or for lz_receive_alert keccak256 of the guid and message it reports' CODEC(ZSTD(1)),
    `executor` Nullable(String) COMMENT 'Account that reported the failure, for lz_receive_alert. The endpoint does not check who calls it' CODEC(ZSTD(1)),
    `gas` Nullable(UInt256) COMMENT 'Gas the executor gave lzReceive, for lz_receive_alert' CODEC(ZSTD(1)),
    `value` Nullable(UInt256) COMMENT 'Wei the executor sent with lzReceive, for lz_receive_alert' CODEC(ZSTD(1)),
    `reason` Nullable(String) COMMENT 'Revert data of the failed lzReceive, 0x-prefixed hex, for lz_receive_alert' CODEC(ZSTD(1)),
    INDEX idx_block_number block_number TYPE minmax GRANULARITY 1
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_packet_inbound_event_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (receiver, src_eid, sender, nonce, block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'LayerZero EndpointV2 events about packets arriving on Ethereum: commits, deliveries, failed execution alerts and voided packets'
