CREATE TABLE sepolia.dim_staking_protocol_address
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `protocol` LowCardinality(String) COMMENT 'Staking protocol: lido, rocketpool, etherfi or eigenlayer',
    `address` String COMMENT 'Withdrawal credential address the protocol controls, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `address_type` LowCardinality(String) COMMENT 'withdrawal_vault, minipool, megapool, eigenpod or etherfi_node',
    `owner` String COMMENT 'Node operator (minipool, megapool) or pod owner (eigenpod), lowercase 0x-prefixed, empty otherwise' CODEC(ZSTD(1)),
    `is_primary` Bool COMMENT 'Whether this is the protocol the address counts under across protocols. An EigenPod owned by another protocol counts under the owner, not eigenlayer',
    `created_block_number` Nullable(UInt64) COMMENT 'Execution block number the address was created or first seen in. NULL for the Lido vault' CODEC(ZSTD(1)),
    `created_date_time` Nullable(DateTime) COMMENT 'Wall clock time the address was created or first seen. NULL for the Lido vault' CODEC(ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'dim_staking_protocol_address_local', cityHash64(protocol, address))
COMMENT 'Withdrawal credential addresses staking protocols control: the Lido vault, Rocket Pool minipools and megapools, EigenPods and ether.fi nodes. An address can appear under two protocols, and is_primary marks the one it counts under'
