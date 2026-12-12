# Dev RFC 3161 time-stamping authority (spec §5.1 fallback to FreeTSA): OpenSSL `ts -reply` behind a tiny HTTP server.
# Dev only: its CA and signing key are generated on first start into the mounted /data volume.
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
RUN apk add --no-cache openssl python3
COPY tsa.cnf server.py entrypoint.sh /opt/tsa/
RUN chmod 0755 /opt/tsa/entrypoint.sh
# Runs as root inside an internal-only, capability-less container so the generated keys in /data stay root-owned (0600).
EXPOSE 8318
ENTRYPOINT ["/opt/tsa/entrypoint.sh"]
