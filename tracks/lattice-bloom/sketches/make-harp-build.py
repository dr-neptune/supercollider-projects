"""Lay out a native Orca harp experiment; Python does not sequence notes.

16 bars at 72 BPM. Local frame 0 is original bar 73; local frame 128 is
original Bloom bar 81. All timing, stage selection, phrase concatenation,
actual-attack indexing, pitch lookup and delayed echoes execute in Orca.

/h [degree, stage, releaseCode, voice]. Degree uses the Bloom scale mapping.
releaseCode is a duration in sixteenth-note frames. Voice 0 is the principal
harp; voice 1 is its softer answer four frames later, read from native memory.
Main release codes are 10/14/18/14 by stage; echoes use 12. The renderer owns
amplitude/pan/engine, and should retain these as provisional musical choices.

Musical choice: A=240, B=154, C=428; calm lower answers, with a rare Bb5.
Stage pairs AB/BA/AC/CA join from actual attack counters, not a MIDI list.
"""
from argparse import ArgumentParser
from pathlib import Path

HERE = Path(__file__).resolve().parent
WIDTH, HEIGHT = 160, 85


def build():
    grid = [list('.' * WIDTH) for _ in range(HEIGHT)]

    def put(x, y, text):
        assert 0 <= y < HEIGHT and 0 <= x <= WIDTH - len(text), (x, y, text)
        for offset, current in enumerate(text):
            previous = grid[y][x + offset]
            assert previous == '.' or previous == current, (x + offset, y, previous, current)
        grid[y][x:x + len(text)] = text

    put(1, 0, '#HARP.BUILD--72.BPM--16.BARS--LOCAL.ZERO.IS.BAR73--BLOOM.AT.FRAME128#')
    put(2, 2, 'D1')
    put(3, 3, '=t0')
    put(9, 2, '2Dw')
    put(9, 4, '1i4')
    put(8, 5, 'sV3')
    put(20, 2, '2Cw')
    put(19, 3, 'pV0')
    put(29, 2, '1C2')
    put(30, 3, '02T10')
    put(30, 4, 'eV0')

    # Q selects one 32-cell rhythm row by the actual four-bar stage;
    # G copies it into T. These are native editable gates, not pitch events.
    # Each slot is two sixteenths. A 4 marks a main note plus a later echo.
    put(44, 6, '.Vs')
    put(44, 7, '00wQ')
    patterns = [
        {14: 1, 28: 1, 50: 1, 62: 1},
        {6: 1, 14: 1, 24: 1, 28: 1, 38: 1, 44: 1, 52: 1, 56: 1, 60: 1},
        {0: 4, 6: 1, 12: 1, 16: 4, 20: 1, 24: 1, 30: 1, 36: 4,
         42: 1, 44: 1, 48: 1, 54: 1, 60: 1},
        {2: 4, 8: 1, 14: 1, 18: 1, 24: 1, 30: 1, 40: 1, 46: 1, 52: 1},
    ]
    for stage, gates in enumerate(patterns):
        row = ['0'] * 32
        for frame, value in gates.items():
            row[frame // 2] = str(value)
        put(48, 7 + stage, ''.join(row))
    put(84, 8, '#CREST.GATE.TABLE#')
    put(12, 8, '35wG' + '0' * 32)
    put(14, 13, '.Vp')
    put(15, 14, '0wT' + '0' * 32)
    put(15, 15, 'qV0')

    # Raw rhythm is masked by an even-frame clock, then nonzero gates are encoded as four.
    put(4, 16, '.Ve')
    put(5, 18, 'J')
    put(2, 18, '.Vq')
    put(4, 19, 'M')
    put(2, 20, 'gV0')
    put(1, 22, '.Vg')
    put(2, 23, '05T04444')
    put(2, 24, 'aV0')

    # Stage selects the two cell offsets and release span. K below joins
    # the live pair choices; every note advances from an actual native gate.
    for x, table, name in [(60, '0306', 'f'), (80, '3060', 'b'), (100, 'aeie', 'r')]:
        put(x, 16, '.Vs')
        put(x + 1, 17, '04T' + table)
        put(x + 1, 18, name + 'V0')
    put(3, 26, '.Va')
    put(4, 27, '0F4')
    put(4, 29, '1i6')
    put(3, 30, 'nV5')
    put(3, 32, '.Vn')
    put(4, 33, '06T012012')
    put(4, 34, 'lV0')
    put(25, 32, '.Vn')
    put(26, 33, '06T000111')
    put(26, 34, 'hV0')
    put(19, 35, '.Vh')
    put(20, 37, 'J')
    put(21, 37, '2Kfb')
    put(20, 38, '02T00')
    put(20, 39, 'oV0')
    put(11, 40, '.Vl')
    put(12, 42, 'J')
    put(9, 42, '.Vo')
    put(11, 43, 'A')
    put(9, 44, 'xV0')
    put(3, 46, '.Vx')
    put(4, 47, '09T240154428')
    put(4, 48, 'dV0')
    put(40, 50, 'zV0')
    put(1, 52, '.Va')
    put(2, 53, '0F4')
    put(4, 53, '4Kdsrz')
    put(4, 54, '=h0000')

    # A second half-speed clock starts two slots behind p. Read before write
    # makes the ring contain the actual earlier degree and the 4-coded gate.
    put(1, 56, '.Ve')
    put(2, 57, '0F1')
    put(2, 59, '1iw')
    put(1, 60, 'jVt')
    for x, name, value_name in [(39, 'm', 'q'), (115, 'k', 'd')]:
        put(x - 4, 61, '06wQ')
        put(x - 36, 62, '77wG' + '0' * 32)
        put(x - 3, 65, '.Vp')
        put(x, 65, '.V' + value_name)
        put(x - 2, 66, '0wP0')
        put(x, 67, '0' * 32)
        put(x - 30, 69, '.Vj')
        put(x - 29, 70, '0wT' + '0' * 32)
        put(x - 29, 71, name + 'V0')
    put(13, 72, '.Ve')
    put(14, 74, 'J')
    put(11, 74, '.Vm')
    put(13, 75, 'M')
    put(11, 76, 'yV0')
    put(45, 77, 'uVc')
    put(55, 77, 'vV1')
    put(1, 78, '.Vy')
    put(2, 79, '0F4')
    put(4, 79, '4Kksuv')
    put(4, 80, '=h0000')
    put(1, 83, '#H--DEGREE.STAGE.RELEASE16THS.VOICE--A240.B154.C428--FOUR.FRAME.MEMORY.ANSWERS#')
    return '\n'.join(''.join(row) for row in grid) + '\n'


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=HERE / 'harp-build.orca')
    args = parser.parse_args()
    args.output.write_text(build())
    print(args.output)
