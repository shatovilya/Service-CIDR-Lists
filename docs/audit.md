# Source audit — KIMI (Moonshot AI) and ZCode (Z.ai / Zhipu) lists

Analysis date: 2026-11-15 (statuses updated 2026-11-16). The document
fixes the origin of the data: the list contains only domains
confirmed by official documentation, plus their current endpoint-/32s.

## 1. Data sources (official only)

| Data | URL | What is confirmed | Date |
|---|---|---|---|
| API China Moonshot | https://platform.kimi.com/docs/api/authentication | `https://api.moonshot.cn/v1`; platform `platform.kimi.com` (legacy `platform.moonshot.cn` → 301) | 2026-11-15 |
| API Global Moonshot | https://platform.kimi.ai/docs/get-your-api-key | `https://api.moonshot.ai/v1` | 2026-11-15 |
| Kimi Code endpoint | https://www.kimi.com/code/docs/en | `https://api.kimi.ai/coding/` | 2026-11-15 |
| API Global Z.ai | https://docs.z.ai/guides/overview/quick-start.md | `https://api.z.ai/api/paas/v4/` | 2026-11-15 |
| API China Zhipu | https://docs.bigmodel.cn/cn/guide/start/quick-start.md | `https://open.bigmodel.cn/api/paas/v4/chat/completions` | 2026-11-15 |
| Zhipu platform | https://docs.bigmodel.cn/ | `bigmodel.cn` | 2026-11-15 |
| IP/ASN attribution | https://stat.ripe.net (network-info, whois, as-overview, prefix-overview) | see sources/evidence.json | 2026-11-15 |
| Endpoint IP resolution | https://dns.google/resolve, https://cloudflare-dns.com/dns-query (DoH) | current A records | daily |

The legacy domain `api.zhipuai.cn` is not mentioned in the current official
documentation — it is **not included** in the lists (unconfirmed data is
not published).

## 2. Deviations from "classic" CIDR lists (deliberate)

1. **No `{svc}_cidr_ipv4.txt`** — the check (see §3) showed that
   Moonshot AI and Zhipu/Z.AI have no own announced prefixes.
   Empty files are not published; `{svc}_endpoints_ipv4.txt` is used
   instead.
2. **Files without comments** — the text lists contain only
   values, one per line; the metadata lives in README/audit/sources.
3. **Endpoint IPs in /32 notation** — unified CIDR notation.

## 3. Proof of absence of own prefixes (evidence)

- PeeringDB API: `net?name__contains=moonshot|zhipu|z.ai` — empty.
- bgp.tools search: serves the page (200), the results are JS-rendered —
  cannot be extracted; no ASN records in the HTML.
- RIPEstat for all official domains: every endpoint is a prefix of
  Alibaba (AS37963/AS45102/AS24429), ChinaNet Hebei IDC (AS134760),
  China Telecom IDC (AS23724), Cloudflare or Vercel. The whois org
  names "Moonshot"/"Zhipu" do not appear.
- Full details: `sources/evidence.json`.

**Refuted claim**: a bgp.tools search result snippet associated
`38.145.202.0/24` with Moonshot AI. Verification: origin
AS18978 (Enzu Inc), whois Cogent/Enzu, PTR `us1.node.check-host.net`
(a monitoring node). It has nothing to do with Moonshot — not included
in the lists. An example of the "unconfirmed data is not published"
rule at work.

## 4. Statuses

| Check | Status | Note |
|---|---|---|
| The generator runs and produces valid lists | B | last_run.json |
| Domains — confirmed by documentation | D | §1 |
| Absence of own CIDR prefixes | D (proven via RIPEstat/whois/PeeringDB) | §3 |
| Endpoint IPs are current as of the commit | B | rotation — see the diff between commits |
| Raw URLs available | **A** | curl 2026-11-16: 4/4 URLs → HTTP 200 |
| CI updates (GitHub Actions) | **A** | workflow run success, the bot commits changes |
