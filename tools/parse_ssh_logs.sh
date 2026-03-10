#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_SSH_DEBUG="${REPO_DIR}/logs/ssh_debug.log"
OUT_DIR="${REPO_DIR}/EVIDENCIA"
RAW_OUT="${OUT_DIR}/ssh_events_raw.log"
CSV_OUT="${REPO_DIR}/ssh_timeline.csv"
mkdir -p "$OUT_DIR"
if [[ ! -f "$LOG_SSH_DEBUG" ]]; then
echo "ERROR: No existe $LOG_SSH_DEBUG"
exit 1
fi
if [[ ! -r "$LOG_SSH_DEBUG" ]]; then
echo "ERROR: No hay permisos de lectura sobre $LOG_SSH_DEBUG"
echo "Ejecutar (desde el usuario principal del codespace):"
echo " sudo chown \$USER:\$USER logs/ssh_debug.log"
echo " sudo chmod 644 logs/ssh_debug.log"
exit 1
fi
grep -E "Failed password|Accepted password" "$LOG_SSH_DEBUG" >
"$RAW_OUT" || true
echo "OK: generado $RAW_OUT"
python3 - <<'PY'
import re, csv
from pathlib import Path
raw_path = Path("EVIDENCIA/ssh_events_raw.log")
csv_out = Path("ssh_timeline.csv")
p_event = re.compile(r"(Failed password|Accepted password)")
p_user = re.compile(r"for\s+(\S+)")
p_ip = re.compile(r"from\s+(\d{1,3}(?:\.\d{1,3}){3})")
p_port = re.compile(r"port\s+(\d+)")
rows = []
if raw_path.exists():
for line in raw_path.read_text(encoding="utf-8", errors="ignore").splitlines():
evm = p_event.search(line)
if not evm:
continue
evento = "SSH_FAIL" if "Failed" in evm.group(1) else "SSH_SUCCESS"
user = "-"
um = p_user.search(line)
if um: user = um.group(1)
ip = "-"
im = p_ip.search(line)
if im: ip = im.group(1)
port = "-"
pm = p_port.search(line)
if pm: port = pm.group(1)
rows.append({
"timestamp": "-", # debug no garantiza timestamp
"fuente": "ssh_debug",
"evento": evento,
"usuario": user,
"ip": ip,
"puerto": port,
"detalle": line.strip()
})
with csv_out.open("w", newline="", encoding="utf-8") as f:
w = csv.DictWriter(f,
fieldnames=["timestamp","fuente","evento","usuario","ip","puerto","detalle"])
w.writeheader()
w.writerows(rows)
print(f"OK: generado {csv_out} (eventos: {len(rows)})")
PY
echo "OK: generado $CSV_OUT"
tail -n 10 "$RAW_OUT" || true