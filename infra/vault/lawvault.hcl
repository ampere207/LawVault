# Dev Vault: file storage on the `vaultdata` volume, so case KEKs survive restarts (dev only: one unseal key,
# no TLS, published on 127.0.0.1 only). Production would use integrated storage, TLS and auto-unseal.
storage "file" {
  path = "/vault/file"
}

listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = true
}

api_addr = "http://127.0.0.1:8200"
ui       = false

# mlock fails under the container's memory limit on WSL. Dev only: memory may be swapped; storage on disk is
# still encrypted by Vault's barrier.
disable_mlock = true
