#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FIXTURES="$ROOT/fixtures"
EVIDENCE="$ROOT/evidence"

URL="https://github.com/user-attachments/files/23686552/dns-three-questions-one-answer.pcap.gz"
NAME="dns-three-questions-one-answer.pcap.gz"
EXPECTED_SHA256="3889febbddb92bd107390030ce44b19eee3de015660ccda43353325103f9f42f"

mkdir -p "$FIXTURES" "$EVIDENCE"

curl -L --fail --show-error -o "$FIXTURES/$NAME" "$URL"

ACTUAL_SHA256="$(sha256sum "$FIXTURES/$NAME" | awk '{print $1}')"

if [[ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]]; then
    echo "ERROR: PCAP SHA256 mismatch" >&2
    echo "Expected: $EXPECTED_SHA256" >&2
    echo "Actual:   $ACTUAL_SHA256" >&2
    exit 1
fi

printf '%s  %s\n' "$ACTUAL_SHA256" "$NAME" > "$EVIDENCE/pcap-sha256.txt"

gzip -dkf "$FIXTURES/$NAME"

echo "PCAP verified"
echo "SHA256: $ACTUAL_SHA256"
file "$FIXTURES/dns-three-questions-one-answer.pcap"
