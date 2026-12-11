#!/bin/sh
set -eu

if [ -n "${APPSTATE_JSON:-}" ]; then
  node <<'NODE'
const fs = require("fs");
let state;
try {
  state = JSON.parse(process.env.APPSTATE_JSON);
} catch {
  console.error("APPSTATE_JSON is set but is not valid JSON.");
  process.exit(1);
}
if (!Array.isArray(state)) {
  console.error("APPSTATE_JSON must be a JSON array.");
  process.exit(1);
}
fs.writeFileSync("/app/appstate.json", JSON.stringify(state), { mode: 0o600 });
NODE
else
  echo "[TEST MODE] APPSTATE_JSON is not set; creating an empty test appstate."
  echo "[]" > /app/appstate.json
fi

node <<'NODE'
const fs = require("fs");
const path = "/app/config.json";
const config = JSON.parse(fs.readFileSync(path, "utf8"));
config.UPDATE = { ...(config.UPDATE || {}), Package: false };
config.removeSt = false;
fs.writeFileSync(path, JSON.stringify(config, null, 2));
NODE

exec node /app/main.js
