#!/usr/bin/env bash
# LawVault dev Fabric network: up | deployCC | down | reset (spec §9.1). Needs the core stack (`make up`) for its
# Docker networks. All Fabric CLIs run in the fabric-tools image; generated crypto lives in infra/.data/fabric.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)
export FABRIC_DATA="$ROOT/infra/.data/fabric"
ENVF="$FABRIC_DATA/.env"
CH=evidence-channel
CC=lawvault
TOOLS=hyperledger/fabric-tools:2.5.16
ORDERER=orderer.orderer.lawvault.local
ORDERER_TLS=/work/crypto/ordererOrganizations/orderer.lawvault.local/orderers/$ORDERER/tls
ORGS="police:PoliceMSP fsl:FSLMSP court:CourtMSP"

log() { printf '\033[1;34m[fabric]\033[0m %s\n' "$*"; }
compose() { docker compose -f "$HERE/compose.yaml" --env-file "$ENVF" "$@"; }
tools() {
  docker run --rm -i --network lawvault_internal --user "$(id -u):$(id -g)" -e HOME=/tmp \
    -v "$FABRIC_DATA:/work" -w /work "$TOOLS" bash -c "$1"
}
# Shell snippet selecting org $1's admin on its peer.
as_admin() {
  local d="/work/crypto/peerOrganizations/$1.lawvault.local"
  echo "export CORE_PEER_TLS_ENABLED=true CORE_PEER_LOCALMSPID=$2 CORE_PEER_ADDRESS=peer0.$1.lawvault.local:7051 \
CORE_PEER_TLS_ROOTCERT_FILE=$d/peers/peer0.$1.lawvault.local/tls/ca.crt CORE_PEER_MSPCONFIGPATH=$d/users/Admin@$1.lawvault.local/msp;"
}
retry() { local n=0; until "$@"; do n=$((n + 1)); [ $n -ge 30 ] && return 1; sleep 2; done; }

generate() {
  docker network inspect lawvault_internal >/dev/null 2>&1 || { echo "Core stack is not running: make up" >&2; exit 1; }
  mkdir -p "$FABRIC_DATA"
  chmod 700 "$FABRIC_DATA"
  if [ ! -f "$ENVF" ]; then
    umask 077
    echo "COUCHDB_PASSWORD=$(openssl rand -hex 24)" >"$ENVF"
  fi
  if [ ! -d "$FABRIC_DATA/crypto" ]; then
    log "generating dev identities (cryptogen) and the channel genesis block"
    cp "$HERE/crypto-config.yaml" "$HERE/configtx.yaml" "$FABRIC_DATA/"
    tools "cryptogen generate --config=crypto-config.yaml --output=crypto >/dev/null && \
      FABRIC_CFG_PATH=/work configtxgen -profile EvidenceChannel -channelID $CH -outputBlock $CH.block 2>/dev/null"
  fi
}

up() {
  generate
  log "starting orderer, peers and CouchDB"
  compose up -d orderer couch-police couch-fsl couch-court peer-police peer-fsl peer-court
  local admin="osnadmin channel %s -o $ORDERER:7053 --ca-file $ORDERER_TLS/ca.crt --client-cert $ORDERER_TLS/server.crt --client-key $ORDERER_TLS/server.key"
  retry tools "$(printf "$admin" list) >/dev/null 2>&1"
  if ! tools "$(printf "$admin" list)" 2>/dev/null | grep -q "\"$CH\""; then
    log "orderer joins $CH"
    tools "$(printf "$admin" join) --channelID $CH --config-block $CH.block >/dev/null"
  fi
  for o in $ORGS; do
    local org=${o%%:*} msp=${o##*:}
    if ! tools "$(as_admin "$org" "$msp") peer channel list 2>/dev/null" | grep -qx "$CH"; then
      log "peer0.$org joins $CH"
      retry tools "$(as_admin "$org" "$msp") peer channel join -b $CH.block >/dev/null 2>&1"
    fi
  done
  deploy_cc
}

deploy_cc() {
  # The label tracks the chaincode sources, so a code change means a new package and the next sequence.
  local hash label pkgdir pkg committed seq
  hash=$(cd "$HERE/../chaincode/lawvault" && cat go.mod go.sum $(find . -name '*.go' | sort) | sha256sum | cut -c1-12)
  label="${CC}_$hash"
  committed=$(tools "$(as_admin police PoliceMSP) peer lifecycle chaincode querycommitted -C $CH -n $CC 2>/dev/null" || true)
  if grep -q "Version: $label," <<<"$committed"; then
    log "chaincode $label already committed"
    CHAINCODE_ID=$(grep CHAINCODE_ID "$ENVF" | cut -d= -f2) || true
    compose --profile cc up -d --build chaincode
    return
  fi
  seq=$(($(grep -o 'Sequence: [0-9]*' <<<"$committed" | grep -o '[0-9]*' || echo 0) + 1))
  log "packaging $label (sequence $seq)"
  pkgdir="$FABRIC_DATA/cc"
  rm -rf "$pkgdir" && mkdir -p "$pkgdir"
  printf '{"address":"chaincode.lawvault.local:9999","dial_timeout":"10s","tls_required":false}' >"$pkgdir/connection.json"
  printf '{"type":"ccaas","label":"%s"}' "$label" >"$pkgdir/metadata.json"
  tar -C "$pkgdir" -czf "$pkgdir/code.tar.gz" connection.json
  tar -C "$pkgdir" -czf "$pkgdir/$CC.tgz" metadata.json code.tar.gz
  pkg=$(tools "peer lifecycle chaincode calculatepackageid cc/$CC.tgz")
  for o in $ORGS; do
    local org=${o%%:*} msp=${o##*:}
    if ! tools "$(as_admin "$org" "$msp") peer lifecycle chaincode queryinstalled" | grep -q "$pkg"; then
      log "installing on peer0.$org"
      tools "$(as_admin "$org" "$msp") peer lifecycle chaincode install cc/$CC.tgz >/dev/null 2>&1"
    fi
  done
  sed -i '/^CHAINCODE_ID=/d' "$ENVF"
  echo "CHAINCODE_ID=$pkg" >>"$ENVF"
  log "starting the chaincode service"
  compose --profile cc up -d --build chaincode
  local common="-o $ORDERER:7050 --tls --cafile $ORDERER_TLS/ca.crt -C $CH -n $CC --version $label --sequence $seq"
  for o in $ORGS; do
    local org=${o%%:*} msp=${o##*:}
    log "approving for $msp"
    tools "$(as_admin "$org" "$msp") peer lifecycle chaincode approveformyorg $common --package-id $pkg >/dev/null 2>&1"
  done
  local peers=""
  for o in $ORGS; do
    local org=${o%%:*}
    peers="$peers --peerAddresses peer0.$org.lawvault.local:7051 --tlsRootCertFiles /work/crypto/peerOrganizations/$org.lawvault.local/peers/peer0.$org.lawvault.local/tls/ca.crt"
  done
  log "committing $label"
  tools "$(as_admin police PoliceMSP) peer lifecycle chaincode commit $common $peers >/dev/null 2>&1"
  log "chaincode $label committed on $CH"
}

down() { [ -f "$ENVF" ] && compose --profile cc down || true; }

reset() {
  [ -f "$ENVF" ] && compose --profile cc down -v || true
  # Generated files may be owned by the tools container user; remove them through it.
  [ -d "$FABRIC_DATA" ] && docker run --rm -v "$ROOT/infra/.data:/d" alpine:3.22 rm -rf /d/fabric
  log "network removed"
}

case "${1:-}" in
  up) up ;;
  deployCC) generate && deploy_cc ;;
  down) down ;;
  reset) reset ;;
  *) echo "usage: $0 up|deployCC|down|reset" >&2; exit 2 ;;
esac
