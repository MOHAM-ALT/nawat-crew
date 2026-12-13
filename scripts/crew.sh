#!/usr/bin/env bash
# Who is working on what: one line per agent run on this computer.
#   bash scripts/crew.sh
set -euo pipefail
cd "$(dirname "$0")/.."
# runs whose dispatch script is gone without a result broke off (chat closed, restart)
alive=" "; for f in .runs/*.session; do [ -f "$f" ] || continue
  pid=$(sed -n 's/^pid=//p' "$f"); [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && alive="$alive$(basename "$f" .session) "; done
ALIVE="$alive" node -e '
  const fs = require("fs"), d = ".runs"; const now = Date.now();
  const runs = fs.existsSync(d) ? fs.readdirSync(d).filter((f) => f.endsWith(".session")) : [];
  if (!runs.length) { console.log("no agent runs yet"); process.exit(0); }
  console.log("| Agent | Run | State | Minutes | USD |\n|---|---|---|---|---|");
  for (const f of runs) {
    const name = f.slice(0, -8), s = Object.fromEntries(fs.readFileSync(`${d}/${f}`, "utf8").trim().split("\n").map((l) => l.split("=")));
    let state = "working", usd = "", end = now;
    try {
      const out = `${d}/${name}.json`, r = JSON.parse(fs.readFileSync(out, "utf8"));
      state = r.is_error ? "stopped: resume it" : "finished"; usd = (r.total_cost_usd || 0).toFixed(2); end = fs.statSync(out).mtimeMs;
    } catch { if (s.ended || !process.env.ALIVE.includes(` ${name} `)) state = "broke off: resume it"; }
    console.log(`| ${s.agent} | ${name} | ${state} | ${s.started ? Math.round((end - s.started * 1000) / 60000) : ""} | ${usd} |`);
  }'
