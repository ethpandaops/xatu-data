CREATE TABLE holesky.fct_staking_protocol_withdrawal_request_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `protocol` LowCardinality(String) COMMENT 'Staking protocol: lido or etherfi, the protocols with a withdrawal queue',
    `queue` LowCardinality(String) COMMENT 'Withdrawal queue: withdrawal_queue (Lido), withdraw_request_nft or priority_queue (ether.fi)',
    `request_id` String COMMENT 'Request ID within the queue: a number for Lido and the ether.fi NFT queue, a 0x hash for the ether.fi priority queue' CODEC(ZSTD(1)),
    `token` LowCardinality(String) COMMENT 'Token the request is in: steth or eeth',
    `account` String COMMENT 'Owner of the request, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `requested_amount_wei` UInt256 COMMENT 'stETH or eETH requested, in wei' CODEC(ZSTD(1)),
    `requested_shares` UInt256 COMMENT 'Shares locked by the request, in 18-decimal units' CODEC(ZSTD(1)),
    `requested_block_number` UInt64 COMMENT 'Execution block number of the request' CODEC(DoubleDelta, ZSTD(1)),
    `requested_date_time` DateTime COMMENT 'Wall clock time of the block of the request' CODEC(DoubleDelta, ZSTD(1)),
    `finalized_date_time` Nullable(DateTime) COMMENT 'When the request was finalized: the first finalization reaching its ID, or its own finalization in the priority queue. NULL until then' CODEC(ZSTD(1)),
    `claimed_date_time` Nullable(DateTime) COMMENT 'When the request was claimed. NULL until then' CODEC(ZSTD(1)),
    `claimed_eth_wei` Nullable(UInt256) COMMENT 'ETH paid at the claim, in wei. NULL until claimed' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'pending, finalized, claimed, cancelled, invalidated or seized',
    `closed_date_time` Nullable(DateTime) COMMENT 'When the request stopped waiting for finalization: its finalization, or its cancellation, invalidation or seizure if that came first. NULL while open' CODEC(ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction hash of the request' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_staking_protocol_withdrawal_request_local', '{replica}', updated_date_time)
PARTITION BY tuple()
ORDER BY (protocol, queue, requested_block_number, request_id)
SETTINGS index_granularity = 8192
COMMENT 'Withdrawal requests of every staking protocol queue, one row per request with when it was finalized and claimed. Each queue keeps its own finalization rule'
