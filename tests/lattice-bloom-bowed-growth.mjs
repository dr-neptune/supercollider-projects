// Contract tests run the installed Orca operators, including a live cell edit.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const app = process.argv[2] || process.env.ORCA_APP || path.join(root, 'result-orca-session-1/share/orca');
const pattern = path.join(root, 'tracks/lattice-bloom/sketches/bowed-pad-growth.orca');
const builder = path.join(root, 'tracks/lattice-bloom/sketches/make-bowed-pad-growth.py');
const delivered = path.join(root, 'tracks/lattice-bloom/docs/bowed-pad-growth-trace');
assert(fs.existsSync(pattern), 'the isolated native bowed-pad growth program exists');
const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'lattice-bloom-bowed-growth-test-'));
try {
  const source = fs.readFileSync(pattern, 'utf8');
  const rebuilt = path.join(folder, 'rebuilt.orca');
  execFileSync('python3', [builder, '--output', rebuilt]);
  assert.equal(fs.readFileSync(rebuilt, 'utf8'), source, 'the guarded builder reproduces the delivered grid');
  const compile = (name) => {
    const output = path.join(folder, `${name}.json`);
    execFileSync(process.execPath, [path.join(root, 'tools/orca-session/compile.mjs'),
      app, pattern, '1664', output, '72']);
    return JSON.parse(fs.readFileSync(output, 'utf8'));
  };
  const trace = compile('first');
  assert.deepEqual(compile('second'), trace, 'a reset reproduces the native handoffs exactly');
  assert.deepEqual(JSON.parse(fs.readFileSync(delivered + '.json', 'utf8')), trace,
    'the delivered JSON is the actual pinned-core output');
  assert.equal(fs.readFileSync(delivered + '.tsv', 'utf8'), trace.events
    .map(event => [event.frame, event.path, ...event.args].join('\t')).join('\n') + '\n',
  'the score-facing TSV preserves every native packet');
  const patterns = [
    [24, 8, 2, 0, 1], [1, 24, 8, 2, 0], [0, 1, 24, 8, 2],
    [2, 0, 1, 24, 8], [8, 2, 0, 1, 24],
  ];
  const growth = trace.events.filter(event => event.path === '/g');
  const clocks = trace.events.filter(event => event.path === '/t');
  assert.equal(trace.frames, 1664);
  assert.equal(growth.length, 60, 'the full song contains 60 seven-beat handoffs');
  assert.deepEqual(growth, Array.from({length: 60}, (_, handoff) =>
    ({frame: handoff * 28, path: '/g', args: patterns[handoff % 5]})),
  'the native five-state cycle advances exactly every 28 frames from frame zero');
  assert(growth.every(event => event.args.reduce((sum, value) => sum + value, 0) === 35),
    'the weights share a fixed total of 35');
  assert.deepEqual(clocks, Array.from({length: 1664}, (_, frame) =>
    ({frame, path: '/t', args: [frame, 72]})), 'each absolute frame carries its 72 BPM clock');
  assert.equal(trace.events.length, 1724, 'only clocks and the five-weight growth packets are emitted');
  for (const event of growth) {
    assert.equal(trace.events.find(candidate => candidate.frame === event.frame).path, '/t',
      'clock comes before each handoff');
  }
  // The later passage starts after a pre-existing handoff at frame 1260.
  assert.deepEqual(growth.filter(event => event.frame >= 1280 && event.frame < 1408)
    .map(event => event.frame), [1288, 1316, 1344, 1372, 1400]);

  const lines = source.trimEnd().split('\n');
  const cellRow = lines.findIndex(line => line.includes('To1028'));
  assert(cellRow >= 0, 'the live first-lane table exists in the grid');
  const cellColumn = lines[cellRow].indexOf('To1028') + 1;
  const changed = [];
  let frame = 0;
  const keys = '0123456789abcdefghijklmnopqrstuvwxyz';
  const client = {io: {osc: {push(address, payload) {
    changed.push({frame, path: address, args: address === '/t' ? [frame, 72]
      : Array.from(payload, glyph => keys.indexOf(glyph.toLowerCase()))});
  }}}};
  const context = vm.createContext({client, console});
  for (const name of ['operator.js', 'library.js', 'orca.js']) {
    vm.runInContext(fs.readFileSync(path.join(app, 'sources/scripts/core', name), 'utf8'), context);
  }
  context.source = source;
  vm.runInContext(`var orca = new Orca(library); orca.load(${lines[0].length}, ${lines.length}, source)`, context);
  for (frame = 0; frame < 1664; frame++) {
    if (frame === 140) vm.runInContext(`orca.write(${cellColumn}, ${cellRow}, 'n')`, context);
    vm.runInContext('orca.run()', context);
  }
  assert.deepEqual(changed, trace.events.map(event => ({...event, args:
    event.path === '/g' && event.frame >= 140 && event.frame % 140 === 0
      ? [23, ...event.args.slice(1)] : event.args})),
  'editing the native phase-zero operand changes only its downstream first-lane weight');
  assert.notDeepEqual(changed, trace.events, 'the native cell table actually controls the handoff');
  console.log('LATTICE_BLOOM_BOWED_GROWTH_PASS: 1664 clocks, 60 exact handoffs, five native states, total weight 35, deterministic trace, live cell causality');
} finally {
  fs.rmSync(folder, {recursive: true, force: true});
}
