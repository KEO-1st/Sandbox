// Studio-only GLB importer. Static, transform-applied, solid-color Blender meshes.
import {readFileSync} from "node:fs";
import assert from "node:assert/strict";
import {withStudio} from "./studio.mjs";

function batches(name) {
  const file = readFileSync("art/" + name + ".glb");
  assert.equal(file.toString("ascii",0,4),"glTF");
  const end = 20 + file.readUInt32LE(12);
  const g = JSON.parse(file.toString("utf8",20,end));
  const bin = file.subarray(end+8);
  const groups = new Map();
  function read(i, type) {
    const a = g.accessors[i], v = g.bufferViews[a.bufferView];
    assert(a.type === type && !a.sparse && !v.byteStride && !v.buffer);
    const C = {5123:Uint16Array,5125:Uint32Array,5126:Float32Array}[a.componentType];
    return new C(bin.buffer,bin.byteOffset+(v.byteOffset||0)+(a.byteOffset||0),a.count*(type==="VEC3"?3:1));
  }
  for (const node of g.nodes) {
    assert(!node.translation && !node.scale && !node.rotation && !node.matrix, "Apply transforms first");
    if (node.mesh == null) continue;
    for (const p of g.meshes[node.mesh].primitives) {
      assert((p.mode??4)===4 && p.indices!=null);
      const m=g.materials[p.material], color=m.pbrMetallicRoughness.baseColorFactor;
      const pos=read(p.attributes.POSITION,"VEC3"), normal=read(p.attributes.NORMAL,"VEC3");
      const idx=read(p.indices,"SCALAR");
      assert.equal(pos.length,normal.length);
      assert(idx.length%3===0);
      if(!groups.has(m.name)) groups.set(m.name,[]);
      const list=groups.get(m.name), remap=new Map();
      for(const i of idx) {
        if(!list.length || list.at(-1).indices.length===18000 ||
          (list.at(-1).indices.length%3===0 && list.at(-1).vertices.length>=6000*6)) {
          remap.clear();
          list.push({name:m.name, rgb:color.slice(0,3).map(x=>Math.round(255*x**(1/2.2))),vertices:[],indices:[]});
        }
        const batch=list.at(-1);
        if(!remap.has(i)) {
          remap.set(i,batch.vertices.length/6);
          const j=i*3;
          batch.vertices.push(pos[j],pos[j+1],pos[j+2],normal[j],normal[j+1],normal[j+2]);
        }
        batch.indices.push(remap.get(i));
      }
    }
  }
  return [...groups.values()].flat();
}

const build = "local function build(v,f,pivot)\n"+readFileSync("tools/mesh.luau","utf8")+"\nend\n";
const cache = "SB_Preview_"+Date.now();
const client = build + readFileSync("tools/review.client.luau","utf8");
const stagePart = build + readFileSync("tools/stage.luau","utf8");
await withStudio(async run=>{
  await run('local f=Instance.new("Folder") f.Name="'+cache+'" f.Parent=game.ServerStorage return true');
  try {
    for(const name of process.argv.includes("--terrace") ? ["solace","terrace"] : ["solace"]) {
      const parts=batches(name);
      const stage="SB_Import_"+Date.now();
      let triangles=0;
      const find='local stage=game.ServerStorage:FindFirstChild("'+stage+'")\n';
      try {
        await run('local f=Instance.new("Model") f.Name="'+stage+'" f.Parent=game.ServerStorage return f.Name');
        let next=0;
        for(const {name:label,rgb,vertices,indices} of parts) {
          const encode=a=>Buffer.from(a.buffer).toString("base64");
          const pivot=name==="solace" && label==="Opal" ? [0.5,8.42,0] : [0,0,0];
          const args=[label,rgb,encode(new Float32Array(vertices)),encode(new Uint16Array(indices))];
          const result=await run(find+`local key="${name}_${next++}" local cache="${cache}" `+"local pivot={"+pivot+"} local label,rgb,v,f="+args.map((a,i)=>i===1?"{"+a+"}":JSON.stringify(a)).join(",")+"\n"+stagePart);
          assert.equal(Number(result),indices.length/3,result.slice(0,240));
          triangles+=indices.length/3;
        }
        console.log(name,parts.length,"batches",triangles,"triangles");
        const result=await run(find+readFileSync("art/"+name+".luau","utf8"));
        console.log(result);
        assert(result.startsWith("OK "));
      } finally {
        await run(find+"if stage then stage:Destroy() end return true");
      }
    }
    await run(`
      local folder=game.ServerStorage["${cache}"]
      local scripts=game.StarterPlayer.StarterPlayerScripts
      local old=scripts:FindFirstChild("SandboxReview")
      assert(not old or old:GetAttribute("SandboxPreview"))
      local s=Instance.new("LocalScript")
      s.Name="SandboxReview"
      s:SetAttribute("SandboxPreview",true)
      s.Source=${JSON.stringify(client)}
      folder.Name="Geometry"
      folder.Parent=s
      if old then old:Destroy() end
      s.Parent=scripts
      return true
    `);
    } finally {
    await run('local f=game.ServerStorage:FindFirstChild("'+cache+'") if f then f:Destroy() end return true');
  }
});
