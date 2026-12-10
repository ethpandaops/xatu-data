CREATE TABLE sepolia.fct_account_delegation_by_delegate_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `delegate` String COMMENT 'The delegate contract, lower-case hex, the zero address for clears' CODEC(ZSTD(1)),
    `authorization_count` UInt32 COMMENT 'Authorisations signed for the delegate' CODEC(ZSTD(1)),
    `authority_count` UInt32 COMMENT 'Distinct accounts that signed for the delegate' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Type-4 transactions that carried an authorisation for the delegate' CODEC(ZSTD(1)),
    `delegations_added` UInt32 COMMENT 'Accounts whose code now delegates to the contract, by a set or a replace' CODEC(ZSTD(1)),
    `delegations_removed` UInt32 COMMENT 'Accounts that stopped delegating to the contract, by a replace or a clear' CODEC(ZSTD(1)),
    `delegations_cleared` UInt32 COMMENT 'Accounts that stopped delegating to the contract by clearing their delegation' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_account_delegation_by_delegate_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, delegate)
SETTINGS index_granularity = 8192
COMMENT 'Daily EIP-7702 authorisations signed and delegations taking effect, per delegate contract'
