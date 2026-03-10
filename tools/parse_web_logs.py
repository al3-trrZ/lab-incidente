import re
import csv
from pathlib import Path

WEB_LOG = Path("logs/web_access.log")
APP_LOG = Path("logs/app.log")
OUT = Path("TIMELINE.csv")

web_re = re.compile( 
    r'^(?P<ts>\S+)\s+rid=(?P<rid>\S+)\s+ip=(?P<ip>\S+)\s+method=(?P<m>\S+)\s+path="(?P<path>[^"]+)"\s+status=(?P<st>\d+)' 
    )

def read_web():
    events = []

    if WEB_LOG.exists():
        for line in WEB_LOG.read_text(encoding="utf-8").splitlines():
            m = web_re.search(line)
            if not m: 
                continue
            events.append({
                "timestamp_utc": m.group("ts"),
                "fuente": "web_access",
                "evento": f'HTTP {m.group("st")}',
                "ip": m.group("ip"),
                "detalle": f'{m.group("m")} {m.group("path")} rid={m.group("rid")}',
            })
        return events
    
    def read_app():
        events = []
        if APP_LOG.exists():
            for line in APP_LOG.read_text(encoding="utf-8").splitlines():
                parts = line.split()
                ts = parts[0] if parts else ""
                events.append({
                "timestamp_utc": ts,
                "fuente": "app",
                "evento": "APP_EVENT",
                "ip": "-",
                "detalle": line,
            })
        return events

    def main():
        events = read_web() + read_app()
        events.sort(key=lambda x: x["timestamp_utc"])
        with OUT.open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f,
        fieldnames=["timestamp_utc","fuente","evento","ip","detalle"])
            w.writeheader()
            w.writerows(events)
        print(f"OK: generado {OUT}")

    if __name__ == "__main__":
        main()