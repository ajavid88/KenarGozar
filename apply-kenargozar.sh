#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(pwd -P)"
ADDON="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
fail() { echo "ERROR: $*" >&2; exit 1; }

[[ -f "$ROOT/package.json" ]] || fail "package.json not found. Run this script from the project root (currently: $ROOT)."
[[ -f "$ROOT/src/pages/index.tsx" ]] || fail "src/pages/index.tsx not found. This repository layout is not supported."
[[ -f "$ADDON/src/helpers/downloadLocalProbe.ts" ]] || fail "Addon helper is missing from the ZIP."
command -v python3 >/dev/null 2>&1 || fail "python3 is required: sudo dnf install python3 -y"

if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  fail "This directory is not a Git repository."
fi

mkdir -p "$ROOT/src/helpers"
HELPER_SRC="$ADDON/src/helpers/downloadLocalProbe.ts"
HELPER_DST="$ROOT/src/helpers/downloadLocalProbe.ts"
if [[ "$HELPER_SRC" -ef "$HELPER_DST" ]]; then
  echo "Helper already extracted in the project; no copy needed."
else
  if [[ -f "$HELPER_DST" ]] && ! cmp -s "$HELPER_SRC" "$HELPER_DST"; then
    cp -a "$HELPER_DST" "$HELPER_DST.bak.$(date +%Y%m%d-%H%M%S)"
  fi
  if ! cmp -s "$HELPER_SRC" "$HELPER_DST"; then
    install -m 0644 "$HELPER_SRC" "$HELPER_DST"
  fi
  echo "Helper installed."
fi

python3 - "$ROOT" <<'PY'
from pathlib import Path
import json, sys

root = Path(sys.argv[1])
page = root / "src/pages/index.tsx"
s = page.read_text(encoding="utf-8")

helper_import = 'import { downloadLocalProbe } from "~/helpers/downloadLocalProbe";'
anchor_import = 'import { download } from "~/helpers/download";'
if helper_import not in s:
    if anchor_import not in s:
        raise SystemExit("ERROR: Could not find the download helper import anchor in src/pages/index.tsx; no page changes were written.")
    s = s.replace(anchor_import, anchor_import + "\n" + helper_import, 1)

button_marker = "downloadLocalProbe(validIPs, sniValue)"
if button_marker not in s:
    # Match the existing commented-out icon regardless of indentation level.
    import re
    match = re.search(r"(?m)^([ \t]*)\{/\*<DocumentTextIcon", s)
    if not match:
        raise SystemExit("ERROR: Could not find the commented DocumentTextIcon anchor in src/pages/index.tsx; no page changes were written.")
    indent = match.group(1)
    button_lines = [
        "{validIPs.length > 0 && (",
        "  <DocumentTextIcon",
        "    onClick={() => downloadLocalProbe(validIPs, sniValue)}",
        '    title="Download local full test (Ping / TCP / TLS / HTTP)"',
        '    className="mx-2 h-6 w-6 cursor-pointer text-blue-600 transition-colors duration-300 hover:text-blue-500"',
        "  />",
        ")}",
    ]
    button = "\n".join(indent + line for line in button_lines) + "\n"
    s = s[:match.start()] + button + s[match.start():]

# Update the page title and description without modifying routing or scanner behavior.
s = s.replace('<title>Cloudflare Scanner | اسکنر آیپی تمیز کلودفلر</title>', '<title>Kenargozar | اسکنر IP کلودفلر و عیب‌یابی شبکه</title>', 1)
s = s.replace('content="Cloudflare Scanner to find clean ip"', 'content="Kenargozar - Cloudflare IP scanner and local network diagnostics"', 1)
page.write_text(s, encoding="utf-8")
print("Integrated local deep-test download action into src/pages/index.tsx.")

# Rename npm package while keeping dependencies unchanged.
for rel in ("package.json", "package-lock.json"):
    path = root / rel
    if not path.exists():
        continue
    data = json.loads(path.read_text(encoding="utf-8"))
    data["name"] = "kenargozar"
    if rel == "package-lock.json" and isinstance(data.get("packages"), dict) and isinstance(data["packages"].get(""), dict):
        data["packages"][""]["name"] = "kenargozar"
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Updated package identity: {rel}")

# Update PWA manifest branding if present.
for rel in ("public/manifest.json", "public/site.webmanifest"):
    path = root / rel
    if path.exists():
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            if isinstance(data, dict):
                data["name"] = "Kenargozar"
                data["short_name"] = "Kenargozar"
                path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
                print(f"Updated app manifest: {rel}")
        except Exception as e:
            print(f"WARNING: Could not update {rel}: {e}")

# README branding only; preserve attribution and original remote URL.
readme = root / "README.md"
if readme.exists():
    text = readme.read_text(encoding="utf-8", errors="replace")
    text = text.replace("# kScanner", "# Kenargozar", 1)
    text = text.replace("## Cloudflare Clean IP Scanner with SNI & Port", "## Cloudflare IP Scanner and Local Network Diagnostics", 1)
    readme.write_text(text, encoding="utf-8")
    print("Updated README branding (original attribution preserved).")
PY

cat <<'EOF'

Kenargozar addon applied.
Next:
  npm ci
  npm run build
EOF
