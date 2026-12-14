import unittest
from resource_meter import evaluate
class Tests(unittest.TestCase):
 def test_unknown(self):
  r=evaluate({'task_id':'unknown'});self.assertIsNone(r['known_cost_subtotal_usd']);self.assertIsNone(r['total_economic_cost_usd'])
 def test_known(self):
  r=evaluate({'task_id':'x','measurement_source':'synthetic fixture','api_cost_usd':1,'tool_cost_usd':2,'local_energy_wh':1000,'electricity_usd_per_kwh':.2,'human_minutes':30,'human_rate_usd_per_hour':10,'hardware_cost_usd':3});self.assertEqual(r['total_economic_cost_usd'],11.2)
 def test_partial(self):
  r=evaluate({'task_id':'x','measurement_source':'fixture','api_cost_usd':0});self.assertEqual(r['known_cost_subtotal_usd'],0);self.assertIsNone(r['total_economic_cost_usd'])
 def test_reference(self):
  r=evaluate({'task_id':'x','reference_query_count':100});self.assertEqual(r['reference_only']['scenarios']['mean']['energy_wh'],290);self.assertIsNone(r['measured_or_supplied']['energy_wh'])
 def test_invalid(self):
  for x in (-1,float('nan'),True,'1'):
   with self.assertRaises(ValueError):evaluate({'task_id':'x','input_tokens':x})
 def test_provenance(self):
  with self.assertRaises(ValueError):evaluate({'task_id':'x','energy_wh':1})
 def test_cache(self):
  with self.assertRaises(ValueError):evaluate({'task_id':'x','input_tokens':1,'cached_input_tokens':2,'measurement_source':'fixture'})
 def test_token_int(self):
  with self.assertRaises(ValueError):evaluate({'task_id':'x','output_tokens':1.5,'measurement_source':'fixture'})
if __name__=='__main__':unittest.main()
