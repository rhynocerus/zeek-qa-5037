#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PCAP_REL="fixtures/dns-three-questions-one-answer.pcap"
PCAP="$ROOT/$PCAP_REL"
ZEEK="${ZEEK_BIN:-/opt/zeek/bin/zeek}"

mkdir -p "$ROOT/evidence" "$ROOT/output"

if [[ ! -x "$ZEEK" ]]; then
    echo "ERROR: Zeek not found at: $ZEEK" >&2
    exit 1
fi

if [[ ! -f "$PCAP" ]]; then
    "$ROOT/scripts/fetch-pcap.sh"
fi

rm -rf "$ROOT/output/repro"
mkdir -p "$ROOT/output/repro"

ZEEK_VERSION="$("$ZEEK" --version | awk '{print $NF}')"

echo "===== ZEEK VERSION ====="
"$ZEEK" --version

echo
echo "===== PCAP / TCPDUMP ====="

(
    cd "$ROOT"
    tcpdump -vv -nn -r "$PCAP_REL" 2>&1
) | tee "$ROOT/evidence/tcpdump-verbose.txt"

echo
echo "===== ZEEK EVENT TRACE ====="

(
    cd "$ROOT/output/repro"
    "$ZEEK" -r "$PCAP" "$ROOT/scripts/trace-dns.zeek" > "$ROOT/evidence/event-trace.txt"
)

cat "$ROOT/evidence/event-trace.txt"

cp "$ROOT/output/repro/dns.log" "$ROOT/evidence/dns-log-zeek-${ZEEK_VERSION}.txt"

echo
echo "===== DNS.LOG RESULT ====="

read -r LOG_QUERY LOG_ANSWERS < <(
    awk -F '\t' '$1 !~ /^#/ { print $10, $22; exit }' "$ROOT/output/repro/dns.log"
)

printf 'query=%s\n' "$LOG_QUERY"
printf 'answers=%s\n' "$LOG_ANSWERS"

echo
echo "===== QA CHECK ====="

TRACE_OK=0
LOG_MISMATCH=0

if grep -Fq 'dns_A_reply | answer_name=bar.com | address=1.2.3.4' "$ROOT/evidence/event-trace.txt"; then
    TRACE_OK=1
    echo "PASS: dns_A_reply associates bar.com with 1.2.3.4"
else
    echo "FAIL: expected dns_A_reply was not observed"
fi

if [[ "$LOG_QUERY" == "example.com" && "$LOG_ANSWERS" == *"1.2.3.4"* ]]; then
    LOG_MISMATCH=1
    echo "BUG: dns.log associates example.com with 1.2.3.4"
else
    echo "INFO: reported dns.log mismatch was not observed"
fi

echo

if (( TRACE_OK == 1 && LOG_MISMATCH == 1 )); then
    {
        echo "RESULT: BUG REPRODUCED"
        echo "Zeek version: $ZEEK_VERSION"
        echo "dns_A_reply: bar.com -> 1.2.3.4"
        echo "dns.log: example.com -> 1.2.3.4"
    } | tee "$ROOT/evidence/result.txt"
    exit 0
fi

echo "RESULT: NOT REPRODUCED AS EXPECTED" | tee "$ROOT/evidence/result.txt"
exit 1
