// Behavioural checks against the pinned native core, including live mutation.
import fs from 'node:fs';
import vm from 'node:vm';
import path from 'node:path';
import assert from 'node:assert/strict';
const [app, patch, output] = process.argv.slice(2);
const source = fs.readFileSync(patch, 'utf8');
const lines = source.trimEnd().split('\n');
const gate = '30030030300300303000003000000000';
const row = lines.findIndex(line => line.includes(gate));
const column = lines[row].indexOf(gate);
const run = (mutate) => {
  let frame = 0;
  const events = [], keys = '0123456789abcdefghijklmnopqrstuvwxyz';
  const client = {io:{osc:{push:(address,payload) => events.push({
    frame,path:address,args:Array.from(payload,c => keys.indexOf(c.toLowerCase()))
  })}}};
  const context = vm.createContext({client,console});
  for(const file of ['operator.js','library.js','orca.js']) {
    vm.runInContext(fs.readFileSync(path.join(app,'sources/scripts/core',file),'utf8'),context);
  }
  context.source=source;
  vm.runInContext(`var orca=new Orca(library);orca.load(${lines[0].length},${lines.length},source)`,context);
  for(frame=0;frame<256;frame++) {
    if(mutate) mutate(context,frame);
    vm.runInContext('orca.run()',context);
  }
  return events;
};
const baseline=run(),second=run();
assert.deepEqual(baseline,second);
const replies=baseline.filter(e=>e.path==='/r'&&e.frame>=128);
assert.equal(replies.length,16);
for(const event of replies) {
  const [role,state,index,phase]=event.args;
  assert.equal(phase,event.frame%32);
  assert.equal(state,Math.floor(event.frame/32)%4);
  assert.equal(role,({0:3,8:6,16:9,22:12})[index]);
  assert.equal(index,(phase+[-4,-2,1,2][state]+32)%32);
}
// Remove the third lead gesture in the answering half. Its delayed reply
// disappears immediately, proving that the actual gate feeds the memory.
const removed=run((context,frame)=>{
  if(frame===128) vm.runInContext(`orca.write(${column+8},${row},'0')`,context);
});
assert(!removed.some(e=>e.path==='/m'&&e.frame===136));
assert(!removed.some(e=>e.path==='/r'&&e.frame===140));
// Remove that gesture only as the predictive half begins. The first early
// reply survives from the previous phrase; the following cycle learns the gap.
const withheld=run((context,frame)=>{
  if(frame===192) vm.runInContext(`orca.write(${column+8},${row},'0')`,context);
});
assert(withheld.some(e=>e.path==='/r'&&e.frame===199&&e.args[0]===6));
assert(!withheld.some(e=>e.path==='/m'&&e.frame===200));
assert(!withheld.some(e=>e.path==='/r'&&e.frame===230));
// Halt the memory writer: all melodic events survive, but no reply occurs.
const memoryRow=lines.findIndex(line=>line.includes('0wP0'));
const memoryColumn=lines[memoryRow].indexOf('0wP0')+2;
const noMemory=run((context,frame)=>{
  if(frame===0) vm.runInContext(`orca.write(${memoryColumn},${memoryRow},'H')`,context);
});
assert.deepEqual(noMemory.filter(e=>e.path==='/m'),baseline.filter(e=>e.path==='/m'));
assert.equal(noMemory.filter(e=>e.path==='/r').length,0);
fs.writeFileSync(output,JSON.stringify({
  deterministic:true,replies,
  delayed_reply_follows_live_lead_gate:true,
  anticipation_uses_previous_phrase_then_learns_missing_gesture:true,
  disabling_memory_silences_drums_without_changing_lead:true
},null,2)+'\n');
console.log('Native Orca memory / live-gate / anticipation checks passed');
