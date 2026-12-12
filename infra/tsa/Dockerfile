# Dev RFC 3161 time-stamping authority (spec §5.1 fallback to FreeTSA): OpenSSL `ts -reply` behind a tiny HTTP server.
# Dev only: its CA and signing key are generated on first start into the mounted /data volume.
FROM alpine:3.22@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f
RUN apk add --no-cache openssl python3
COPY tsa.cnf server.py entrypoint.sh /opt/tsa/
RUN chmod 0755 /opt/tsa/entrypoint.sh
# Runs as root inside an internal-only, capability-less container so the generated keys in /data stay root-owned (0600).
EXPOSE 8318
ENTRYPOINT ["/opt/tsa/entrypoint.sh"]
