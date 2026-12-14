#!/usr/bin/env python3
"""UAS resource ledger: manual/provider-supplied measurements, no network or hidden telemetry."""
import argparse, json, math, pathlib, sys
FIELDS = ('input_tokens','output_tokens','cached_input_tokens','energy_wh','onsite_water_ml','grid_water_ml','co2e_g','api_cost_usd','tool_cost_usd','local_energy_wh','electricity_usd_per_kwh','human_minutes','human_rate_usd_per_hour','hardware_cost_usd')
BENCHMARK = {'source':'https://openai.com/index/how-much-water-and-electricity-does-ai-use/','sample':'July 2026 ChatGPT/Codex; published 2026-12-09; indirect water and CO2e US sites only','median':{'energy_wh':0.33,'onsite_water_ml':0.002,'grid_water_ml':0.91,'co2e_g':0.15},'mean':{'energy_wh':2.9,'onsite_water_ml':0.97,'grid_water_ml':11,'co2e_g':1.5},'p90':{'energy_wh':2.7,'onsite_water_ml':1.0,'grid_water_ml':11,'co2e_g':1.5}}
def value(x):
    if x is None: return None
    if isinstance(x,bool) or not isinstance(x,(int,float)) or not math.isfinite(x) or x<0: raise ValueError('measurement must be a finite nonnegative number or null')
    return x
def evaluate(r):
    if not isinstance(r.get('task_id'),str) or not r['task_id'].strip(): raise ValueError('task_id required')
    m={k:value(r.get(k)) for k in FIELDS}
    for k in ('input_tokens','output_tokens','cached_input_tokens'):
        if m[k] is not None and int(m[k])!=m[k]: raise ValueError('tokens must be integers')
    if m['cached_input_tokens'] is not None and m['input_tokens'] is not None and m['cached_input_tokens']>m['input_tokens']: raise ValueError('cached tokens exceed input tokens')
    if any(v is not None for v in m.values()) and not r.get('measurement_source'): raise ValueError('measurement_source required for recorded values')
    local=(m['local_energy_wh']/1000*m['electricity_usd_per_kwh'] if m['local_energy_wh'] is not None and m['electricity_usd_per_kwh'] is not None else None)
    labor=(m['human_minutes']/60*m['human_rate_usd_per_hour'] if m['human_minutes'] is not None and m['human_rate_usd_per_hour'] is not None else None)
    costs={'api_cost_usd':m['api_cost_usd'],'tool_cost_usd':m['tool_cost_usd'],'local_electricity_usd':local,'labor_value_usd':labor,'hardware_cost_usd':m['hardware_cost_usd']}
    n=value(r.get('reference_query_count'))
    if n is not None and int(n)!=n: raise ValueError('query count must be integer')
    # Reference extrapolation, NOT measured usage or upper/lower bound; no total of separate medians.
    estimates=None if n is None else {k:{a:n*b for a,b in BENCHMARK[k].items()} for k in ('median','mean','p90')}
    return {'task_id':r['task_id'],'measurement_source':r.get('measurement_source'),'measured_or_supplied':m,'cost_components':costs,'known_cost_subtotal_usd':round(sum(v for v in costs.values() if v is not None),8) if any(v is not None for v in costs.values()) else None,'total_economic_cost_usd':round(sum(costs.values()),8) if all(v is not None for v in costs.values()) else None,'missing_cost_components':[k for k,v in costs.items() if v is None],'reference_only':{'query_count':n,'source':BENCHMARK['source'],'scope':BENCHMARK['sample'],'scenarios':estimates,'warning':'Scaled population statistics, not actual job usage or confidence bounds. Separate medians/percentiles must not be added.'} if n is not None else None,'new_evidence':r.get('new_evidence'),'decision':r.get('decision','REVIEW'),'water_quality_and_local_scarcity':'NOT_MEASURED'}
def main():
    p=argparse.ArgumentParser(description=__doc__); p.add_argument('record',type=pathlib.Path);p.add_argument('--append',type=pathlib.Path);a=p.parse_args()
    out=evaluate(json.loads(a.record.read_text())); print(json.dumps(out,indent=2,allow_nan=False))
    if a.append:
        with a.append.open('a',encoding='utf-8') as f:f.write(json.dumps(out,allow_nan=False)+'\n')
if __name__=='__main__':main()
