"""Lay out native Orca cell selection; Python never sequences musical events.

Run from any directory. The default output is the full-song bloom.orca.
The pinned core owns clocks, attack gating, counters, pair selection, cell
selection, scale-degree lookup and OSC emission at execution time.
"""
from argparse import ArgumentParser
from pathlib import Path

HERE = Path(__file__).resolve().parent
WIDTH, HEIGHT = 100, 40


def build():
    grid = [list('.' * WIDTH) for _ in range(HEIGHT)]

    def put(x, y, text):
        assert 0 <= y < HEIGHT and 0 <= x <= WIDTH - len(text), (x, y, text)
        for offset, current in enumerate(text):
            previous = grid[y][x + offset]
            assert previous == '.' or previous == current, (x + offset, y, previous, current)
        grid[y][x:x + len(text)] = text

    put(1, 0, '#LATTICE.BLOOM--72.BPM--104.BARS--NATIVE.CELL.COMBINATIONS#')
    # OSC clock is first in row-major execution order, every frame.
    put(2, 2, 'D1')
    put(3, 3, '=t0')

    # A 32-position half-speed clock plus an even-frame mask yields the
    # accepted six attacks at 4,10,20,30,46,58 in each 64-frame phrase.
    put(7, 2, '2Cw')
    gate = ['0'] * 32
    for index in (2, 5, 10, 15, 23, 29):
        gate[index] = '3'
    put(8, 3, '0wT' + ''.join(gate))
    put(8, 4, 'aV0')
    put(50, 2, '1C2')
    put(51, 3, '02T10')
    put(51, 4, 'bV0')
    put(12, 5, '.Vb')
    put(10, 7, '.Va')
    put(13, 7, 'J')
    put(12, 8, 'M')
    put(10, 9, 'gV0')

    # 2*32 frames per four-bar phrase. Lowercase i advances only on its
    # native bang. Initializing at modulus-1 makes the first index zero.
    put(62, 2, '2Dw')
    put(62, 4, '1i9')
    put(61, 5, 'pV8')

    # Pair choices encode cell starting offsets into the shared 9-degree
    # table: A=0, B=3, C=6. AB AC BA BC CA CB AA BB CC.
    put(60, 7, '.Vp')
    put(61, 8, '09T003366036')
    put(61, 9, 'fV0')
    put(78, 7, '.Vp')
    put(79, 8, '09T360603036')
    put(79, 9, 'sV0')

    # The per-phrase note index counts actual lead attacks, not frames.
    put(3, 10, '.Vg')
    put(4, 11, '0F3')
    put(4, 13, '1i6')
    put(3, 14, 'nV5')

    # Local index 0,1,2 repeats within the pair. Half selector chooses
    # the first cell for attacks 0..2 and second cell for attacks 3..5.
    put(3, 16, '.Vn')
    put(4, 17, '06T012012')
    put(4, 18, 'lV0')
    put(25, 16, '.Vn')
    put(26, 17, '06T000111')
    put(26, 18, 'hV0')

    # K copies the two live pair choices into a native T's operands.
    put(19, 19, '.Vh')
    put(20, 21, 'J')
    put(21, 21, '2Kfs')
    put(20, 22, '02T00')
    put(20, 23, 'oV0')

    # Add the chosen cell's offset and the note's local index.
    put(11, 24, '.Vl')
    put(12, 26, 'J')
    put(9, 26, '.Vo')
    put(11, 27, 'A')
    put(9, 28, 'xV0')

    # One editable source of pitch truth, read by the native grid.
    put(3, 30, '.Vx')
    put(4, 31, '09T248654a98')
    put(4, 32, 'dV0')

    # /p = [scaleDegree, pairIndex 0..8, noteIndex 0..5].
    put(1, 34, '.Vg')
    put(2, 35, '0F3')
    put(4, 35, '3Kdpn')
    put(4, 36, '=p000')
    put(1, 38, '#P--DEGREE.PAIR.NOTE--CELLS.A248.B654.CA98--NO.EXTERNAL.SEQUENCER#')
    return '\n'.join(''.join(row) for row in grid) + '\n'


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE.parent / 'bloom.orca')
    args = parser.parse_args()
    args.output.write_text(build())
    print(args.output)
