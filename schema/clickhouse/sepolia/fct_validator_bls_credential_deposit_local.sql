CREATE TABLE sepolia.fct_validator_bls_credential_deposit_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `slot` UInt32 COMMENT 'Slot of the block with the deposit request' CODEC(DoubleDelta, ZSTD(1)),
    `slot_start_date_time` DateTime COMMENT 'Wall clock time when the slot started' CODEC(DoubleDelta, ZSTD(1)),
    `block_root` String COMMENT 'Root of the block' CODEC(ZSTD(1)),
    `position_in_block` UInt32 COMMENT 'Position of the deposit request in the block' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'Validator public key the deposit is for' CODEC(ZSTD(1)),
    `withdrawal_credentials` String COMMENT '0x00 withdrawal credentials of the deposit' CODEC(ZSTD(1)),
    `amount` UInt64 COMMENT 'Amount in Gwei' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'pending: not processed yet. created: it created the validator. skipped: it was processed and created no validator, so its ETH is lost. top_up: a row stored earlier whose public key turned out to have a validator, or an earlier deposit that creates one',
    `validator_index` Nullable(UInt32) COMMENT 'Index of the validator it created, NULL otherwise' CODEC(ZSTD(1)),
    `validator_created_date_time` Nullable(DateTime) COMMENT 'Start of the first epoch that validator was seen in, NULL otherwise' CODEC(ZSTD(1)),
    `validator_credential_type` LowCardinality(String) COMMENT 'Type of that validator\\'s withdrawal credentials now: 0x00, 0x01 or 0x02. Empty otherwise'
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_validator_bls_credential_deposit_local', '{replica}', updated_date_time)
PARTITION BY toStartOfYear(slot_start_date_time)
ORDER BY (slot_start_date_time, block_root, position_in_block)
SETTINGS index_granularity = 8192
COMMENT 'Deposit requests with 0x00 (BLS) withdrawal credentials for public keys without a validator, and what became of each. Top-ups of existing validators are left out, whatever credentials they carry. Starts with Electra, when deposits became execution requests'
