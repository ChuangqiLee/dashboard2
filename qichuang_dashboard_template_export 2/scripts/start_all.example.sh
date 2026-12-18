#!/usr/bin/env bash
set -euo pipefail
BASE="/home/qcera/ISCB_dashboards"
PY="$BASE/.venv/bin/python"
SERVER="$BASE/template/dashboard/server.py"
LOGS="$BASE/logs"
TS_IP="100.118.88.116"
mkdir -p "$LOGS"

for pid in $(ps -eo pid,comm,args | awk "\$2 ~ /^python/ && (/ISCB_dashboards\/template\/dashboard\/server\.py/ || /ISCB_dashboards\/sync_uzh_all\.py/) {print \$1}"); do
  kill "$pid" 2>/dev/null || true
done
sleep 1

start_dash() {
  local proj="$1"
  local port="$2"
  AN_ROOT="$BASE/$proj" \
  AN_TRANSCRIPTS="$BASE/$proj/transcripts" \
  AN_DASH_HOST="$TS_IP" \
  AN_DASH_PORT="$port" \
  AN_DASH_ALLOWED_HOSTS="spark-a74a.tail512566.ts.net,100.118.88.116" \
  ISCB_SYNC_SCRIPT="$BASE/sync_uzh_all.py" \
  ISCB_SYNC_PYTHON="$PY" \
  nohup "$PY" -I "$SERVER" > "$LOGS/${proj}.log" 2>&1 < /dev/null &
  echo "$!" > "$LOGS/${proj}.pid"
  echo "Started $proj on $TS_IP:$port (PID $(cat "$LOGS/${proj}.pid"))"
}

start_dash acl_llm_collapse 17303
start_dash acl_missing_modality 17304
start_dash verifiable_med_reasoning 17305
start_dash acl_clinical_seq_decision 17306
echo "Manual-refresh-only mode active: zero background sync_uzh_all.py daemon started."
