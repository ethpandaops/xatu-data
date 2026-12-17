CREATE TABLE sepolia.int_etherfi_deposit_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `account` String COMMENT 'The address credited with the eETH, lowercase 0x-prefixed. Deposits made through DepositAdapter or MembershipManager name that contract' CODEC(ZSTD(1)),
    `source` LowCardinality(String) COMMENT 'Source of funds: undefined, eeth, ether_fan or delegated_staking. Empty for deposits before November 2023, which had none',
    `referral` String COMMENT 'Referral address, lowercase 0x-prefixed. Empty for deposits before November 2023' CODEC(ZSTD(1)),
    `amount_wei` UInt256 COMMENT 'Value deposited, in wei. Liquifier deposits of stETH and other tokens count at their ETH value' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the execution block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_etherfi_deposit_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(event_date_time)
ORDER BY (event_block_number, log_index)
SETTINGS index_granularity = 8192
COMMENT 'ether.fi LiquidityPool deposits on Ethereum mainnet, excluding the protocol fee and MembershipManager rewards minted in rebase transactions'
