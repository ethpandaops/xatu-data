CREATE TABLE sepolia.fct_eigenlayer_validator_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `validator_index` UInt32 COMMENT 'The beacon chain validator index' CODEC(ZSTD(1)),
    `pubkey` String COMMENT 'The validator public key, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `pubkey_hash` String COMMENT 'sha256(pubkey ++ bytes16(0)), the name EigenPods use for the validator from v1.6.0 on, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `withdrawal_credentials` String COMMENT 'The latest 0x01 or 0x02 withdrawal credentials of the validator' CODEC(ZSTD(1)),
    `pod_address` String COMMENT 'The EigenPod the withdrawal credentials point at, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `pod_owner` String COMMENT 'The address that owns the EigenPod, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `pod_created_date_time` DateTime COMMENT 'Timestamp of the block that deployed the EigenPod' CODEC(ZSTD(1)),
    `operator` String COMMENT 'The operator the pod owner is currently delegated to, lowercase 0x-prefixed, empty when not delegated' CODEC(ZSTD(1)),
    `restaked_date_time` Nullable(DateTime) COMMENT 'Timestamp of the block in which the pod last proved the withdrawal credentials of the validator, null when it never did' CODEC(ZSTD(1)),
    `withdrawn_date_time` Nullable(DateTime) COMMENT 'Timestamp of the block in which the pod last proved the validator fully withdrawn, null when it never did' CODEC(ZSTD(1)),
    `is_restaked` Bool COMMENT 'Whether the pod has proved the validator and not proved it fully withdrawn since',
    `last_balance_gwei` Nullable(UInt64) COMMENT 'The validator balance in gwei from the latest balance update the pod emitted, null when none. Capped at 32 ETH before checkpoints, and checkpoints emit an update only when the balance changed' CODEC(ZSTD(1)),
    `last_balance_proof_date_time` Nullable(DateTime) COMMENT 'The beacon chain timestamp that balance update proves against, null when none or when the pod had never checkpointed' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_eigenlayer_validator_local', '{replica}', updated_date_time)
PARTITION BY toStartOfMonth(pod_created_date_time)
ORDER BY validator_index
SETTINGS index_granularity = 8192
COMMENT 'Beacon chain validators whose withdrawal credentials point at an EigenLayer EigenPod, with the pod owner, its delegated operator and the restaking state of the validator'
