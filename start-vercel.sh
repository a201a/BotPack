#!/bin/sh
set -eu

if [ -z "${APPSTATE_JSON:-}" ]; then
  echo "APPSTATE_JSON is missing. Add it as a sensitive Production environment variable in Vercel."
  exit 1
fi

node <<'NODE'
const fs = require("fs");
let state;
try {
  state = JSON.parse(process.env.APPSTATE_JSON);
} catch {
  console.error("APPSTATE_JSON is not valid JSON.");
  process.exit(1);
}
if (!Array.isArray(state) || state.length === 0) {
  console.error("APPSTATE_JSON must be a non-empty session array.");
  process.exit(1);
}
fs.writeFileSync("/app/appstate.json", JSON.stringify(state), { mode: 0o600 });
NODE

node <<'NODE'
const fs = require("fs");
const path = "/app/config.json";
const config = JSON.parse(fs.readFileSync(path, "utf8"));
config.UPDATE = { ...(config.UPDATE || {}), Package: false };
config.removeSt = false;
fs.writeFileSync(path, JSON.stringify(config, null, 2));
NODE

exec node /app/main.js
