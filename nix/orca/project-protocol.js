// Include absolute position and tempo so reset/seek/tempo changes stay in sync.
function orcaProjectClock (frame, bpm) {
  if (!Number.isInteger(frame) || frame < 0 || !Number.isFinite(bpm) || bpm < 60 || bpm > 300) {
    throw new Error('Invalid Orca project clock')
  }
  return [frame, bpm]
}
if (typeof window === 'undefined') module.exports = orcaProjectClock
