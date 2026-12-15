"""Read-only UAS portfolio monitor. No networking, commands or release authority."""
import argparse
import datetime as dt
import json
from pathlib import Path

STAGES = {f"R{i}" for i in range(8)}
STATES = {"HOLD", "FAIL", "PASS", "UNKNOWN"}
PREFIX = "https://github.com/2chances2/"

def validate(s):
    if s.get("schema") != 1 or s.get("execution_authorized") is not False or s.get("release_authorized") is not False:
        raise ValueError("invalid advisory snapshot")
    date = dt.date.fromisoformat(s["recorded_date"])
    rows = s["projects"]
    if not isinstance(rows, list) or not rows:
        raise ValueError("missing project inventory")
    ids = set()
    for p in rows:
        if p["id"] in ids or not p["id"] or not p["repository"] or not p["version"]:
            raise ValueError("duplicate or incomplete project")
        ids.add(p["id"])
        if p["stage"] not in STAGES or p["release"] not in STATES:
            raise ValueError("invalid stage or status")
        if not p["sources"] or any(not isinstance(u,str) or not u.startswith(PREFIX) or "?" in u or "#" in u for u in p["sources"]):
            raise ValueError("invalid evidence reference")
        if not p["evidence_scope"]:
            raise ValueError("missing evidence scope")
        if p["release"] == "PASS":
            raise ValueError("monitor cannot certify production PASS; independent release receipt required outside this schema")
        if not p["blockers"]:
            raise ValueError("missing blocker or explicit unknown")
        for m in p["metrics"]:
            if not m["scope"]:
                raise ValueError("missing metric scope")
            if "passed" in m:
                a,b=m["passed"],m["total"]
                if type(a) is not int or type(b) is not int or not 0 <= a <= b or b <= 0:
                    raise ValueError("invalid metric counts")
            elif type(m.get("count")) is not int or m["count"] < 0:
                raise ValueError("invalid count")
    return date

def render(s, today):
    date=validate(s)
    age=(today-date).days
    freshness="FUTURE DATE" if age<0 else "CURRENT-DATE SNAPSHOT" if age==0 else f"STALE / {age} days old"
    lines=["# UAS Portfolio Monitor", "", f"Snapshot: {date} | {freshness} | advisory only",
           "", "| Project | Candidate | Stage | Release |", "|---|---|---|---|"]
    for p in s["projects"]:
        lines.append(f"| {p['name']} | {p['version']} | {p['stage']} | {p['release']} |")
    for p in s["projects"]:
        lines += ["",f"## {p['name']}",p["evidence_scope"],"", "### Recorded metrics"]
        for m in p["metrics"]:
            n=f"{m['passed']}/{m['total']}" if "passed" in m else str(m["count"])
            lines.append(f"- {m['name']}: {n} ({m['scope']})")
        lines += ["","### Blockers"]+["- "+x for x in p["blockers"]]+["","### Sources"]+["- "+u for u in p["sources"]]
    return "\n".join(lines)+"\n"

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("snapshot",type=Path)
    p.add_argument("--date",type=dt.date.fromisoformat,default=dt.date.today())
    args=p.parse_args()
    try:
        print(render(json.loads(args.snapshot.read_text(encoding="utf-8")),args.date),end="")
    except (ValueError,KeyError,TypeError,OSError):
        raise SystemExit("HOLD: invalid or unavailable snapshot")
