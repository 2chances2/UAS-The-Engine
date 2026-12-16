import unittest
from verify_version import verify
class VersionTests(unittest.TestCase):
    def setUp(self):
        self.v={'version':'1.0.0-alpha.9','revision':'DEV145','androidVersionCode':24,'baseline':{'androidVersionCode':23},'artifactPattern':'evoxtv-v{version}-{revision}-arm32-{edition}.apk'}
        self.name='evoxtv-v1.0.0-alpha.9-dev145-arm32-lite.apk'
        self.badging="package: name='org.evoxtv.app.light' versionCode='24' versionName='1.0.0-alpha.9'"
    def test_lite(self): self.assertTrue(verify(self.v,self.name,self.badging,'lite'))
    def test_full(self): self.assertTrue(verify(self.v,self.name.replace('lite','full'),self.badging.replace('.light','.full'),'full'))
    def test_mismatch(self):
        for b in [self.badging.replace("'24'","'23'"),self.badging.replace('.light','.full'),self.badging.replace('alpha.9','alpha.8'),'']:
            with self.subTest(b=b), self.assertRaises(ValueError): verify(self.v,self.name,b,'lite')
    def test_filename(self):
        with self.assertRaises(ValueError): verify(self.v,'wrong.apk',self.badging,'lite')
    def test_nonincreasing(self):
        self.v['androidVersionCode']=23
        with self.assertRaises(ValueError): verify(self.v,self.name,self.badging,'lite')
    def test_invalid_semver(self):
        self.v['version']='1.0.0-alpha.09'
        with self.assertRaises(ValueError): verify(self.v,self.name,self.badging,'lite')

    def test_unknown_edition(self):
        for edition in ('unknown','light',''):
            with self.subTest(edition=edition), self.assertRaises(ValueError):
                verify(self.v,self.name.replace('lite',edition),self.badging.replace('.light','.full'),edition)
