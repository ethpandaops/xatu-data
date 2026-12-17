CREATE TABLE sepolia.fct_layerzero_packet_inbound_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `receiver` String COMMENT 'App on Ethereum the packet is for, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `src_eid` UInt32 COMMENT 'LayerZero endpoint ID of the source chain' CODEC(ZSTD(1)),
    `sender` String COMMENT 'Sender on the source chain as 32 bytes, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `nonce` UInt64 COMMENT 'Nonce of the packet' CODEC(ZSTD(1)),
    `guid` FixedString(66) COMMENT 'Globally unique packet ID, computed from the origin and receiver' CODEC(ZSTD(1)),
    `status` LowCardinality(String) COMMENT 'delivered, cleared, burnt, skipped, nilified, committed, verifying or unverified' CODEC(ZSTD(1)),
    `payload_hash` Nullable(FixedString(66)) COMMENT 'Payload hash the endpoint committed, null before a commit' CODEC(ZSTD(1)),
    `verifiers` Array(String) COMMENT 'Every account that submitted a verification for this packet, sorted. Anyone can, so check them against the receiver DVN configuration' CODEC(ZSTD(1)),
    `verified_dvns` Array(String) COMMENT 'Accounts that verified payload_hash, sorted, empty before a commit' CODEC(ZSTD(1)),
    `conflicting_dvns` Array(String) COMMENT 'Accounts that verified a different payload hash than the one committed, sorted, empty before a commit' CODEC(ZSTD(1)),
    `first_verified_block_number` Nullable(UInt32) COMMENT 'Block of the first verification by any account' CODEC(ZSTD(1)),
    `first_verified_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `commit_count` UInt32 COMMENT 'PacketVerified events for the packet' CODEC(ZSTD(1)),
    `committed_block_number` Nullable(UInt32) COMMENT 'Block of the latest PacketVerified' CODEC(ZSTD(1)),
    `committed_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `committed_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction of the latest PacketVerified' CODEC(ZSTD(1)),
    `delivered` Bool COMMENT 'Whether the endpoint emitted PacketDelivered, by executing or clearing the packet' CODEC(ZSTD(1)),
    `executed` Bool COMMENT 'Whether the delivery came from an lzReceive call that succeeded, rather than the receiver clearing it' CODEC(ZSTD(1)),
    `delivered_block_number` Nullable(UInt32) COMMENT 'Block of the PacketDelivered' CODEC(ZSTD(1)),
    `delivered_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `delivered_transaction_hash` Nullable(FixedString(66)) COMMENT 'Transaction of the PacketDelivered' CODEC(ZSTD(1)),
    `attempt_count` UInt32 COMMENT 'Calls to lzReceive for the packet, including reverted ones' CODEC(ZSTD(1)),
    `failed_attempt_count` UInt32 COMMENT 'Reverted lzReceive calls with the committed payload. Anyone can cause one with too little gas, so it is a hint' CODEC(ZSTD(1)),
    `last_attempt_error` Nullable(String) COMMENT 'Error of the latest of those calls' CODEC(ZSTD(1)),
    `alert_count` UInt32 COMMENT 'LzReceiveAlert events reporting the committed payload' CODEC(ZSTD(1)),
    `last_alert_executor` Nullable(String) COMMENT 'Account that sent the latest of those alerts, which the endpoint does not check' CODEC(ZSTD(1)),
    `last_alert_reason` Nullable(String) COMMENT 'Revert data of the latest of those alerts, 0x-prefixed hex' CODEC(ZSTD(1)),
    PROJECTION p_by_first_verified_date_time
    (
        SELECT *
        ORDER BY first_verified_date_time
    )
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_layerzero_packet_inbound_local', '{replica}', updated_date_time)
ORDER BY (receiver, src_eid, sender, nonce)
SETTINGS deduplicate_merge_projection_mode = 'rebuild', allow_nullable_key = 1, index_granularity = 8192
COMMENT 'The current state of every LayerZero packet sent to Ethereum: DVN verifications, commit, execution attempts and delivery'
