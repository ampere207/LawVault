# Fabric network

Hyperledger Fabric 2.5.16 dev network: Police, FSL and Court peers (CouchDB) + one Raft orderer, channel
`evidence-channel`, chaincode `lawvault` run as a service. Spec §9.1–9.4.

```
make up          # core stack first (provides the Docker networks)
make fabric-up   # identities, channel, chaincode (re-run after chaincode changes: new sequence)
make fabric-down # stop, keep ledgers
make fabric-reset
```

Generated identities and the genesis block live in `infra/.data/fabric` (git-ignored). Dev uses `cryptogen`;
production would run a Fabric CA per org.
