"""Иконки приложения из знака Ordo: Android, iOS, web.

Запуск: python3 tool/build_brand.py
Нужен только Pillow. Форма знака — та же, что в
`lib/design_system/brand/ordo_mark.dart`: меняя одно, меняйте и другое.
"""
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
TEAL, TEAL_LIGHT = (0x0B, 0x4A, 0x45), (0x16, 0x66, 0x5E)
SAFFRON, WHITE, PAPER = (0xF6, 0xB4, 0x0E), (255, 255, 255), (0xF4, 0xF3, 0xEF)
STROKE, OUTER, CURL = 8, 23, 8.7
# (центр, радиус, от, до) в поле 60 × 60, градусы по часовой стрелке.
ARCS = [((30, 30), OUTER, 158, 270), ((30, 30 - OUTER + CURL), CURL, 270, 445)]


def point(center, radius, angle):
    a = math.radians(angle)
    return center[0] + radius * math.cos(a), center[1] + radius * math.sin(a)


def horn(turned):
    """Точки первой половины; turned — вторая, на пол-оборота."""
    out = []
    for center, radius, start, end in ARCS:
        steps = 200
        for i in range(steps + 1):
            x, y = point(center, radius, start + (end - start) * i / steps)
            out.append((60 - x, 60 - y) if turned else (x, y))
    return out


def path(turned):
    """Та же половина для векторной картинки Android."""
    f = (lambda p: (60 - p[0], 60 - p[1])) if turned else (lambda p: p)
    n = lambda p: f'{p[0]:.3f},{p[1]:.3f}'
    (c1, r1, a1, b1), (c2, r2, a2, b2) = ARCS
    return (f'M{n(f(point(c1, r1, a1)))}A{r1},{r1} 0 0 1 {n(f(point(c1, r1, b1)))}'
            f'A{r2},{r2} 0 0 1 {n(f(point(c2, r2, b2)))}')


def stroke(draw, points, color, scale, shift):
    r = STROKE * scale / 2
    for x, y in points:
        x, y = x * scale + shift, y * scale + shift
        draw.ellipse([x - r, y - r, x + r, y + r], fill=color)


def icon(size, share=0.62, plate='full', first=SAFFRON, second=WHITE):
    """share — доля поля под знак; plate: full, round или none."""
    ss = max(1024, size * 4)
    image = Image.new('RGBA', (ss, ss), (0, 0, 0, 0))
    if plate != 'none':
        shade = Image.new('RGB', (1, ss))
        for y in range(ss):
            t = y / (ss - 1)
            shade.putpixel((0, y), tuple(
                round(a + (b - a) * t) for a, b in zip(TEAL_LIGHT, TEAL)))
        mask = Image.new('L', (ss, ss), 255 if plate == 'full' else 0)
        if plate == 'round':
            ImageDraw.Draw(mask).rounded_rectangle(
                [0, 0, ss - 1, ss - 1], ss * 0.24, fill=255)
        image.paste(shade.resize((ss, ss)), mask=mask)
    draw = ImageDraw.Draw(image)
    scale = ss * share / 60
    shift = ss * (1 - share) / 2
    stroke(draw, horn(True), second, scale, shift)
    stroke(draw, horn(False), first, scale, shift)
    return image.resize((size, size), Image.LANCZOS)


def vector(name, field, share, first, second):
    """Знак в поле field dp, знак занимает share поля."""
    k = field * share / 60
    move = field * (1 - share) / 2
    line = ('        <path android:pathData="{d}" android:strokeColor="{c}"\n'
            f'            android:strokeWidth="{STROKE}" android:strokeLineCap="round"/>\n')
    (RES / 'drawable' / name).write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<!-- Собрано tool/build_brand.py. Не править. -->\n'
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        f'    android:width="{field}dp" android:height="{field}dp"\n'
        f'    android:viewportWidth="{field}" android:viewportHeight="{field}">\n'
        f'    <group android:scaleX="{k:.4f}" android:scaleY="{k:.4f}"\n'
        f'        android:translateX="{move:.3f}" android:translateY="{move:.3f}">\n'
        + line.format(d=path(True), c=second) + line.format(d=path(False), c=first)
        + '    </group>\n</vector>\n', encoding='utf-8')


def flat(image, color):
    """iOS не принимает иконку с прозрачностью."""
    out = Image.new('RGB', image.size, color)
    out.paste(image, mask=image.split()[3])
    return out


def main():
    # Android 8+: слои, систему форму маски выбирает сама. Знак — в
    # безопасном круге 66 из 108.
    vector('ic_launcher_foreground.xml', 108, 0.5, '#F6B40E', '#FFFFFF')
    vector('ic_launcher_monochrome.xml', 108, 0.5, '#000000', '#000000')
    # Заставка Android 12+: видимый круг — 2/3 поля.
    vector('splash_mark.xml', 240, 0.4, '#F6B40E', '#0B4A45')
    # Заставка до Android 12.
    vector('launch_mark.xml', 96, 1, '#F6B40E', '#0B4A45')
    for name, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96,
                       'xxhdpi': 144, 'xxxhdpi': 192}.items():
        icon(size, 0.66, 'round').save(RES / f'mipmap-{name}/ic_launcher.png')
    ios = ROOT / 'ios/Runner/Assets.xcassets'
    for item in json.loads((ios / 'AppIcon.appiconset/Contents.json').read_text())['images']:
        size = round(float(item['size'].split('x')[0]) * int(item['scale'][0]))
        flat(icon(size), TEAL).save(ios / 'AppIcon.appiconset' / item['filename'])
    for k, name in enumerate(['LaunchImage.png', 'LaunchImage@2x.png', 'LaunchImage@3x.png'], 1):
        icon(96 * k, 1, 'none', second=TEAL).save(ios / 'LaunchImage.imageset' / name)
    web = ROOT / 'web'
    icon(64, 0.7, 'round').save(web / 'favicon.png')
    for size in (192, 512):
        icon(size, 0.66, 'round').save(web / f'icons/Icon-{size}.png')
        icon(size, 0.52).save(web / f'icons/Icon-maskable-{size}.png')


if __name__ == '__main__':
    main()
