CREATE TABLE holesky.int_lido_deposit
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `account` String COMMENT 'Address that staked the ETH, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `amount_wei` UInt256 COMMENT 'ETH staked, in wei' CODEC(ZSTD(1)),
    `referral` String COMMENT 'Referral address given with the deposit, lowercase 0x-prefixed, the zero address when none' CODEC(ZSTD(1)),
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Wall clock time of the block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'holesky', 'int_lido_deposit_local', cityHash64(event_block_number, log_index))
COMMENT 'ETH staked with Lido for stETH, one row per Submitted event of the Lido contract'
