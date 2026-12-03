# TSA

Self-hosted RFC 3161 time-stamping authority for dev (spec §5.1 fallback to FreeTSA): `openssl ts -reply` behind a
small HTTP server on the internal network (`http://tsa:8318/`, POST `application/timestamp-query`).

On first start it creates a dev root CA and a TSA signing certificate (EKU `timeStamping`, critical) in
`infra/.data/tsa` (git-ignored; keys root-owned 0600). The API trusts `ca.pem` from there (`TSA_CA_CERT_PATH`).
Check a stored token by hand: `make tsa-verify EV=<evidence code>`.
