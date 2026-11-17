#!/usr/bin/env bash
# scripts/update_lists.sh — regeneration of the Service-CIDR-Lists lists.
#
# What it does:
#   1. Reads the curated lists of official domains from sources/*.domains
#      (only documentation-confirmed domains; see docs/audit.md).
#   2. Resolves current A records via DoH (Google + Cloudflare) and
#      builds {svc}_endpoints_ipv4.txt (IP/32, sort -u).
#   3. Builds {svc}_domains.txt (clean lines, no comments).
#
# Own announced prefixes (ASN-based *_cidr_ipv4.txt) are NOT
# generated: the 2026-11-15 check showed that Moonshot AI and Zhipu/Z.AI
# have no own ASNs/prefixes — see sources/evidence.json for the evidence.
#
# Guarantees: set -Eeuo pipefail; quoting; no eval;
# only https to fixed DoH hosts with host validation; atomic
# writes (tmp → validate → mv); re-runs are idempotent.

set -Eeuo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCES_DIR="${REPO_ROOT}/sources"
RUN_STAMP="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

# --- fixed allowed DoH hosts (verified to be public) ---
readonly -a DOH_URLS=(
  'https://dns.google/resolve?name=%s&type=A'
  'https://cloudflare-dns.com/dns-query?name=%s&type=A'
)

# Strict IPv4: each octet 0-255.
readonly IPV4_RE='^(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])(\.(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])){3}$'
# Host name: RFC-1123-like, lowercase.
readonly HOST_RE='^([a-z0-9]([a-z0-9_-]*[a-z0-9])?\.)*[a-z]([a-z0-9-]*[a-z0-9])?$'

die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
log() { printf '[update_lists] %s\n' "$*" >&2; }

# Reject localhost/loopback/private/reserved addresses in a URL host.
assert_public_host() {
  local host="$1" ip oct1 oct2
  [[ "$host" =~ $HOST_RE ]] || die "invalid host name: ${host}"
  case "$host" in
    localhost|*.localhost|*.local|*.lan|*.arpa|*.internal) die "reserved host: ${host}" ;;
  esac
  if [[ "$host" =~ ^[0-9.]+$ ]]; then
    [[ "$host" =~ $IPV4_RE ]] || die "malformed IPv4 literal: ${host}"
    IFS=. read -r oct1 oct2 _ _ <<<"$host"
    # 0/8, 10/8, 127/8, 169.254/16, 172.16/12, 192.168/16, 100.64/10, etc.
    if (( oct1 == 0 || oct1 == 10 || oct1 == 127 )) ||
       { (( oct1 == 172 )) && (( oct2 >= 16 && oct2 <= 31 )); } ||
       { (( oct1 == 192 )) && (( oct2 == 168 )); } ||
       { (( oct1 == 169 )) && (( oct2 == 254 )); } ||
       { (( oct1 == 100 )) && (( oct2 >= 64 && oct2 <= 127 )); }; then
      die "private/reserved address is not allowed: ${host}"
    fi
  fi
}

# A records of a domain via all allowed DoH resolvers (IPv4, no CNAME).
doh_a_records() {
  local name="$1" url resp out=""
  [[ "$name" =~ $HOST_RE ]] || { log "skipping an invalid domain: ${name}"; return 0; }
  for url in "${DOH_URLS[@]}"; do
    assert_public_host "$(printf '%s' "$url" | sed -E 's#^https://([^/?]+).*$#\1#')"
    resp="$(curl -fsS --max-time 15 -H 'accept: application/dns-json' \
      "${url/\%s/${name}}" 2>/dev/null || true)"
    [[ -n "$resp" ]] || continue
    out+="$(printf '%s' "$resp" \
      | jq -r 'if .Status == 0 then (.Answer[]? | select(.type == 1) | .data) else empty end' \
      2>/dev/null || true)"$'\n'
  done
  printf '%s' "$out" | grep -E "$IPV4_RE" | sort -u || true
}

# Atomic write: tmp → validation → mv.
atomic_write() {
  local dst="$1" tmp="${1}.tmp"
  [[ -s "$tmp" ]] || die "empty result for ${dst}"
  mv -f "$tmp" "$dst"
}

# service <directory-name> <file-slug (lowercase)> <sources-file>
build_service() {
  local svc="$1" slug="$2" src="$3"
  local dir="${REPO_ROOT}/${svc}"
  mkdir -p "$dir"

  # 1. Domains: strip //-comments and empty lines, sort.
  local domains_tmp="${dir}/${slug}_domains.txt.tmp"
  awk '{ sub(/\/\/.*/, ""); gsub(/^[ \t]+|[ \t]+$/, ""); print }' "$src" \
    | grep -Ev '^$' | sort -u > "$domains_tmp"
  while IFS= read -r d; do
    [[ -n "$d" ]] || continue
    [[ "$d" =~ $HOST_RE ]] || die "invalid domain in ${src}: ${d}"
  done < "$domains_tmp"
  atomic_write "${dir}/${slug}_domains.txt"

  # 2. Endpoints: resolve each domain → IP/32.
  local ips_tmp="${dir}/${slug}_endpoints_ipv4.txt.tmp"
  : > "$ips_tmp"
  local d total=0
  while IFS= read -r d; do
    [[ -n "$d" ]] || continue
    local recs
    recs="$(doh_a_records "$d")"
    if [[ -z "$recs" ]]; then
      log "${svc}: ${d} — no A records at the allowed resolvers (skipped)"
      continue
    fi
    printf '%s\n' "$recs" | sed 's/$/\/32/' >> "$ips_tmp"
    total=$(( total + $(printf '%s\n' "$recs" | wc -l) ))
  done < "${dir}/${slug}_domains.txt"

  grep -E "^([0-9]{1,3}\.){3}[0-9]{1,3}/32$" "$ips_tmp" | sort -u > "${ips_tmp}.sorted" \
    || die "${svc}: no domain resolves — the endpoints list is empty"
  mv -f "${ips_tmp}.sorted" "$ips_tmp"
  atomic_write "${dir}/${slug}_endpoints_ipv4.txt"

  printf '%s\n' "$(wc -l < "${dir}/${slug}_domains.txt") $(wc -l < "${dir}/${slug}_endpoints_ipv4.txt")"
}

main() {
  local kimi_counts zcode_counts bitdefender_counts
  kimi_counts="$(build_service Kimi kimi "${SOURCES_DIR}/kimi.domains")"
  zcode_counts="$(build_service ZCode zcode "${SOURCES_DIR}/zcode.domains")"
  bitdefender_counts="$(build_service Bitdefender bitdefender "${SOURCES_DIR}/bitdefender.domains")"

  jq -n --arg run "$RUN_STAMP" \
        --arg k "$kimi_counts" --arg z "$zcode_counts" --arg b "$bitdefender_counts" \
        '{run_utc: $run,
          kimi:        {domains: ($k | split(" ")[0] | tonumber), endpoints: ($k | split(" ")[1] | tonumber)},
          zcode:       {domains: ($z | split(" ")[0] | tonumber), endpoints: ($z | split(" ")[1] | tonumber)},
          bitdefender: {domains: ($b | split(" ")[0] | tonumber), endpoints: ($b | split(" ")[1] | tonumber)}}' \
    > "${SOURCES_DIR}/last_run.json"
  log "done: Kimi(domains/endpoints)=${kimi_counts}, ZCode=${zcode_counts}, Bitdefender=${bitdefender_counts}"
}

main "$@"
