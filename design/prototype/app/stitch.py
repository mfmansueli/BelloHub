# -*- coding: utf-8 -*-
"""One long picture for a screen that scrolls, from the positions the walk saved (PrototypeWalk+Scroll.swift).

  <folder>/<CODE>.png, .tree.json          the screen as the walk left it
  <folder>/long/<CODE>/<n>.png, .tree.json  the same screen, further down each time
  <folder>/long/<CODE>/scroll.json          {frame, start, count}
  <folder>/long/<CODE>/scroll.json          {downs, box, radius} for a sheet of the web pages, with <n>.png and <n>.json

How far two positions are apart comes from the same elements in both trees and is settled by the pixels. Only what
scrolls is joined; the bars stay in <CODE>.jpg. Needs Pillow (build.py --import is the only one that calls it).
"""
import json
import os
import re

from PIL import Image, ImageChops, ImageStat

import hotspots

K = 3                                # the pictures are 3 pixels to the point
WINDOW, TABBAR = 4, 22
SCROLLS = (33, 32, 46)
BAR = re.compile(r'(?:Barra de rolagem vertical|Vertical scroll bar), \d+ p')
BLUR = 26                            # under its top bar the system blurs what passes
ROUND = 32                           # the corners of a menu, and the edges where it blurs what passes
PILL = (20, 791, 362, 62)            # the tab bar, floating over the content


def read(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


def owner(tree, frame):
    """The scroll view of the frame: the one whose scroll bar has it, else the one that stands there (calendar pages)."""
    for i, node in enumerate(tree):
        if node['t'] == 1 and BAR.match(node['l']) and node['f'][3] == frame[3] and abs(node['f'][1] - frame[1]) < 70:
            found = next((j for j in range(i - 1, -1, -1) if tree[j]['d'] < node['d']), None)
            if found is not None and abs(max(0, tree[found]['f'][0]) - frame[0]) < 2:
                return found, node['f'][1]
    for i, node in enumerate(tree):                          # the bar got shorter or longer with the title
        if node['t'] == 1 and BAR.match(node['l']) and abs(node['f'][1] + node['f'][3] - frame[1] - frame[3]) < 3 and node['f'][3] >= 180:
            found = next((j for j in range(i - 1, -1, -1) if tree[j]['d'] < node['d']), None)
            if found is not None and abs(max(0, tree[found]['f'][0]) - frame[0]) < 2:
                return found, node['f'][1]
    for i in range(len(tree) - 1, -1, -1):
        node = tree[i]
        if node['t'] in SCROLLS and abs(node['f'][0] - frame[0]) < 2 and abs(node['f'][1] - frame[1]) < 4 and abs(node['f'][2] - frame[2]) < 4:
            return i, node['f'][1]
    return None, frame[1]


def places(tree, frame):
    """The top of each element that is the only one of its kind, and those of them that are in sight."""
    tops, repeated, seen = {}, set(), set()
    for node in tree:
        x, y, w, h = node['f']
        if not (node['i'] or node['l']) or BAR.match(node['l']) or w <= 0 or h <= 0 or x < frame[0] - 1 or x + w > frame[0] + frame[2] + 1:
            continue
        key = (node['t'], node['i'], node['l'], x, w, h)
        if key in tops:
            repeated.add(key)
        tops[key] = y
        if y + h > frame[1] and y < frame[1] + frame[3]:
            seen.add(key)
    return {k: v for k, v in tops.items() if k not in repeated}, seen


def shift(old, new, frame):
    (before, had), (after, has) = places(old, frame), places(new, frame)
    votes = {}
    for key, y in before.items():                            # off the screen a lazy list only guesses where its parts are
        if key in after and after[key] != y:
            votes[y - after[key]] = votes.get(y - after[key], 0) + (100 if key in had and key in has else 10 if key in had or key in has else 1)
    return max(votes.items(), key=lambda v: v[1])[0] if votes else 0


def apart(one, two):
    return sum(ImageStat.Stat(ImageChops.difference(one, two)).mean) / 3


class Long:
    """The positions of one screen, read and measured."""

    def __init__(self, folder, code):
        here = os.path.join(folder, 'long', code)
        record = read(os.path.join(here, 'scroll.json'))
        self.code, self.frame, self.start, self.notes = code, record['frame'], record['start'], []
        place = lambda n, kind: os.path.join(here, f'{n}{kind}')
        first = os.path.join(folder, code) if self.start == 0 else os.path.join(here, '0')
        names = [first] + [os.path.join(here, str(n)) for n in range(1, record['count'])]
        self.base_tree = read(os.path.join(folder, code + '.tree.json'))
        self.trees = [read(n + '.tree.json') for n in names]
        self.pictures = [Image.open(n + '.png').convert('RGB') for n in names]
        self.screen = next(n['f'] for n in self.base_tree if n['t'] == WINDOW)
        if self.pictures[0].size[0] != self.screen[2] * K:
            raise ValueError(f'{code}: pictures of {self.pictures[0].size[0]} pixels')
        self.tabs = any(n['t'] == TABBAR and n['f'][1] > self.screen[3] / 2 and n['f'][1] < self.screen[3] for n in self.base_tree)
        # A toast of the walk's own picture is gone in the one taken after the scroll.
        after = place('after', '.png')
        if self.start == 0 and os.path.exists(after):
            self.pictures[0] = Image.open(after).convert('RGB')
        self.x, self.w = self.frame[0], self.frame[2]
        place, self.top = owner(self.base_tree, self.frame)
        self.tops = [owner(t, self.frame)[1] for t in self.trees]
        self.menu = self.x > 8 and self.w < 380 and place is not None
        if self.menu:                                        # a menu scrolls in its whole box
            box = next(self.base_tree[i]['f'] for i in range(place - 1, -1, -1) if self.base_tree[i]['d'] < self.base_tree[place]['d'])
            self.top, self.bottom = box[1], box[1] + box[3]
            self.tops = [self.top] * len(self.trees)
        else:
            self.bottom = self.find_bottom()
        self.corner = self.find_corner()
        self.offsets = [0]
        for i in range(1, len(self.trees)):
            self.offsets.append(self.offsets[-1] + self.settle(i, shift(self.trees[i - 1], self.trees[i], self.frame) * K))
        self.height = (self.offsets[-1] + (self.bottom - self.top) * K + K - 1) // K

    def rows_apart(self, a, b, y):
        box = ((self.x + 4) * K, y * K, (self.x + self.w - 8) * K, (y + 1) * K)
        return max(high for _, high in ImageChops.difference(a.crop(box), b.crop(box)).getextrema())

    def find_bottom(self):
        """The last row that moves: under the scroll bar the content goes on to the edge of the bar at the bottom."""
        low, end = self.frame[1] + self.frame[3], self.screen[3]
        if self.tabs and low > 760 or low > 760 and not self.pinned():
            return end
        last = low
        for a, b in zip(self.pictures, self.pictures[1:]):
            for y in range(end - 1, last, -1):
                if self.rows_apart(a, b, y) > 40:
                    last = y + 1
                    break
        return end if last > end - 16 else max(last, min(low + 8, end))

    def pinned(self):
        """Is something that does not scroll at the bottom of the screen: a button, a text?"""
        place = owner(self.base_tree, self.frame)[0]
        depth, inside = self.base_tree[place]['d'] if place is not None else 0, False
        for i, node in enumerate(self.base_tree):
            inside = place is not None and i > place and (inside or i == place + 1) and node['d'] > depth
            x, y, w, h = node['f']
            if not inside and i != place and node['t'] in (*hotspots.KINDS, 48) and w > 0 and 0 < h < 200 and y > 640 and y + h <= self.screen[3] + 1:
                return True
        return False

    def settle(self, i, guess):
        """The exact distance of position i from the one before, in pixels."""
        a, b = self.pictures[i - 1], self.pictures[i]
        best = None
        for d in range(guess - 5, guess + 6):
            low, high = (self.tops[i] + 60) * K, min(self.bottom - 60, 740) * K - d
            if high - low < 30 * K:
                low, high = (self.tops[i] + 6) * K, self.bottom * K - d
            if high - low < 6 * K or d <= 0:
                continue
            left, right = (self.x + 8) * K, (self.x + self.w - 12) * K
            gap = apart(a.crop((left, low + d, right, high + d)), b.crop((left, low, right, high)))
            if best is None or gap < best[0]:
                best = (gap, d)
        if best is None:
            self.notes.append(f'position {i}: nothing in common with the one before')
            return guess
        if best[0] > 6:
            self.notes.append(f'position {i}: the pixels differ by {best[0]:.1f}')
        return best[1]

    def elements(self):
        base = owner(self.base_tree, self.frame)[0]
        positions = [(t, owner(t, self.frame)[0], round(o / K)) for t, o in zip(self.trees, self.offsets)]
        return hotspots.long_elements(self.base_tree, base, [p for p in positions if p[1] is not None], self.row())

    # ---------- the picture ----------

    def clean(self, i, strict=True):
        """The rows of position i, in pixels of the screen, that nothing blurs or covers."""
        last = i == len(self.pictures) - 1
        top = self.top if i == 0 else self.tops[i] + (BLUR + 8 * self.menu if strict else 1)
        if last:
            bottom = self.bottom
        elif self.menu:
            bottom = self.bottom - (ROUND if strict else 2)
        elif self.tabs and self.bottom > 800:
            bottom = 752 if strict else 786
        else:
            bottom = self.bottom - ((40 if self.bottom > 860 else 12) if strict else 2)
        return top * K, bottom * K

    def seam(self, i):
        """The row of the strip where position i gives place to the next one."""
        for strict in (True, False):
            low = self.clean(i + 1, strict)[0] + self.offsets[i + 1] - self.top * K
            high = self.clean(i, strict)[1] + self.offsets[i] - self.top * K
            if high - low >= 2:
                break
        else:
            self.notes.append(f'a gap of {low - high} pixels after position {i}')
            return max(0, high)
        best = None
        for y in range(low, high, 2):
            mine, other = y - self.offsets[i] + self.top * K, y - self.offsets[i + 1] + self.top * K
            box = lambda r: (self.x * K, r, (self.x + self.w) * K, r + 2)
            row = self.pictures[i].crop(box(mine))
            gap = apart(row, self.pictures[i + 1].crop(box(other)))
            ink = sum(ImageStat.Stat(row).stddev)
            price = gap * 8 + ink + abs(y - (low + high) / 2) / 60
            if best is None or price < best[0]:
                best = (price, y, gap)
        if best[2] > 5:
            self.notes.append(f'the seam after position {i} differs by {best[2]:.1f}')
        return best[1]

    def picture(self):
        strip = Image.new('RGB', (self.w * K, self.height * K))
        cuts = [0] + [self.seam(i) for i in range(len(self.pictures) - 1)] + [self.offsets[-1] + (self.bottom - self.top) * K]
        for i, picture in enumerate(self.pictures):
            a, z = cuts[i], cuts[i + 1]
            if z <= a:
                continue
            y = a - self.offsets[i] + self.top * K
            strip.paste(picture.crop((self.x * K, y, (self.x + self.w) * K, y + z - a)), (0, a))
        end = cuts[-1]
        if end < strip.size[1]:
            strip.paste(strip.crop((0, end - 1, strip.size[0], end)).resize((strip.size[0], strip.size[1] - end)), (0, end))
        if self.tabs and self.bottom > 800:
            self.clear_tabs(strip)
        if self.menu:
            self.square(strip, ROUND)
            self.square(strip, ROUND, top=True)
        elif self.corner:
            self.fill_corner(strip)
        return strip

    def square(self, strip, size, top=False):
        """The rounded corners of a menu or of a sheet belong to its box, not to what scrolls in it."""
        for y in range(size * K) if top else range(strip.size[1] - size * K, strip.size[1]):
            for side, at in ((0, size * K), (strip.size[0] - size * K, strip.size[0] - size * K - 1)):
                strip.paste(strip.getpixel((at, y)), (side, y, side + size * K, y + 1))

    def fill_corner(self, strip):
        radius, height = self.corner, strip.size[1]
        for up in range(radius * K):
            h = up / K
            inset = radius if h < 3 else radius - (radius ** 2 - (radius - h) ** 2) ** .5
            wide, y = strip.size[0] // 2 if h < 3 else round((inset + 7) * K), height - 1 - up
            for side, at in ((0, wide), (strip.size[0] - wide, strip.size[0] - wide - 1)):
                strip.paste(strip.getpixel((at, min(y, height - 3 * K))), (side, y, side + wide, y + 1))

    def find_corner(self):
        """The round corners a sheet has at the bottom of the screen, in points."""
        if self.menu or self.tabs or self.bottom < self.screen[3] - 2:
            return 0
        last = self.pictures[-1]
        unlike = lambda y: max(abs(a - b) for a, b in zip(last.getpixel(((self.x + 2) * K, y)), last.getpixel(((self.x + 76) * K, y)))) > 14
        y = self.bottom * K - 2
        while y > (self.bottom - 76) * K and unlike(y):
            y -= 1
        seen = (self.bottom * K - y) // K + 1
        return round(seen + 2 * (seen + 13) ** .5) if seen > 8 else 0      # it starts 2 points from the side

    def clear_tabs(self, strip):
        """Under the last row of the content, where the tab bar is in the pictures: the page's own colour."""
        first = strip.size[1] - (self.bottom - 785) * K
        for y in range(first, strip.size[1]):
            row = strip.crop((0, y, strip.size[0], y + 1))
            left, right = row.getpixel((5, 0)), row.getpixel((row.size[0] - 8, 0))
            ends = Image.new('RGB', (2, 1))
            ends.putpixel((0, 0), left)
            ends.putpixel((1, 0), right)
            strip.paste(ends.resize((strip.size[0], 1), Image.BILINEAR), (0, y))

    def first_look(self, strip):
        """How far the strip is from the screen's own picture where that one shows it."""
        base = self.pictures[0]
        y0, y1 = self.top + 4, min(self.bottom, 740) - 8
        a = base.crop((self.x * K, y0 * K, (self.x + self.w) * K, y1 * K))
        return apart(a, strip.crop((0, (y0 - self.top) * K, strip.size[0], (y1 - self.top) * K)))

    def bar(self):
        """The tab bar with nothing under it: the last position's."""
        if not (self.tabs and self.bottom > 800):
            return None
        x, y, w, h = (n * K for n in PILL)
        return self.pictures[-1].crop((x, y, x + w, y + h))

    def row(self):
        return dict(file=self.code + '.long.jpg', x=self.x, w=self.w, top=self.top, bottom=self.bottom, height=self.height,
                    at=self.start, **({'round': ROUND} if self.menu else {'low': self.corner} if self.corner else {}), **({'tabs': self.code + '.tabs.jpg'} if self.tabs and self.bottom > 800 else {}))


class Sheet:
    """The positions of one sheet of the web pages, whose steps down are known."""

    def __init__(self, folder, code):
        here = os.path.join(folder, 'long', code)
        self.code, self.record, self.notes, self.start = code, read(os.path.join(here, 'scroll.json')), [], 0
        names = [os.path.join(folder, code)] + [os.path.join(here, str(n)) for n in range(1, len(self.record['downs']))]
        self.pictures = [Image.open(n + '.png').convert('RGB') for n in names]
        self.saved = [read(n + '.json') for n in names]
        self.screen = [0, 0] + self.saved[0]['size']
        self.k = self.pictures[0].size[0] / self.screen[2]
        self.x, self.top, self.w, self.high = self.record['box']
        self.height = self.record['downs'][-1] + self.high

    def picture(self):
        k = self.k
        strip = Image.new('RGB', (round(self.w * k), round(self.height * k)), 'white')
        for i, (picture, down) in enumerate(zip(self.pictures, self.record['downs'])):
            skip = self.record['radius'] + 12 if i else 0              # the corners of the sheet's box stay where they are
            part = picture.crop(tuple(round(n * k) for n in (self.x, self.top + skip, self.x + self.w, self.top + self.high)))
            place = round((down + skip) * k)
            if i:
                under = strip.crop((0, place, part.size[0], place + round(60 * k)))
                gap = apart(under, part.crop((0, 0) + under.size))
                if gap > 5:
                    self.notes.append(f'position {i}: the pixels differ by {gap:.1f}')
            strip.paste(part, (0, place))
        size = round((self.record['radius'] + 1) * k)
        for y in range(size):                                          # nor are they part of what scrolls
            for side, at in ((0, size), (strip.size[0] - size, strip.size[0] - size - 1)):
                strip.paste(strip.getpixel((at, y)), (side, y, side + size, y + 1))
        return strip

    def bar(self):
        return None

    def first_look(self, strip):
        edge = self.record['radius'] + 4
        box = [round(n * self.k) for n in (self.x, self.top + edge, self.x + self.w, self.top + self.high)]
        return apart(self.pictures[0].crop(box), strip.crop((0, round(edge * self.k), strip.size[0], round(self.high * self.k))))

    def elements(self):
        found, seen = [], set()
        for saved, down in zip(self.saved, self.record['downs']):
            for one in saved['els']:
                fixed = one['kind'] == 'dismiss' or not self.top <= one['y'] + one['h'] / 2 <= self.top + self.high
                if (fixed and down) or (one['id'], one['label']) in seen:
                    continue
                seen.add((one['id'], one['label']))
                found.append(one if fixed else dict(one, y=one['y'] + down - self.top, c=1))
        return dict(size=self.saved[0]['size'], els=found)

    def row(self):
        return dict(file=self.code + '.long.jpg', x=self.x, w=self.w, top=self.top, bottom=self.top + self.high, height=self.height,
                    at=0, **({'high': self.record['radius']} if self.record['radius'] else {}))


def of(folder, code):
    web = 'downs' in read(os.path.join(folder, 'long', code, 'scroll.json'))
    return (Sheet if web else Long)(folder, code)


def codes(folder):
    here = os.path.join(folder, 'long')
    return sorted(c for c in os.listdir(here) if os.path.exists(os.path.join(here, c, 'scroll.json'))) if os.path.isdir(here) else []
