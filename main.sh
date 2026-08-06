#!/usr/bin/env bash

CLAMD_PORT="3310"
CLAMD_ADRESSE="127.0.0.1"
PORT_A_EXPOSER="4040"

source "$(dirname "${BASH_SOURCE[0]}")/tls.sh"

run() {
  autorite_de_certification_client="$1"
  autorite_de_certification_serveur_certificat="$2"
  autorite_de_certification_serveur_cle="$3"
  domaine_expose="$4"
  journal="$5"

  echo "genere le certificat du serveur..."
  genere_demande_de_signature_de_certificat s.key s.csr "$domaine_expose"
  signe_certificat "$autorite_de_certification_serveur_certificat" "$autorite_de_certification_serveur_cle" s.csr s.crt "/C=FR/ST=Paris/L=Paris/O=CompanyName/OU=CompanySectionName/CN=$domaine"

  echo "expose \`clamd\` via TLS..."
  socat \
    ${journal:+ -r $journal} \
    "OPENSSL-LISTEN:$PORT_A_EXPOSER,cert=s.crt,key=s.key,cafile=$autorite_de_certification_client,verify=1,fork" \
    "TCP:${CLAMD_ADRESSE}:${CLAMD_PORT}" \
    &
}
