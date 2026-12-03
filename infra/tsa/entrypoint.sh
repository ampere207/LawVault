#!/bin/sh
# First start: create a dev CA and a TSA signing certificate (EKU timeStamping, critical) in /data.
set -eu
cd /data
if [ ! -f tsa.pem ]; then
  umask 077
  openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out ca.key
  openssl req -x509 -new -key ca.key -sha256 -days 3650 -subj "/O=LawVault Dev/CN=LawVault Dev TSA Root" \
    -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" -out ca.pem
  openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out tsa.key
  openssl req -new -key tsa.key -subj "/O=LawVault Dev/CN=LawVault Dev TSA" -out tsa.csr
  printf 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature,nonRepudiation\nextendedKeyUsage=critical,timeStamping\n' > tsa.ext
  openssl x509 -req -in tsa.csr -CA ca.pem -CAkey ca.key -CAcreateserial -sha256 -days 1825 -extfile tsa.ext -out tsa.pem
  rm -f tsa.csr tsa.ext
  echo 01 > serial
  chmod 0644 ca.pem tsa.pem
  echo "tsa: created dev CA and signing certificate in /data"
fi
exec python3 /opt/tsa/server.py
