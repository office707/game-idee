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


LEAF_LOW, LEAF_HIGH = "2f8f3a", "a4dc4a"


def tree(name, layout, low, high, fruit=None):
    m = Model()
    tube(m, (0, .1, 0), (0, .95, 0), .34, .22, "7a4a2c", "a56c40")
    tube(m, (0, .95, 0), (0, 1.75, 0), .22, .17, "a56c40", "8a5631")
    top = max(p[1] + r for p, r in layout)
    for p, r in layout:
        blob(m, p, r, low, high, 2, (1, .88, 1), .1, .035, 1.2, top)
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
                      ((0, 3.0, 0), .62)], "d0568f", "ffc4dc", ("ffe9f2", "ffffff"))
tree("tree_fruit", [((0, 2.4, 0), .92), ((.62, 2.1, .25), .6), ((-.6, 2.05, .3), .62), ((0, 2.1, -.6), .6),
                    ((.1, 3.0, 0), .62)], "3c9a3c", "b7e04f", ("e08a1a", "ffc23a"))

m = Model(); tube(m, (0, 0, 0), (0, .34, 0), .43, .33, "7a4a2c", "a56c40", 12)
tube(m, (0, .335, 0), (0, .36, 0), .28, .28, "f6d59a", caps="f9dfae", seg=12)
tube(m, (0, .355, 0), (0, .366, 0), .15, .15, "e0b377", caps="e9c289", seg=12); m.save("stump")

m = Model(); tube(m, (-.46, 0, 0), (.46, 0, 0), .165, .165, "a8683a", seg=10, caps="f9dfae")
tube(m, (-.2, 0, 0), (-.14, 0, 0), .172, .172, "8a5230", seg=10); tube(m, (.18, 0, 0), (.22, 0, 0), .172, .172, "8a5230", seg=10)
m.save("log")

for name, low, high in (("pink", "d64f8c", "ffb3d2"), ("blue", "4b78dd", "b4d4ff"), ("purple", "8a4fd0", "dcb6ff")):
    m = Model()
    blob(m, (0, .38, 0), .58, "2c7f38", "6cc048", 2, (1, .8, 1), .1, .03)
    for i in range(11):
        an = i * 2.4; el = .15 + .8 * i / 11
        d = np.array([np.cos(an) * np.cos(el * 1.5), np.sin(el * 1.5), np.sin(an) * np.cos(el * 1.5)])
        blob(m, np.array([0, .38, 0]) + d * np.array([.55, .46, .55]), .2, low, high, 1, lump=.16, speckle=.05)
    m.save("flowerbush_" + name)

m = Model(); blob(m, (0, .32, 0), .5, LEAF_LOW, LEAF_HIGH, 2, (1, .8, 1), .1, .035)
blob(m, (.38, .22, .1), .34, LEAF_LOW, LEAF_HIGH, 2, (1, .85, 1), .1, .035); m.save("bush")

m = Model()
for x in np.linspace(-.72, .72, 5):
    for y in (.32, .74):
        blob(m, (x, y, rng.uniform(-.04, .04)), .4, "2b8038", "93d148", 1, (1, .85, .95), .1, .03, 0, 1.15)
m.save("hedge")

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
    col = "ff6b6b" if i % 2 else "fff6e6"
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
for x, lo, hi in ((-1.05, "d64f8c", "ffb3d2"), (-.72, "f2a81d", "ffe25e")):
    tube(m, (x, .96, .42), (x, 1.2, .42), .1, .15, "d9643a", "f08a55", 10)
    for k in range(5):
        a = k * 1.26; blob(m, (x + np.cos(a) * .1, 1.33 + .05 * (k % 2), .42 + np.sin(a) * .1), .1, lo, hi, 1, lump=.1, speckle=.04)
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
        p, q = a + (b - a) * k / 4, a + (b - a) * (k + 1) / 4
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
