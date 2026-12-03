#!/bin/sh
# Runs inside the Kubo container after `ipfs init`, before the daemon starts (spec §10.4).
# Private swarm: install the shared swarm key, remove public bootstrap peers, no public gateway.
set -e
cp /run/lawvault/swarm.key "$IPFS_PATH/swarm.key"
chmod 600 "$IPFS_PATH/swarm.key"
ipfs bootstrap rm --all
ipfs config --json Routing.Type '"dht"'
ipfs config --json Discovery.MDNS.Enabled false
ipfs config --json AutoConf.Enabled false 2>/dev/null || true
ipfs config Addresses.Gateway ""
ipfs config Addresses.API /ip4/0.0.0.0/tcp/5001
