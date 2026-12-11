# What the API may do (spec §10.3): per-case Transit KEKs, wrapped data keys and decrypt. No export, no
# deletion, no other secrets engines.
path "sys/mounts" {
  capabilities = ["read"]
}

path "transit/keys/case-*" {
  capabilities = ["create", "read", "update"]
}

path "transit/datakey/wrapped/case-*" {
  capabilities = ["update"]
}

path "transit/decrypt/case-*" {
  capabilities = ["update"]
}
