CREATE TABLE mainnet.int_address_eth_withdrawal_by_slot_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'Slot whose block applied the withdrawals' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Start of the slot, the timestamp of the execution block that credited the withdrawals' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Withdrawal address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_count` UInt32 COMMENT 'Number of withdrawals to the address in the slot' CODEC(ZSTD(1)),
    `amount` UInt256 COMMENT 'ETH credited in wei' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/int_address_eth_withdrawal_by_slot_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(slot_start_date_time)
ORDER BY (address, slot_start_date_time)
SETTINGS index_granularity = 8192
COMMENT 'ETH credited to each address by beacon withdrawals, per slot'
