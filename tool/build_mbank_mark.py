"""Знак MBank из официального SVG (mbank.kg/en/guide_logo) в Dart-контур.

Запуск: python3 tool/build_mbank_mark.py mbank_logo_full.svg > \
    lib/design_system/brand/mbank_mark_path.dart
"""
import re
import sys

svg = open(sys.argv[1], encoding='utf-16').read()


def convert(name, d):
    out, x, y = [], 0.0, 0.0
    n = lambda v: f'{v:.1f}'.rstrip('0').rstrip('.')
    for cmd, args in re.findall(r'([A-Za-z])([^A-Za-z]*)', d):
        v = [float(a) for a in re.findall(r'-?\d+\.?\d*', args)]
        if cmd == 'M':
            x, y = v
            out.append(f'..moveTo({n(x)}, {n(y)})')
        elif cmd == 'l':
            for dx, dy in zip(v[::2], v[1::2]):
                x, y = x + dx, y + dy
                if dx or dy:
                    out.append(f'..lineTo({n(x)}, {n(y)})')
        elif cmd == 'c':
            for i in range(0, len(v), 6):
                p = [v[i + k] + (x if k % 2 == 0 else y) for k in range(6)]
                x, y = p[4], p[5]
                out.append(f'..cubicTo({", ".join(map(n, p))})')
        elif cmd == 'z':
            out.append('..close()')
        else:
            raise SystemExit(f'Неизвестная команда {cmd}')
    body = '\n  '.join(out)
    return f'Path {name}() => Path()\n  {body};\n'


paths = dict(re.findall(r'<path class="(fil\d)" d="([^"]+)"', svg))
print("// Собрано tool/build_mbank_mark.py из официального файла. Не править.")
print("import 'dart:ui';\n")
print('/// Зелёная половина знака MBank.')
print(convert('mbankGreen', paths['fil5']))
print('/// Жёлтая половина знака MBank.')
print(convert('mbankYellow', paths['fil6']), end='')
