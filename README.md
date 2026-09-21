# Zeek QA #5037

Independent reproduction and investigation of:

https://github.com/zeek/zeek/issues/5037

Issue: `dns.log does not correctly report multi-question query results`

## Result

**BUG REPRODUCED on Zeek 9.0.0.**

The supplied DNS PCAP contains three questions:

- `foo.com`
- `bar.com`
- `example.com`

The DNS response contains one A record:

`bar.com -> 1.2.3.4`

Zeek's underlying DNS events interpret the packet correctly:

- `dns_request | query=foo.com | qtype=1 | qclass=1`
- `dns_request | query=bar.com | qtype=1 | qclass=1`
- `dns_request | query=example.com | qtype=1 | qclass=1`
- `dns_A_reply | answer_name=bar.com | address=1.2.3.4`

However, `dns.log` records:

- `query=example.com`
- `answers=1.2.3.4`

This makes the final log appear to associate `1.2.3.4` with
`example.com`, although the DNS answer belongs to `bar.com`.

## Environment

The reproduction was performed with:

- Zeek 9.0.0
- Linux Mint 22.1
- Linux kernel 6.8
- ext4 filesystem
- tcpdump 4.99.4

See `evidence/environment.txt` for the recorded environment.

## Reproduce

Zeek is expected at `/opt/zeek/bin/zeek`.

Download and verify the PCAP:

`./scripts/fetch-pcap.sh`

Run the reproduction:

`./scripts/run-repro.sh`

A successful reproduction ends with:

- `PASS: dns_A_reply associates bar.com with 1.2.3.4`
- `BUG: dns.log associates example.com with 1.2.3.4`
- `RESULT: BUG REPRODUCED`

## Evidence

Recorded evidence:

- `evidence/environment.txt`
- `evidence/event-trace.txt`
- `evidence/tcpdump-verbose.txt`
- `evidence/dns-log-zeek-9.0.0.txt`
- `evidence/result.txt`
- `evidence/pcap-sha256.txt`

The PCAP itself is not committed to this repository.

It is downloaded from the attachment on the upstream Zeek issue and
verified by SHA-256.

## Scope

This repository is an independent QA reproduction.

It does not claim to identify the root cause or provide a source-code fix.

The evidence shows that Zeek's `dns_A_reply` event associates the answer
with `bar.com -> 1.2.3.4`, while the resulting `dns.log` associates the
same address with `example.com -> 1.2.3.4`.
