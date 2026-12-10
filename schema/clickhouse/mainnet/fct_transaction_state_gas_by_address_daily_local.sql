CREATE TABLE mainnet.fct_transaction_state_gas_by_address_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `to_address` String COMMENT 'The transaction recipient, lower-case hex, empty for a contract creation' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Transactions to the address that used state gas' CODEC(ZSTD(1)),
    `sender_count` UInt32 COMMENT 'Distinct senders of those transactions' CODEC(ZSTD(1)),
    `state_gas_used` UInt64 COMMENT 'State gas the transactions used' CODEC(ZSTD(1)),
    `state_bytes` UInt64 COMMENT 'New state bytes paid for: state gas / 1530' CODEC(ZSTD(1)),
    `execution_gas_used` UInt64 COMMENT 'Execution gas the same transactions used, before refunds' CODEC(ZSTD(1)),
    `plain_transfer_count` UInt32 COMMENT 'Transactions without calldata, type 4 left out, that used state gas: value transfers that created the recipient\\'s account' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_transaction_state_gas_by_address_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, to_address)
SETTINGS index_granularity = 8192
COMMENT 'Daily EIP-8037 state gas per recipient address'
