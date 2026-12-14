import unittest
from telemetry_import import api_record,provider_record,history_summary
class ImportTests(unittest.TestCase):
 def test_api(self):
  r=api_record({'id':'fixture','usage':{'input_tokens':100,'output_tokens':40,'input_tokens_details':{'cached_tokens':20},'output_tokens_details':{'reasoning_tokens':10}}}); self.assertEqual(r['measured_or_supplied']['output_tokens'],40);self.assertEqual(r['measured_or_supplied']['cached_input_tokens'],20);self.assertIsNone(r['total_economic_cost_usd'])
 def test_api_missing(self):
  with self.assertRaises(ValueError):api_record({'id':'fixture'})
 def test_provider(self):
  r=provider_record({'provider':'fixture','date':'2026-12-14','scope':'workspace','source':'fixture','credits_estimated':12.388,'calls':43});self.assertEqual(r['metrics']['credits_estimated'],12.388);self.assertIsNone(r['tokens']);self.assertIsNone(r['cost_usd'])
 def test_provider_scope(self):
  with self.assertRaises(ValueError):provider_record({'scope':'task'})
 def test_history(self):
  m=lambda role,t:{'author':{'role':role},'content':{'content_type':'text','parts':[t]}}
  data=[{'id':'a','current_node':'b','mapping':{'a':{'message':m('user','hi'),'parent':None},'b':{'message':m('assistant','hello'),'parent':'a'},'c':{'message':m('assistant','unused'),'parent':'a'}}}]
  r=history_summary(data,{'a'});self.assertEqual(r['visible_text']['assistant_characters'],5);self.assertIsNone(r['exact_tokens'])
 def test_history_scope(self):
  with self.assertRaises(ValueError):history_summary([],set())
 def test_history_cycle(self):
  with self.assertRaises(ValueError):history_summary([{'id':'a','current_node':'n','mapping':{'n':{'parent':'n'}}}],{'a'})
