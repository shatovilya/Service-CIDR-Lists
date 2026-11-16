# Service-CIDR-Lists

Automatically updated lists of domains and current IPv4 addresses for the
**KIMI (Moonshot AI)** and **ZCode (Z.ai / Zhipu)** services.

Data comes from official sources only, no third-party
aggregators. Refreshed daily via GitHub Actions (04:17 UTC).

## Files

| File | Contents | Updated |
|---|---|---|
| [`Kimi/kimi_domains.txt`](Kimi/kimi_domains.txt) | Official Moonshot/Kimi domains (API and products) | on documentation changes (manually) |
| [`Kimi/kimi_endpoints_ipv4.txt`](Kimi/kimi_endpoints_ipv4.txt) | Current A records of these domains (IPv4/32) | daily (DoH) |
| [`ZCode/zcode_domains.txt`](ZCode/zcode_domains.txt) | Official Z.ai/BigModel domains | on documentation changes (manually) |
| [`ZCode/zcode_endpoints_ipv4.txt`](ZCode/zcode_endpoints_ipv4.txt) | Current A records of these domains (IPv4/32) | daily (DoH) |

Raw URLs (branch `main`):

```
https://raw.githubusercontent.com/shatovilya/Service-CIDR-Lists/main/Kimi/kimi_domains.txt
https://raw.githubusercontent.com/shatovilya/Service-CIDR-Lists/main/Kimi/kimi_endpoints_ipv4.txt
https://raw.githubusercontent.com/shatovilya/Service-CIDR-Lists/main/ZCode/zcode_domains.txt
https://raw.githubusercontent.com/shatovilya/Service-CIDR-Lists/main/ZCode/zcode_endpoints_ipv4.txt
```

## Format

- Clean lines without comments: a domain or a CIDR (`…/32`) per line,
  `\n`, no trailing whitespace, sorted and unique.
- Domains are bare names (`example.com`).

## Why there are no service CIDR prefix lists

Neither Moonshot AI nor Zhipu/Z.AI **own any announced IP
prefixes**: their infrastructure is hosted on Alibaba Cloud
(AS37963/AS45102/AS24429), ChinaNet/China Telecom IDC
(AS134760/AS23724), Cloudflare and Vercel. Those providers' ranges
are shared with thousands of other services and must not be published.

Therefore the IP lists here are the **current endpoint-/32s** of officially
documented domains, obtained via DoH (Google +
Cloudflare). The addresses rotate (see the diff between adjacent
commits — it demonstrates this clearly) and are shared CDN/cloud
addresses.

The full evidence base (including the verification and refutation of
third-party claims, e.g. attributing `38.145.202.0/24` to Moonshot) is in
[`docs/audit.md`](docs/audit.md) and [`sources/evidence.json`](sources/evidence.json).

## Updates

- Daily at 04:17 UTC —
  [GitHub Actions](.github/workflows/update.yml) runs
  `scripts/update_lists.sh` and commits the changes.
- Manually: `bash scripts/update_lists.sh` (requires `curl`, `jq`).

## Verification statuses

| Check | Status | Where |
|---|---|---|
| Domains confirmed by official documentation | D | docs/audit.md |
| Endpoint resolutions fresh as of the commit | B | sources/last_run.json |
| Services' own CIDR prefixes | none (proven) | docs/audit.md |
| Raw URLs available | A | curl 2026-11-16, 4/4 → 200 |

## License

MIT — see [LICENSE](LICENSE).
