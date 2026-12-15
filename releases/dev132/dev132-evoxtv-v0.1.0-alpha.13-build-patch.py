from pathlib import Path
import shutil
h=Path.home();b=h/'.tcl-system/evoxtv-android-build';d=h/'EvoXTV/DEV/dev132';s=b/'source-alpha13'
assert not s.exists()
shutil.copytree(b/'source-alpha12',s)
j=s/'java/org/evoxtv/app'
shutil.copy2(d/'resources.json',s/'assets/resource-catalog.json')
p=j/'MainActivity.java';t=p.read_text()
a='        body.addView(button("Install / update tools and APKs",()->startActivity(new Intent(this,ToolSetupActivity.class))));'
assert a in t
t=t.replace(a,a+'\n        body.addView(button("Resource hub / local runtimes",()->show("Resources")));',1)
a='            case "Resources":\n                if(BuildConfig.FULL) {showRecords("resources");item("Registered integrations","Historical catalog; availability and runtime compatibility are unqualified.");showRecords("integration_catalog");}break;'
assert a in t
t=t.replace(a,'''            case "Resources":
                body.addView(button("Local runtimes and npm diagnostic",()->startActivity(new Intent(this,MissionActivity.class).putExtra("runtime",true))));
                body.addView(button("Install / update APKs",()->startActivity(new Intent(this,ToolSetupActivity.class))));
                body.addView(button("Open Termux",()->launchPackage("com.termux")));
                try(InputStream in=getAssets().open("resource-catalog.json");ByteArrayOutputStream out=new ByteArrayOutputStream()){
                    byte[] buf=new byte[4096];int n;while((n=in.read(buf))!=-1){if(out.size()+n>131072)throw new java.io.IOException("Catalog limit");out.write(buf,0,n);}
                    JSONArray list=new JSONObject(new String(out.toByteArray(),StandardCharsets.UTF_8)).getJSONArray("resources");
                    for(int k=0;k<list.length();k++){
                        JSONObject x=list.getJSONObject(k);String name=x.getString("name"),pkg=x.optString("pkg"),url=x.getString("url");
                        String state="Research candidate / not installed by EvoXTV";
                        if(!pkg.isEmpty())try{android.content.pm.PackageInfo pi=getPackageManager().getPackageInfo(pkg,0);state=(pi.applicationInfo.enabled?"Installed / enabled":"Installed / disabled")+" · "+pi.versionName;}catch(PackageManager.NameNotFoundException e){state="Absent or not visible";}
                        item(name,x.getString("scope")+" · "+state+"\\n"+x.getString("note"));
                        if(!pkg.isEmpty() && (getPackageManager().getLeanbackLaunchIntentForPackage(pkg)!=null||getPackageManager().getLaunchIntentForPackage(pkg)!=null))body.addView(button("Open "+name,()->launchPackage(pkg)));
                        body.addView(button("Upstream: "+name,()->openIntent(new Intent(Intent.ACTION_VIEW,android.net.Uri.parse(url)))));
                    }
                }catch(Exception e){item("Resource catalog","Unavailable: "+e.getClass().getSimpleName());}
                break;''')
# retain Resources after recreation on guided edition
t=t.replace('"Updates","Privacy","Notifications").contains(restored)','"Updates","Privacy","Notifications","Resources").contains(restored)')
p.write_text(t)
p=j/'MissionActivity.java';t=p.read_text();a='        actions.addView(button("GitHub / main",()->run("github_head","GitHub / main")));';assert a in t
t=t.replace(a,a+'\n        actions.addView(button("Local runtime scan",()->run("runtime_inventory","Local runtime scan")));\n        actions.addView(button("Run local npm diagnostic",()->run("npm_diagnostic","Local npm diagnostic")));')
t=t.replace('if(!session.isEmpty()){run("device_status","Device / live");}else actions.getChildAt(0).requestFocus();','if(!session.isEmpty()){if(getIntent().getBooleanExtra("runtime",false))run("runtime_inventory","Local runtime scan");else run("device_status","Device / live");}else if(getIntent().getBooleanExtra("runtime",false))pairForm();else actions.getChildAt(0).requestFocus();')
p.write_text(t)
p=b/'build-alpha13.py';t=(b/'build-alpha12.py').read_text().replace('alpha.12','alpha.13').replace("'--version-code','12'","'--version-code','13'").replace('latest-alpha12-build','latest-alpha13-build');p.write_text(t)
# Keep the existing local bridge protocol, pairing and original server. Add only two fixed read-only operations.
root=h/'EvoXTV/DEV/dev126'; p=root/'dev126-server.py'; t=p.read_text()
backup=d/'dev132-original-server.py';shutil.copy2(p,backup)
assert 'def runtime_inventory' not in t
a='TOOLS={';assert a in t
insert='''def runtime_inventory():
    return local_runtime([])
def npm_diagnostic():
    return local_runtime(["npm"])
def local_runtime(args):
    path=ROOT / "DEV/dev132/runtime-probe.py"
    # Resolve by sibling checkpoint, independent of repository snapshot configuration.
    path=Path(__file__).resolve().parent.parent / "dev132/runtime-probe.py"
    result=subprocess.run([sys.executable,str(path),*args],capture_output=True,text=True,timeout=30,check=True)
    if len(result.stdout)>65536:raise RuntimeError("Runtime output exceeds bound")
    return json.loads(result.stdout)
'''
t=t.replace(a,insert+a+'\n "runtime_inventory":("Read local runtime versions using fixed commands",runtime_inventory),\n "npm_diagnostic":("Run fixed offline npm diagnostic without package installation",npm_diagnostic),')
candidate=d/'dev132-server.py';candidate.write_text(t)
print("Prepared native resource hub and local read-only MCP extension")
