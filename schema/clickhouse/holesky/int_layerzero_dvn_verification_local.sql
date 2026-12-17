CREATE TABLE holesky.int_layerzero_dvn_verification_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `library` String COMMENT 'Receive library the verification was submitted to' CODEC(ZSTD(1)),
    `dvn` String COMMENT 'Account that submitted the verification, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source chain' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Sender on the source chain as 32 bytes, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'Nonce of the packet' CODEC(ZSTD(1)),
    `dst_eid` UInt32 COMMENT 'LayerZero endpoint ID of the destination in the header, 30101 for Ethereum' CODEC(ZSTD(1)),
    `receiver` String COMMENT 'Receiver from the header as an address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `payload_hash` FixedString(66) COMMENT 'Payload hash the DVN vouched for' CODEC(ZSTD(1)),
    `confirmations` UInt64 COMMENT 'Source chain block confirmations the DVN waited for' CODEC(ZSTD(1)),
    INDEX idx_block_number block_number TYPE minmax GRANULARITY 1
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_dvn_verification_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (receiver, src_eid, sender, nonce, block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every packet verification a DVN submitted to a LayerZero receive library on Ethereum'
