#!/usr/bin/env python3
"""Import front and three-quarter Affinity-compatible layers without touching masters.

Standard library only. Named eye groups are retained so fins, eyes and highlights
can move together, like PuffPuff's native artwork. Unknown SVG features fail loudly.
"""
from pathlib import Path
import json
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'Design/RescueFriends/Front-and-Profile/Eye-Colors/Sprites'
THREE_QUARTER = ROOT / 'Design/RescueFriends/Three-Quarter/Sprites'
OUTPUT = ROOT / 'puffpuff/Art/ReefFriendPaths.swift'
NUMBER = r'[-+]?(?:\d*\.\d+|\d+\.?\d*)(?:[eE][-+]?\d+)?'
CHARACTERS = [('Bailey', 'bailey'), ('Baby-turtle', 'babyTurtle'),
              ('Mama-turtle', 'mamaTurtle'), ('Seabiscuit', 'seabiscuit')]
CATALOG = {
    'Bailey': ('BaileyThreeQuarter', (15, 80, 276, 152)),
    'Baby-turtle': ('BabyTurtleThreeQuarter', (35, 80, 240, 164)),
    'Mama-turtle': ('MamaTurtleThreeQuarter', (18, 40, 260, 228)),
    'Seabiscuit': ('SeabiscuitThreeQuarter', (76, 13, 180, 280)),
}


def number(value):
    return format(float(value), '.12g')


def color(value):
    if value == 'none':
        return 'nil'
    if not re.fullmatch(r'#[0-9a-fA-F]{6}', value):
        raise ValueError(f'Unsupported color: {value}')
    return '0x' + value[1:].upper()


def contour(data):
    tokens = re.findall(r'[A-Za-z]|' + NUMBER, data)
    ops, values, i = [], [], 0
    sizes = {'M': 2, 'L': 2, 'C': 6, 'Q': 4, 'Z': 0}
    while i < len(tokens):
        op = tokens[i]
        if op not in sizes:
            raise ValueError(f'Unsupported path command: {op}')
        i += 1
        while True:
            count = sizes[op]
            points = tokens[i:i+count]
            if len(points) != count:
                raise ValueError('Incomplete SVG path')
            values.extend(map(float, points))
            ops.append(op)
            i += count
            if i == len(tokens) or tokens[i].isalpha():
                break
            if op == 'Z':
                raise ValueError('Coordinates after close')
            if op == 'M':
                op = 'L'
    return ''.join(ops), values


def layers(source):
    root = ET.parse(source).getroot()
    assert root.get('viewBox') == '0 0 300 300'
    gradients, result = {}, []
    for gradient in root.findall('.//{*}linearGradient'):
        assert [gradient.get(k) for k in ('x1', 'y1', 'x2', 'y2')] == ['0', '0', '0', '1']
        stops = list(gradient)
        assert len(stops) == 2 and [s.get('offset') for s in stops] == ['0', '1']
        gradients[gradient.get('id')] = [color(s.get('stop-color')) for s in stops]

    clips = {}
    for clip in root.findall('.//{*}clipPath'):
        assert clip.get('clipPathUnits', 'userSpaceOnUse') == 'userSpaceOnUse'
        assert not clip.get('transform')
        assert len(clip) == 1 and list(clip)[0].tag.endswith('path')
        assert not list(clip)[0].get('transform')
        clips[clip.get('id')] = contour(list(clip)[0].attrib['d'])

    def visit(node, eye=None, joint=None, clip=None):
        tag = node.tag.rsplit('}', 1)[-1]
        name = node.get('id', '').split('--')[-1]
        if node.get('clip-path'):
            assert clip is None, 'Nested clips need an explicit intersection'
            reference = node.attrib['clip-path']
            assert reference.startswith('url(#') and reference.endswith(')')
            clip = clips[reference[5:-1]]
        if node.get('data-motion'):
            kinds={'head':'head','tail':'tail','dorsal':'dorsal','near-fin':'nearFin',
                   'far-fin':'farFin','back-fin':'backFin'}
            x,y=map(float,node.attrib['data-pivot'].split())
            joint=f'.init(kind: .{kinds[node.attrib["data-motion"]]}, anchor: CGPoint(x: {number(x)}, y: {number(y)}))'
        if tag == 'g':
            assert not node.get('transform')
            for child in node:
                visit(child, name if name.endswith('-eye') else eye, joint, clip)
            return
        if tag not in ('path', 'ellipse'):
            raise ValueError(f'Unsupported element: {tag}')
        assert name
        if eye:
            name = eye + '-' + name
        allowed = {'id', 'd', 'cx', 'cy', 'rx', 'ry', 'fill', 'stroke', 'stroke-width', 'transform',
                   'data-motion', 'data-pivot', 'clip-path'}
        if set(node.attrib) - allowed:
            raise ValueError(f'Unsupported attributes: {node.attrib}')
        if tag == 'path':
            ops, points = contour(node.attrib['d'])
        else:
            ops, points = 'E', [float(node.get(k)) for k in ('cx', 'cy', 'rx', 'ry')]
        fill = node.get('fill', '#000000')
        if fill.startswith('url('):
            top, bottom = gradients[fill[5:-1]]
            paint = f'.vertical({top}, {bottom})'
        elif fill == 'none':
            paint = 'nil'
        else:
            paint = f'.solid({color(fill)})'
        transform = node.get('transform')
        if transform not in (None, 'translate(300 0) scale(-1 1)'):
            raise ValueError(f'Unsupported transform: {transform}')
        result.append((name, ops, points, paint, color(node.get('stroke', 'none')),
                       node.get('stroke-width', '0'), bool(transform), joint, clip))

    for group in root.findall('{*}g'):
        visit(group)
    assert len({p[0] for p in result}) == len(result), 'Duplicate layer names'
    return result


def main():
    output = ['import SwiftUI', '',
              '// GENERATED by scripts/import-reef-friend-art.py. Original front artwork',
              '// and new Three-Quarter/Sprites remain separate. Masters stay untouched.',
              'enum ReefFriendPaths {']
    poses=[(SOURCE, '-front.svg', ''), (THREE_QUARTER, '-three-quarter.svg', 'ThreeQuarter')]
    for directory, suffix, swift_suffix in poses:
        for source, character in CHARACTERS:
            parts = layers(directory / (source + suffix))
            character += swift_suffix
            output.append(f'    static let {character}: [ReefFriendLayer] = [')
            for name, ops, points, fill, stroke, width, mirrored, joint, clip in parts:
                output.extend([
                    f'        .init(name: "{name}", operations: "{ops}",',
                    '              coordinates: [' + ', '.join(map(number, points)) + '],',
                    f'              fill: {fill}, stroke: {stroke}, width: {number(width)}' +
                    (', mirrored: true' if mirrored else '') +
                    (f', joint: {joint}' if joint else '') + '),',
                ])
                if clip:
                    clip_ops, clip_points = clip
                    output[-1] = output[-1][:-2] + f', clipOperations: "{clip_ops}", clipCoordinates: [' + ', '.join(map(number, clip_points)) + ']),'
            output.append('    ]')
    output.extend(['}', ''])
    OUTPUT.write_text('\n'.join(output))
    # Only the new derived catalog entries; never replace a front/profile asset.
    ET.register_namespace('', 'http://www.w3.org/2000/svg')
    for source, (asset, bounds) in CATALOG.items():
        target = ROOT / 'puffpuff/Assets.xcassets' / (asset + '.imageset')
        target.mkdir(exist_ok=True)
        tree = ET.parse(THREE_QUARTER / (source + '-three-quarter.svg'))
        art = tree.getroot()
        art.set('viewBox', ' '.join(map(str, bounds)))
        art.set('width', str(bounds[2] * 2)); art.set('height', str(bounds[3] * 2))
        filename = asset + '.svg'
        tree.write(target / filename, encoding='utf-8', xml_declaration=True)
        (target / 'Contents.json').write_text(json.dumps({
            'images': [{'filename': filename, 'idiom': 'universal'}],
            'info': {'author': 'xcode', 'version': 1},
            'properties': {'preserves-vector-representation': True},
        }, indent=2) + '\n')
    print(f'Imported {len(CHARACTERS)} front and {len(CHARACTERS)} three-quarter poses into {OUTPUT.name}')


if __name__ == '__main__':
    main()
