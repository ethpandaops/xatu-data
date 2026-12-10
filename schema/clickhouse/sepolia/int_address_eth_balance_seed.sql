CREATE TABLE sepolia.int_address_eth_balance_seed
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `day_start_date` Date COMMENT 'First day fct_address_eth_balance_daily wrote, which it computed these addresses\\' balances for from scratch' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_address` Bool COMMENT 'Whether the address had received a beacon chain withdrawal by the end of the day' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_address_eth_balance_seed_local', cityHash64(address))
COMMENT 'Addresses that could have held at least 1 ETH or received a withdrawal by the end of the first day fct_address_eth_balance_daily wrote, gathered once so that day reads them once'
