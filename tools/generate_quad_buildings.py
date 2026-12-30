#!/usr/bin/env python3
"""Draws the Hemington's Quad building sprites.

Usage: python3 tools/generate_quad_buildings.py   (requires Pillow)

Every pixel is original and computed here. The sprites use the Quad's top-down
three-quarter projection: south walls face the viewer, roofs recede upward, and
light falls from the upper left. All coordinates are Quad map pixels, so a wall
at y=272 lines up with tile row 17. Output is deterministic.
"""

import math
from pathlib import Path

from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "knight/assets/sprites/quad_buildings"
MAP_W, MAP_H = 768, 480


def rgb(value):
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4)) + (255,)


# Ramps run light to dark. The outline, moss, and tile tones match the tilesets.
INK = rgb("141b1b")
STONE = [rgb(c) for c in ("ece6d6", "d3cab8", "b5aca0", "8f8a88", "686672", "474857")]
SLATE = [rgb(c) for c in ("b4cbd8", "86a6bf", "6484a6", "4a6488", "36496a", "27334d")]
CLAY = [rgb(c) for c in ("ffc587", "f39a5a", "dc7142", "b2543a", "843f34", "5c2f2d")]
WOOD = [rgb(c) for c in ("e6ae6c", "c08048", "8f5836", "623a2b", "40282a")]
MOSS = [rgb(c) for c in ("c3cf4e", "adbc3a", "74a334", "4a7f4b", "345a52")]
GLASS = [rgb(c) for c in ("7fa3b8", "3f5878", "26344f", "1a2338")]
CRIMSON = [rgb(c) for c in ("d8574c", "a93440", "742539")]
GOLD = [rgb(c) for c in ("ffe08a", "eab24a", "a86f34")]


def noise(*key):
    value = 2166136261
    for part in key:
        value = ((value ^ (int(part) & 0xFFFFFFFF)) * 16777619) & 0xFFFFFFFF
        value ^= value >> 13
    return (value * 2654435761 & 0xFFFFFFFF) / 2**32


def smooth_noise(x, y, scale, seed):
    gx, gy = x / scale, y / scale
    ix, iy = math.floor(gx), math.floor(gy)
    fx, fy = gx - ix, gy - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    top = noise(ix, iy, seed) * (1 - fx) + noise(ix + 1, iy, seed) * fx
    low = noise(ix, iy + 1, seed) * (1 - fx) + noise(ix + 1, iy + 1, seed) * fx
    return top * (1 - fy) + low * fy


def tone(ramp, level):
    return ramp[max(0, min(len(ramp) - 1, int(level)))]


class Canvas:
    """A map-sized layer. Pieces are drawn on their own layer, then outlined."""

    def __init__(self):
        self.image = Image.new("RGBA", (MAP_W, MAP_H))
        self.px = self.image.load()

    def put(self, x, y, color):
        if 0 <= x < MAP_W and 0 <= y < MAP_H:
            self.px[x, y] = color

    def solid(self, x, y):
        return 0 <= x < MAP_W and 0 <= y < MAP_H and self.px[x, y][3] > 0

    def rect(self, x0, y0, x1, y1, color):
        for y in range(y0, y1):
            for x in range(x0, x1):
                self.put(x, y, color)

    def outline(self):
        x0, y0, x1, y1 = self.image.getbbox()
        edge = [
            (x, y)
            for y in range(y0 - 1, y1 + 1)
            for x in range(x0 - 1, x1 + 1)
            if not self.solid(x, y)
            and any(self.solid(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        ]
        for x, y in edge:
            self.put(x, y, INK)

    def add(self, piece, outline=True):
        if outline:
            piece.outline()
        self.image.alpha_composite(piece.image)
        self.px = self.image.load()

    def shade(self, x0, y0, x1, y1, amount=0.74):
        for y in range(y0, y1):
            for x in range(x0, x1):
                if self.solid(x, y):
                    r, g, b, a = self.px[x, y]
                    self.put(x, y, (int(r * amount), int(g * amount), int(b * (amount + 0.06)), a))

    def save(self, name):
        box = self.image.getbbox()
        self.image.crop(box).save(OUT / f"{name}.png", optimize=True)
        print(f"{name}.png origin={box[:2]} size={(box[2] - box[0], box[3] - box[1])}")


# --- Materials -------------------------------------------------------------


def masonry(u, v, level, seed=0):
    """Coursed ashlar: mostly flat blocks, with a few light or dark accents."""
    course = v // 6
    shift = int(noise(course, seed) * 12)
    block = (u + shift) // 12
    if v % 6 == 5 or (u + shift) % 12 == 11:
        return tone(STONE, level + 1)
    accent = noise(block, course, seed + 7)
    if accent > 0.88:
        level += 1
    elif accent < 0.14 and level > 0:
        level -= 1
    return tone(STONE, level)


def shingle(along, down, level, ramp, seed=0):
    """Rows of tiles; `down` runs from ridge to eave and `along` follows the ridge."""
    row = down // 5
    offset = 4 * (row % 2)
    tile = (along + offset) // 8
    if down % 5 == 4:
        return tone(ramp, level + 1)
    if (along + offset) % 8 == 7 and down % 5 >= 2:
        return tone(ramp, level + 1)
    accent = noise(tile, row, seed + 31)
    if accent > 0.9:
        level += 1
    elif accent < 0.12:
        level -= 1
    return tone(ramp, level)


def mossy(x, y, seed, amount):
    return smooth_noise(x, y, 9, seed) + noise(x // 2, y // 2, seed) * 0.12 > 1 - amount


def moss_color(x, y, seed):
    return MOSS[1 if noise(x // 2, y // 2, seed + 3) < 0.55 else 2]


# --- Pieces ----------------------------------------------------------------


def wall(target, x0, top, x1, base, level=1, seed=0, eave=True):
    cv = Canvas()
    for y in range(top, base):
        for x in range(x0, x1):
            lv = level
            if eave and y < top + 4:
                lv += 1
            cv.put(x, y, masonry(x - x0, base - 1 - y, lv, seed))
    # Projecting plinth keeps the wall planted on the ground.
    cv.rect(x0, base - 7, x1, base - 6, STONE[0])
    cv.rect(x0, base - 1, x1, base, STONE[4])
    target.add(cv)


def string_course(cv, x0, x1, y):
    cv.rect(x0, y, x1, y + 1, STONE[0])
    cv.rect(x0, y + 1, x1, y + 2, STONE[1])
    cv.rect(x0, y + 2, x1, y + 3, STONE[4])


def buttress(cv, x, top, base):
    piece = Canvas()
    for y in range(top, base):
        half = 3 if y < top + 14 else 4
        for dx in range(-half, half):
            level = 0 if dx < -half + 2 else (3 if dx >= half - 2 else 1)
            piece.put(x + dx, y, masonry(dx + 9, base - y, level, x))
    piece.rect(x - 3, top, x + 3, top + 2, STONE[0])
    piece.rect(x - 4, top + 14, x + 4, top + 16, STONE[0])
    cv.shade(x + 4, top + 2, x + 7, base)
    cv.add(piece)


def arch_inside(dx, y, top, half):
    """True inside a pointed arch whose apex is at `top`."""
    rise = y - top
    if rise < 0:
        return False
    if rise >= half * 1.3:
        return abs(dx) <= half
    return abs(dx) <= half * math.sqrt(max(0.0, 1 - (1 - rise / (half * 1.3)) ** 2))


def arch_window(cv, cx, top, bottom, half=3):
    for y in range(top - 3, bottom + 1):
        for x in range(cx - half - 2, cx + half + 3):
            dx = x - cx
            if arch_inside(dx, y, top - 2, half + 2):
                cv.put(x, y, STONE[0] if dx < half else STONE[2])
    for y in range(top, bottom):
        for x in range(cx - half, cx + half + 1):
            dx = x - cx
            if arch_inside(dx, y, top, half):
                color = GLASS[2]
                if dx == 0 or (y - top) % 6 == 5:
                    color = INK
                elif dx < 0 and (y - top) % 6 < 2:
                    color = GLASS[0]
                elif dx < 0:
                    color = GLASS[1]
                cv.put(x, y, color)
    cv.rect(cx - half - 2, bottom, cx + half + 3, bottom + 1, STONE[0])
    cv.rect(cx - half - 2, bottom + 1, cx + half + 3, bottom + 2, STONE[4])


def arch_door(cv, cx, top, base, half, open_dark=False, double=False):
    for y in range(top - 4, base):
        for x in range(cx - half - 4, cx + half + 5):
            dx = x - cx
            if arch_inside(dx, y, top - 4, half + 4):
                joint = (y - top) % 6 == 5
                cv.put(x, y, STONE[3] if joint else (STONE[0] if dx < half else STONE[2]))
    for y in range(top - 1, base):
        for x in range(cx - half - 1, cx + half + 2):
            if arch_inside(x - cx, y, top - 1, half + 1):
                cv.put(x, y, INK)
    for y in range(top, base):
        for x in range(cx - half, cx + half + 1):
            dx = x - cx
            if not arch_inside(dx, y, top, half):
                continue
            if open_dark:
                deep = y - top < (base - top) * 0.6
                cv.put(x, y, GLASS[3] if deep else rgb("2b2b38"))
                continue
            level = 1 if dx < 0 else 2
            if (dx + half) % 4 == 3:
                level += 1
            if y < top + 5:
                level += 1
            color = tone(WOOD, level)
            if (base - y) in (7, 8) or (y - top) in (int(half * 1.3) + 1, int(half * 1.3) + 2):
                color = STONE[5]
            if double and dx == 0:
                color = INK
            cv.put(x, y, color)
    if not open_dark:
        for hx in ((cx - 2, cx + 2) if double else (cx + half - 2,)):
            cv.rect(hx, base - 13, hx + 1, base - 11, GOLD[0])
    cv.rect(cx - half - 3, base - 2, cx + half + 4, base - 1, STONE[0])
    cv.rect(cx - half - 3, base - 1, cx + half + 4, base, STONE[2])


def battlements(cv, x0, x1, y, seed=0, broken=0.0):
    """Merlons rising from a parapet whose walk is at `y`."""
    piece = Canvas()
    piece.rect(x0, y, x1, y + 4, STONE[1])
    piece.rect(x0, y + 4, x1, y + 5, STONE[4])
    x = x0
    index = 0
    while x + 6 <= x1 + 1:
        height = 7
        if noise(index, seed, 91) < broken:
            height = int(noise(index, seed, 92) * 4)
        end = min(x + 6, x1)
        piece.rect(x, y - height, end, y, STONE[1])
        if height:
            piece.rect(x, y - height, end, y - height + 2, STONE[0])
            piece.rect(end - 1, y - height + 2, end, y, STONE[3])
        x += 10
        index += 1
    cv.add(piece)


def tower_body(cv, cx, top, base, r, seed=0, ragged=False, level=0):
    piece = Canvas()
    depth = r * 0.32
    for dx in range(-r, r + 1):
        n = dx / (r + 0.5)
        curve = depth * math.sqrt(1 - n * n)
        around = int((r + 0.5) * math.asin(n) * 1.15) + 60
        light = 1 if n < -0.8 else 0 if n < -0.15 else 1 if n < 0.35 else 2 if n < 0.72 else 3
        start = top + int(noise(dx // 3, seed, 55) * 9) if ragged else top
        bottom = int(round(base - depth + curve))
        for y in range(start, bottom):
            v = int(bottom - 1 - y)
            piece.put(cx + dx, y, masonry(around, v, light + level, seed))
        piece.put(cx + dx, bottom - 1, STONE[4])
        piece.put(cx + dx, bottom - 7, tone(STONE, light + level - 1))
    cv.add(piece)


def tower_cap(cv, cx, rim, r, height, ramp=SLATE, flag=False, seed=0):
    """Corbelled collar and a conical roof whose front lip dips toward the viewer."""
    collar = Canvas()
    for dx in range(-r - 1, r + 2):
        n = dx / (r + 1.5)
        dip = r * 0.32 * math.sqrt(1 - n * n)
        for k in range(7):
            level = 0 if n < 0 else 1 if n < 0.5 else 2
            if k >= 4:
                level += 3 if (dx + 100) % 4 < 2 else 1
            elif k < 2:
                level += 2
            collar.put(cx + dx, int(rim + dip) + k, tone(STONE, level))
    cv.add(collar)
    cone = Canvas()
    reach = r + 4
    apex = rim - height
    for dx in range(-reach, reach + 1):
        n = dx / (reach + 0.5)
        lip = rim + reach * 0.32 * math.sqrt(1 - n * n)
        for y in range(apex, int(round(lip)) + 1):
            t = (y - apex) / (height + reach * 0.32)
            half = max(0.6, reach * min(1.0, t * 1.06))
            if abs(dx) > half:
                continue
            m = dx / (half + 0.5)
            light = 1 if m < -0.65 else 0 if m < -0.3 else 1 if m < 0.1 else 2 if m < 0.55 else 3
            arc = int(y - apex - half * 0.32 * math.sqrt(max(0.0, 1 - m * m)) + 40)
            around = int(math.asin(max(-1, min(1, m))) * 13) + 80
            cone.put(cx + dx, y, shingle(around, arc, light + 1, ramp, seed))
    cv.add(cone)
    top = Canvas()
    top.rect(cx, apex - 5, cx + 1, apex + 1, GOLD[1])
    top.rect(cx - 1, apex - 3, cx + 2, apex - 1, GOLD[0])
    if flag:
        top.rect(cx, apex - 15, cx + 1, apex - 4, WOOD[2])
        for i in range(11):
            wave = 1 if 3 < i < 8 else 0
            for k in range(6 - (i > 8)):
                top.put(cx + 1 + i, apex - 15 + wave + k, CRIMSON[0 if k < 2 else 1])
    cv.add(top)


def slit(cv, cx, top, height=9):
    cv.rect(cx - 2, top - 1, cx + 2, top + height + 1, STONE[0])
    cv.rect(cx - 1, top, cx + 1, top + height, INK)


def roof_ns(cv, x0, x1, eave_y, rise, depth, ramp, seed=0, moss=0.0):
    """Gabled roof whose ridge runs north, away from the viewer."""
    piece = Canvas()
    mid = (x0 + x1) // 2
    half = mid - x0
    for x in range(x0 - 4, x1 + 4):
        off = abs(x + 0.5 - mid)
        front = eave_y - rise * (1 - off / half)
        left = x < mid
        for y in range(int(front - depth), int(front) + 1):
            along = int(y + rise * (1 - off / half)) + 400
            level = 1 if left else 3
            color = shingle(along, int(off), level, ramp, seed)
            if off < 2:
                color = tone(ramp, 0 if left else 2)
            elif off > half + 1:
                color = tone(ramp, level + 2)
            elif moss and mossy(x, y, seed, moss * (1.25 if not left else 1)):
                color = moss_color(x, y, seed) if left else MOSS[2 if noise(x // 2, y // 2) < 0.6 else 3]
            piece.put(x, y, color)
    cv.add(piece)


def gable_front(cv, x0, x1, eave_y, rise, seed=0, timber=False):
    """Triangular south gable with a raised stone coping."""
    piece = Canvas()
    mid = (x0 + x1) // 2
    half = mid - x0
    for x in range(x0, x1):
        off = abs(x + 0.5 - mid)
        for y in range(int(eave_y - rise * (1 - off / half)), eave_y):
            piece.put(x, y, masonry(x - x0, eave_y + 599 - y, 1, seed))
    if timber:
        for x in range(x0, x1):
            off = abs(x + 0.5 - mid)
            for y in range(int(eave_y - rise * (1 - off / half)), eave_y):
                plaster = rgb("f1ece2") if x < mid else rgb("e0d3bd")
                lean = min(abs(off - (eave_y - y) * 0.8 - 6), 99)
                beam = (x - mid) % 18 in (0, 1, 17) or y > eave_y - 4 or lean < 1.3
                piece.put(x, y, WOOD[2] if beam else plaster)
    cv.add(piece)
    coping = Canvas()
    for x in range(x0 - 4, x1 + 4):
        off = abs(x + 0.5 - mid)
        y = int(eave_y - rise * (1 - off / half))
        for k in range(-3, 3):
            ramp = WOOD if timber else STONE
            level = (0 if k < -1 else 1 if k < 2 else 3) + (x >= mid)
            coping.put(x, y + k, tone(ramp, level))
    cv.add(coping)
    for x in range(x0, x1):
        off = abs(x + 0.5 - mid)
        y = int(eave_y - rise * (1 - off / half)) + 4
        if y + 3 < eave_y:
            cv.shade(x, y, x + 1, y + 3, 0.78)


def roof_ew(cv, x0, x1, ridge_y, eave_y, ramp, seed=0, moss=0.0):
    """Gabled roof whose ridge runs east-west: a sliver of north slope, then the south slope."""
    piece = Canvas()
    for y in range(ridge_y - 7, eave_y + 3):
        for x in range(x0, x1):
            if y < ridge_y:
                color = shingle(x, y - ridge_y + 50, 3, ramp, seed)
            elif y < ridge_y + 2:
                color = tone(ramp, 0)
            elif y >= eave_y + 1:
                color = tone(ramp, 4)
            else:
                color = shingle(x, y - ridge_y, 1 if y < (ridge_y + eave_y) // 2 else 2, ramp, seed)
                if moss and mossy(x, y, seed, moss):
                    color = moss_color(x, y, seed)
            piece.put(x, y, color)
    cv.add(piece)


def dormer(cv, cx, base, ramp, dark=False):
    piece = Canvas()
    for dx in range(-7, 8):
        top = base - 17 + abs(dx)
        for y in range(top - 9 + abs(dx) // 2, top + 3):
            piece.put(cx + dx, y, tone(ramp, (0 if dx < 0 else 3) + (y > top)))
        if abs(dx) <= 5:
            for y in range(top + 3, base):
                piece.put(cx + dx, y, STONE[1 if dx < 3 else 2])
    piece.rect(cx - 2, base - 9, cx + 3, base - 2, INK)
    piece.rect(cx - 2, base - 9, cx, base - 6, GLASS[0])
    piece.rect(cx - 2, base - 6, cx, base - 2, GLASS[1])
    piece.rect(cx - 3, base - 2, cx + 4, base - 1, STONE[0])
    cv.shade(cx + 7, base - 9, cx + 11, base + 1)
    cv.add(piece)


def chimney(cv, x, base, height):
    piece = Canvas()
    for y in range(base - height, base):
        for dx in range(10):
            piece.put(x + dx, y, masonry(dx + 3, base - y, 0 if dx < 5 else 2, x))
    piece.rect(x - 1, base - height - 3, x + 11, base - height + 1, STONE[1])
    piece.rect(x - 1, base - height - 5, x + 11, base - height - 3, STONE[0])
    piece.rect(x + 2, base - height - 5, x + 8, base - height - 3, INK)
    cv.shade(x + 11, base - height + 8, x + 15, base)
    cv.add(piece)


def banner(cv, cx, top, length):
    piece = Canvas()
    for y in range(length):
        for dx in range(-4, 5):
            if y > length - 5 and abs(dx) < y - (length - 5):
                continue
            piece.put(cx + dx, top + y, CRIMSON[0 if dx < 1 else 1])
    piece.rect(cx - 5, top - 1, cx + 6, top + 1, GOLD[1])
    # Shield device.
    piece.rect(cx - 2, top + 6, cx + 3, top + 10, GOLD[0])
    piece.rect(cx - 1, top + 10, cx + 2, top + 12, GOLD[1])
    cv.add(piece)


def rose_window(cv, cx, cy, r):
    for y in range(cy - r - 2, cy + r + 3):
        for x in range(cx - r - 2, cx + r + 3):
            d = math.hypot(x - cx, y - cy)
            if d <= r + 2:
                cv.put(x, y, STONE[0] if x + y < cx + cy + 4 else STONE[2])
            if d <= r:
                spoke = int((math.atan2(y - cy, x - cx) + math.pi) / (math.pi / 4)) % 2
                color = GLASS[0] if spoke else GLASS[1]
                if d > r - 1 or 2.4 < d < 3.4:
                    color = INK
                elif d <= 2.4:
                    color = GOLD[0]
                cv.put(x, y, color)


def ivy(cv, x0, x1, top, base, seed):
    """Climbing growth that thickens near the ground; only sticks to drawn pixels."""
    for y in range(top, base):
        for x in range(x0, x1):
            climb = (y - top) / (base - top)
            if cv.solid(x, y) and smooth_noise(x, y, 6, seed) < climb * 0.62:
                pick = noise(x // 2, y // 2, seed)
                cv.put(x, y, MOSS[1 if pick < 0.3 else 2 if pick < 0.72 else 3])


# --- Buildings -------------------------------------------------------------


def main_hall():
    cv = Canvas()
    # North corner towers stand behind the great hall roof.
    for cx, seed in ((468, 1), (572, 2)):
        tower_body(cv, cx, 66, 150, 12, seed, level=1 if cx > 520 else 0)
        slit(cv, cx - 5 if cx < 520 else cx + 5, 92)
        tower_cap(cv, cx, 64, 12, 30, seed=seed)

    # East wing.
    wall(cv, 572, 218, 672, 272, seed=3)
    string_course(cv, 572, 672, 243)
    for cx in (591, 615, 639):
        arch_window(cv, cx, 225, 239)
        arch_window(cv, cx, 249, 262)
    for x in (603, 627, 651):
        buttress(cv, x, 226, 272)
    roof_ew(cv, 572, 676, 180, 217, SLATE, seed=4, moss=0.18)
    for cx in (603, 639):
        dormer(cv, cx, 208, SLATE)
    ivy(cv, 578, 600, 236, 270, 8)

    # Yard tower with the door to the training yard.
    cv.shade(655, 200, 664, 272)
    tower_body(cv, 680, 180, 277, 17, seed=5)
    slit(cv, 676, 200)
    arch_door(cv, 680, 251, 276, 7)
    tower_cap(cv, 680, 178, 17, 38, flag=True, seed=6)
    slit(cv, 684, 224)

    # Great hall: long roof running north from a tall gable.
    wall(cv, 464, 212, 576, 272, seed=9, eave=False)
    roof_ns(cv, 464, 576, 212, 46, 122, SLATE, seed=10, moss=0.15)
    for cx, base in ((490, 118), (490, 158), (550, 118), (550, 158)):
        dormer(cv, cx, base, SLATE)
    gable_front(cv, 464, 576, 212, 46, seed=9)
    rose_window(cv, 520, 189, 9)

    # Bell turret riding the ridge.
    turret = Canvas()
    turret.rect(511, 88, 530, 112, STONE[1])
    turret.rect(524, 88, 530, 112, STONE[3])
    turret.rect(511, 108, 530, 110, STONE[0])
    cv.shade(531, 94, 541, 114)
    cv.add(turret)
    arch_window(cv, 520, 95, 106, 3)
    tower_cap(cv, 520, 82, 9, 28, seed=11)

    # Gatehouse: battlemented front between twin round towers.
    wall(cv, 496, 216, 545, 276, seed=12, eave=False, level=0)
    battlements(cv, 496, 545, 214, seed=1)
    arch_door(cv, 520, 238, 276, 12, double=True)
    for cx, seed in ((482, 13), (558, 14)):
        cv.shade(cx + 16, 196, cx + 21, 270)
        tower_body(cv, cx, 184, 278, 15, seed)
        slit(cv, cx, 206)
        banner(cv, cx, 226, 26)
        tower_cap(cv, cx, 180, 15, 36, seed=seed, flag=cx < 520)
    ivy(cv, 566, 576, 240, 276, 21)
    cv.save("main_hall")


def main_hall_porch():
    cv = Canvas()
    wall(cv, 426, 174, 466, 208, seed=20, eave=False)
    roof_ns(cv, 426, 466, 174, 18, 22, SLATE, seed=21, moss=0.18)
    gable_front(cv, 426, 466, 174, 18, seed=20)
    arch_door(cv, 446, 182, 208, 7)
    ivy(cv, 426, 435, 180, 207, 22)
    cv.save("main_hall_porch")


def dormitory():
    cv = Canvas()
    wall(cv, 112, 172, 216, 224, seed=30, eave=False)
    roof_ns(cv, 112, 216, 172, 44, 92, CLAY, seed=31, moss=0.12)
    for base in (84, 114, 144):
        dormer(cv, 136, base, CLAY)
        dormer(cv, 192, base, CLAY)
    chimney(cv, 146, 78, 30)
    chimney(cv, 176, 116, 34)
    gable_front(cv, 112, 216, 172, 44, seed=30, timber=True)
    arch_window(cv, 164, 146, 162, 4)
    # Jetty beam between the timbered gable and the stone ground floor.
    cv.rect(110, 171, 218, 174, WOOD[1])
    cv.rect(110, 174, 218, 175, WOOD[3])
    for x in range(114, 216, 9):
        cv.rect(x, 175, x + 3, 178, WOOD[2])
    cv.shade(112, 178, 216, 181, 0.82)
    for cx in (124, 164, 206):
        arch_window(cv, cx, 188, 204)
    # Dormitory door and the broad kitchen door under a striped awning.
    arch_door(cv, 144, 192, 224, 8)
    arch_door(cv, 185, 196, 224, 9, double=True)
    awning = Canvas()
    for y in range(9):
        for x in range(171 - y // 3, 200 + y // 3):
            stripe = ((x - 171) // 5) % 2
            color = CRIMSON[0 if y < 5 else 1] if stripe else rgb("f1ece2" if y < 5 else "c8adbc")
            awning.put(x, 184 + y, color)
    cv.shade(171, 194, 200, 197)
    cv.add(awning)
    ivy(cv, 112, 121, 184, 223, 33)
    cv.save("dormitory")


def dormitory_wing():
    cv = Canvas()
    wall(cv, 212, 124, 256, 160, seed=40)
    roof_ew(cv, 212, 260, 90, 123, CLAY, seed=41, moss=0.12)
    coping = Canvas()
    for y in range(84, 126):
        coping.rect(257, y, 261, y + 1, WOOD[1 if y < 90 else 2])
    cv.add(coping)
    arch_window(cv, 246, 135, 149)
    arch_door(cv, 229, 134, 160, 7)
    cv.save("dormitory_wing")


def admin_hall():
    cv = Canvas()
    x0, x1, base, front, back = 290, 354, 448, 394, 358
    # Collapsed roof: weeds and fallen beams on an open floor behind the parapet.
    floor = Canvas()
    for y in range(back, front + 2):
        for x in range(x0, x1):
            if x < x0 + 5 or x >= x1 - 5 or y < back + 5:
                color = masonry(x, y, 0 if x < x1 - 5 else 2, 50)
            elif y < back + 10:
                color = STONE[5]
            else:
                color = MOSS[1 if noise(x // 3, y // 2, 51) < 0.55 else 2]
                if smooth_noise(x, y, 11, 52) > 0.6:
                    color = tone(STONE, 3 + (noise(x // 4, y // 3, 53) > 0.6))
                hole = ((x - 334) / 13) ** 2 + ((y - 381) / 9) ** 2 + noise(x // 2, y // 2, 54) * 0.35
                if hole < 1:
                    color = GLASS[3]
                elif hole < 1.3:
                    color = STONE[4]
            floor.put(x, y, color)
    cv.add(floor)
    battlements(cv, x0, x1, back + 1, seed=5, broken=0.45)
    for i in range(30):
        cv.rect(318 + i, 389 - i // 2, 319 + i, 392 - i // 2, WOOD[2 if i % 7 else 3])

    wall(cv, x0, front, x1, base, seed=55, eave=False, level=2)
    battlements(cv, x0, x1, front, seed=8, broken=0.5)
    # Cracks climb out of the doorway arch.
    for start_x, start_y, lean, length in ((332, 420, 1, 20), (346, 446, -1, 16), (310, 402, 1, 12)):
        x = start_x
        for i in range(length):
            cv.put(x, start_y - i, INK)
            if i % 3 == 0:
                cv.put(x - 1, start_y - i, STONE[4])
            x += lean if noise(i, start_x, 56) > 0.45 else 0
    arch_window(cv, 342, 409, 424)
    for i in range(13):
        cv.rect(336 + i, 412 + i // 2, 337 + i, 415 + i // 2, WOOD[1])
        cv.rect(336 + i, 422 - i // 3, 337 + i, 425 - i // 3, WOOD[2])
    # The front door is gone; only the bent top hinge remains.
    arch_door(cv, 322, 418, base, 9, open_dark=True)
    cv.rect(313, 429, 317, 431, GOLD[2])

    # Broken corner turret that lost its cap.
    cv.shade(304, 402, 309, 446)
    tower_body(cv, 292, 376, 451, 12, seed=57, ragged=True, level=1)
    slit(cv, 291, 402)
    ivy(cv, 280, 305, 396, 451, 58)
    ivy(cv, 334, 354, 412, 448, 59)
    cv.save("admin_hall")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    main_hall()
    main_hall_porch()
    dormitory()
    dormitory_wing()
    admin_hall()
