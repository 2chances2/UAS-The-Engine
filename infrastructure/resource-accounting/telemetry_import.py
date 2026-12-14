#!/usr/bin/env python3
"""Offline usage import; no credentials, model requests, or telemetry transmission."""
import argparse, json, pathlib
from resource_meter import evaluate, value

def api_record(response):
    u=response.get('usage')
    if not isinstance(u,dict): raise ValueError('provider usage missing')
    details=u.get('input_tokens_details') or {}
    result=evaluate({'task_id':response.get('id'),'measurement_source':'OpenAI API response usage (supplied file)', 'input_tokens':u.get('input_tokens'),'output_tokens':u.get('output_tokens'),'cached_input_tokens':details.get('cached_tokens')})
    result['scope']='one API response; not ChatGPT app usage or internal cost'
    return result

def provider_record(s):
    if s.get('scope') not in ('account','workspace'): raise ValueError('aggregate scope required')
    fields=('credits_reported','credits_estimated','calls','busy_seconds','embedding_jobs')
    return {'provider':s['provider'],'date':s['date'],'scope':s['scope'],'metrics':{k:value(s.get(k)) for k in fields},'task_attribution':None,'tokens':None,'energy_wh':None,'water_ml':None,'cost_usd':None,'source':s['source']}

def history_summary(conversations,ids):
    if not ids: raise ValueError('explicit conversation IDs required')
    selected=[c for c in conversations if c.get('id') in ids or c.get('conversation_id') in ids]
    counts={'conversations':len(selected),'user_messages':0,'assistant_messages':0,'user_characters':0,'assistant_characters':0}
    for c in selected:
        mapping=c.get('mapping') or {}; node=c.get('current_node'); seen=set()
        while node:
            if node in seen or node not in mapping: raise ValueError('invalid conversation branch')
            seen.add(node); entry=mapping[node]; msg=entry.get('message') or {}; role=(msg.get('author') or {}).get('role'); content=msg.get('content') or {}
            if role in ('user','assistant') and content.get('content_type')=='text':
                parts=[p for p in content.get('parts',[]) if isinstance(p,str)]
                counts[role+'_messages']+=1;counts[role+'_characters']+=sum(map(len,parts))
            node=entry.get('parent')
    return {'visible_text':counts,'exact_tokens':None,'energy_wh':None,'water_ml':None,'internal_cost_usd':None,'scope':'selected active text branches only; excludes hidden context, tool payloads, reasoning and images'}

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('mode',choices=['api','provider','history']);p.add_argument('file',type=pathlib.Path);p.add_argument('--id',action='append',default=[]);a=p.parse_args();data=json.loads(a.file.read_text());result=api_record(data) if a.mode=='api' else provider_record(data) if a.mode=='provider' else history_summary(data,set(a.id));print(json.dumps(result,indent=2,allow_nan=False))
if __name__=='__main__': main()
