# Source audit — KIMI (Moonshot AI), ZCode (Z.ai / Zhipu) and Cursor + Grok/xAI lists

Analysis date: 2026-11-15 (statuses updated 2026-11-16). The document
fixes the origin of the data: the list contains only domains
confirmed by official documentation, plus their current endpoint-/32s.
Section 5 (Cursor + Grok / xAI) added 2026-12-08.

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

## 5. Cursor (Anysphere) + Grok / xAI (SpaceXSI) — audit of 2026-12-08, domains delta of 2026-12-29

Combining into one service is justified: Grok Build (docs.grok.com) is
a Cursor-based IDE by SpaceXSI; its official network configuration
includes both `*.cursor.sh` hosts and Grok/xAI hosts.

### 5.1. Data sources (official only)

| Data | URL | What is confirmed | Date |
|---|---|---|---|
| Required Domains Cursor IDE | https://cursor.com/docs/enterprise/network-configuration | 30 hosts: suffixes + api2–api5, agent*, gcpp, authentication, S3, Azure (Wayback snapshot 2026-09-24) | 2026-12-08 |
| Required Domains Cursor IDE, refreshed | https://cursor.com/docs/enterprise/network-configuration | accounts.spacex.ai as the new sign-in page (suffix spacex.ai; Wayback snapshot 2026-10-30) | 2026-12-29 |
| Grok Build network configuration | https://docs.grok.com/build/agents-window/enterprise/network-configuration | wildcard patterns `*.cursor.com/sh/cursorapi/cursor-cdn/cursorvm`, hosts outside the suffixes (Wayback snapshot 2026-12-03) | 2026-12-08 |
| Grok Build network configuration, refreshed | https://docs.grok.com/build/agents-window/enterprise/network-configuration | Grok Build TUI hosts: cli-chat-proxy.grok.com (required), auth.x.ai (required), code.grok.com, assets.grok.com, storage.googleapis.com, media.x.ai; optional docs videos *.mux.com / image.mux.com (Wayback snapshot 2026-12-09) | 2026-12-29 |
| Grok sign-in domains | https://docs.grok.com/x-subscription/sign-in-domains | accounts.x.ai, accounts.spacexsi.com, auth.grok.com, auth.grokusercontent.com, auth.grokipedia.com, console.x.ai, docs.grok.com, status.x.ai (Wayback snapshot 2026-12-02) | 2026-12-08 |
| xAI API | https://docs.x.ai | api.x.ai, docs.x.ai | 2026-12-08 |
| Cursor agent egress IPs | https://cursor.com/docs/ips.json | 419 /32: 12 pools us1–us7(+p) + gitEgressProxy (version 1, modified 2026-05-29; Wayback snapshot 2026-09-17) | 2026-12-08 |

Community cross-check (corroboration only, not a data source per the
repo policy): https://github.com/comol/ai-tools-proxy-domains
(checked 2026-10-09) — independently lists accounts.spacex.ai,
auth.x.ai, cli-chat-proxy.grok.com, gcpp.cursor.sh; matches the
official snapshots above.

Wayback snapshots were used because cursor.com is not directly
reachable from the author's network (timeout) — precisely the case
these lists exist for.

The 2026-12-29 delta fixes the "Cursor is not available in your
region" error appearing after the Cursor update of that day: the
updated client requires the new sign-in host accounts.spacex.ai and
the Grok Build TUI hosts, which were missing from the 2026-12-08
list. Sign-in is mid-migration (spacexsi.com → spacex.ai / x.ai);
both variants are kept in the list.

### 5.2. Deliberately NOT included (unconfirmed data is not published)

- **Wildcard masks** `*.api5.cursor.sh`, `*.authentication.cursor.sh` —
  not resolvable; covered by the `cursor.sh` suffix in domain-based
  routing.
- **Infrastructure subdomains from CT logs** (`*.models.x.ai`,
  `us-central-*.api.x.ai`, `metrics.cursor.sh`, `cdn.grok.com`,
  `livekit.grok.com`, etc.) — not listed in the official
  documentation; covered by the suffixes for domain-based routing.
- **X-account sign-in domains** (`x.com`, `twitter.com`,
  `twimg.com`) — absent from the official sign-in domains list.

### 5.3. Own prefixes: xAI/X Corp has them (AS63179)

- PeeringDB API: `name__contains=anysphere|cursor|grok|spacexsi` —
  empty; `name__contains=xai` → **AS63179 "xAI"** (website x.ai).
- RIPEstat `as-overview` AS63179: holder **TWITTER - Twitter Inc.**
  (X Corp); whois of all the prefixes: OrgName Twitter Inc.
- RIPEstat `announced-prefixes` AS63179: `69.12.56.0/21`,
  `192.48.236.0/24`, `192.48.237.0/24`, `209.237.208.0/24`.
- Interpretation: this is xAI / X Corp's own datacenter
  infrastructure (PeeringDB links the ASN to xAI), **not** consumer
  endpoints — `api.x.ai` and `grok.com` resolve to Cloudflare.
  Published as the static file `Cursor/xai_own_prefixes_ipv4.txt`;
  consumer traffic is routed by domains and endpoint-/32s.
- Anysphere (Cursor): no own ASN/prefixes — the endpoints are on
  Cloudflare/AWS/Azure/Vercel (see sources/evidence.json,
  `cursor_grok_xai_audit`).

### 5.4. Static files (not part of the daily CI)

- `Cursor/cursor_agent_egress_ipv4.txt` — Cursor cloud agent egress
  IPs from ips.json: outbound traffic of Cursor agents towards your
  infrastructure (for an allowlist on your side). The direction is
  the reverse of the endpoints; updated manually whenever a new
  ips.json is published.
- `Cursor/xai_own_prefixes_ipv4.txt` — AS63179 prefixes (see §5.3);
  updated manually from RIPEstat.

### 5.5. Statuses (Cursor)

| Check | Status | Note |
|---|---|---|
| Domains — confirmed by documentation | D | §5.1, sources/cursor.domains |
| Hosts without A records don't get into endpoints, stay in the domain list | B | api5.cursor.sh, cursorapi.com, cursorvm.com, grokusercontent.com, gcpp.cursor.sh, us-asia/us-eu.gcpp.cursor.sh — same as the upstream gseldon list |
| xAI own prefixes documented and separated from the endpoints | D | §5.3, RIPEstat/whois/PeeringDB |
| Endpoint IPs validated (no private/reserved/FakeIP) | B | python check 2026-12-08: the file is clean |
