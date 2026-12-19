#!/usr/bin/env bash
# Cache-busting web deploy for GitHub Pages.
# Usage: ./deploy_web.sh 0.2.2
# Exports with a versioned base name (hatchling-v022.*) so browsers can never
# serve a stale .pck/.wasm/.js, and writes docs/index.html as a tiny loader
# that fetches docs/version.json with cache:no-store and redirects to the
# current versioned page. The loader itself never changes, so Pages'
# Cache-Control: max-age=600 on it is harmless.
set -euo pipefail
cd "$(dirname "$0")"
VER="${1:?usage: deploy_web.sh X.Y.Z}"
TAG="v${VER//./}"
BASE="hatchling-${TAG}"
GODOT="${GODOT:-$HOME/workspace/godot/godot}"

mkdir -p export/web docs
"$GODOT" --headless --path . --export-release Web "export/web/${BASE}.html"

# Remove stale game files from docs/ (old unversioned index.* and prior versions)
rm -f docs/*.import docs/index.js docs/index.wasm docs/index.pck docs/index.png \
      docs/index.icon.png docs/index.apple-touch-icon.png \
      docs/index.audio.worklet.js docs/index.audio.position.worklet.js \
      docs/hatchling-v*.html docs/hatchling-v*.js docs/hatchling-v*.wasm \
      docs/hatchling-v*.pck docs/hatchling-v*.png \
      docs/hatchling-v*.audio.worklet.js docs/hatchling-v*.audio.position.worklet.js
cp "export/web/${BASE}.html" "export/web/${BASE}.js" "export/web/${BASE}.wasm" \
   "export/web/${BASE}.pck" docs/
for f in "export/web/${BASE}.png" "export/web/${BASE}.icon.png" \
         "export/web/${BASE}.apple-touch-icon.png" \
         "export/web/${BASE}.audio.worklet.js" \
         "export/web/${BASE}.audio.position.worklet.js"; do
  [ -f "$f" ] && cp "$f" docs/
done
touch docs/.nojekyll
printf '{"version":"%s","page":"%s.html"}\n' "$VER" "$BASE" > docs/version.json
cat > docs/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0">
<title>Hatchling — Godot 3D</title>
<style>html,body{margin:0;background:#0a140d;color:#e8f0e0;font-family:sans-serif}
#msg{position:absolute;inset:0;display:flex;align-items:center;justify-content:center}</style>
</head>
<body>
<div id="msg">Loading Hatchling…</div>
<script>
// Always ask the server which build is current; never trust a cached copy.
fetch('version.json', { cache: 'no-store' })
  .then(r => r.json())
  .then(v => { location.replace(v.page); })
  .catch(() => { document.getElementById('msg').textContent =
    'Could not check for the latest build. Pull to refresh.'; });
</script>
</body>
</html>
HTML
echo "Deployed ${BASE} (v${VER}) into docs/:"
ls -la docs/
grep -o '"executable":"[^"]*"' "docs/${BASE}.html"
grep -o '"fileSizes":{[^}]*}' "docs/${BASE}.html"
