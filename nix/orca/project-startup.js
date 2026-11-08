// Optional project launch. Ordinary ./bin/orca keeps upstream's startup.
function startOrcaProject (client) {
  const filename = process.env.ORCA_PROJECT_FILE
  if (!filename) return
  const fs = require('fs')
  const path = require('path')
  const bpm = Number(process.env.ORCA_PROJECT_BPM || 116)
  const port = Number(process.env.ORCA_PROJECT_OSC_PORT || 57130)
  const frame = Number(process.env.ORCA_PROJECT_FRAME || 0)
  if (!Number.isFinite(bpm) || bpm < 60 || bpm > 300 ||
      !Number.isInteger(port) || port < 1024 || port > 65535 ||
      !Number.isInteger(frame) || frame < 0) {
    throw new Error('Invalid Orca project tempo, port or starting frame')
  }
  client.clock.stop()
  const source = fs.readFileSync(filename, 'utf8')
  const lines = source.trimEnd().split('\n')
  const remote = require('@electron/remote')
  const area = remote.screen.getPrimaryDisplay().workAreaSize
  const zoom = Math.min(1, (area.width - 130) / (lines[0].length * 10),
    (area.height - 170) / ((lines.length + 2) * 15))
  remote.getCurrentWindow().setContentSize(
    Math.min(area.width - 40, Math.ceil(lines[0].length * 10 * zoom + 80)),
    Math.min(area.height - 80, Math.ceil((lines.length + 2) * 15 * zoom + 90)))
  client.whenOpen({ name: path.basename(filename) }, source)
  client.modZoom(zoom - 1)
  client.toggleGuide(false)
  client.io.osc.select(port)
  client.clock.setSpeed(bpm, bpm, true)
  // Stateful Orca operators need the same history as the offline compiler.
  // Advance the real grid silently, without flushing its queued OSC messages.
  for (let prior = 0; prior < frame; prior++) {
    client.io.clear()
    client.orca.run()
  }
  client.io.clear()
  client.clock.setFrame(frame)
  client.update()
  const osc = require('node-osc')
  const nativePlay = client.io.osc.play.bind(client.io.osc)
  client.io.osc.play = event => {
    if (event.path !== '/t') return nativePlay(event)
    const message = new osc.Message('/t')
    // Orca increments f after operating the grid and before flushing its I/O.
    for (const value of orcaProjectClock(client.orca.f - 1, client.clock.speed.value)) message.append(value)
    client.io.osc.socket.send(message)
  }
  document.title = 'Lattice Bloom — Orca + SuperCollider'
  client.clock.play()
}
