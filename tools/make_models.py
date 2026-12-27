#!/usr/bin/env python3
"""Builds the garden models as OBJ files with painted vertex colours. Needs numpy.

Usage: python3 tools/make_models.py
"""
import pathlib
import numpy as np

OUT = pathlib.Path(__file__).resolve().parent.parent / "assets/models/garden"
rng = np.random.default_rng(5)


def rgb(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


class Model:
    def __init__(self):
        self.v, self.n, self.c, self.f, self.count = [], [], [], [], 0

    def add(self, v, n, c, f):
        self.v.append(v); self.n.append(n); self.c.append(np.clip(c, 0, 1)); self.f.append(f + self.count)
        self.count += len(v)

    def save(self, name):
        v, n, c, f = (np.concatenate(x) for x in (self.v, self.n, self.c, self.f))
        lines = ["v %.3f %.3f %.3f %.3f %.3f %.3f" % (*a, *b) for a, b in zip(v, c)]
        lines += ["vn %.2f %.2f %.2f" % tuple(a) for a in n]
        lines += ["f %d//%d %d//%d %d//%d" % (a, a, b, b, d, d) for a, b, d in f + 1]
        (OUT / (name + ".obj")).write_text("\n".join(lines) + "\n")
        print(name, len(f), "Dreiecke")


def icosphere(sub):
    t = (1 + 5 ** .5) / 2
    v = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t),
         (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    f = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6),
         (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10),
         (8, 6, 7), (9, 8, 1)]
    v = [np.array(x) / np.linalg.norm(x) for x in v]
    for _ in range(sub):
        mid, new = {}, []
        def m(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid:
                p = v[a] + v[b]; mid[k] = len(v); v.append(p / np.linalg.norm(p))
            return mid[k]
        for a, b, c in f:
            ab, bc, ca = m(a, b), m(b, c), m(c, a)
            new += [(a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)]
        f = new
    return np.array(v), np.array(f)


ICO = [icosphere(i) for i in range(4)]


def normals(v, f):
    n = np.zeros_like(v)
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    for i in range(3):
        np.add.at(n, f[:, i], fn)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)


# Godot and OBJ both use counter-clockwise faces here.
def blob(m, pos, r, low, high, sub=2, squash=(1, 1, 1), lump=.06, speckle=.05, y0=None, y1=None):
    """A bumpy ball, dark at the bottom and light on top."""
    u, f = ICO[sub]
    k = rng.normal(0, 3.2, (5, 3)); ph = rng.uniform(0, 6.3, 5)
    d = np.sin(u @ k.T + ph).sum(1) / 5 + rng.uniform(-.5, .5, len(u)) * .6
    v = u * (1 + lump * d)[:, None] * r * np.array(squash) + np.array(pos)
    n = normals(v, f)
    y0 = pos[1] - r if y0 is None else y0; y1 = pos[1] + r if y1 is None else y1
    t = np.clip((v[:, 1] - y0) / (y1 - y0), 0, 1) * .6 + np.clip(n[:, 1] * .5 + .5, 0, 1) * .4
    c = rgb(low) * (1 - t)[:, None] + rgb(high) * t[:, None]
    m.add(v, n, c + rng.normal(0, speckle, (len(v), 1)), f)


def tube(m, a, b, ra, rb, low, high=None, seg=10, caps=None):
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / np.linalg.norm(b - a)
    s = np.cross(d, [0, 0, 1] if abs(d[2]) < .9 else [1, 0, 0]); s /= np.linalg.norm(s); w = np.cross(d, s)
    an = np.arange(seg) * 2 * np.pi / seg
    ring = np.cos(an)[:, None] * s + np.sin(an)[:, None] * w
    v = np.concatenate([a + ring * ra, b + ring * rb]); n = np.concatenate([ring, ring])
    c = np.concatenate([np.tile(rgb(low), (seg, 1)), np.tile(rgb(high or low), (seg, 1))])
    c = c + np.tile(rng.normal(0, .025, (seg, 1)), (2, 1))
    f = []
    for i in range(seg):
        j = (i + 1) % seg; f += [(i, j, seg + i), (j, seg + j, seg + i)]
    m.add(v, n, c, np.array(f))
    for p, r, sign in ((a, ra, -1), (b, rb, 1)):
        col = rgb(caps or (low if sign < 0 else high or low))
        cv = np.concatenate([[p], p + ring * r]); cn = np.tile(d * sign, (seg + 1, 1))
        cc = np.concatenate([[col * .86], np.tile(col, (seg, 1))])
        cf = [(0, 1 + i, 1 + (i + 1) % seg)[::sign] for i in range(seg)]
        m.add(cv, cn, cc, np.array(cf))


def box(m, center, size, color, top=None):
    c, h = np.array(center, float), np.array(size, float) / 2
    for ax in range(3):
        for s in (-1, 1):
            n = np.zeros(3); n[ax] = s; u = np.roll(np.abs(n), 1); w = np.cross(n, u)
            v = np.array([c + h * (n + a * u + b * w) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
            col = rgb(top) if top and ax == 1 and s > 0 else rgb(color)
            shade = 1 - .16 * (v[:, 1] < c[1])[:, None]
            m.add(v, np.tile(n, (4, 1)), col * shade, np.array([(0, 1, 2), (0, 2, 3)]))


LEAF_LOW, LEAF_HIGH = "3b7f35", "a9cf4b"


def leaves(m, blobs, squash, count, size, low, high):
    """Scatters small leaves over the visible surface of some balls."""
    done = 0
    while done < count:
        p, r = blobs[rng.integers(len(blobs))]
        d = rng.normal(size=3); d[1] = d[1] * .8 + .35; d /= np.linalg.norm(d)
        at = np.array(p) + d * r * np.array(squash) * 1.02
        if any(np.linalg.norm((at - np.array(q)) / np.array(squash)) < o * .97 for q, o in blobs):
            continue
        done += 1
        side = np.cross(d, rng.normal(size=3)); side /= np.linalg.norm(side); up = np.cross(side, d)
        s = size * rng.uniform(.75, 1.25); tip = up * s + d * s * .45
        v = np.array([at - up * s * .7, at + side * s * .45 + d * s * .12, at + tip, at - side * s * .45 + d * s * .12])
        t = np.clip(d[1] * .5 + .5 + rng.uniform(-.25, .3), 0, 1)
        c = np.tile(rgb(low) * (1 - t) + rgb(high) * t, (4, 1)); c[2] *= 1.1
        f = np.array([(0, 1, 2), (0, 2, 3)])
        m.add(v, np.tile(d, (4, 1)), c, np.concatenate([f, f[:, ::-1]]))


def tree(name, layout, low, high, fruit=None, leaf=None):
    m = Model()
    tube(m, (0, .1, 0), (0, .95, 0), .34, .22, "7a4a2c", "a56c40")
    tube(m, (0, .95, 0), (0, 1.75, 0), .22, .17, "a56c40", "8a5631")
    top = max(p[1] + r for p, r in layout)
    for p, r in layout:
        blob(m, p, r, low, high, 2, (1, .88, 1), .1, .035, 1.2, top)
    leaves(m, layout, (1, .88, 1), 230, .135, low, high if fruit is None else leaf or high)
    if fruit:
        for p, r in layout:
            for _ in range(3):
                d = rng.normal(size=3); d[1] = abs(d[1]) * .6; d /= np.linalg.norm(d)
                blob(m, np.array(p) + d * r * np.array([1, .88, 1]), .11, *fruit, 1, lump=0, speckle=0)
    m.save(name)


OUT.mkdir(parents=True, exist_ok=True)
tree("tree_round", [((0, 2.45, 0), .95), ((.62, 2.05, .3), .62), ((-.6, 2.1, .32), .64), ((.1, 2.0, -.62), .62),
                    ((-.25, 3.05, -.1), .66), ((.4, 2.95, .1), .55)], LEAF_LOW, LEAF_HIGH)
tree("tree_blossom", [((0, 2.35, 0), .9), ((.6, 2.1, .3), .6), ((-.58, 2.15, .25), .62), ((.05, 2.05, -.6), .58),
                      ((0, 3.0, 0), .62)], "c9588c", "ffc9dc", ("ffe9f2", "ffffff"), "ffe3ee")
tree("tree_fruit", [((0, 2.4, 0), .92), ((.62, 2.1, .25), .6), ((-.6, 2.05, .3), .62), ((0, 2.1, -.6), .6),
                    ((.1, 3.0, 0), .62)], "4a8a35", "bcd653", ("e0681a", "ffab3a"), "d3e36a")

m = Model(); tube(m, (0, 0, 0), (0, .34, 0), .43, .33, "7a4a2c", "a56c40", 12)
tube(m, (0, .335, 0), (0, .36, 0), .28, .28, "f6d59a", caps="f9dfae", seg=12)
tube(m, (0, .355, 0), (0, .366, 0), .15, .15, "e0b377", caps="e9c289", seg=12); m.save("stump")

m = Model(); tube(m, (-.46, 0, 0), (.46, 0, 0), .165, .165, "a8683a", seg=10, caps="f9dfae")
tube(m, (-.2, 0, 0), (-.14, 0, 0), .172, .172, "8a5230", seg=10); tube(m, (.18, 0, 0), (.22, 0, 0), .172, .172, "8a5230", seg=10)
m.save("log")

for name, low, high in (("pink", "d64f8c", "ffb3d2"), ("blue", "4b78dd", "b4d4ff"), ("purple", "8a4fd0", "dcb6ff")):
    m = Model()
    blob(m, (0, .38, 0), .58, "356f33", "7fb347", 2, (1, .8, 1), .1, .03)
    leaves(m, [((0, .38, 0), .58)], (1, .8, 1), 40, .15, "4a8a3a", "a5cf58")
    for i in range(11):
        an = i * 2.4; el = .15 + .8 * i / 11
        d = np.array([np.cos(an) * np.cos(el * 1.5), np.sin(el * 1.5), np.sin(an) * np.cos(el * 1.5)])
        blob(m, np.array([0, .38, 0]) + d * np.array([.55, .46, .55]), .2, low, high, 1, lump=.16, speckle=.05)
    m.save("flowerbush_" + name)

m = Model(); blob(m, (0, .32, 0), .5, LEAF_LOW, LEAF_HIGH, 2, (1, .8, 1), .1, .035)
blob(m, (.38, .22, .1), .34, LEAF_LOW, LEAF_HIGH, 2, (1, .85, 1), .1, .035)
leaves(m, [((0, .32, 0), .5), ((.38, .22, .1), .34)], (1, .8, 1), 70, .13, LEAF_LOW, "c4e067"); m.save("bush")

m = Model(); balls = []
for x in np.linspace(-.72, .72, 5):
    for y in (.32, .74):
        balls.append(((x, y, rng.uniform(-.04, .04)), .4))
        blob(m, balls[-1][0], .4, "35702f", "93bf45", 1, (1, .85, .95), .1, .03, 0, 1.15)
leaves(m, balls, (1, .85, .95), 130, .13, "467f35", "b8d95c"); m.save("hedge")

m = Model(); blob(m, (0, .18, 0), .42, "8a93a6", "e4e8ee", 1, (1.1, .7, .9), .18, .02)
blob(m, (.38, .1, .16), .22, "8a93a6", "d9dee6", 1, (1, .75, 1), .16, .02); m.save("rock")


def leaf_blade(m, base, tip, width, low, high):
    b, t = np.array(base, float), np.array(tip, float); s = np.cross(t - b, [0, 0, 1]) + np.array([0, 0, .001])
    s = s / np.linalg.norm(s) * width; mid = (b + t) / 2 + np.array([0, .02, 0])
    v = np.array([b - s * .6, b + s * .6, mid + s, t, mid - s]); up = np.tile([0, 1, 0], (5, 1))
    c = np.array([rgb(low), rgb(low), (rgb(low) + rgb(high)) / 2, rgb(high), (rgb(low) + rgb(high)) / 2])
    f = np.array([(0, 1, 2), (0, 2, 4), (4, 2, 3)])
    m.add(v, up, c, np.concatenate([f, f[:, ::-1]]))


m = Model()
for i in range(7):
    a = i * 2.4; r = .1 + .03 * i
    leaf_blade(m, (np.cos(a) * .05, 0, np.sin(a) * .05), (np.cos(a) * r, .2 + .03 * (i % 3), np.sin(a) * r), .035, "5fb63f", "c2ec62")
m.save("grass")

for name, low, high in (("red", "d92f45", "ff7d7d"), ("yellow", "f2a81d", "ffe25e"), ("white", "e8dcea", "ffffff")):
    m = Model()
    for i in range(5):
        a = i * 2.4 + .4; r = .08 + .055 * i; h = .3 + .04 * (i % 3); x, z = np.cos(a) * r, np.sin(a) * r
        leaf_blade(m, (x, 0, z), (x + .09, h * .7, z + .02), .03, "3c9a3c", "8bd04e")
        tube(m, (x, 0, z), (x, h, z), .012, .012, "4aa53f", seg=4)
        blob(m, (x, h + .05, z), .075, low, high, 1, (1, 1.25, 1), 0, .02)
    m.save("tulips_" + name)

# Market stall. The merchant stands between the counter and the striped awning. Front is +Z.
m = Model()
box(m, (0, .42, .42), (2.7, .84, .6), "f4ead8")
for x in np.linspace(-1.2, 1.2, 7):
    box(m, (x, .42, .73), (.3, .7, .04), "ffffff" if round((x + 1.2) / .4) % 2 else "8fd0c4")
box(m, (0, .9, .42), (2.95, .13, .8), "c07a41", "d9975a")
for x in (-1.3, 1.3):
    for z in (-.55, -1.45):
        tube(m, (x, 0, z), (x, 2.6, z), .055, .055, "f7f2e8", seg=8)
N = 8
for i in range(N):
    col = "ee5a5a" if i % 2 else "fff4e0"
    x = -1.6 + 3.2 * (i + .5) / N; w = 3.2 / N
    pts = [(-.3, 2.45), (-.75, 2.75), (-1.65, 2.95)]
    for (z0, y0), (z1, y1) in zip(pts, pts[1:]):
        v = np.array([(x - w / 2, y0, z0), (x + w / 2, y0, z0), (x + w / 2, y1, z1), (x - w / 2, y1, z1)])
        n = np.cross(v[1] - v[0], v[3] - v[0]); n /= np.linalg.norm(n)
        f = np.array([(0, 1, 2), (0, 2, 3)])
        m.add(v, np.tile(n, (4, 1)), np.tile(rgb(col), (4, 1)), f)
        m.add(v - n * .02, np.tile(-n, (4, 1)), np.tile(rgb(col) * .75, (4, 1)), f[:, ::-1])
    an = np.linspace(np.pi, 2 * np.pi, 7)
    v = np.array([(x, 2.45, -.295)] + [(x + np.cos(a) * w / 2, 2.45 + np.sin(a) * .2, -.29) for a in an])
    f = np.array([(0, k, k + 1) for k in range(1, 7)])
    m.add(v, np.tile([0, .3, .95], (8, 1)), np.tile(rgb(col) * .95, (8, 1)), np.concatenate([f, f[:, ::-1]]))
m.save("stall")

m = Model()
for s in (-1, 1):
    box(m, (0, .2, s * .33), (1.0, .4, .06), "c98449", "e0a368"); box(m, (s * .47, .2, 0), (.06, .4, .6), "c98449", "e0a368")
box(m, (0, .05, 0), (.92, .08, .62), "7a4a2c"); m.save("crate")

# Smithy: a small house with a blue roof, chimney, forge and anvil. Front is +Z.
m = Model()
box(m, (0, .1, -.1), (2.9, .2, 2.1), "a9a3a0", "c9c3bd")
box(m, (0, 1.0, -.35), (2.4, 1.65, 1.35), "f3dfc0")
for x in (-1.2, 1.2):
    for z in (.33, -1.02):
        box(m, (x, 1.0, z), (.18, 1.7, .18), "9a5f38")
box(m, (0, 1.78, .34), (2.5, .16, .12), "9a5f38")
box(m, (-.55, .72, .34), (.62, 1.1, .08), "7a4526"); box(m, (-.34, .72, .39), (.07, .07, .05), "ffd257")
box(m, (.55, .78, .3), (.95, 1.0, .2), "8d8a92"); box(m, (.55, .7, .38), (.66, .66, .08), "4a2a26")
blob(m, (.55, .52, .4), .24, "ff5a1f", "ffd84a", 1, (1.2, .8, .4), .12, .03)
A, B, C = np.array([1.5, 1.72, .75]), np.array([1.5, 1.72, -1.45]), np.array([1.5, 2.75, -.35])
for (a, b) in ((A, C), (C, B)):
    for k in range(4):
        # Each row reaches under the next one, so no gap shows.
        p, q = a + (b - a) * k / 4, a + (b - a) * min(k + 1.35, 4) / 4
        lift = np.array([0, .05, 0]); left = np.array([-3.0, 0, 0])
        v = np.array([p + lift, q + lift * .2, q + lift * .2 + left, p + lift + left])
        n = np.cross(v[1] - v[0], v[3] - v[0]); n /= np.linalg.norm(n)
        col = rgb("3f7fd0" if k % 2 else "5a9be6")
        m.add(v, np.tile(n, (4, 1)), np.tile(col, (4, 1)), np.array([(0, 1, 2), (0, 2, 3)]))
        m.add(v, np.tile(-n, (4, 1)), np.tile(col * .6, (4, 1)), np.array([(0, 2, 1), (0, 3, 2)]))
for x, s in ((1.21, 1), (-1.21, -1)):
    v = np.array([(x, 1.72, .33), (x, 1.72, -1.03), (x, 2.68, -.35)])
    m.add(v, np.tile([s, 0, 0], (3, 1)), np.tile(rgb("f3dfc0"), (3, 1)), np.array([(0, 1, 2), (0, 2, 1)]))
box(m, (.8, 2.65, -.75), (.42, 1.2, .42), "a9a3a0"); box(m, (.8, 3.28, -.75), (.54, .14, .54), "87828a", "4a4650")
tube(m, (1.15, .2, .85), (1.15, .5, .85), .2, .17, "8a5530", seg=10)
box(m, (1.15, .6, .85), (.5, .2, .26), "6b7080", "9aa1b2"); box(m, (.82, .64, .85), (.22, .1, .16), "6b7080", "9aa1b2")
m.save("smithy")

m = Model(); tube(m, (0, 0, -.045), (0, 0, .045), .2, .2, "e59a12", seg=16, caps="ffcf3d")
tube(m, (0, 0, -.055), (0, 0, .055), .12, .12, "e59a12", seg=12, caps="ffe680"); m.save("coin")


# Where everything starts: a plain wooden table. Same counter height as the stall.
m = Model()
for k in range(4):
    box(m, (0, .92, .12 + k * .2), (2.5, .09, .19), "b57a45" if k % 2 else "a96f3c", "d9a466" if k % 2 else "cd9658")
for x in (-1.1, 1.1):
    for z in (.12, .72):
        tube(m, (x, 0, z), (x, .9, z), .07, .07, "8a5a33", "a06a3d", 8)
box(m, (0, .3, .42), (2.1, .08, .1), "8a5a33"); m.save("table")

# Garden props
m = Model(); layers = [((0, .75, 0), .62), ((0, 1.45, 0), .56), ((0, 2.15, 0), .45), ((0, 2.75, 0), .3)]
tube(m, (0, 0, 0), (0, .5, 0), .14, .12, "7a4a2c")
for p, r in layers:
    blob(m, p, r, "2f6b3a", "7fae52", 2, (1, 1.15, 1), .06, .03, 0, 3.1)
leaves(m, layers, (1, 1.15, 1), 120, .15, "3a7a40", "9cc462"); m.save("cypress")

m = Model()
for x in (-.7, 0, .7):
    box(m, (x, .36, 0), (.13, .72, .09), "f1ebdd", "ffffff")
    tube(m, (x, .7, 0), (x, .84, 0), .09, .01, "ffffff", seg=4)
for y in (.26, .54):
    box(m, (0, y, .02), (1.62, .1, .05), "e9e2d2", "ffffff")
m.save("fence")

m = Model(); tube(m, (0, 0, 0), (0, .16, 0), .2, .14, "3f4a5c", seg=10); tube(m, (0, .16, 0), (0, 2.1, 0), .055, .045, "4b586d", seg=8)
box(m, (0, 2.12, 0), (.34, .06, .34), "3f4a5c"); box(m, (0, 2.32, 0), (.25, .36, .25), "ffe9a0", "fff3c4")
for x in (-.13, .13):
    for z in (-.13, .13):
        box(m, (x, 2.32, z), (.035, .38, .035), "3f4a5c")
tube(m, (0, 2.5, 0), (0, 2.72, 0), .25, .03, "3f4a5c", "55637a", 4); m.save("lamp")

for name, lo, hi in (("pink", "d64f8c", "ffb3d2"), ("yellow", "eda21d", "ffe066"), ("red", "cf3444", "ff8a80")):
    m = Model(); tube(m, (0, 0, 0), (0, .42, 0), .27, .34, "a9673a", "c8834f", 12)
    tube(m, (0, .1, 0), (0, .15, 0), .3, .305, "5d6574", seg=12); tube(m, (0, .3, 0), (0, .35, 0), .335, .34, "5d6574", seg=12)
    blob(m, (0, .46, 0), .34, "3b7f35", "8fc04b", 1, (1, .55, 1), .1, .03)
    for k in range(9):
        a = k * 2.4; r = .08 + .028 * k
        blob(m, (np.cos(a) * r, .68 - r * .3, np.sin(a) * r), .115, lo, hi, 1, lump=.14, speckle=.04)
    m.save("barrel_" + name)

# Flower bed: soil with a wooden frame, plants stand on it one by one.
m = Model(); box(m, (0, .06, 0), (5.3, .12, 2.5), "6f4a30", "8a5d3c")
for z in (-1.3, 1.3):
    box(m, (0, .11, z), (5.6, .22, .14), "b57a45", "d9a466")
for x in (-2.73, 2.73):
    box(m, (x, .11, 0), (.14, .22, 2.6), "b57a45", "d9a466")
for z in (-.6, .6):
    for k in range(5):
        blob(m, (-2 + k, .1, z), .33, "5f3e28", "93643f", 1, (1, .3, 1), .1, .02)
m.save("flower_bed")
m = Model(); blob(m, (0, .1, 0), .2, "5f3e28", "93643f", 1, (1, .45, 1), .1, .02); m.save("soil")


def bloom(m, at, r, lo, hi):
    """A tulip head made of a ball and pointed petals."""
    blob(m, at, r, lo, hi, 1, (1, 1.2, 1), 0, .02)
    for k in range(5):
        a = k * 1.257; o = np.array([np.cos(a), 0, np.sin(a)]) * r * .62
        tube(m, np.array(at) + o + [0, .1 * r, 0], np.array(at) + o * 1.15 + [0, 1.55 * r, 0], r * .5, .004, hi, hi, 5)


for name, lo, hi in (("pink", "e0508c", "ff9cc4"), ("orange", "ee7a28", "ffbf5e")):
    m = Model()
    for i in range(6):
        a = i * 2.4 + .3; r = .06 + .038 * i; h = .48 + .07 * (i % 3); x, z = np.cos(a) * r, np.sin(a) * r
        leaf_blade(m, (x, 0, z), (x + np.cos(a) * .2, h * .75, z + np.sin(a) * .2), .055, "3f8a3a", "95c855")
        tube(m, (x, 0, z), (x * 1.3, h, z * 1.3), .018, .016, "5aa544", seg=5)
        bloom(m, (x * 1.3, h + .07, z * 1.3), .095, lo, hi)
    m.save("flower_" + name)

# Bouquet lying on its side along X
m = Model(); tube(m, (-.42, 0, 0), (.16, 0, 0), .05, .19, "f3ead9", "ffffff", 10, "7fb347")
tube(m, (-.2, 0, 0), (-.14, 0, 0), .115, .13, "e0508c", seg=10)
for k in range(7):
    a = k * 1.047; r = 0 if k == 6 else .13
    blob(m, (.25 + (.07 if k == 6 else 0), np.sin(a) * r, np.cos(a) * r), .1, "e0508c" if k % 2 else "ee7a28", "ffb0d0" if k % 2 else "ffcf7a", 1, lump=.1, speckle=.03)
m.save("bouquet")

m = Model(); tube(m, (0, 0, 0), (0, .05, 0), .92, .86, "d9a94f", "efc970", 20); tube(m, (0, .05, 0), (0, .42, 0), .57, .46, "e3b75c", "f3d283", 16)
tube(m, (0, .06, 0), (0, .17, 0), .585, .56, "d8473f", seg=16); m.save("straw_hat")
