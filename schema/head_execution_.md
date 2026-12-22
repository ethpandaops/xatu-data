
Execution layer data collected at the chain head by ethpandaops sentries, before finality. Every block seen at the head is kept, keyed by block hash, so a height that was reorged has rows for both the canonical and the orphaned block. Filter on block_hash, or join the canonical_execution_ tables, to keep only the finalized chain.

## Availability
- EthPandaOps Clickhouse
- Public Parquet Files

## Tables

<!-- schema_toc_start -->
- [`head_execution_transaction`](#head_execution_transaction)
<!-- schema_toc_end -->

<!-- schema_start -->
## head_execution_transaction

Contains the transactions of execution blocks collected at chain head, keyed by block hash. Success and gas used come from head_execution_receipt.

### Availability
Data is partitioned in chunks of **1000** on **block_number** for the following networks:

- **mainnet**: `26650000` to `26683000`
- **hoodi**: `4231000` to `4261000`

### Examples

<details>
<summary>Parquet file</summary>

> https://data.ethpandaops.io/xatu/NETWORK/databases/default/head_execution_transaction/1000/CHUNK_NUMBER.parquet

To find the parquet file with the `block_number` you're looking for, you need the correct `CHUNK_NUMBER` which is in intervals of `1000`. Take the following examples;

Contains `block_number` between `0` and `999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/head_execution_transaction/1000/0.parquet

Contains `block_number` between `26650000` and `26650999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/head_execution_transaction/1000/26650000.parquet

Contains `block_number` between `1000000` and `1001999`:
> https://data.ethpandaops.io/xatu/mainnet/databases/default/head_execution_transaction/1000/{1000..1001}000.parquet

```bash
docker run --rm -it clickhouse/clickhouse-server clickhouse local --query --query="""
    SELECT
        *
    FROM url('https://data.ethpandaops.io/xatu/mainnet/databases/default/head_execution_transaction/1000/{26650..26651}000.parquet', 'Parquet')
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>Your Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
docker run --rm -it --net host clickhouse/clickhouse-server clickhouse client --query="""
    SELECT
        *
    FROM default.head_execution_transaction FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 10
    FORMAT Pretty
"""
```
</details>

<details>
<summary>EthPandaOps Clickhouse</summary>

> **Note:** [`FINAL`](https://clickhouse.com/docs/en/sql-reference/statements/select/from#final-modifier) should be used when querying this table

```bash
echo """
    SELECT
        *
    FROM default.head_execution_transaction FINAL
    WHERE
        block_number BETWEEN 50000 AND 51000
    LIMIT 3
    FORMAT Pretty
""" | curl "https://clickhouse-raw.xatu.ethpandaops.io" -u "$CLICKHOUSE_USER:$CLICKHOUSE_PASSWORD" --data-binary @-
```
</details>

### Columns
| Name | Type | Description |
|--------|------|-------------|
| **updated_date_time** | `DateTime` | *Timestamp when the record was last updated* |
| **block_date_time** | `DateTime64(3)` | *The block timestamp* |
| **block_number** | `UInt64` | *The block number* |
| **block_hash** | `FixedString(66)` | *The hash of the block that holds the transaction* |
| **transaction_index** | `UInt64` | *The transaction index* |
| **transaction_hash** | `FixedString(66)` | *The transaction hash* |
| **nonce** | `UInt64` | *The transaction nonce* |
| **from_address** | `String` | *The transaction from address* |
| **to_address** | `Nullable(String)` | *The transaction to address* |
| **value** | `UInt256` | *The transaction value in wei* |
| **input** | `Nullable(String)` | *The transaction input in hex* |
| **gas_limit** | `UInt64` | *The transaction gas limit* |
| **gas_price** | `UInt128` | *The transaction gas price* |
| **transaction_type** | `UInt8` | *The transaction type* |
| **max_priority_fee_per_gas** | `UInt64` | *The transaction max priority fee per gas* |
| **max_fee_per_gas** | `UInt64` | *The transaction max fee per gas* |
| **n_input_bytes** | `UInt32` | *The transaction input bytes* |
| **n_input_zero_bytes** | `UInt32` | *The transaction input zero bytes* |
| **n_input_nonzero_bytes** | `UInt32` | *The transaction input nonzero bytes* |
| **max_priority_fee_per_gas_value** | `Nullable(UInt64)` | *The transaction max priority fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1* |
| **max_fee_per_gas_value** | `Nullable(UInt64)` | *The transaction max fee per gas. Null on a transaction type that signs a gas price instead, which is types 0 and 1* |
| **max_fee_per_blob_gas** | `Nullable(UInt64)` | *The transaction max fee per blob gas (EIP-4844). Null on a transaction that carries no blobs* |
| **blob_versioned_hashes** | `Array(FixedString(66))` | *The versioned hash of each blob the transaction carries (EIP-4844)* |
| **authorization_chain_ids** | `Array(UInt256)` | *The chain ID of each EIP-7702 authorization in a set code transaction* |
| **authorization_addresses** | `Array(FixedString(42))` | *The address each EIP-7702 authorization delegates its authority\'s code to* |
| **authorization_nonces** | `Array(UInt64)` | *The authority nonce of each EIP-7702 authorization* |
| **authorization_authorities** | `Array(String)` | *The account that signed each EIP-7702 authorization, recovered from its signature. Empty when the signature does not recover* |
| **n_access_list_addresses** | `Nullable(UInt32)` | *The number of addresses in the transaction\'s EIP-2930 access list. Null on a transaction type that signs no access list, which is type 0* |
| **access_list_addresses** | `Array(FixedString(42))` | *The addresses of the transaction\'s EIP-2930 access list, in order* |
| **access_list_storage_key_counts** | `Array(UInt32)` | *How many storage keys each address of the access list claims, in the same order as access_list_addresses* |
| **access_list_storage_keys** | `Array(FixedString(66))` | *The storage keys of the transaction\'s EIP-2930 access list, belonging to the addresses in order* |
| **meta_client_name** | `LowCardinality(String)` | *Name of the collector that wrote the row. Not part of the key: copies from several collectors collapse into one row* |
| **meta_network_name** | `LowCardinality(String)` | *Ethereum network name* |

<!-- schema_end -->
