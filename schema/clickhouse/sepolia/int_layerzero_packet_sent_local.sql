CREATE TABLE sepolia.int_layerzero_packet_sent_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `guid` FixedString(66) COMMENT 'Globally unique packet ID the endpoint assigned' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'Outbound nonce of the sender for this destination and receiver' CODEC(ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source, 30101 for Ethereum' CODEC(ZSTD(1)),
    `sender` String COMMENT 'App on Ethereum that sent the packet, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `dst_eid` UInt32 COMMENT 'LayerZero endpoint ID of the destination chain' CODEC(ZSTD(1)),
    `receiver` String COMMENT 'Receiver on the destination chain as 32 bytes, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `message_size` UInt32 COMMENT 'Length of the app message in bytes' CODEC(ZSTD(1)),
    `options` String COMMENT 'Executor and DVN options the sender passed, 0x-prefixed hex' CODEC(ZSTD(1)),
    `send_library` String COMMENT 'Message library that encoded the packet and paid its workers' CODEC(ZSTD(1)),
    `executor` Nullable(String) COMMENT 'Executor paid to deliver the packet, from ExecutorFeePaid, or null when the send library emitted none, as for lzRead packets' CODEC(ZSTD(1)),
    `executor_fee` Nullable(UInt256) COMMENT 'Fee paid to the executor in wei' CODEC(ZSTD(1)),
    `required_dvns` Array(String) COMMENT 'Required DVNs paid to verify the packet, from DVNFeePaid' CODEC(ZSTD(1)),
    `optional_dvns` Array(String) COMMENT 'Optional DVNs paid to verify the packet, from DVNFeePaid' CODEC(ZSTD(1)),
    `dvn_fees` Array(UInt256) COMMENT 'Fee paid to each DVN in wei, required DVNs first' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_packet_sent_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every packet sent out of Ethereum through the LayerZero EndpointV2, with the DVNs and executor its send library paid'
