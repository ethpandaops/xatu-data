CREATE TABLE sepolia.int_etherfi_node
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `node_address` String COMMENT 'The EtherFiNode contract address, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `event_name` LowCardinality(String) COMMENT 'Event that named the node: stake_deposit, node_deployed, validator_created or pubkey_linked',
    `event_block_number` UInt64 COMMENT 'Execution block number the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `event_date_time` DateTime COMMENT 'Timestamp of the execution block the event was emitted in' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Execution transaction hash that emitted the event' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Log index of the event within the block' CODEC(DoubleDelta, ZSTD(1))
)
ENGINE = Distributed('{cluster}', 'sepolia', 'int_etherfi_node_local', cityHash64(node_address))
COMMENT 'ether.fi EtherFiNode contracts on Ethereum mainnet, one row per StakingManager or EtherFiNodesManager event that names one. ether.fi validators have a withdrawal address that is one of these nodes or an EigenPod a node owns'
