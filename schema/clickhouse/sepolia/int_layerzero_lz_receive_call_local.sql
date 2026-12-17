CREATE TABLE sepolia.int_layerzero_lz_receive_call_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the call' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that made the call' CODEC(ZSTD(1)),
    `internal_index` UInt32 COMMENT 'Position of the call frame in the transaction trace' CODEC(ZSTD(1)),
    `trace_address` String COMMENT 'Path of the call frame in the trace, empty for the root' CODEC(ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source chain' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Sender on the source chain as 32 bytes, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'Nonce of the packet' CODEC(ZSTD(1)),
    `receiver` String COMMENT 'App on Ethereum the packet is for, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `guid` FixedString(66) COMMENT 'Packet ID passed to lzReceive' CODEC(ZSTD(1)),
    `payload_hash` FixedString(66) COMMENT 'keccak256 of the guid and message passed, which the endpoint checks against the committed payload hash' CODEC(ZSTD(1)),
    `caller` String COMMENT 'Account that called lzReceive, usually an executor' CODEC(ZSTD(1)),
    `value` UInt256 COMMENT 'Wei sent with the call' CODEC(ZSTD(1)),
    `gas` UInt64 COMMENT 'Gas given to the call' CODEC(ZSTD(1)),
    `gas_used` UInt64 COMMENT 'Gas the call used' CODEC(ZSTD(1)),
    `error` Nullable(String) COMMENT 'Error of the call frame, null when it did not revert' CODEC(ZSTD(1)),
    `succeeded` Bool COMMENT 'Whether the call, its ancestors and the transaction all finished without an error' CODEC(ZSTD(1)),
    INDEX idx_block_number block_number TYPE minmax GRANULARITY 1
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_lz_receive_call_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (receiver, src_eid, sender, nonce, block_number, transaction_hash, internal_index)
SETTINGS index_granularity = 8192
COMMENT 'Every call to lzReceive on the LayerZero EndpointV2, including the ones that reverted'
