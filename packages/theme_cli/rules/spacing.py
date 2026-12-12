"""Spacing by measured letter shapes: equal gaps between what you see, not between element centres.

Usage: set THEME_FONTS_DIR to the designer's font folder, then
    t = Theme('My Theme', 'spec.json')
    t.stack(-258, [day_row(t, .54), 13, clock_row(t, 2.25), 15, date_row(t, 1, 12)])
    json.dump(t.spec, open('spec.json', 'w'), indent=1)
and check the result with preview_lockscreen.
"""
import glob
import json
import os

from PIL import ImageFont

FD = os.environ.get('THEME_FONTS_DIR', '')


def _font_file(font):
    hits = glob.glob(os.path.join(FD, '**', font + '.*tf'), recursive=True)
    if not hits:
        raise FileNotFoundError(f'{font} not found under THEME_FONTS_DIR={FD!r}')
    return hits[0]


def ink(font, text, scale):
    """(width, height, x offset, y offset) of the ink, in canvas units, relative to the element centre."""
    f = ImageFont.truetype(_font_file(font), 1000)
    a, d = f.getmetrics()
    l, t, r, b = f.getbbox(text)
    k = 35 * scale / 1000
    return ((r - l) * k, (b - t) * k, ((l + r) / 2 - f.getlength(text) / 2) * k, ((t + b) / 2 - (a + d) / 2) * k)


class Theme:
    def __init__(self, name, src):
        self.name = name
        self.spec = json.load(open(src))
        self.els = self.spec['lockscreen']['elements']

    def get(self, kind, i=0):
        return [e for e in self.els if e['type'] == kind or e.get('instanceId') == kind][i]

    # place an element so that its ink centre lands on (x, y)
    def clock(self, kind, text, scale, x, y):
        e = self.get(kind)
        w, h, ox, oy = ink(e['font'], text, scale)
        e.update(scale=round(scale, 3), dx=round(x - ox, 1), dy=round(y - oy, 1))

    def height(self, kind, text, scale):
        return ink(self.get(kind)['font'], text, scale)[1]

    def width(self, kind, text, scale):
        return ink(self.get(kind)['font'], text, scale)[0]

    def date(self, n, x, y, size=None):
        e = self.get(f'dateTimeText{n}')
        e.update(dx=x, dy=round(y, 1))
        if size:
            e['fontSize'] = size

    def shape(self, ident, x, y):
        self.get(ident).update(dx=x, dy=round(y, 1))

    def line(self, scale, y, maxw=238, air=.075):
        """hour : minute with the same air on both sides of the colon; returns ink height."""
        while True:
            H = self.height('hourClock', '0236', scale)
            wh, wc, wm = self.width('hourClock', '02', scale), self.width('dotClock', ':', scale), self.width('minClock', '36', scale)
            widest = max(max(self.width('hourClock', f'{v:02d}', scale) for v in range(1, 13)) - wh,
                         max(self.width('minClock', f'{v:02d}', scale) for v in range(60)) - wm)
            g = max(H * air, widest / 2 + 2)  # no time of day may touch the colon
            total = wh + wc + wm + 2 * g
            if total <= maxw:
                break
            scale *= .98
        x = -total / 2
        self.clock('hourClock', '02', scale, x + wh / 2, y)
        self.clock('dotClock', ':', scale, x + wh + g + wc / 2, y)
        self.clock('minClock', '36', scale, x + wh + g + wc + g + wm / 2, y)
        return H

    def stack(self, top, rows):
        """rows: (height, draw(centre_y)) or a number meaning a gap."""
        y = top
        for r in rows:
            if isinstance(r, (int, float)):
                y += r
                continue
            h, draw = r
            draw(y + h / 2)
            y += h
        return y


def clock_row(t, scale, **kw):
    H = t.height('hourClock', '0236', scale)
    wh = t.width('hourClock', '02', scale) + t.width('minClock', '36', scale) + t.width('dotClock', ':', scale) + .15 * H
    if wh > kw.get('maxw', 238):
        scale *= kw.get('maxw', 238) / wh
        H = t.height('hourClock', '0236', scale)
    return (H, lambda y: t.line(scale, y, **kw))


def day_row(t, scale, x=0):
    return (t.height('weekClock', 'Wednesday', scale), lambda y: t.clock('weekClock', 'Wednesday', scale, x, y))


def date_row(t, n, size, x=0):
    return (size * .95, lambda y: t.date(n, x, y, size))


def shape_row(t, ident, h, x=0):
    return (h, lambda y: t.shape(ident, x, y))


def digits(t, kind, text, scale, x=0):
    return (t.height(kind, text, scale), lambda y: t.clock(kind, text, scale, x, y))


# side-by-side layouts: equal gap between hour and minute; returns (hour centre y, bottom y)
def tower(t, x, top, scale, gap):
    a = t.height('hourClock', '02', scale)
    b = t.height('minClock', '36', scale)
    t.stack(top, [digits(t, 'hourClock', '02', scale, x), gap, digits(t, 'minClock', '36', scale, x)])
    return top + a / 2, top + a + gap + b
