# Shared by dispatch.sh and resume.sh; not run directly.
run_agent() { # <folder> <run name> <agent> <prompt file> <claude session flags...>
  local folder=$1 name=$2 agent=$3 prompt=$4; shift 4
  local out="$RUNS/$name.json" err="$RUNS/$name.err"
  local code=0 # "|| code=$?" keeps set -e from ending the caller before the summary and the resume hint
  rm -f "$out"; sed -i.bak "/^ended=/d;/^pid=/d" "$RUNS/$name.session" && rm -f "$RUNS/$name.session.bak"
  echo "pid=$$" >> "$RUNS/$name.session"
  ( cd "$folder" && NAWAT_AGENT="$agent" "$CLAUDE" -p --agent "$agent" -n "$name" --permission-mode acceptEdits --max-budget-usd "$MAX_USD" \
      --output-format json "${MCP_FLAGS[@]}" "$@" --allowedTools "${ALLOWED_TOOLS[@]}" < "$prompt" > "$out" 2> "$err" ) || code=$?
  echo "ended=$(date +%s)" >> "$RUNS/$name.session"
  node -e '
    const fs = require("fs"); let r;
    try { r = JSON.parse(fs.readFileSync(process.argv[1], "utf8")); }
    catch { console.log("NO RESULT (see the .err file)\n" + fs.readFileSync(process.argv[2], "utf8").slice(0, 2000)); process.exit(1); }
    console.log("cost USD " + (r.total_cost_usd || 0).toFixed(2) + " · error " + Boolean(r.is_error));
    console.log(r.result || "(no text; reason: " + r.subtype + ")");
    process.exit(r.is_error ? 1 : 0);' "$out" "$err" || code=1
  [ "$code" = 0 ] || echo "The work so far is in $folder. Continue: bash scripts/resume.sh $name <note file>"
  return $code
}
