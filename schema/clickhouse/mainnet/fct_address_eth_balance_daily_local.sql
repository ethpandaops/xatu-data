CREATE TABLE mainnet.fct_address_eth_balance_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'UTC day the balance is at the end of' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `balance` UInt256 COMMENT 'Balance in wei at the end of the day, including withdrawals' CODEC(ZSTD(1)),
    `key_exposure` LowCardinality(String) COMMENT 'contract: a contract was created at the address. signed: its key has signed a transaction or EIP-7702 authorization, so its public key is on chain. never_signed: neither, so only the hash of its public key is known' CODEC(ZSTD(1)),
    `signed_block_number` Nullable(UInt32) COMMENT 'Block the address first signed in, null if it has not' CODEC(ZSTD(1)),
    `created_block_number` Nullable(UInt32) COMMENT 'Block a contract was first created at the address in, null if none was' CODEC(ZSTD(1)),
    `withdrawal_address` Bool COMMENT 'Whether the address has received a beacon chain withdrawal' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_address_eth_balance_daily_local', '{replica}', updated_date_time)
PARTITION BY toYYYYMM(day_start_date)
ORDER BY (day_start_date, address)
SETTINGS index_granularity = 8192
COMMENT 'End-of-day ETH balance and key exposure of every address holding at least 1 ETH, and of every address that has received a beacon chain withdrawal'
