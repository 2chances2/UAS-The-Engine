#!/usr/bin/env python3
"""DEV127 review-only plan validator. No tool dispatch, status mutation, or execution."""
import argparse, collections, hashlib, json, sys
from pathlib import Path

FIELDS={"project","type","parent","source","limit","assignments","execution"}
def validate(plan, queue, source):
    if not isinstance(plan,dict) or set(plan)!=FIELDS: raise ValueError("Plan schema mismatch")
    if (plan["project"],plan["type"],plan["parent"],plan["source"],plan["limit"],plan["execution"]) != ("EvoXTV","review-only-plan","DEV123",source,20,"NOT_AUTHORIZED"):
        raise ValueError("Scope, source or execution policy mismatch")
    if queue.get("checkpoint")!="DEV123" or queue.get("wave_cap")!=20: raise ValueError("Queue checkpoint mismatch")
    tasks=queue["tasks"]
    byid={x["id"]:x for x in tasks}
    if len(tasks)!=130 or len(byid)!=130 or dict(collections.Counter(x["status"] for x in tasks))!=queue["counts"]: raise ValueError("Canonical queue integrity mismatch")
    items=plan["assignments"]
    if not isinstance(items,list) or not 1<=len(items)<=20: raise ValueError("Select 1 to 20 orders")
    seen=set()
    for x in items:
        if not isinstance(x,dict) or set(x)!={"id","name","sector","status"}: raise ValueError("Assignment schema mismatch")
        i=x["id"]
        if not isinstance(i,str) or i in seen or i not in byid: raise ValueError("Unknown or duplicate order")
        seen.add(i)
        y=byid[i]
        if y.get("selected") is not True or y["status"]!="QUEUED" or any(x[k]!=y[k] for k in ("id","name","sector","status")): raise ValueError("Order is not eligible or canonical")
    digest=hashlib.sha256(json.dumps(plan,sort_keys=True,separators=(",",":")).encode()).hexdigest()
    return {"state":"READY_FOR_HUMAN_REVIEW","execution":"NOT_AUTHORIZED","count":len(items),"source":source,"plan_sha256":digest,"assignments":[x["id"] for x in items]}
def main():
    p=argparse.ArgumentParser();p.add_argument("queue",type=Path);p.add_argument("source");p.add_argument("plan",type=Path);a=p.parse_args()
    try:
        if a.queue.stat().st_size>2_000_000 or a.plan.stat().st_size>100_000:raise ValueError("Input size limit")
        q=json.loads(a.queue.read_text()); plan=json.loads(a.plan.read_text())
        print(json.dumps(validate(plan,q,a.source),indent=2))
    except (ValueError,KeyError,TypeError,OSError) as e:print(json.dumps({"state":"HOLD","error":str(e)}));return 2
    return 0
if __name__=="__main__":sys.exit(main())
