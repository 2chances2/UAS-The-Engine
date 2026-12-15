from pathlib import Path
import json
root=Path(__file__).resolve().parent
v=json.loads((root/'VERSION.json').read_text())
assert v['version']=='1.0.0-alpha.9' and v['androidVersionCode']==24
src=Path.home()/'.tcl-system/evoxtv-android-build/build-major-alpha8.py'
s=src.read_text()
def replace(a,b):
 global s
 assert s.count(a)==1, a
 s=s.replace(a,b)
replace("args=p.parse_args()", "p.add_argument('--native-dir',type=pathlib.Path,required=True)\n    args=p.parse_args()\n    native=args.native_dir.resolve()/'libevoxtv_ai.so'\n    if not native.is_file():raise SystemExit('HOLD native library missing')\n    header=native.open('rb').read(20)\n    if header[:6]!=b'\\x7fELF\\x01\\x01' or int.from_bytes(header[16:18],'little')!=3 or int.from_bytes(header[18:20],'little')!=40:raise SystemExit('HOLD native ELF ABI mismatch')")
replace('VERSION_NAME="1.0.0-alpha.8"', 'VERSION_NAME="'+v['version']+'"')
replace("'--version-code','23','--version-name','1.0.0-alpha.8'", "'--version-code','"+str(v['androidVersionCode'])+"','--version-name','"+v['version']+"'")
replace("for f in (d/'dex').glob('classes*.dex'):z.write(f,f.name)", "for f in (d/'dex').glob('classes*.dex'):z.write(f,f.name)\n            z.write(native,'lib/armeabi-v7a/libevoxtv_ai.so')")
replace("dev144-evoxtv-v1.0.0-alpha.8-'+edition+'-universal.apk", "evoxtv-v"+v['version']+"-dev145-arm32-'+('lite' if edition=='light' else edition)+'.apk")
replace("if any(n.startswith('lib/') or n.endswith('.sh') or n.endswith('.apk') for n in z.namelist()):raise RuntimeError('unexpected payload')", "if [n for n in z.namelist() if n.startswith('lib/')] != ['lib/armeabi-v7a/libevoxtv_ai.so'] or any(n.endswith(('.sh','.apk')) for n in z.namelist()):raise RuntimeError('unexpected payload')\n            if hashlib.sha256(z.read('lib/armeabi-v7a/libevoxtv_ai.so')).hexdigest()!=sha256(native):raise RuntimeError('native payload mismatch')")
replace("latest-major-alpha8-build","latest-major-alpha9-build")
replace("run(['apksigner','verify','--verbose',apk]);run(['zipalign','-c','4',apk])", "run(['apksigner','verify','--verbose',apk]);run(['zipalign','-c','4',apk])\n        run(["+repr(__import__('sys').executable)+","+repr(str(root/'validate_native_payload.py'))+",str(apk),sha256(native)])")
out=root/'build-major-alpha9.py'
compile(s,str(out),'exec')
out.write_text(s)
print('PATCH_SYNTAX_PASS')
