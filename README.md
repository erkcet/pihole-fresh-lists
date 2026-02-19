# Fresh Pi-hole Blocklists

Curated and categorized Pi-hole-compatible blocklists that are actively maintained.

## Why this repo

Many public adlists are stale. This project keeps a smaller, high-signal set and re-verifies each source for:
- URL availability
- Pi-hole-compatible format
- Upstream freshness

Last full verification run: **2026-02-19 (UTC)**

## Recommended Profiles

### Balanced (most home networks)

Use `categories/balanced.txt`:
- HaGeZi Pro
- OISD Small
- URLhaus Hostfile

### Aggressive (more blocking, higher breakage risk)

Use `categories/aggressive.txt`:
- HaGeZi Ultimate
- OISD Big
- 1Hosts Xtra
- URLhaus Hostfile

### Security only (pair with your existing adlist)

Use `categories/security-only.txt`:
- URLhaus Hostfile
- The Block List Project Malware
- The Block List Project Scam

## Full Categorized List

Source entries are in `data/lists.tsv`.
Verification output is in `reports/latest-check.md`.

## Pi-hole Import

1. Open Pi-hole Admin.
2. Go to `Group Management` -> `Adlists`.
3. Add URLs from one profile file (or your own selection from `data/lists.tsv`).
4. Update gravity.

## Validation Workflow

Run:

```bash
./scripts/verify.sh
```

This regenerates:
- `reports/latest-check.tsv`
- `reports/latest-check.md`

## Notes

- Do not stack multiple mega-lists blindly. Duplicates increase processing time without much benefit.
- Start with the Balanced profile, then add stricter lists only if needed.
- Always keep at least one security-focused feed enabled.

## License

CC0-1.0
