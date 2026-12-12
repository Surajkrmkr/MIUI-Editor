#!/usr/bin/env python3
"""Cuts the foreground subject out of a wallpaper (isnet) for a depthLayer.

usage: make_depth.py <wallpaper> <out.png> --model <isnet.onnx> [--preview <png>]
Prints one JSON line: {"width":..,"height":..,"coverage":..,"top":..,"bottom":..}
"""
import argparse, json, sys

import numpy as np
import onnxruntime as ort
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument('src'); ap.add_argument('out')
ap.add_argument('--model', required=True)
ap.add_argument('--preview', help='also write the cutout over magenta to this PNG')
a = ap.parse_args()

im = Image.open(a.src).convert('RGB'); W, H = im.size
x = np.asarray(im.resize((1024, 1024), Image.BILINEAR), dtype=np.float32) / 255.0
x = (x - 0.5).transpose(2, 0, 1)[None].astype(np.float32)
s = ort.InferenceSession(a.model, providers=['CPUExecutionProvider'])
m = s.run(None, {s.get_inputs()[0].name: x})[0].reshape(1024, 1024)
lo, hi = m.min(), m.max(); m = (m - lo) / (hi - lo if hi - lo > 1e-6 else 1)
alpha = np.asarray(Image.fromarray((m * 255).astype(np.uint8)).resize((W, H), Image.BILINEAR), dtype=np.float32) / 255.0
alpha = np.clip((alpha - 0.08) / 0.84, 0, 1)
rgba = np.dstack([np.asarray(im), (alpha * 255).round().astype(np.uint8)])
Image.fromarray(rgba, 'RGBA').save(a.out)

if a.preview:
    mag = np.zeros((H, W, 3), np.float32); mag[:] = (255, 0, 255)
    comp = np.asarray(im, np.float32) * alpha[..., None] + mag * (1 - alpha[..., None])
    p = Image.fromarray(comp.astype(np.uint8))
    p.thumbnail((540, 1200)); p.save(a.preview)

rows = np.where((alpha > .5).any(axis=1))[0]
print(json.dumps({'width': W, 'height': H, 'coverage': round(float((alpha > .5).mean()), 3),
                  'top': round(float(rows[0] / H), 3) if len(rows) else None,
                  'bottom': round(float(rows[-1] / H), 3) if len(rows) else None}))
