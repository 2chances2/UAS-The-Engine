import semver from "semver";
import {createHash} from "node:crypto";
import {createReadStream} from "node:fs";
import {readFile,stat} from "node:fs/promises";
import {dirname,join} from "node:path";
import {fileURLToPath} from "node:url";
const root=join(dirname(fileURLToPath(import.meta.url)),"..","dev136");
const version="1.0.0-alpha.1";
const prefix="dev136-evoxtv-v"+version+"-";
const expected=new Set([prefix+"light-universal.apk",prefix+"full-universal.apk",prefix+"source.tar.gz","install.sh"]);
const artifacts=[];
for(const line of (await readFile(join(root,"SHA256SUMS"),"utf8")).trim().split(/\r?\n/)){
 const m=/^([a-f0-9]{64})  ([A-Za-z0-9.+_-]+)$/.exec(line);
 if(!m||!expected.delete(m[2]))throw Error("Unexpected or duplicate artifact");
 const h=createHash("sha256");for await(const chunk of createReadStream(join(root,m[2])))h.update(chunk);
 const actual=h.digest("hex");if(actual!==m[1])throw Error("SHA-256 mismatch: "+m[2]);
 artifacts.push({name:m[2],bytes:(await stat(join(root,m[2]))).size,sha256:actual});
}
if(expected.size||!semver.valid(version)||!semver.gt(version,"0.1.0-alpha.15"))throw Error("Missing payload or version ordering");
console.log(JSON.stringify({status:"PASS",scope:"Actual DEV136 local release files",version,artifacts}));
