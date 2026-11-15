"""Lay out the native Orca bowed-pad handoff experiment.

Python places operators and static operands only. The installed Orca core
owns the phase clock, table reads, trigger timing and five-weight OSC output.
"""
from argparse import ArgumentParser
from pathlib import Path

HERE = Path(__file__).resolve().parent
WIDTH, HEIGHT = 100, 15


def build():
    grid = [list('.' * WIDTH) for _ in range(HEIGHT)]

    def put(x, y, text):
        assert 0 <= y < HEIGHT and 0 <= x <= WIDTH - len(text), (x, y, text)
        for offset, current in enumerate(text):
            previous = grid[y][x + offset]
            assert previous == '.' or previous == current, (x + offset, y, previous, current)
        grid[y][x:x + len(text)] = text

    put(1, 0, '#BOWED.PAD.GROWTH--72.BPM--SEVEN.BEAT.HANDOFF--FIXED.WEIGHT.35#')
    put(2, 2, 'D1')
    put(3, 3, '=t0')

    # s = 28 frames = seven beats; five phases rotate independently of
    # the song's eight-beat chord changes. V is written before its readers.
    put(14, 2, 'sC5')
    put(13, 3, 'pV0')

    # Each lane reads the same native phase. The columns, together, are:
    # [24,8,2,0,1], [1,24,8,2,0], [0,1,24,8,2],
    # [2,0,1,24,8], [8,2,0,1,24]. Orca key o encodes 24.
    lanes = ((5, 'a', 'o1028'), (23, 'b', '8o102'),
             (41, 'c', '28o10'), (59, 'd', '028o1'),
             (77, 'e', '1028o'))
    for x, variable, table in lanes:
        put(x, 5, '.Vp')
        put(x + 1, 6, '05T' + table)
        put(x + 1, 7, variable + 'V0')

    # Delay 4*7 emits one bang every 28 frames, including frame zero.
    # Native Y carries the bang one cell east so K's five-value length
    # operand and the delay's seven-value modulus have separate cells.
    put(1, 10, '4D7')
    put(5, 10, '5Kabcde')
    put(3, 11, 'Y')
    put(5, 11, '=g00000')
    put(1, 13, '#G--WEIGHT0.WEIGHT1.WEIGHT2.WEIGHT3.WEIGHT4--TOTAL.35#')
    return '\n'.join(''.join(row) for row in grid) + '\n'


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE / 'bowed-pad-growth.orca')
    args = parser.parse_args()
    args.output.write_text(build())
    print(args.output)
