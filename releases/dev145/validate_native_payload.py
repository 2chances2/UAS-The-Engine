"""Offline DEV145 APK payload gate; does not establish Android runtime compatibility."""
import hashlib
import zipfile
from pathlib import Path

NATIVE = "lib/armeabi-v7a/libevoxtv_ai.so"

def validate(apk, expected_sha256):
    with zipfile.ZipFile(apk) as z:
        names = z.namelist()
        if len(names) != len(set(names)):
            raise ValueError("duplicate ZIP entries")
        if [n for n in names if n.startswith("lib/")] != [NATIVE]:
            raise ValueError("unexpected native payload")
        if any(n.lower().endswith((".sh", ".apk")) for n in names):
            raise ValueError("unexpected embedded executable")
        if any(n.startswith("/") or ".." in n.split("/") or "\\" in n for n in names):
            raise ValueError("unsafe ZIP path")
        if z.testzip() is not None:
            raise ValueError("corrupt ZIP")
        data = z.read(NATIVE)
        if len(data) < 52 or data[:6] != b"\x7fELF\x01\x01" or int.from_bytes(data[16:18], "little") != 3 or int.from_bytes(data[18:20], "little") != 40:
            raise ValueError("not ARM32 shared ELF")
        # Validate structural ELF32 bounds before treating the payload as a candidate.
        import struct
        if data[6] != 1 or int.from_bytes(data[20:24], "little") != 1:
            raise ValueError("invalid ELF version")
        phoff = int.from_bytes(data[28:32], "little")
        ehsize, phentsize, phnum = struct.unpack_from("<HHH", data, 40)
        if ehsize != 52 or phentsize != 32 or phnum == 0 or phnum == 65535 or phoff < ehsize or phoff + phnum * phentsize > len(data):
            raise ValueError("invalid program header table")
        load = dynamic = False
        for i in range(phnum):
            typ, offset, vaddr, paddr, filesz, memsz, flags, align = struct.unpack_from("<8I", data, phoff + i * phentsize)
            if typ in (1, 2):
                if offset > len(data) or filesz > len(data) - offset or filesz > memsz or filesz == 0:
                    raise ValueError("invalid load/dynamic segment")
                load |= typ == 1
                dynamic |= typ == 2
        if not load or not dynamic:
            raise ValueError("missing load or dynamic segment")
        if hashlib.sha256(data).hexdigest() != expected_sha256.lower():
            raise ValueError("native hash mismatch")
        return True

if __name__ == "__main__":
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("apk", type=Path)
    p.add_argument("sha256")
    a = p.parse_args()
    validate(a.apk, a.sha256)
    print("PAYLOAD_GATE_PASS")
