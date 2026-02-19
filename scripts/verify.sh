#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IN_FILE="$ROOT_DIR/data/lists.tsv"
OUT_TSV="$ROOT_DIR/reports/latest-check.tsv"
OUT_MD="$ROOT_DIR/reports/latest-check.md"
NOW_UTC="$(date -u +'%Y-%m-%d %H:%M:%S UTC')"

printf 'name\tcategory\tfocus\tstatus\tlines\tpi_hole_like_lines\tlast_modified\trepo_pushed_at\turl\n' > "$OUT_TSV"

while IFS=$'\t' read -r name category focus url repo; do
  [ "$name" = "name" ] && continue
  hdr=$(mktemp)
  body=$(mktemp)

  status=$(curl -L -I -o "$hdr" -s -w '%{http_code}' --max-time 25 "$url" || true)
  curl -L -s --max-time 30 "$url" > "$body" || true

  lines=$(wc -l < "$body" | tr -d ' ')
  matched=$( (tr -d '\r' < "$body" | rg -c '^(\|\|[A-Za-z0-9._-]+\^|0\.0\.0\.0[[:space:]]+[A-Za-z0-9._-]+|127\.0\.0\.1[[:space:]]+[A-Za-z0-9._-]+|[A-Za-z0-9._-]+)$') || true )
  last_modified=$( (rg -i '^last-modified:' "$hdr" | head -n1 | sed 's/^[^:]*:[[:space:]]*//' | tr -d '\r') || true )

  repo_pushed_at="-"
  if [ "$repo" != "-" ]; then
    repo_pushed_at=$(gh repo view "$repo" --json pushedAt -q '.pushedAt' 2>/dev/null || echo "-")
  fi

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$name" "$category" "$focus" "${status:-000}" "${lines:-0}" "${matched:-0}" "${last_modified:--}" "$repo_pushed_at" "$url" >> "$OUT_TSV"

  rm -f "$hdr" "$body"
done < "$IN_FILE"

{
  echo "# Pi-hole List Verification Report"
  echo
  echo "Generated: $NOW_UTC"
  echo
  echo "| List | Category | HTTP | Lines | Pi-hole-like | Last-Modified | Repo Pushed |"
  echo "|---|---|---:|---:|---:|---|---|"
  tail -n +2 "$OUT_TSV" | while IFS=$'\t' read -r n c f s l m lm rp u; do
    echo "| $n | $c | $s | $l | $m | ${lm:--} | $rp |"
  done
} > "$OUT_MD"

printf 'Wrote %s and %s\n' "$OUT_TSV" "$OUT_MD"
