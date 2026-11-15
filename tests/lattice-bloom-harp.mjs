// Run the installed native Orca core and verify the score-facing harp contract.
// Catches missing stage gating, MIDI-list substitution, lost live table edits,
// broken answer memory, and traces which drift from the executable grid.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const app = process.argv[2] || path.join(root, 'result-orca-session-1/share/orca');
const patch = path.join(root, 'tracks/lattice-bloom/sketches/harp-build.orca');
assert(fs.existsSync(patch), 'the executable 16-bar harp grid exists');
const source = fs.readFileSync(patch, 'utf8');
const lines = source.trimEnd().split('\n');
const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'lattice-harp-test-'));
try {
  const rebuilt = path.join(temp, 'rebuilt.orca');
  execFileSync('python3', [path.join(root, 'tracks/lattice-bloom/sketches/make-harp-build.py'), '--output', rebuilt]);
  assert.equal(fs.readFileSync(rebuilt, 'utf8'), source, 'builder reproduces the editable native grid');
  const compile = suffix => {
    const output = path.join(temp, `${suffix}.json`);
    execFileSync(process.execPath, [path.join(root, 'tools/orca-session/compile.mjs'), app, patch, '256', output, '72']);
    return JSON.parse(fs.readFileSync(output, 'utf8'));
  };
  const trace = compile('first');
  assert.deepEqual(compile('second'), trace, 'reset deterministically reproduces the native trace');
  assert.deepEqual(JSON.parse(fs.readFileSync(path.join(root, 'tracks/lattice-bloom/docs/harp-build-trace.json'), 'utf8')), trace);
  assert.equal(fs.readFileSync(path.join(root, 'tracks/lattice-bloom/docs/harp-build-trace.tsv'), 'utf8'),
    trace.events.map(e => [e.frame, e.path, ...e.args].join('\t')).join('\n') + '\n');
  const notes = trace.events.filter(e => e.path === '/h');
  const main = notes.filter(e => e.args[3] === 0);
  assert.equal(trace.frames, 256);
  assert.equal(trace.events.filter(e => e.path === '/t').length, 256);
  assert.deepEqual([0,1,2,3].map(stage => main.filter(e => e.args[1] === stage).length), [4,9,13,9]);
  assert.deepEqual(main.slice(0,4).map(e => [e.frame,e.args[0]]), [[14,2],[28,4],[50,0],[62,1]], 'quiet answers keep their gaps');
  for (const event of notes) {
    const [degree, stage, duration, voice] = event.args;
    assert([0,1,2,4,5,8].includes(degree));
    assert.equal(stage, Math.floor(event.frame / 64));
    assert(duration >= 10 && duration <= 18);
    assert(voice === 0 || voice === 1);
  }
  assert(main.some(e => e.args[1] === 2 && e.args[0] === 8), 'the crest actually opens the upper cell');
  assert(main.every(e => e.frame % 2 === 0));
  assert(main.at(-1).frame <= 244, 'the ending leaves time to breathe');
  const echoes = notes.filter(e => e.args[3] === 1);
  assert.deepEqual(echoes.map(e => e.frame), [132,148,168,198]);
  for (const echo of echoes) {
    const parent = main.find(e => e.frame === echo.frame - 4);
    assert(parent, 'each echo is an actual earlier harp attack');
    assert.equal(echo.args[0], parent.args[0]);
  }
  // Native execution with a live operand edit. The table's first note affects
  // subsequent A-cell attacks and echoes; timing and routing remain intact.
  const run = mutation => {
    let frame = 0;
    const events = [], keys = '0123456789abcdefghijklmnopqrstuvwxyz';
    const client = {io:{osc:{push(address,payload) {
      events.push({frame,path:address,args: address === '/t' ? [frame,72] : Array.from(payload,c => keys.indexOf(c.toLowerCase()))});
    }}}};
    const context = vm.createContext({client,console});
    for (const name of ['operator.js','library.js','orca.js']) {
      vm.runInContext(fs.readFileSync(path.join(app,'sources/scripts/core',name),'utf8'),context);
    }
    context.source = source;
    vm.runInContext(`var orca = new Orca(library); orca.load(${lines[0].length},${lines.length},source)`,context);
    for (frame=0;frame<256;frame++) {
      if (mutation) mutation(context,frame);
      vm.runInContext('orca.run()',context);
    }
    return events.filter(e => e.path === '/h');
  };
  const row = lines.findIndex(line => line.includes('T240154428'));
  assert(row >= 0);
  const col = lines[row].indexOf('T240154428') + 1;
  const changed = run((context,frame) => {
    if (frame === 64) vm.runInContext(`orca.write(${col},${row},'5')`,context);
  });
  assert.deepEqual(changed.map(e => [e.frame,...e.args.slice(1)]), notes.map(e => [e.frame,...e.args.slice(1)]));
  assert.notDeepEqual(changed, notes, 'editing a native motif cell actually changes the resulting notes');
  assert.deepEqual(changed.filter(e => e.frame < 64), notes.filter(e => e.frame < 64));
  // A deleted live rhythm gate suppresses its delayed echo, proving that
  // the memory answer does not fabricate notes separately.
  const gateRow = lines.findIndex(line => line.includes('#CREST.GATE.TABLE#')) + 1;
  const gateCol = lines[gateRow].indexOf('4');
  assert(gateRow > 0 && gateCol >= 0);
  const suppressed = run((context,frame) => {
    if (frame === 128) vm.runInContext(`orca.write(${gateCol},${gateRow},'0')`,context);
  });
  assert(!suppressed.some(e => e.frame === 128 && e.args[3] === 0));
  assert(!suppressed.some(e => e.frame === 132 && e.args[3] === 1));
  assert(suppressed.some(e => e.frame === 148 && e.args[3] === 1));
  console.log('LATTICE_BLOOM_HARP_PASS: 16 bars, sparse-to-fluent native motifs, deterministic trace, live cell edit, four causal memory echoes');
} finally { fs.rmSync(temp,{recursive:true,force:true}); }
