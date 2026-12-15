"""Synthetic ELF/APK structural fixtures; no install, signature or runtime claims."""
import hashlib, struct, tempfile, unittest, zipfile
from pathlib import Path
from validate_native_payload import validate, NATIVE

def elf():
    data=bytearray(128)
    data[:7]=b'\x7fELF\x01\x01\x01'
    struct.pack_into('<HHI',data,16,3,40,1)
    struct.pack_into('<I',data,28,52)
    struct.pack_into('<HHH',data,40,52,32,2)
    struct.pack_into('<8I',data,52,1,0,0,0,128,128,5,4)
    struct.pack_into('<8I',data,84,2,116,116,116,12,12,6,4)
    return data

class PayloadTests(unittest.TestCase):
    def check(self,data,expected=True,extra=None,wrong_hash=False):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'fixture.apk'
            with zipfile.ZipFile(p,'w') as z:
                z.writestr(NATIVE,data)
                if extra: z.writestr(extra,b'fixture')
            digest=hashlib.sha256(data).hexdigest()
            if wrong_hash: digest='0'*64
            try: ok=validate(p,digest)
            except ValueError: ok=False
            self.assertEqual(ok,expected)
    def test_valid_structure(self): self.check(elf())
    def test_header_only(self): self.check(elf()[:52],False)
    def test_bad_ident_version(self):
        b=elf(); b[6]=0; self.check(b,False)
    def test_bad_version(self):
        b=elf(); struct.pack_into('<I',b,20,0); self.check(b,False)
    def test_bad_header_size(self):
        b=elf(); struct.pack_into('<H',b,40,0); self.check(b,False)
    def test_bad_entry_size(self):
        b=elf(); struct.pack_into('<H',b,42,1); self.check(b,False)
    def test_zero_count(self):
        b=elf(); struct.pack_into('<H',b,44,0); self.check(b,False)
    def test_table_overflow(self):
        b=elf(); struct.pack_into('<I',b,28,120); self.check(b,False)
    def test_segment_overflow(self):
        b=elf(); struct.pack_into('<I',b,100,1000); self.check(b,False)
    def test_missing_dynamic(self):
        b=elf(); struct.pack_into('<I',b,84,0); self.check(b,False)
    def test_wrong_abi(self):
        b=elf(); struct.pack_into('<H',b,18,183); self.check(b,False)
    def test_wrong_hash(self): self.check(elf(),False,wrong_hash=True)
    def test_extra_native(self): self.check(elf(),False,extra='lib/arm64-v8a/extra.so')
    def test_unsafe_path(self): self.check(elf(),False,extra='../fixture')
    def test_embedded_apk(self): self.check(elf(),False,extra='assets/other.apk')

if __name__ == '__main__': unittest.main()
