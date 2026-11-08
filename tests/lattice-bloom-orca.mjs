// Execute the actual pinned native Orca core: no replacement sequencer.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const app = process.argv[2] || process.env.ORCA_APP || path.join(root, 'result-orca-session-1/share/orca');
const pattern = path.join(root, 'tracks/lattice-bloom/bloom.orca');
const builder = path.join(root, 'tracks/lattice-bloom/parts/make-bloom-orca.py');
assert(fs.existsSync(pattern), 'the full Lattice Bloom native Orca program exists');

const folder = fs.mkdtempSync(path.join(os.tmpdir(), 'lattice-bloom-orca-test-'));
try {
  const source = fs.readFileSync(pattern, 'utf8');
  const rebuilt = path.join(folder, 'rebuilt.orca');
  execFileSync('python3', [builder, '--output', rebuilt]);
  assert.equal(fs.readFileSync(rebuilt, 'utf8'), source, 'the overlap-checked builder reproduces the grid');

  const compile = (suffix) => {
    const output = path.join(folder, `${suffix}.json`);
    execFileSync(process.execPath, [path.join(root, 'tools/orca-session/compile.mjs'),
      app, pattern, '1664', output, '72']);
    return JSON.parse(fs.readFileSync(output, 'utf8'));
  };
  const trace = compile('first');
  assert.deepEqual(compile('second'), trace, 'a reset deterministically reproduces the full native trace');
  assert.deepEqual(JSON.parse(fs.readFileSync(path.join(root,
    'tracks/lattice-bloom/docs/bloom-trace.json'), 'utf8')), trace,
  'the delivered JSON trace matches the executable program and pinned core');
  assert.equal(fs.readFileSync(path.join(root, 'tracks/lattice-bloom/docs/bloom-trace.tsv'), 'utf8'),
    trace.events.map(event => [event.frame, event.path, ...event.args].join('\t')).join('\n') + '\n',
  'the score-facing TSV carries every compiled packet without conversion drift');
  assert.equal(trace.frames, 1664);
  const pitches = trace.events.filter(event => event.path === '/p');
  const clocks = trace.events.filter(event => event.path === '/t');
  assert.equal(pitches.length, 156, '26 four-bar phrases each emit six attacks');
  assert.deepEqual(clocks, Array.from({length: 1664}, (_, frame) =>
    ({frame, path: '/t', args: [frame, 72]})), 'the clock carries every absolute frame and 72 BPM');
  for (let frame = 0; frame < 1664; frame++) {
    assert.equal(trace.events.find(event => event.frame === frame).path, '/t', 'clock precedes notes');
  }
  assert.deepEqual(pitches.slice(0, 12).map(event => event.args[0]),
    [2, 4, 8, 6, 5, 4, 2, 4, 8, 10, 9, 8], 'the accepted first eight bars survive');

  // Hand-checked ordered pairs AB, AC, BA, BC, CA, CB, AA, BB, CC.
  const pairs = [
    [2, 4, 8, 6, 5, 4], [2, 4, 8, 10, 9, 8],
    [6, 5, 4, 2, 4, 8], [6, 5, 4, 10, 9, 8],
    [10, 9, 8, 2, 4, 8], [10, 9, 8, 6, 5, 4],
    [2, 4, 8, 2, 4, 8], [6, 5, 4, 6, 5, 4],
    [10, 9, 8, 10, 9, 8],
  ];
  const offsets = [4, 10, 20, 30, 46, 58];
  for (let phrase = 0; phrase < 26; phrase++) {
    const actual = pitches.slice(phrase * 6, phrase * 6 + 6);
    const pair = phrase % 9;
    assert.deepEqual(actual, offsets.map((offset, note) =>
      ({frame: phrase * 64 + offset, path: '/p', args: [pairs[pair][note], pair, note]})),
    `phrase ${phrase + 1} has exact attacks, native degrees, pair and note indices`);
  }
  assert.equal(new Set(pitches.map(event => event.args[1])).size, 9, 'all nine ordered pairs occur');

  // Change a cell operand during native execution. The first note of A now
  // changes in every affected pair; timing and all metadata stay untouched.
  const lines = source.trimEnd().split('\n');
  const cellRow = lines.findIndex(line => line.includes('T248654a98'));
  assert(cellRow >= 0, 'the native shared three-cell table is available');
  const cellColumn = lines[cellRow].indexOf('T248654a98') + 1;
  const mutatedEvents = [];
  let frame = 0;
  const keys = '0123456789abcdefghijklmnopqrstuvwxyz';
  const client = {io: {osc: {push(address, payload) {
    const args = address === '/t' ? [frame, 72]
      : Array.from(payload, glyph => keys.indexOf(glyph.toLowerCase()));
    mutatedEvents.push({frame, path: address, args});
  }}}};
  const context = vm.createContext({client, console});
  for (const name of ['operator.js', 'library.js', 'orca.js']) {
    vm.runInContext(fs.readFileSync(path.join(app, 'sources/scripts/core', name), 'utf8'), context);
  }
  context.source = source;
  vm.runInContext(`var orca = new Orca(library); orca.load(${lines[0].length}, ${lines.length}, source)`, context);
  for (frame = 0; frame < 1664; frame++) {
    if (frame === 64) vm.runInContext(`orca.write(${cellColumn}, ${cellRow}, '1')`, context);
    vm.runInContext('orca.run()', context);
  }
  const mutated = mutatedEvents.filter(event => event.path === '/p');
  assert.deepEqual(mutated.map(event => event.frame), pitches.map(event => event.frame));
  assert.deepEqual(mutated.map(event => event.args.slice(1)), pitches.map(event => event.args.slice(1)));
  assert.deepEqual(mutated.map(event => event.args[0]), pitches.map(event =>
    event.frame >= 64 && event.args[0] === 2 ? 1 : event.args[0]),
  'editing native cell A changes only its actual downstream notes after the edit');
  assert.notDeepEqual(mutated, pitches, 'cell-table causality is audible rather than decorative');
  console.log('LATTICE_BLOOM_ORCA_PASS: 1664 clocks, 156 exact attacks, nine native pairs, accepted opening, deterministic trace, live cell-table causality');
} finally {
  fs.rmSync(folder, {recursive: true, force: true});
}
