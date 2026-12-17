CREATE TABLE mainnet.int_layerzero_oft_transfer_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block of the event' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of the block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_index` UInt32 COMMENT 'Position of its transaction in the block' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the event in the block' CODEC(ZSTD(1)),
    `oft` String COMMENT 'Contract that emitted the event, lowercase 0x-prefixed. Any contract can be an app, so which OFTs matter comes from dim_bridge_contract or the consumer' CODEC(ZSTD(1)),
    `oapp` Nullable(String) COMMENT 'App the endpoint sent or delivered the packet for: the OFT, or the TokenMessaging contract of a Stargate pool. Null for Stargate bus rides and retries, which have no packet in their transaction' CODEC(ZSTD(1)),
    `direction` LowCardinality(String) COMMENT 'sent (OFTSent) or received (OFTReceived)' CODEC(ZSTD(1)),
    `guid` FixedString(66) COMMENT 'Packet ID the tokens travelled in' CODEC(ZSTD(1)),
    `eid` UInt32 COMMENT 'Remote LayerZero endpoint ID: the destination for sent, the source for received' CODEC(ZSTD(1)),
    `account` String COMMENT 'Sender on Ethereum for sent, recipient on Ethereum for received' CODEC(ZSTD(1)),
    `amount_sent_ld` Nullable(UInt256) COMMENT 'Amount debited on Ethereum in local decimals, for sent' CODEC(ZSTD(1)),
    `amount_received_ld` UInt256 COMMENT 'For sent, the amount after dust and fees in Ethereum local decimals. For received, the amount credited on Ethereum' CODEC(ZSTD(1)),
    `mechanism` LowCardinality(String) COMMENT 'lock, release, burn, mint or none, from the token transfer that moved the amount' CODEC(ZSTD(1)),
    `token` Nullable(String) COMMENT 'ERC-20 token of that transfer' CODEC(ZSTD(1)),
    `token_amount` Nullable(UInt256) COMMENT 'Amount of that transfer' CODEC(ZSTD(1)),
    `token_log_index` Nullable(UInt32) COMMENT 'Log index of that transfer' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_layerzero_oft_transfer_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Tokens bridged through LayerZero OFT contracts on Ethereum, confirmed by the EndpointV2, with how the tokens moved'
