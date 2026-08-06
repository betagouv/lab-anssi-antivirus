#!/usr/bin/env bash

SUBJECT_POUR_CLIENT="/C=FR/ST=Paris/L=Paris/O=CompanyName/OU=CompanySectionName/CN=localhost"

genere_authorite_de_certification() {
  certificat_ac="$1"
  clef_ac="$2"

  openssl genpkey 2>/dev/null \
    -algorithm RSA \
    -pkeyopt rsa_keygen_bits:2048 \
    -out "$clef_ac"

  openssl req \
    -quiet \
    -new \
    -x509 \
    -key "$clef_ac" \
    -out "$certificat_ac" \
    -days 365 \
    -subj "$SUBJECT_POUR_CLIENT"
}

signe_certificat() {
    certificat_ac="$1"
    clef_ac="$2"
    requete="$3"
    certificat_signe="$4"
    sujet="$5"

    openssl req \
      -x509 \
      -in "$requete" \
      -CA "$certificat_ac" \
      -CAkey "$clef_ac" \
      -out "$certificat_signe" \
      -nodes \
      -days 365 \
      -subj "$sujet"
}

signe_certificat_client() {
  certificat_ac="$1"
  clef_ac="$2"
  requete_client="$3"
  certificat_client_signe="$4"

  _signe_certificat "$certificat_ac" "$clef_ac" "$requete_client" "$certificat_client_signe" "$SUBJECT_POUR_CLIENT"
}

genere_demande_de_signature_de_certificat() {
  clef="$1"
  demande_de_signature_de_certificat="$2"
  domaine="$3"

  openssl genpkey 2>/dev/null \
    -algorithm RSA \
    -pkeyopt rsa_keygen_bits:2048 \
    -out "$clef"

  openssl req \
    -new \
    -key "$clef" \
    -out "$demande_de_signature_de_certificat" \
    -subj "/C=FR/ST=Paris/L=Paris/O=CompanyName/OU=CompanySectionName/CN=$domaine"
}