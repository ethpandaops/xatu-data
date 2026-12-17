CREATE TABLE holesky.int_etherfi_withdrawal_event_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'requested, finalized, claimed, cancelled, invalidated, validated, seized, redeemed or withdrawn',
    `withdrawal_path` LowCardinality(String) COMMENT 'withdraw_request_nft (the standard queue), priority_queue, instant_redemption, or liquidity_pool for direct withdrawals before November 2023',
    `request_id` String COMMENT 'withdraw_request_nft: the NFT token ID, and for finalized the highest finalized ID, which repeats when a report finalizes nothing new. priority_queue: the 0x-prefixed request hash. Empty otherwise' CODEC(ZSTD(1)),
    `account` String COMMENT 'Request owner, the receiver of an instant redemption, or the recipient of a direct withdrawal, lowercase 0x-prefixed. Empty when the event names none' CODEC(ZSTD(1)),
    `eeth_amount_wei` UInt256 COMMENT 'eETH requested, finalized, cancelled, invalidated or redeemed (before fees), in wei. 0 for claims, direct withdrawals and NFT finalizations' CODEC(ZSTD(1)),
    `eeth_shares` UInt256 COMMENT 'eETH shares locked by the request, or burned at the claim' CODEC(ZSTD(1)),
    `eth_amount_wei` UInt256 COMMENT 'Claimed or withdrawn: ETH paid out. Redeemed: output token paid out after fees. 0 otherwise' CODEC(ZSTD(1)),
    `fee_wei` UInt256 COMMENT 'Fee taken, in eETH wei: a request fee recorded at creation or charged at the claim, or the exit fee of an instant redemption' CODEC(ZSTD(1)),
    `output_token` String COMMENT 'Redeemed: the token paid out, 0xeeee...eeee for ETH. Empty otherwise' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the execution block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block. NFT finalizations emit no event and use the EtherFiAdmin AdminOperationsExecuted log of the same transaction' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_etherfi_withdrawal_event_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_block_number, log_index, event_name)
SETTINGS index_granularity = 8192
COMMENT 'ether.fi withdrawal lifecycle on Ethereum mainnet: WithdrawRequestNFT and PriorityWithdrawalQueue requests, finalizations and claims, EtherFiRedemptionManager instant redemptions, and LiquidityPool direct withdrawals before November 2023'
