#!/usr/bin/env python3
"""Fail-closed preliminary scanner for an explicitly staged public export."""
import argparse, collections, pathlib, re, sys, json
PATTERNS={
 'mac_address':r'(?i)(?<![0-9a-f])(?:[0-9a-f]{2}[:-]){5}[0-9a-f]{2}(?![0-9a-f])',
 'ip_address':r'(?i)(?<![0-9.])(?:[0-9]{1,3}\.){3}[0-9]{1,3}(?![0-9.])|(?:\b[0-9a-f]{1,4}:){2,}[0-9a-f:]{1,}',
 'uuid':r'(?i)\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b',
 'email':r'(?i)\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
 'private_path':r'(?i)(?:/data/data/|/home/[^/\s]+/|/Users/[^/\s]+/|[A-Z]:\\Users\\[^\\\s]+\\)',
 'secret_material':r'(?i)-----BEGIN [A-Z ]*PRIVATE KEY-----|\b(?:gh[pousr]_|github_pat_|sk-)[A-Za-z0-9_-]{12,}\b|\bBearer\s+[A-Za-z0-9._-]{12,}',
 'identifier_or_secret_field':r'(?i)["\x27]?(?:serial(?:_?(?:number|no))?|mac(?:_?address)?|bssid|ssid|android_?id|advertising_?id|imei|imsi|boot_?id|device_?serial|password|api_?key|access_?token|refresh_?token|cookie|authorization|build_?fingerprint|adb_?key)["\x27]?\s*[:=]\s*["\x27]?(?!null\b|unknown\b|redacted\b|none\b|false\b|true\b|\[redacted\])[^\s"\x27,}\]]+',
 'raw_log_name':r'(?i)(?:^|[/\\])[^/\\]*(?:logcat|dumpsys|bugreport|pcap|raw[-_]?log|raw[-_]?telemetry)[^/\\]*$'
}
COMPILED={k:re.compile(v) for k,v in PATTERNS.items()}
TEXT={'.md','.json','.txt','.html','.svg','.sh','.py','.yaml','.yml','.csv','.css','.js','.mjs'}
MAX_BYTES=4*1024*1024

def scan(root):
    root=pathlib.Path(root)
    if not root.is_dir() or root.is_symlink(): return {'status':'HOLD','findings':{'invalid_export_root':1},'files_reviewed':0}
    counts=collections.Counter(); reviewed=0
    for p in root.rglob('*'):
        rel=str(p.relative_to(root))
        for name,rx in COMPILED.items():
            if rx.search(rel): counts[name]+=1
        if p.is_symlink(): counts['symlink']+=1; continue
        if p.is_dir(): continue
        if not p.is_file() or p.suffix.lower() not in TEXT: counts['unreviewed_file_type']+=1; continue
        try:
            if p.stat().st_size>MAX_BYTES: counts['oversized_file']+=1; continue
            content=p.read_text(encoding='utf-8'); reviewed+=1
            for name,rx in COMPILED.items():
                if name!='raw_log_name' and rx.search(content): counts[name]+=1
        except (OSError,UnicodeError): counts['unreadable_file']+=1
    if not reviewed: counts['empty_or_unreviewed_export']+=1
    return {'status':'HOLD' if counts else 'PATTERN_CHECK_CLEAR_MANUAL_REVIEW_REQUIRED','findings':dict(counts),'files_reviewed':reviewed,'publication_approved':False,'scope':'Staged export only; no history or image inspection; no matched values or filenames emitted'}

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('export_dir');a=p.parse_args();r=scan(a.export_dir);print(json.dumps(r,indent=2,sort_keys=True));sys.exit(2 if r['status']=='HOLD' else 0)
