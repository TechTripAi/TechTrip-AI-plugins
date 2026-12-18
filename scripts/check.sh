#!/usr/bin/env bash
# Catalog health check for TechTrip-AI-plugins. Read-only; exits non-zero on any failure.
#
# Usage: bash scripts/check.sh [--harnesses]
# Checks the marketplace file's shape and the README's version line and Version column, compares every entry's version with the plugin's live
# .claude-plugin/plugin.json on GitHub (needs `gh` logged in; skipped otherwise), and runs
# `claude plugin validate .` (the known reserved-name finding is a warning, see CLAUDE.md).
#
# --harnesses also asks Codex, Grok Build and GitHub Copilot CLI, where installed, to list
# this catalog, and fails when one drops an entry. A tool that is not installed is skipped
# with a warning, never a failure. That part is not read-only while it runs: it registers
# a temporary copy of the catalog with each tool under the name techtrip-catalog-check and
# removes it again before the script exits. Run it before a release that touches an entry's source.
set -eu
HARNESSES=0
[ "${1:-}" = "--harnesses" ] && HARNESSES=1
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT"
M=.claude-plugin/marketplace.json
fails=0
ok()   { printf 'ok    %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; fails=$((fails + 1)); }
warn() { printf 'warn  %s\n' "$1"; }

# 1. shape
python3 -m json.tool "$M" >/dev/null 2>&1 && ok "json $M" || { fail "json $M"; echo "check: $fails failure(s)"; exit 1; }
python3 - "$M" <<'EOF' || fails=$((fails + 1))
import json, sys
d = json.load(open(sys.argv[1])); bad = 0
for k in ("name", "owner", "plugins"):
    if k not in d: print(f"FAIL  missing top-level {k}"); bad += 1
for e in d.get("plugins", []):
    for k in ("name", "source", "description", "category", "version"):
        if k not in e: print(f"FAIL  entry {e.get('name','?')}: missing {k}"); bad += 1
    s = e.get("source")
    if isinstance(s, str): print(f"FAIL  entry {e.get('name','?')}: relative source; this catalog hosts nothing"); bad += 1
    elif isinstance(s, dict) and s.get("source") == "github":
        print(f"FAIL  entry {e.get('name','?')}: github source; Codex and Grok Build drop it. Use url (docs/packaging.md, section 2)"); bad += 1
    elif isinstance(s, dict) and s.get("source") not in ("git-subdir", "url"):
        print(f"FAIL  entry {e.get('name','?')}: unexpected source type {s.get('source')}"); bad += 1
    elif isinstance(s, dict) and s.get("source") == "url" and not (s.get("url", "").startswith("https://") and s.get("url", "").endswith(".git")):
        print(f"FAIL  entry {e.get('name','?')}: url source must be a full https://... .git address"); bad += 1
if bad == 0: print("ok    every entry has name, source (url or git-subdir), description, category, version")
sys.exit(1 if bad else 0)
EOF

# 1b. README: the top line names metadata.version with a date, and the Version column of
# the table matches every entry.
python3 - "$M" README.md <<'EOF' || fails=$((fails + 1))
import json, re, sys
d = json.load(open(sys.argv[1])); lines = open(sys.argv[2]).read().split("\n"); bad = 0
cat = d.get("metadata", {}).get("version", "")
top = next((l for l in lines[:12] if l.startswith("**Catalog ")), "")
if not top.startswith(f"**Catalog {cat}**"): print(f"FAIL  README top line does not say Catalog {cat}: {top or 'no line'}"); bad += 1
elif not re.search(r"updated \d{4}-\d{2}-\d{2}", top): print("FAIL  README top line has no 'updated YYYY-MM-DD'"); bad += 1
# The first table that names a plugin is "What is in the catalog"; later tables (Supported tools) are not version tables.
rows = {}
for c in (l.split("|") for l in lines if l.startswith("| ")):
    if len(c) > 3: rows.setdefault(c[1].strip(), c[2].strip())
for e in d.get("plugins", []):
    got = rows.get(e["name"])
    if got != e.get("version"): print(f"FAIL  README Version column: {e['name']} says {got}, entry says {e.get('version')}"); bad += 1
if bad == 0: print("ok    README catalog line and Version column match marketplace.json")
sys.exit(1 if bad else 0)
EOF

# 2. live version compare
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    while IFS=$'\t' read -r name ver kind repo path; do
        case "$kind" in
            url)        api="repos/$repo/contents/.claude-plugin/plugin.json" ;;
            git-subdir) api="repos/$repo/contents/$path/.claude-plugin/plugin.json" ;;
            *)          warn "$name: $kind source, live compare not implemented"; continue ;;
        esac
        live="$(gh api "$api" --jq '.content' 2>/dev/null | base64 -d 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get("version",""))' 2>/dev/null || true)"
        if [ -z "$live" ]; then fail "$name: could not read live plugin.json ($api)"
        elif [ "$live" = "$ver" ]; then ok "$name: $ver matches live plugin.json"
        else fail "$name: entry $ver vs live plugin.json $live"; fi
    done < <(python3 - "$M" <<'EOF'
import json, sys
for e in json.load(open(sys.argv[1]))["plugins"]:
    s = e["source"]; kind = s["source"]
    repo = s.get("repo") or s.get("url", "").replace("https://github.com/", "").removesuffix(".git")
    print("\t".join([e["name"], str(e.get("version", "")), kind, repo, s.get("path", "")]))
EOF
)
else
    warn "gh not available or not logged in; skipped live version compare"
fi

# 3. Claude Code's validator
if command -v claude >/dev/null 2>&1; then
    if out="$(claude plugin validate . 2>&1)"; then
        if printf '%s' "$out" | grep -q 'warning'; then warn "claude plugin validate passed with warnings"; else ok "claude plugin validate"; fi
    elif [ "$(printf '%s\n' "$out" | grep -c '❯')" -eq "$(printf '%s\n' "$out" | grep -c 'is reserved: it passes as one of Anthropic')" ]; then
        warn "claude plugin validate: only the known reserved-name finding (claude- prefix); accepted for now (ADR-006)"
    else fail "claude plugin validate"; printf '%s\n' "$out" | sed 's/^/      /'; fi
else
    warn "claude not on PATH; skipped claude plugin validate"
fi

# 4. Other harnesses, on request: does each tool that is installed list every entry?
if [ "$HARNESSES" -eq 1 ]; then
    want="$(python3 -c 'import json,sys; print(" ".join(e["name"] for e in json.load(open(sys.argv[1]))["plugins"]))' "$M")"
    tmp="$(mktemp -d)"; probe="$tmp/techtrip-catalog-check"; mkdir -p "$probe/.claude-plugin"
    python3 - "$M" "$probe/.claude-plugin/marketplace.json" <<'EOF'
import json, sys
d = json.load(open(sys.argv[1])); d["name"] = "techtrip-catalog-check"
json.dump(d, open(sys.argv[2], "w"), indent=2)
EOF
    grok_cfg="$HOME/.grok/config.toml"; grok_cfg_was=1; [ -e "$grok_cfg" ] || grok_cfg_was=0
    cleanup() {
        command -v codex >/dev/null 2>&1 && codex plugin marketplace remove techtrip-catalog-check >/dev/null 2>&1 || true
        command -v grok  >/dev/null 2>&1 && grok plugin marketplace remove "$probe" >/dev/null 2>&1 || true
        command -v copilot >/dev/null 2>&1 && copilot plugin marketplace remove techtrip-catalog-check >/dev/null 2>&1 || true
        # Grok creates its config file on the first add; take it away again if it was not there and is empty.
        if [ "$grok_cfg_was" -eq 0 ] && [ -f "$grok_cfg" ] && [ ! -s "$grok_cfg" ]; then rm -f "$grok_cfg"; fi
        rm -f "$probe/.claude-plugin/marketplace.json"; rmdir "$probe/.claude-plugin" "$probe" "$tmp" 2>/dev/null || true
    }
    trap cleanup EXIT

    if command -v codex >/dev/null 2>&1; then
        if codex plugin marketplace add "$probe" >/dev/null 2>&1; then
            seen="$(codex plugin list 2>/dev/null | grep -o '[A-Za-z0-9_-]*@techtrip-catalog-check' | sed 's/@.*//' | sort -u | tr '\n' ' ')"
            for n in $want; do
                case " $seen " in *" $n "*) ok "codex lists $n" ;; *) fail "codex does not list $n" ;; esac
            done
        else fail "codex could not add the catalog"; fi
    else warn "codex not on PATH; skipped its listing check"; fi

    if command -v grok >/dev/null 2>&1; then
        if grok plugin marketplace add "$probe" >/dev/null 2>&1; then
            seen="$(grok plugin list --json --available 2>/dev/null | python3 -c 'import json,sys; print(" ".join(sorted(x["name"] for x in json.load(sys.stdin) if x.get("marketplace") == "techtrip-catalog-check")))' 2>/dev/null || true)"
            for n in $want; do
                case " $seen " in *" $n "*) ok "grok lists $n" ;; *) fail "grok does not list $n" ;; esac
            done
        else fail "grok could not add the catalog"; fi
    else warn "grok not on PATH; skipped its listing check"; fi

    if command -v copilot >/dev/null 2>&1; then
        if copilot plugin marketplace add "$probe" >/dev/null 2>&1; then
            seen="$(copilot plugin marketplace browse techtrip-catalog-check 2>/dev/null | sed -n 's/^ *[^A-Za-z0-9]* *\([A-Za-z0-9_-]*\) - .*/\1/p' | sort -u | tr '\n' ' ')"
            for n in $want; do
                case " $seen " in *" $n "*) ok "copilot lists $n" ;; *) fail "copilot does not list $n" ;; esac
            done
        else fail "copilot could not add the catalog"; fi
    else warn "copilot not on PATH; skipped its listing check"; fi
fi

echo
if [ "$fails" -eq 0 ]; then echo "check: all green"; else echo "check: $fails failure(s)"; exit 1; fi
