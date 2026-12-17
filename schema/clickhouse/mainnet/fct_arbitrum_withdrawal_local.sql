CREATE TABLE mainnet.fct_arbitrum_withdrawal_local
(
    `updated_date_time` DateTime COMMENT 'Timestamp when the record was last updated' CODEC(DoubleDelta, ZSTD(1)),
    `chain` LowCardinality(String) COMMENT 'Arbitrum chain of the bridge, such as arbitrum_one' CODEC(ZSTD(1)),
    `block_number` UInt32 COMMENT 'Block the bridge made the call in' CODEC(DoubleDelta, ZSTD(1)),
    `block_date_time` DateTime COMMENT 'Timestamp of that block' CODEC(DoubleDelta, ZSTD(1)),
    `transaction_hash` FixedString(66) COMMENT 'Transaction that executed the withdrawal' CODEC(ZSTD(1)),
    `log_index` UInt32 COMMENT 'Position of the BridgeCallTriggered event in the block' CODEC(ZSTD(1)),
    `token_address` Nullable(String) COMMENT 'L1 token withdrawn through a registered gateway, or null for ETH and for calls without value (withdrawal_type call)' CODEC(ZSTD(1)),
    `amount` UInt256 COMMENT 'Amount in the token base unit, or wei for ETH' CODEC(ZSTD(1)),
    `from_address` String COMMENT 'L2 account that started the withdrawal, or empty when no Outbox execution pairs with the call' CODEC(ZSTD(1)),
    `to_address` String COMMENT 'L1 recipient: the gateway withdrawal recipient, otherwise the bridge call target' CODEC(ZSTD(1)),
    `withdrawal_type` LowCardinality(String) COMMENT 'token (withdrawal through a registered gateway), eth (ETH sent with the call) or call (no value)' CODEC(ZSTD(1)),
    `bridge` String COMMENT 'Bridge that made the call, lowercase 0x-prefixed' CODEC(ZSTD(1)),
    `outbox` String COMMENT 'Outbox the bridge made the call for' CODEC(ZSTD(1)),
    `outbox_registered` Bool COMMENT 'Whether dim_bridge_contract lists the outbox for this chain at this block' CODEC(ZSTD(1)),
    `call_to` String COMMENT 'Target of the bridge call' CODEC(ZSTD(1)),
    `eth_value` UInt256 COMMENT 'ETH in wei the bridge sent with the call' CODEC(ZSTD(1)),
    `call_data_length` UInt32 COMMENT 'Length of the bridge call data in bytes' CODEC(ZSTD(1)),
    `outbox_log_index` Nullable(UInt32) COMMENT 'Position of the OutBoxTransactionExecuted event at the same nesting depth, or null when none pairs' CODEC(ZSTD(1)),
    `l2_sender` Nullable(String) COMMENT 'L2 sender from the Outbox execution' CODEC(ZSTD(1)),
    `outbox_entry_index` Nullable(UInt64) COMMENT 'Outbox entry the message belongs to, for Classic outboxes. Zero for Nitro outboxes' CODEC(ZSTD(1)),
    `outbox_transaction_index` Nullable(UInt64) COMMENT 'Index of the spent L2 to L1 message. With outbox and outbox_entry_index it marks the message spent' CODEC(ZSTD(1)),
    `l2_block_number` Nullable(UInt64) COMMENT 'L2 block that sent the message, from the executeTransaction call' CODEC(ZSTD(1)),
    `l2_date_time` Nullable(DateTime) COMMENT 'L2 timestamp of the message, from the executeTransaction call' CODEC(ZSTD(1)),
    `gateway` Nullable(String) COMMENT 'Bridge call target that emitted WithdrawalFinalized during the call, registered or not' CODEC(ZSTD(1)),
    `gateway_registered` Nullable(Bool) COMMENT 'Whether dim_bridge_contract lists the gateway as a token gateway for this chain. An unregistered gateway withdrawal is typed by its ETH' CODEC(ZSTD(1)),
    `gateway_token_address` Nullable(String) COMMENT 'L1 token the gateway reports withdrawing, registered or not' CODEC(ZSTD(1)),
    `gateway_token_amount` Nullable(UInt256) COMMENT 'Amount the gateway reports withdrawing, in the token base unit, registered or not' CODEC(ZSTD(1)),
    `exit_num` Nullable(UInt256) COMMENT 'Gateway exit number of the token withdrawal' CODEC(ZSTD(1))
)
ENGINE = ReplicatedReplacingMergeTree('/clickhouse/{installation}/{cluster}/tables/{shard}/mainnet/fct_arbitrum_withdrawal_local', '{replica}', updated_date_time)
PARTITION BY intDiv(block_number, 5000000)
ORDER BY (chain, block_number, transaction_hash, log_index)
SETTINGS index_granularity = 8192
COMMENT 'Every call an Arbitrum bridge made for an outbox: executed L2 to L1 withdrawals of ETH, tokens and messages. ETH leaving the bridge is eth_value in every row'
