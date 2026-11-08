"""Build the editable native Orca listening patch; no musical event generation.

The original lead/bass lanes are preserved. Added native operators remember
selected actual lead gates and read that memory late, then ahead of the lead.
"""
from pathlib import Path

HERE = Path(__file__).resolve().parent
original = (HERE / 'dark-physical-eight-bars.orca').read_text().splitlines()
width = len(original[0])
base = len(original) + 1
grid = [list(row) for row in original] + [list('.' * width) for _ in range(33)]


def put(x, y, text):
    assert x >= 0 and x + len(text) <= width
    grid[base + y][x:x + len(text)] = text


put(1, 0, '#LEAD.MEMORY--FOUR.GESTURES--ANSWER.THEN.ANTICIPATE#')
# Each I's first output is respectively phase-4, phase-2, phase+1, phase+2.
for x, name, initial in [(6, 'q', 'r'), (16, 'r', 't'), (26, 'u', '0'), (36, 'z', '1')]:
    put(x - 1, 2, '1Iw')
    put(x - 2, 3, name + 'V' + initial)
put(45, 2, '1Cw')
put(44, 3, 'fV0')
put(55, 2, 'wC4')
put(54, 3, 'eV0')

# Select one of the four phase counters, one state per two-bar phrase.
put(0, 4, '.Ve')
put(1, 6, 'J')
put(2, 6, '4Kqruz')
put(1, 7, '04T0000')
put(1, 8, 'jV0')

# Structural roles are admitted only when the existing lead gate t fires.
# M multiplies roles 1/2/3/4 by the actual lead gate 3 -> codes 3/6/9/c.
put(43, 6, '.Vf')
put(44, 7, '0wT10000000200000003000004000000000')
put(43, 9, '.Vt')
put(46, 9, 'J')
put(45, 10, 'M')
put(43, 11, 'hV0')

# Q/G project the persistent P ring into T. Read precedes today's write:
# future positions therefore contain previous-phrase memory.
put(38, 12, '06wQ')
put(6, 13, '77wG' + '0' * 32)
put(39, 16, '.Vf')
put(42, 16, '.Vh')
put(40, 17, '0wP0')
put(42, 18, '0' * 32)
put(12, 20, '.Vj')
put(13, 21, '0wT' + '0' * 32)
put(13, 22, 'yV0')

# Four role gates emit /r [role, state, remembered index, present phase].
for x, role in [(2, '3'), (22, '6'), (42, '9'), (62, 'c')]:
    put(x - 2, 24, '.Vy')
    put(x - 1, 25, '0F' + role)
    put(x + 2, 25, '3Kejf')
    put(x + 1, 26, '=r' + role + '000')
put(1, 29, '#P.RETAINS.LEAD.EVENTS--STATES.LATE4.LATE2.EARLY1.EARLY2#')
put(1, 30, '#PREROLL.FROM.ZERO--LISTEN.FRAMES.128.TO.255.AT.96.BPM#')
output = HERE / 'answer-anticipate-eight-bars.orca'
output.write_text('\n'.join(''.join(row) for row in grid) + '\n')
print(output)
