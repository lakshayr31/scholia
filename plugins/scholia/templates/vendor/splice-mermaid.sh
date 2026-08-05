#!/bin/sh
# splice-mermaid.sh <doc.html> — inline the vendored mermaid build into a scholia
# doc at the MERMAID SLOT marker. No-op for diagram-free docs; idempotent via the
# sentinel comment.
VENDOR="$(dirname "$0")/mermaid.min.js"

[ -n "${1:-}" ] || { echo "usage: splice-mermaid.sh <doc.html>" >&2; exit 2; }
[ -f "$1" ] || { echo "no such file: $1" >&2; exit 2; }

grep -Eq '<pre[^>]*class="mermaid' "$1" || exit 0
grep -q '<!-- scholia:mermaid-vendored -->' "$1" && exit 0

[ -r "$VENDOR" ] || { echo "vendor mermaid.min.js not readable: $VENDOR" >&2; exit 1; }

# Exact-line match: a literal marker inside doc content can never trigger a
# second injection inside <main>.
awk -v f="$VENDOR" '{print} $0 == "<!-- MERMAID SLOT -->" {print "<!-- scholia:mermaid-vendored -->"; print "<script>"; while ((getline line < f) > 0) print line; close(f); print "</script>"}' "$1" > "$1.tmp"

# A silent getline failure must never ship an empty <script> + sentinel.
orig_size=$(wc -c < "$1")
tmp_size=$(wc -c < "$1.tmp")
min_growth=$(wc -c < "$VENDOR")
if [ "$tmp_size" -lt "$((orig_size + min_growth))" ]; then
  rm -f "$1.tmp"
  echo "splice failed: output did not grow by the vendor bundle size" >&2
  exit 1
fi
mv "$1.tmp" "$1"
