CREATE TABLE holesky.int_address_eth_reward_by_block
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Proof-of-work block that paid the reward' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(DoubleDelta, ZSTD(1)),
    `address` String COMMENT 'Address credited, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `reward_count` UInt32 COMMENT 'Number of block and uncle rewards to the address in the block' CODEC(ZSTD(1)),
    `amount` UInt256 COMMENT 'ETH credited in wei' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'holesky', 'int_address_eth_reward_by_block_local', cityHash64(address))
COMMENT 'ETH credited to each address by proof-of-work block and uncle rewards, per block. Rewards change balances without a transaction'
