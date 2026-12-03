# lawvault chaincode (Go)

`core/` holds every rule independent of the Fabric shim (tested with an in-memory ledger: `make test-cc`);
`main.go` adapts it to `fabric-contract-api-go` and runs as chaincode-as-a-service. Each write takes one JSON request
with an `idempotencyKey` and `actor`, uses the tx timestamp, emits `lv.<Type>` and returns `{evidence, event}`.
Errors read `CODE: message`. Spec §9.5.
