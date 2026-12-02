// Build-time conversion only. Usage: node career3d_decode_models.mjs DECODER INPUT OUTPUT
import fs from 'node:fs/promises';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
const [decoder,input,output]=process.argv.slice(2);
const {MeshoptDecoder}=await import(pathToFileURL(path.resolve(decoder)));
await MeshoptDecoder.ready;
await fs.mkdir(output,{recursive:true});
for(const name of await fs.readdir(input)) {
  if(!name.endsWith('.glb'))continue;
  const original=await fs.readFile(path.join(input,name));
  if(original.readUInt32LE(0)!==0x46546c67)throw Error('Invalid GLB');
  const length=original.readUInt32LE(12);
  const document=JSON.parse(original.subarray(20,20+length).toString());
  const bin=original.subarray(28+length);
  const chunks=[];let offset=0;
  for(const view of document.bufferViews) {
    const compressed=view.extensions?.EXT_meshopt_compression;
    let data;
    if(compressed) {
      if(compressed.buffer!==0)throw Error('Unexpected compressed buffer');
      data=Buffer.alloc(compressed.count*compressed.byteStride);
      MeshoptDecoder.decodeGltfBuffer(data,compressed.count,compressed.byteStride,
        bin.subarray(compressed.byteOffset??0,(compressed.byteOffset??0)+compressed.byteLength),compressed.mode,compressed.filter);
      delete view.extensions.EXT_meshopt_compression;
      if(!Object.keys(view.extensions).length)delete view.extensions;
    } else {
      if(view.buffer!==0)throw Error('Missing compressed fallback');
      data=bin.subarray(view.byteOffset??0,(view.byteOffset??0)+view.byteLength);
    }
    view.buffer=0;view.byteOffset=offset;view.byteLength=data.length;
    chunks.push(data);offset+=data.length;
    const padding=(4-offset%4)%4;if(padding){chunks.push(Buffer.alloc(padding));offset+=padding;}
  }
  document.buffers=[{byteLength:offset}];
  for(const key of ['extensionsUsed','extensionsRequired']) {
    if(document[key]){document[key]=document[key].filter(x=>!['EXT_meshopt_compression','EXT_texture_webp'].includes(x));if(!document[key].length)delete document[key];}
  }
  // Native renderer selects materials by name and reads the separate recipe.
  document.materials=(document.materials??[]).map(material=>({name:material.name}));
  delete document.images;delete document.textures;delete document.samplers;
  document.scene??=0;
  const json=Buffer.from(JSON.stringify(document));
  const padded=Buffer.concat([json,Buffer.alloc((4-json.length%4)%4,32)]);
  const header=Buffer.alloc(20);header.writeUInt32LE(0x46546c67,0);header.writeUInt32LE(2,4);
  header.writeUInt32LE(28+padded.length+offset,8);header.writeUInt32LE(padded.length,12);header.writeUInt32LE(0x4e4f534a,16);
  const bh=Buffer.alloc(8);bh.writeUInt32LE(offset,0);bh.writeUInt32LE(0x004e4942,4);
  await fs.writeFile(path.join(output,name),Buffer.concat([header,padded,bh,...chunks]));
  console.log(name,offset);
}
