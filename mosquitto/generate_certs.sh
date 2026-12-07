#!/bin/bash
# Regenerates the self-signed CA and server certificate used by the TLS listener (port 8883).
# For local testing only.
set -e
cd "$(dirname "$0")/tls_auth"

DAYS=3650

openssl req -x509 -newkey rsa:2048 -nodes -days "$DAYS" \
  -keyout ca.key -out ca.crt -subj "/CN=docker-apps test CA"

openssl req -newkey rsa:2048 -nodes \
  -keyout server.key -out server.csr -subj "/CN=localhost"

openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -days "$DAYS" -out server.crt \
  -extfile <(printf "subjectAltName=DNS:localhost,IP:127.0.0.1")

chmod 644 server.key
rm -f server.csr ca.key ca.srl
