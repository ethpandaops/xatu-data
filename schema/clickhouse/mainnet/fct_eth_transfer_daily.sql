CREATE TABLE mainnet.fct_eth_transfer_daily
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'The day (UTC)' CODEC(DoubleDelta, ZSTD(1)),
    `transfer_count` UInt32 COMMENT 'EIP-7708 Transfer logs' CODEC(ZSTD(1)),
    `transaction_count` UInt32 COMMENT 'Transactions that moved ETH' CODEC(ZSTD(1)),
    `value` UInt256 COMMENT 'ETH moved, in wei' CODEC(ZSTD(1)),
    `sender_count` UInt32 COMMENT 'Distinct senders' CODEC(ZSTD(1)),
    `recipient_count` UInt32 COMMENT 'Distinct recipients' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'mainnet', 'fct_eth_transfer_daily_local', cityHash64(day_start_date))
COMMENT 'Daily ETH moved, from the EIP-7708 Transfer logs'
