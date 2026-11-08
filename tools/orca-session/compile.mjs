// Execute the installed, pinned Orca core without replacing its operators.
import fs from 'node:fs';
import vm from 'node:vm';
import path from 'node:path';
import crypto from 'node:crypto';
import projectClock from '../../nix/orca/project-protocol.js';

const [app, pattern, frameText, output, bpmText='116'] = process.argv.slice(2);
const frames = Number(frameText);
const bpm = Number(bpmText);
if (!app || !pattern || !output || !Number.isInteger(frames) || frames < 1 || frames > 65536) {
  throw new Error('Usage: compile.mjs ORCA_APP PATTERN FRAMES OUTPUT.json');
}
const source = fs.readFileSync(pattern, 'utf8');
const lines = source.trimEnd().split('\n');
const width = lines[0].length;
if (!width || !lines.every(line => line.length === width)) {
  throw new Error('Orca program must be a rectangular grid');
}
const keys = '0123456789abcdefghijklmnopqrstuvwxyz';
const events = [];
let frame = 0;
const client = {io: {osc: {push: (address, payload) => {
  const args = address === '/t' ? projectClock(frame,bpm)
    : Array.from(payload, c => keys.indexOf(c.toLowerCase()));
  if (args.some(value => value < 0)) throw new Error(`Invalid OSC payload: ${payload}`);
  events.push({frame, path: address, args});
}}}};
const context = vm.createContext({client, console});
const hashes = {};
for (const relative of ['core/operator.js', 'core/library.js', 'core/orca.js']) {
  const file = path.join(app, 'sources/scripts', relative);
  const content = fs.readFileSync(file);
  hashes[relative] = crypto.createHash('sha256').update(content).digest('hex');
  vm.runInContext(content.toString(), context, {filename: file});
}
context.source = source;
vm.runInContext(`var orca = new Orca(library); orca.load(${width}, ${lines.length}, source)`, context);
for (frame = 0; frame < frames; frame++) vm.runInContext('orca.run()', context);
const trace = {frames, width, height: lines.length,
  pattern_sha256: crypto.createHash('sha256').update(source).digest('hex'),
  core_sha256: hashes, events};
fs.writeFileSync(output, JSON.stringify(trace, null, 2) + '\n');
// A simple interchange format for the SuperCollider score compiler.
fs.writeFileSync(output.replace(/\.json$/, '') + '.tsv', events.map(event =>
  [event.frame, event.path, ...event.args].join('\t')).join('\n') + '\n');
console.log(`ORCA_COMPILED ${frames} frames, ${events.length} packets -> ${output}`);
