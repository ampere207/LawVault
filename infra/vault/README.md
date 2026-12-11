# vault

HashiCorp Vault for the dev stack, with **file storage** (volume `vaultdata`), so per-case keys survive container
and WSL restarts. Spec §10.3: one Transit KEK per case; the API gets wrapped data keys and decrypts them at
access time.

- `entrypoint.sh` runs on every start. On the first start it initialises Vault with **one** unseal key and writes
  the unseal key and root token to `infra/.data/vault/unseal.env` (git-ignored, mode 600, owned by your user). On
  every start it unseals, enables Transit, writes the `lawvault-api` policy and creates or renews the API's token
  (the `VAULT_TOKEN` in `infra/.env`, a periodic token renewed on each start).
- `lawvault-api.hcl`: the API may create/read per-case keys, request wrapped data keys and decrypt. It cannot
  export or delete keys, read other secrets, mount engines or create tokens (`make vault-check` shows this).
- `make vault-check` restarts Vault and checks that a data key still decrypts afterwards.

**Keep `infra/.data/vault/unseal.env`.** Without it the stored keys can never be unsealed again, and every item
encrypted under them becomes unreadable (hashes and ledger records are unaffected). Back it up outside the repo
if the demo data matters.

Dev only: one unseal key stored next to the data, no TLS, mlock disabled, listener published on 127.0.0.1 only.
A real deployment would use TLS, integrated storage, several key shares held by different people, and auto-unseal
from an HSM or cloud KMS.

To start over (destroys every case key): `docker compose … rm -sf vault`, `docker volume rm lawvault_vaultdata`,
delete `infra/.data/vault/unseal.env`, then `make up`.
