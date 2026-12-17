CREATE TABLE holesky.fct_bridge_escrow_balance_daily_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Chain the contract bridges to, from dim_bridge_contract. A contract serving several chains carries its whole balance here, with the others in shared_with, because L1 does not split it between them' CODEC(ZSTD(1)),
    `role` LowCardinality(String) COMMENT 'Role of the contract, from dim_bridge_contract' CODEC(ZSTD(1)),
    `address` String COMMENT 'Bridge contract holding the balance, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `token_address` String COMMENT 'ERC-20 token contract, lowercase 0x-prefixed, or empty for ETH' CODEC(ZSTD(1)),
    `balance` Int256 COMMENT 'Balance at the end of the day in the smallest unit. ETH comes from balance diffs. Tokens are the sum of Transfer events in and out, so they drift from balanceOf for tokens that move balances without Transfer events or emit Transfer events without moving them, such as rebasing, upgraded or spam tokens, which can also turn negative' CODEC(ZSTD(1)),
    `inflow` UInt256 COMMENT 'Amount that came in during the day: the net change of each transaction that raised an ETH balance, or the sum of token transfers in. Includes funds moved in from a retired contract when custody migrates' CODEC(ZSTD(1)),
    `outflow` UInt256 COMMENT 'Amount that went out during the day: the net change of each transaction that lowered an ETH balance, or the sum of token transfers out' CODEC(ZSTD(1)),
    `transfer_count` UInt32 COMMENT 'ETH balance changes or token transfers in and out during the day' CODEC(ZSTD(1)),
    `is_custody` Bool COMMENT 'Whether dim_bridge_contract has the contract holding bridged ETH, or bridged tokens, at the last block of the day. It describes the contract, so every token at a token bridge counts, spam included' CODEC(ZSTD(1)),
    `shared_with` Array(LowCardinality(String)) COMMENT 'Other chains whose funds the contract holds, from dim_bridge_contract' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_bridge_escrow_balance_daily_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(day_start_date)
ORDER BY (day_start_date, chain, address, token_address)
SETTINGS index_granularity = 8192
COMMENT 'ETH and ERC-20 balances of the contracts in dim_bridge_contract that hold bridged funds: one row per contract, asset and day while the balance is not zero or moved that day. Filter on is_custody for bridged totals'
