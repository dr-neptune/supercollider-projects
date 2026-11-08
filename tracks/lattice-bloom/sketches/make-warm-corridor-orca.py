"""Lay out a fresh native Orca theme and slow harmonic clock."""
from pathlib import Path

HERE = Path(__file__).resolve().parent
grid = [list('.' * 90) for _ in range(25)]
def put(x, y, text):
    assert x >= 0 and x + len(text) <= 90
    for previous, current in zip(grid[y][x:x+len(text)], text):
        assert previous == '.' or previous == current, (x, y, text)
    grid[y][x:x+len(text)] = text

put(1, 0, '#WARM.CORRIDOR--NEW.MATERIAL--72.BPM--EIGHT.BARS#')
put(2, 2, 'D1'); put(3, 3, '=t0')
put(7, 2, '2Cw')
gate = ['0'] * 32
for index in [2, 5, 10, 15, 23, 29]: gate[index] = '3'
put(8, 3, '0wT' + ''.join(gate)); put(8, 4, 'aV0')
put(59, 2, '1C2'); put(60, 3, '02T10'); put(60, 4, 'bV0')
put(12, 5, '.Vb')
put(10, 7, '.Va'); put(13, 7, 'J')
put(12, 8, 'M'); put(10, 9, 'tV0')
# A note counter advances only on actual sparse lead attacks.
put(3, 10, '.Vt'); put(4, 11, '0F3')
put(4, 13, '1ic'); put(5, 14, 'bcT248654248a98'); put(5, 15, 'dV0')
put(1, 17, '.Vt'); put(2, 18, '0F3'); put(5, 18, '1Kd')
put(4, 19, '=pj0')
# Four two-bar harmonic openings, emitted by the native slow clock.
put(44, 5, '1DwwC4'); put(46, 6, '=c0')
put(1, 22, '#TWELVE.PIANO.NOTES--A.FLAT.LYDIAN--NO.DRUM.CLOCK#')
put(1, 23, '#LOW.REGISTER.STAYS.FIXED--UPPER.VOICES.OPEN.OUT#')
output = HERE / 'warm-corridor.orca'
output.write_text('\n'.join(''.join(row) for row in grid) + '\n')
print(output)
