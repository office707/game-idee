#!/usr/bin/env python3
"""Synthesises all game sounds as WAV files. Needs numpy.

Usage: python3 tools/make_sounds.py
"""
import pathlib
import wave
import numpy as np

OUT = pathlib.Path(__file__).resolve().parent.parent / "assets/sounds"
RATE = 44100
rng = np.random.default_rng(3)


def t(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def tone(freq, seconds, decay, harmonics=(1, .3, .1), slide=0.0):
    x = t(seconds); phase = 2 * np.pi * np.cumsum(freq * np.exp(slide * x)) / RATE
    return sum(a * np.sin(phase * (i + 1)) for i, a in enumerate(harmonics)) * np.exp(-x * decay)


def noise(seconds, decay, smooth):
    x = rng.normal(size=len(t(seconds)))
    x = np.convolve(x, np.hanning(smooth) / np.hanning(smooth).sum(), "same")
    return x / np.abs(x).max() * np.exp(-t(seconds) * decay)


def mix(*parts):
    end = max(int(RATE * at) + len(x) for at, x in parts); out = np.zeros(end)
    for at, x in parts:
        i = int(RATE * at); out[i:i + len(x)] += x
    return out


def save(name, x, volume):
    fade = min(len(x), 400); x = x / np.abs(x).max() * volume; x[-fade:] *= np.linspace(1, 0, fade); x[:40] *= np.linspace(0, 1, 40)
    with wave.open(str(OUT / (name + ".wav")), "wb") as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE); f.writeframes((x * 32767).astype("<i2").tobytes())


OUT.mkdir(parents=True, exist_ok=True)
save("chop", mix((0, tone(210, .16, 32, slide=-5)), (0, .7 * noise(.1, 55, 12))), .55)
save("fall", mix((0, tone(95, .4, 9, slide=-3)), (0, .8 * noise(.45, 9, 60))), .6)
save("pickup", tone(430, .11, 28, (1, .15), slide=7), .4)
save("sell", tone(660, .16, 20, (1, .35, .12)), .4)
save("coin", mix((0, tone(1320, .1, 26, (1, .2, .25))), (.045, tone(1760, .2, 16, (1, .2, .2)))), .28)
save("pay", tone(980, .07, 40, (1, .2)), .25)
save("full", mix((0, tone(300, .12, 16)), (.11, tone(225, .2, 13))), .4)
CHORD = (523, 659, 784, 1047)
save("build", mix((0, .7 * noise(.2, 20, 40)), *[(.06 + i * .085, tone(f, .55, 6)) for i, f in enumerate(CHORD)]), .6)
save("upgrade", mix(*[(i * .06, tone(f * 1.26, .4, 8)) for i, f in enumerate(CHORD)]), .5)
save("happy", mix((0, tone(784, .16, 14)), (.09, tone(1175, .3, 10))), .4)
save("tap", tone(520, .06, 45, (1, .2)), .3)
