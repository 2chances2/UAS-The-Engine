import hashlib
import tempfile
import unittest
import warnings
import zipfile
from pathlib import Path
from validate_native_payload import validate, NATIVE

class PayloadTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.apk = Path(self.tmp.name)/"fixture.apk"
        b = bytearray(52)
        b[:6] = b"\x7fELF\x01\x01"
        b[16:18] = b"\x03\x00"
        b[18:20] = b"\x28\x00"
        self.data = bytes(b)
        self.digest = hashlib.sha256(self.data).hexdigest()
    def make(self, entries):
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", UserWarning)
            with zipfile.ZipFile(self.apk,"w") as z:
                for name,data in entries: z.writestr(name,data)
    def test_valid(self):
        self.make([(NATIVE,self.data),("classes.dex",b"fixture")])
        self.assertTrue(validate(self.apk,self.digest))
    def test_rejections(self):
        for extra in ["lib/arm64-v8a/other.so","assets/test.SH","assets/nested.apk","../escape","/absolute","a\\b"]:
            with self.subTest(extra=extra):
                self.make([(NATIVE,self.data),(extra,b"x")])
                with self.assertRaises(ValueError): validate(self.apk,self.digest)
    def test_duplicate(self):
        self.make([(NATIVE,self.data),(NATIVE,self.data)])
        with self.assertRaises(ValueError): validate(self.apk,self.digest)
    def test_missing(self):
        self.make([("classes.dex",b"x")])
        with self.assertRaises(ValueError): validate(self.apk,self.digest)
    def test_wrong_elf(self):
        self.make([(NATIVE,b"x"*52)])
        with self.assertRaises(ValueError): validate(self.apk,self.digest)
    def test_wrong_hash(self):
        self.make([(NATIVE,self.data)])
        with self.assertRaises(ValueError): validate(self.apk,"0"*64)

if __name__=="__main__": unittest.main()
