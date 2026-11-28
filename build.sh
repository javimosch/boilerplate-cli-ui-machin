#!/usr/bin/env bash
# Build the single native binary: embed the UI, compose the MFL sources, compile.
set -euo pipefail
cd "$(dirname "$0")"

# machin compiler: on PATH, or set MACHIN=/path/to/machin (build it from
# https://github.com/javimosch/machin with `go build -o machin .`).
MACHIN="${MACHIN:-machin}"
command -v "$MACHIN" >/dev/null 2>&1 || { echo "error: '$MACHIN' not found (set MACHIN=/path/to/machin)"; exit 1; }

# 1. Embed ui/index.html as an MFL function. JSON string escaping (", \, \n) is
#    MFL's string-literal escaping for ", \, \n, \r and \t, so json.dumps yields a
#    valid literal as long as it does not \u-escape non-ASCII text.
python3 - <<'PY' > src/ui_gen.src
import json, sys
html = open('ui/index.html', encoding='utf-8').read()
# MFL has no \uXXXX escape: keep non-ASCII text as raw UTF-8.
line = 'func index_html() (h) { h = ' + json.dumps(html, ensure_ascii=False) + ' }\n'
sys.stdout.buffer.write(line.encode('utf-8'))
PY

# 2. Compose every source into one canonical .mfl, then 3. compile to native.
"$MACHIN" encode src/*.src > app.mfl
"$MACHIN" build app.mfl -o boilerplate-cli-ui-machin

echo "built ./boilerplate-cli-ui-machin  (try: ./boilerplate-cli-ui-machin start)"
