CREATE TABLE holesky.int_lido_withdrawal_queue_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'requested, finalized or claimed',
    `request_id_from` UInt64 COMMENT 'First withdrawal request ID the event covers. A finalization covers a range, the other events one request' CODEC(ZSTD(1)),
    `request_id_to` UInt64 COMMENT 'Last withdrawal request ID the event covers, inclusive' CODEC(ZSTD(1)),
    `requestor` String COMMENT 'Address that made the request, lowercase 0x-prefixed. Empty for other events' CODEC(ZSTD(1)),
    `owner` String COMMENT 'Owner of the request NFT, lowercase 0x-prefixed. Empty for finalized' CODEC(ZSTD(1)),
    `receiver` String COMMENT 'Address the claimed ETH was sent to, lowercase 0x-prefixed. Empty for other events' CODEC(ZSTD(1)),
    `steth_amount_wei` UInt256 COMMENT 'stETH requested, in wei. 0 for other events' CODEC(ZSTD(1)),
    `shares` UInt256 COMMENT 'stETH shares requested, or shares burnt by a finalization. 0 for claimed' CODEC(ZSTD(1)),
    `eth_amount_wei` UInt256 COMMENT 'ETH locked for the finalized range, or ETH claimed, in wei. 0 for requested' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_lido_withdrawal_queue_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_name, request_id_from, event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Lido withdrawal queue requests, finalizations and claims, from WithdrawalRequested, WithdrawalsFinalized and WithdrawalClaimed events'
