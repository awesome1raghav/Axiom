"""Writes assets/models/ta1-rev-a.glb: a simplified model of the AXIOM
sample Training Assembly TA-1, revision A.

Authored for this project from the catalogue description only; it is not
CAD of any real machine and contains no third-party content. Every mesh
node is named with the catalogue component ID it shows, and carries its
authored exploded offset in `extras.explode` (metres, model space).

Deterministic: running it again produces the same bytes.
Usage: python -I make_ta1_glb.py <output.glb>
"""
import json
import math
import struct
import sys


def box(cx, cy, cz, sx, sy, sz):
    hx, hy, hz = sx / 2, sy / 2, sz / 2
    faces = [
        ((1, 0, 0), [(hx, -hy, -hz), (hx, hy, -hz), (hx, hy, hz), (hx, -hy, hz)]),
        ((-1, 0, 0), [(-hx, -hy, hz), (-hx, hy, hz), (-hx, hy, -hz), (-hx, -hy, -hz)]),
        ((0, 1, 0), [(-hx, hy, -hz), (-hx, hy, hz), (hx, hy, hz), (hx, hy, -hz)]),
        ((0, -1, 0), [(-hx, -hy, hz), (-hx, -hy, -hz), (hx, -hy, -hz), (hx, -hy, hz)]),
        ((0, 0, 1), [(-hx, -hy, hz), (hx, -hy, hz), (hx, hy, hz), (-hx, hy, hz)]),
        ((0, 0, -1), [(hx, -hy, -hz), (-hx, -hy, -hz), (-hx, hy, -hz), (hx, hy, -hz)]),
    ]
    pos, nor, idx = [], [], []
    for n, quad in faces:
        base = len(pos)
        for x, y, z in quad:
            pos.append((cx + x, cy + y, cz + z))
            nor.append(n)
        idx += [base, base + 1, base + 2, base, base + 2, base + 3]
    return pos, nor, idx


def cylinder_x(cx, cy, cz, radius, length, segments=24):
    """A closed cylinder along the X axis."""
    pos, nor, idx = [], [], []
    h = length / 2
    for i in range(segments):
        a0 = 2 * math.pi * i / segments
        a1 = 2 * math.pi * (i + 1) / segments
        y0, z0 = math.cos(a0), math.sin(a0)
        y1, z1 = math.cos(a1), math.sin(a1)
        base = len(pos)
        pos += [
            (cx - h, cy + radius * y0, cz + radius * z0),
            (cx + h, cy + radius * y0, cz + radius * z0),
            (cx + h, cy + radius * y1, cz + radius * z1),
            (cx - h, cy + radius * y1, cz + radius * z1),
        ]
        nor += [(0, y0, z0), (0, y0, z0), (0, y1, z1), (0, y1, z1)]
        idx += [base, base + 2, base + 1, base, base + 3, base + 2]
        for sign in (-1, 1):
            b = len(pos)
            pos += [
                (cx + sign * h, cy, cz),
                (cx + sign * h, cy + radius * y0, cz + radius * z0),
                (cx + sign * h, cy + radius * y1, cz + radius * z1),
            ]
            nor += [(sign, 0, 0)] * 3
            idx += [b, b + 1, b + 2] if sign > 0 else [b, b + 2, b + 1]
    return pos, nor, idx


def merge(*parts):
    pos, nor, idx = [], [], []
    for p, n, i in parts:
        base = len(pos)
        pos += p
        nor += n
        idx += [base + k for k in i]
    return pos, nor, idx


SHAFT_Y = 0.75

PARTS = [
    (
        'cmp-ta1-housing', 'Housing', (0.42, 0.45, 0.50), (0, -0.55, 0),
        merge(
            box(0, 0.075, 0, 3.0, 0.15, 1.2),
            box(-1.2, 0.5, 0, 0.18, 0.7, 0.7),
            box(1.2, 0.5, 0, 0.18, 0.7, 0.7),
        ),
    ),
    (
        'cmp-ta1-shaft', 'Drive shaft', (0.78, 0.80, 0.84), (0, 0.85, 0),
        cylinder_x(0.15, SHAFT_Y, 0, 0.06, 3.3),
    ),
    (
        'cmp-ta1-bearing', 'Bearing block', (0.30, 0.52, 0.78), (-0.7, 0.45, 0),
        merge(
            box(-1.2, SHAFT_Y + 0.11, 0, 0.36, 0.2, 0.5),
            box(-1.2, SHAFT_Y - 0.11, 0, 0.36, 0.2, 0.5),
        ),
    ),
    (
        'cmp-ta1-coupling', 'Coupling', (0.86, 0.60, 0.22), (0.9, 0.35, 0),
        merge(
            cylinder_x(1.68, SHAFT_Y, 0, 0.15, 0.16),
            cylinder_x(1.86, SHAFT_Y, 0, 0.15, 0.16),
        ),
    ),
    (
        'cmp-ta1-sensor-mount', 'Sensor mount', (0.45, 0.65, 0.48), (0, 0, 0.85),
        merge(
            box(0.3, 0.2, 0.45, 0.4, 0.1, 0.2),
            box(0.3, 0.42, 0.53, 0.4, 0.34, 0.04),
        ),
    ),
]


def build():
    blob = bytearray()
    views, accessors, meshes, materials, nodes = [], [], [], [], []

    def add_view(data, target):
        while len(blob) % 4:
            blob.append(0)
        views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': len(data), 'target': target})
        blob.extend(data)
        return len(views) - 1

    for i, (cid, name, colour, explode, (pos, nor, idx)) in enumerate(PARTS):
        p = b''.join(struct.pack('<3f', *v) for v in pos)
        n = b''.join(struct.pack('<3f', *v) for v in nor)
        ix = b''.join(struct.pack('<H', k) for k in idx)
        lo = [min(v[a] for v in pos) for a in range(3)]
        hi = [max(v[a] for v in pos) for a in range(3)]
        accessors.append({'bufferView': add_view(p, 34962), 'componentType': 5126, 'count': len(pos), 'type': 'VEC3', 'min': lo, 'max': hi})
        accessors.append({'bufferView': add_view(n, 34962), 'componentType': 5126, 'count': len(nor), 'type': 'VEC3'})
        accessors.append({'bufferView': add_view(ix, 34963), 'componentType': 5123, 'count': len(idx), 'type': 'SCALAR'})
        materials.append({'name': name, 'pbrMetallicRoughness': {'baseColorFactor': [*colour, 1.0], 'metallicFactor': 0.2, 'roughnessFactor': 0.6}})
        meshes.append({'name': name, 'primitives': [{'attributes': {'POSITION': 3 * i, 'NORMAL': 3 * i + 1}, 'indices': 3 * i + 2, 'material': i}]})
        nodes.append({'name': cid, 'mesh': i, 'extras': {'componentId': cid, 'label': name, 'explode': list(explode)}})

    nodes.append({'name': 'ref-ta1-rev-a', 'children': list(range(len(PARTS)))})
    gltf = {
        'asset': {
            'version': '2.0',
            'generator': 'AXIOM tools/models/make_ta1_glb.py',
            'copyright': 'Simplified sample model authored for AXIOM; not CAD of real equipment.',
            'extras': {'referenceId': 'ref-ta1', 'revision': 'A', 'modelVersion': 'ta1-rev-a-1'},
        },
        'scene': 0,
        'scenes': [{'nodes': [len(nodes) - 1]}],
        'nodes': nodes,
        'meshes': meshes,
        'materials': materials,
        'accessors': accessors,
        'bufferViews': views,
        'buffers': [{'byteLength': len(blob)}],
    }
    js = json.dumps(gltf, separators=(',', ':'), sort_keys=True).encode()
    js += b' ' * (-len(js) % 4)
    while len(blob) % 4:
        blob.append(0)
    total = 12 + 8 + len(js) + 8 + len(blob)
    out = struct.pack('<4sII', b'glTF', 2, total)
    out += struct.pack('<I4s', len(js), b'JSON') + js
    out += struct.pack('<I4s', len(blob), b'BIN\x00') + bytes(blob)
    return out


if __name__ == '__main__':
    data = build()
    with open(sys.argv[1], 'wb') as f:
        f.write(data)
    print(len(data), 'bytes')
