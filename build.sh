#!/bin/bash
# Rebuilds index.html from the prototype: proper <head>, Maze snippet first, noindex,
# and the album covers embedded as data: URIs (the prototype loads them from ../proto/covers/, which isn't hosted).
cd "$(dirname "$0")"
PROTO=~/Desktop/Claude/proto
python3 -I - "$PROTO" > body.tmp <<'PY'
import json, base64, re, sys, os
proto = sys.argv[1]
s = open(os.path.join(proto, "tempo-favorites-v2.html"), encoding="utf8").read()
m = re.search(r'const COVERS = (\{.*?\});', s)
cmap = json.loads(m.group(1))
emb = {k: "data:image/jpeg;base64," + base64.b64encode(open(os.path.join(proto, "covers", v), "rb").read()).decode() for k, v in cmap.items()}
sys.stdout.write(s[:m.start(1)] + json.dumps(emb, ensure_ascii=False, separators=(',', ':')) + s[m.end(1):])
PY
{ printf '<!doctype html>\n<html lang="en">\n<head>\n'; cat maze-snippet.html; printf '<meta name="robots" content="noindex, nofollow">\n'; cat body.tmp; } > index.html
rm body.tmp
