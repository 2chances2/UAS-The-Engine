import semver from "semver";
import {createHash} from "node:crypto";
import {createReadStream} from "node:fs";
import {readFile,stat} from "node:fs/promises";
import {dirname,join} from "node:path";
import {fileURLToPath} from "node:url";
const root=dirname(fileURLToPath(import.meta.url));
const version="0.1.0-alpha.13";
const prefix="dev132-evoxtv-v"+version+"-";
const expected=new Set([prefix+"light-universal.apk",prefix+"full-universal.apk",prefix+"source.tar.gz"]);
const manifest=await readFile(join(root,prefix+"distribution.sha256"),"utf8");
const artifacts=[];
for(const line of manifest.trim().split(/\r?\n/)){
  const m=/^([a-f0-9]{64})  ([A-Za-z0-9.+_-]+)$/.exec(line);
  if(!m || !expected.delete(m[2]))throw Error("Unexpected or duplicate artifact");
  const h=createHash("sha256");
  for await(const chunk of createReadStream(join(root,m[2])))h.update(chunk);
  const actual=h.digest("hex");if(actual!==m[1])throw Error("SHA-256 mismatch: "+m[2]);
  artifacts.push({name:m[2],bytes:(await stat(join(root,m[2]))).size,sha256:actual});
}
if(expected.size||!semver.valid(version)||!semver.gt(version,"0.1.0-alpha.12"))throw Error("Missing payload or invalid version ordering");
console.log(JSON.stringify({status:"PASS",scope:"Actual local DEV132 release files",version,localToolVersion:"0.1.0-alpha.13+dev133",node:process.version,arch:process.arch,artifacts}));
