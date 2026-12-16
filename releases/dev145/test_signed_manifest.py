import tempfile, pathlib, subprocess, json, unittest
from signed_manifest import verify
class TestManifest(unittest.TestCase):
 def test_signature(self):
  with tempfile.TemporaryDirectory() as d:
   p=pathlib.Path(d); k=p/'key'; pub=p/'pub'; m=p/'manifest'; s=p/'sig'
   def cmd(*a): subprocess.run(['openssl',*map(str,a)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
   cmd('genpkey','-algorithm','RSA','-pkeyopt','rsa_keygen_bits:2048','-out',k)
   cmd('pkey','-in',k,'-pubout','-out',pub)
   data={'versionCode':25,'editions':{e:{'sha256':'a'*64,'signer':'b'*64,'package':'org.evoxtv.app.'+n} for e,n in [('lite','light'),('full','full')]}}
   def sign(): m.write_text(json.dumps(data));cmd('dgst','-sha256','-sign',k,'-out',s,m)
   sign();self.assertEqual(verify(m,s,pub),data)
   m.write_bytes(m.read_bytes()+b' ')
   with self.assertRaises(subprocess.CalledProcessError):verify(m,s,pub)
   data['versionCode']=True;sign()
   with self.assertRaises(ValueError):verify(m,s,pub)
   data['versionCode']=25;data['editions']['lite']['package']='wrong';sign()
   with self.assertRaises(ValueError):verify(m,s,pub)
   data['editions']['lite']['package']='org.evoxtv.app.light';data['editions']['lite']['sha256']='bad';sign()
   with self.assertRaises(ValueError):verify(m,s,pub)
if __name__=='__main__':unittest.main()
