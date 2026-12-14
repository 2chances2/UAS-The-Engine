#!/usr/bin/env bash
# EvoXTV / UAS TV Light - read-only interface candidate
set -eu
umask 077
py=$(command -v python3 || command -v python || true)
[ -n "$py" ] || { printf 'Python unavailable\n' >&2; exit 69; }
exec "$py" - light "$0" "$@" <<'PYTHON'
import json, pathlib, re, subprocess, sys, shutil
EDITION, SCRIPT, *args = sys.argv[1:]
VERSION = '0.1.0-alpha.1'
ROOT = pathlib.Path(SCRIPT).resolve().parent.parent
GROUPS = ('hardware','display-media','connectivity','android','recovery')
STATES = ('SCOPED_OBSERVED','DECLARED_ONLY','FIXTURE_PASS','DOCUMENTED','PARTIAL','RESEARCH_ONLY','HOLD')
CHANNELS = ('stable','beta','alpha')

def load(path):
    with path.open(encoding='utf-8') as f:
        return json.load(f)

def emit(obj):
    print(json.dumps(obj, indent=2, sort_keys=True))

def integer(v):
    return v if type(v) is int and 0 <= v <= 10000000 else None

def version(v):
    if not isinstance(v,str) or len(v)>48: return None
    m=re.fullmatch(r'(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(?:-(alpha|beta)\.(0|[1-9][0-9]*))?',v)
    if not m: return None
    return tuple(map(int,m.group(1,2,3)))+({'alpha':0,'beta':1,None:2}[m[4]],int(m[5] or 0))

def command(argv):
    try:
        p=subprocess.run(argv,stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True,timeout=15,check=False)
        return p.stdout.strip() if p.returncode==0 and len(p.stdout)<100000 else None
    except (OSError,subprocess.TimeoutExpired,UnicodeError): return None

def probe():
    gp='/system/bin/getprop'; pm='/system/bin/pm'
    if not pathlib.Path(gp).is_file(): return {'status':'ANDROID_UNAVAILABLE','sdk':None,'abi':None,'kernel':None,'features':{}}
    sdk=command([gp,'ro.build.version.sdk']); abi=command([gp,'ro.product.cpu.abilist']); kernel=command(['uname','-r'])
    km=re.match(r'^([0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,4})',kernel or '')
    allowed={'armeabi','armeabi-v7a','arm64-v8a','x86','x86_64','riscv64'}
    f={}
    for name in ('android.software.leanback','android.software.picture_in_picture','android.hardware.usb.host','android.hardware.bluetooth','android.hardware.wifi','android.hardware.vulkan.level'):
        v=command([pm,'has-feature',name]); f[name]=True if v=='true' else False if v=='false' else None
    return {'status':'LOCAL_READ_ONLY','sdk':int(sdk) if sdk and re.fullmatch(r'[1-9][0-9]?',sdk) else None,'abi':abi.split(',') if abi and set(abi.split(','))<=allowed else None,'kernel':km[1] if km else None,'features':f,'scope':'Declarations only; no native workload qualification'}

def updates(channel,remote):
    if channel not in CHANNELS: return {'status':'INVALID_CHANNEL'}
    try:
        if remote:
            s=command(['gh','api','--hostname','github.com','-H','Accept: application/vnd.github.raw+json','repos/2chances2/UAS-The-Engine/contents/updates/channels.json?ref=main'])
            if not s: raise ValueError()
            m=json.loads(s)
        else: m=load(ROOT/'updates/channels.json')
        r=m['channels'][channel]
        if r.get('published') is not True:
            return {'channel':channel,'status':'NO_PUBLISHED_RELEASE','installed_candidate':VERSION,'install_performed':False}
        v=r['version']; k=version(v)
        if k is None or k[3]!= {'alpha':0,'beta':1,'stable':2}[channel]: raise ValueError()
        return {'channel':channel,'status':'NEWER_METADATA' if k>version(VERSION) else 'NO_NEWER_METADATA','version':v,'installed_candidate':VERSION,'install_performed':False,'qualification':'Metadata only; authenticity and compatibility unverified'}
    except (OSError,ValueError,KeyError,TypeError,AttributeError): return {'channel':channel,'status':'CHECK_UNAVAILABLE','install_performed':False}

def main():
    cmd=args[0] if args else 'status'; rest=args[1:]
    common=['status','probe','updates','help','--version']; full=['capabilities','resources','brands','plan']
    allowed=common+(full if EDITION=='full' else [])
    if cmd not in allowed: emit({'status':'UNSUPPORTED_COMMAND'}); return 64
    if cmd=='help': emit({'edition':EDITION,'commands':allowed,'updates':'updates [stable|beta|alpha] [--remote]','policy':'Read only; no automatic installation'}); return 0
    if cmd=='--version': emit({'edition':EDITION,'version':VERSION,'channel':'alpha','publication':'CANDIDATE'}); return 0
    if cmd=='updates':
        if len(rest)>2 or any(x not in CHANNELS+('--remote',) for x in rest) or sum(x in CHANNELS for x in rest)>1 or rest.count('--remote')>1: return 64
        emit(updates(next((x for x in rest if x in CHANNELS),'stable'),'--remote' in rest)); return 0
    if rest: return 64
    if cmd=='probe': emit(probe()); return 0
    if cmd=='status':
        o={'edition':EDITION,'version':VERSION,'mode':'READ_ONLY_CANDIDATE','legacy_controller_executed':False,'automatic_install':False}
        try:
            d=load(ROOT/'devices/registry.json')['summary']; o['catalog']={k:integer(d.get(k)) for k in ('catalog_ids','provisional_brand_mappings','unassigned','stable_supported_devices')}
        except (OSError,ValueError,KeyError,TypeError,AttributeError): o['catalog']='UNAVAILABLE'
        emit(o); return 0
    try:
        if cmd=='capabilities':
            rows=load(ROOT/'devices/capabilities.json')['features']; o={g:{s:sum(r.get('group')==g and r.get('status')==s for r in rows) for s in STATES} for g in GROUPS}
        elif cmd=='resources': o={'registered_resources':len(load(ROOT/'infrastructure/registries/system-resources.json')['resources'])}
        elif cmd=='brands':
            rows=load(ROOT/'docs/registry/manufacturer-collaboration.json')['rows']; o={'records':len(rows),'awaiting_reply':sum(r.get('status')=='AWAITING_REPLY' for r in rows),'observed_first_replies':sum(bool(r.get('first_reply_at')) for r in rows)}
        else:
            rows=load(ROOT/'releases/dev124/continuation-02.json')['tasks']; o={'cap':20,'selected_count':min(len(rows),20),'counts':{s:sum(r.get('status')==s for r in rows[:20]) for s in ('PASS','PARTIAL','HOLD')},'dispatch':'NONE'}
        emit(o); return 0
    except (OSError,ValueError,KeyError,TypeError,AttributeError): emit({'status':'DATA_UNAVAILABLE'}); return 2

if __name__=='__main__': sys.exit(main())
PYTHON
