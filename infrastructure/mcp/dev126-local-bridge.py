#!/usr/bin/env python3
"""Local Android app transport to DEV126 stdio MCP. Not a public MCP endpoint."""
import argparse, hmac, json, os, secrets, subprocess, sys, time
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from collections import OrderedDict

ROOT=Path(__file__).resolve().parent
PAIR=ROOT/"dev126-pair.json"
PORT=8765
SESSIONS=OrderedDict()
ATTEMPTS={}
def issue():
    code=f"{secrets.randbelow(100000000):08d}"
    tmp=ROOT/"dev126-pair.new"
    fd=os.open(tmp,os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600)
    with os.fdopen(fd,"w") as f: json.dump({"code":code,"expires":time.time()+300},f)
    os.replace(tmp,PAIR)
    print(code)
class Handler(BaseHTTPRequestHandler):
    def setup(self):
        super().setup();self.connection.settimeout(10)
    def log_message(self,*args): pass
    def send_json(self,status,obj):
        raw=json.dumps(obj,separators=(",",":")).encode()
        self.send_response(status); self.send_header("Content-Type","application/json");self.send_header("Cache-Control","no-store");self.send_header("Content-Length",str(len(raw)));self.end_headers();self.wfile.write(raw)
    def do_POST(self):
        if self.client_address[0]!="127.0.0.1" or self.headers.get("Host") not in ("127.0.0.1:8765","localhost:8765") or self.headers.get("Origin"): return self.send_json(403,{"error":"Local native client only"})
        try:
            size=int(self.headers.get("Content-Length","0"))
            if not 0<size<=65536: return self.send_json(413,{"error":"Request size"})
            if self.headers.get_content_type()!="application/json": return self.send_json(415,{"error":"JSON required"})
            req=json.loads(self.rfile.read(size))
            if not isinstance(req,dict): return self.send_json(400,{"error":"Invalid body"})
        except Exception: return self.send_json(400,{"error":"Invalid JSON"})
        if self.path=="/pair":
            try: pair=json.loads(PAIR.read_text())
            except Exception: return self.send_json(401,{"error":"No active pairing code"})
            code=pair["code"]; now=time.time()
            ATTEMPTS.setdefault(code,0);ATTEMPTS[code]+=1
            if now>pair["expires"] or ATTEMPTS[code]>5 or not hmac.compare_digest(str(req.get("code","")),code):return self.send_json(401,{"error":"Pairing rejected"})
            PAIR.unlink();ATTEMPTS.clear();token=secrets.token_urlsafe(32)
            SESSIONS[token]=now+28800
            while len(SESSIONS)>2:SESSIONS.popitem(last=False)
            return self.send_json(200,{"token":token,"expires_in":28800})
        if self.path!="/mcp": return self.send_json(404,{"error":"Unknown endpoint"})
        auth=self.headers.get("Authorization","")
        token=auth[7:] if auth.startswith("Bearer ") else ""
        now=time.time()
        valid=any(hmac.compare_digest(token,t) and exp>now for t,exp in SESSIONS.items())
        if not valid:return self.send_json(401,{"error":"Pairing required"})
        if req.get("method") not in ("initialize","ping","tools/list","tools/call") or "id" not in req:return self.send_json(400,{"error":"Unsupported method"})
        try:
            p=subprocess.run([sys.executable,str(ROOT/"dev126-server.py")],input=json.dumps(req)+"\n",text=True,capture_output=True,timeout=35,check=True)
            if len(p.stdout)>2_000_000:raise ValueError()
            return self.send_json(200,json.loads(p.stdout))
        except Exception:return self.send_json(503,{"error":"Local MCP unavailable"})
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--pair",action="store_true");a=p.parse_args()
    if a.pair: issue()
    else: HTTPServer(("127.0.0.1",PORT),Handler).serve_forever()
