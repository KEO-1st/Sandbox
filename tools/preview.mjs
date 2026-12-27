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
      assert(idx.length<=30000 && idx.length%3===0);
      if(!groups.has(m.name)) groups.set(m.name,[]);
      const list=groups.get(m.name);
      if(!list.length || list.at(-1).indices.length+idx.length>30000)
        list.push({name:m.name, rgb:color.slice(0,3).map(x=>Math.round(255*x**(1/2.2))),vertices:[],indices:[]});
      const batch=list.at(-1), offset=batch.vertices.length/6;
      for(let i=0;i<pos.length;i+=3)
        batch.vertices.push(pos[i],pos[i+1],pos[i+2],normal[i],normal[i+1],normal[i+2]);
      for(const i of idx) batch.indices.push(i+offset);
    }
  }
  return [...groups.values()].flat();
}

const build = readFileSync("tools/mesh.luau","utf8");
await withStudio(async run=>{
  for(const name of ["solace"]) {
    const parts=batches(name);
    const stage="SB_Import_"+Date.now();
    let triangles=0;
    const find='local stage=game.ServerStorage:FindFirstChild("'+stage+'")\n';
    try {
      await run('local f=Instance.new("Model") f.Name="'+stage+'" f.Parent=game.ServerStorage return f.Name');
      for(const {name:label,rgb,vertices,indices} of parts) {
        const encode=a=>Buffer.from(a.buffer).toString("base64");
        const pivot=name==="solace" && label==="Opal" ? [0.5,8.42,0] : [0,0,0];
        const args=[label,rgb,encode(new Float32Array(vertices)),encode(new Uint16Array(indices))];
        const result=await run(find+"local pivot={"+pivot+"} local label,rgb,v,f="+args.map((a,i)=>i===1?"{"+a+"}":JSON.stringify(a)).join(",")+"\n"+build);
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
});
