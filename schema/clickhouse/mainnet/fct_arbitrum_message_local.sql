CREATE TABLE mainnet.fct_arbitrum_message_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the bridge, such as arbitrum_one' CODEC(ZSTD(1)),
    `message_index` UInt64 COMMENT 'Position of the message in the bridge delayed inbox' CODEC(DoubleDelta, ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block the message was queued in' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that delivered the message' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the MessageDelivered event in the block' CODEC(ZSTD(1)),
    `bridge` String COMMENT 'Bridge that queued the message, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `inbox` String COMMENT 'Contract that delivered the message to the bridge' CODEC(ZSTD(1)),
    `inbox_registered` Bool COMMENT 'Whether dim_bridge_contract lists the inbox for this chain' CODEC(ZSTD(1)),
    `kind_name` LowCardinality(String) COMMENT 'Message type, as in int_arbitrum_delayed_message' CODEC(ZSTD(1)),
    `l1_sender` String COMMENT 'L1 account that sent the message, unaliased for messages from a registered Inbox' CODEC(ZSTD(1)),
    `eth_value` UInt256 COMMENT 'ETH in wei the message brought into the bridge, including retryable fees and ETH a WETH gateway unwrapped' CODEC(ZSTD(1)),
    `l2_to` Nullable(String) COMMENT 'L2 recipient of an eth_deposit, retryable or funded L2 transaction' CODEC(ZSTD(1)),
    `gateway` Nullable(String) COMMENT 'Contract that sent the message with a DepositInitiated event for it, or null' CODEC(ZSTD(1)),
    `gateway_registered` Nullable(Bool) COMMENT 'Whether dim_bridge_contract lists the gateway as a token gateway for this chain' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'L1 token the gateway reports depositing' CODEC(ZSTD(1)),
    `token_amount` Nullable(UInt256) COMMENT 'Amount the gateway reports depositing, in the token base unit' CODEC(ZSTD(1)),
    `data_hash_matches` Nullable(Bool) COMMENT 'Whether the logged message data hashes to the committed hash, or null without logged data' CODEC(ZSTD(1)),
    `included_batch_sequence_number` Nullable(UInt64) COMMENT 'First sequencer batch that read the message, or null while none has' CODEC(ZSTD(1)),
    `included_block_number` Nullable(UInt32) COMMENT 'Block of that batch' CODEC(ZSTD(1)),
    `included_date_time` Nullable(DateTime) COMMENT 'Timestamp of that block' CODEC(ZSTD(1)),
    `inclusion_delay_seconds` Nullable(UInt32) COMMENT 'Seconds from queueing the message to the batch that read it' CODEC(ZSTD(1)),
    `force_included` Nullable(Bool) COMMENT 'Whether that batch was a forced inclusion, which carries no data' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_arbitrum_message_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, message_index)
SETTINGS index_granularity = 8192
COMMENT 'Every L1 to L2 message queued in an Arbitrum Nitro bridge, and the sequencer batch that included it'
