#!/usr/bin/env bash
# Builds dist-hostinger/wholesale-street-hostinger.zip: a trimmed source package that Hostinger's
# Node.js Web Apps builds itself (npm install, npm run build, npm start). See deploy/hostinger/.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cd "$ROOT"
cp -r src public next.config.ts postcss.config.mjs tsconfig.json "$STAGE/"
cp deploy/hostinger/env.example "$STAGE/.env.example"
cp deploy/hostinger/DEPLOY-HOSTINGER.md "$STAGE/"
# Keep only what the production build needs (drops Playwright, Supabase CLI, Vitest, ESLint...).
node -e '
const p = require(process.argv[1] + "/package.json");
const keep = ["@tailwindcss/postcss","@types/node","@types/nodemailer","@types/react","@types/react-dom","tailwindcss","typescript"];
p.devDependencies = Object.fromEntries(Object.entries(p.devDependencies).filter(([k]) => keep.includes(k)));
// Webpack, not Turbopack: Turbopack runs PostCSS in a child Node process that Hostinger's shared hosting kills.
p.scripts = { dev: "next dev", build: "next build --webpack", start: "next start" };
require("fs").writeFileSync(process.argv[2] + "/package.json", JSON.stringify(p, null, 2) + "\n");
' "$ROOT" "$STAGE"
(cd "$STAGE" && npm install --package-lock-only --no-audit --no-fund >/dev/null)
mkdir -p dist-hostinger
OUT="$ROOT/dist-hostinger/wholesale-street-hostinger.zip"
rm -f "$OUT"
(cd "$STAGE" && zip -qr "$OUT" .)
echo "Wrote $OUT"
