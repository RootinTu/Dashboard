"""Compile the checked-in dashboard SVG paths to native Flutter Canvas paths.

Run from the repository root: python tool/sync_cluster_geometry.py
No browser, image assets, runtime SVG parser, or extra Flutter package is needed.
"""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
source = (ROOT / 'web_dashboard/index.html').read_text(encoding='utf-8')
svg = ET.fromstring(source[source.index('<svg '):source.index('</svg>') + 6])


def num(n):
    return f'{n:.5f}'.rstrip('0').rstrip('.') if n else '0'


def path_code(d):
    tokens = re.findall(r'[a-zA-Z]|[-+]?(?:\d*\.\d+|\d+\.?\d*)(?:[eE][-+]?\d+)?', d)
    i, x, y, start, last_q = 0, 0., 0., (0., 0.), None
    out, command = ['Path()'], None
    while i < len(tokens):
        if tokens[i].isalpha():
            command = tokens[i]
            i += 1
        op, relative = command.upper(), command.islower()
        if op == 'Z':
            out.append('..close()')
            x, y = start
            command, last_q = None, None
            continue
        count = {'M': 2, 'L': 2, 'H': 1, 'V': 1, 'C': 6, 'Q': 4, 'T': 2}[op]
        v = list(map(float, tokens[i:i + count]))
        i += count
        if op in ('M', 'L', 'C', 'Q', 'T') and relative:
            v = [a + (x if j % 2 == 0 else y) for j, a in enumerate(v)]
        if op == 'H':
            v = [v[0] + (x if relative else 0), y]
        elif op == 'V':
            v = [x, v[0] + (y if relative else 0)]
        if op == 'T':
            q = (2 * x - last_q[0], 2 * y - last_q[1]) if last_q else (x, y)
            v = [*q, *v]
        method = {'M': 'moveTo', 'L': 'lineTo', 'H': 'lineTo', 'V': 'lineTo',
                  'C': 'cubicTo', 'Q': 'quadraticBezierTo', 'T': 'quadraticBezierTo'}[op]
        out.append(f'..{method}({", ".join(map(num, v))})')
        x, y = v[-2:]
        last_q = tuple(v[:2]) if op in ('Q', 'T') else None
        if op == 'M':
            start = x, y
            command = 'l' if relative else 'L'
    return '\n      '.join(out)


def color(value):
    value = value.lstrip('#')
    if len(value) == 3:
        value = ''.join(c * 2 for c in value)
    return f'const Color(0xFF{value.upper()})'


paths, draws, fuel_index = [], [], 0


def walk(node, inherited=None):
    global fuel_index
    a = {**(inherited or {}), **node.attrib}
    tag = node.tag
    if tag in ('defs', 'title', 'text'):
        return
    # The speed digits are a separate dynamic painter.
    if a.get('transform') == 'skewX(-9)':
        return
    own_transform = node.attrib.get('transform')
    if own_transform:
        draws.append('canvas.save();')
        for kind, args in re.findall(r'(translate|scale)\(([^)]+)\)', own_transform):
            v = re.split(r'[ ,]+', args)
            if len(v) == 1:
                v.append(v[0] if kind == 'scale' else '0')
            draws.append(f'canvas.{kind}({", ".join(v)});')
    if tag == 'path':
        if a.get('stroke') == 'url(#gold)':
            if 'filter' not in node.attrib:
                draws.append('_paintAmberRules(canvas);')
        else:
            n = len(paths)
            paths.append(path_code(a['d']))
            fill = a.get('fill', '#000')
            # The last redline endpoint is the edge of the wedge, not a dot.
            if fill != 'none' and not a['d'].startswith('M896 117'):
                fill_expr = color(fill)
                if a['d'].startswith(('M330.0 ', 'M363.2 ', 'M394.4 ', 'M425.6 ',
                                      'M456.8 ', 'M488.0 ', 'M519.2 ', 'M550.4 ')):
                    fill_expr = f'litFuelCells > {fuel_index} ? const Color(0xFFF6F6F6) : const Color(0xFF070809)'
                    fuel_index += 1
                draws.append(f'canvas.drawPath(_paths[{n}], Paint()..color = {fill_expr});')
                if n == 0:
                    draws.append('paintTachometerFill(canvas, _paths[0], rpm);')
            if a.get('stroke', 'none') != 'none':
                p = [f'Paint()..color = {color(a["stroke"])}',
                     '..style = PaintingStyle.stroke', f'..strokeWidth = {a.get("stroke-width", "1")}']
                if a.get('stroke-opacity'):
                    p.append(f'..color = {color(a["stroke"])}.withValues(alpha: {a["stroke-opacity"]})')
                if a.get('stroke-linecap') == 'round':
                    p.append('..strokeCap = StrokeCap.round')
                if a.get('stroke-linejoin') == 'round':
                    p.append('..strokeJoin = StrokeJoin.round')
                if a.get('filter') == 'url(#rail-shadow)':
                    p.append('..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)')
                draws.append(f'canvas.drawPath(_paths[{n}], {"".join(p)});')
    elif tag == 'rect':
        rect = f'Rect.fromLTWH({a["x"]}, {a["y"]}, {a["width"]}, {a["height"]})'
        shape = f'RRect.fromRectAndRadius(const {rect}, const Radius.circular({a.get("rx", "0")}))'
        draws.append(f'canvas.drawRRect({shape}, Paint()..color = {color(a["fill"])});')
        if a.get('stroke'):
            draws.append(f'canvas.drawRRect({shape}, Paint()..color = {color(a["stroke"])}..style = PaintingStyle.stroke..strokeWidth = {a["stroke-width"]});')
    elif tag == 'circle':
        draws.append(f'canvas.drawCircle(const Offset({a["cx"]}, {a["cy"]}), {a["r"]}, Paint()..color = {color(a["stroke"])}..style = PaintingStyle.stroke..strokeWidth = {a["stroke-width"]});')
    for child in node:
        walk(child, a)
    if own_transform:
        draws.append('canvas.restore();')


walk(svg)
assert fuel_index == 8
output = '''// Generated by tool/sync_cluster_geometry.py from web_dashboard/index.html.
// Native vector geometry only; text and telemetry live in the Flutter widgets.
import 'package:flutter/material.dart';
import 'site_tachometer_fill.dart';

void paintSiteClusterGeometry(Canvas canvas, double fuel, double rpm) {
  final litFuelCells = ((fuel.isFinite ? fuel : 0).clamp(0.0, 1.0) * 8).round();
'''
output += '\n'.join('  ' + line for line in draws)
output += '''
}

void _paintAmberRules(Canvas canvas) {
  for (final y in [52.0, 478.0]) {
    final shader = const LinearGradient(
      colors: [
        Color(0x00A15D00),
        Color(0x80D47800),
        Color(0xFFFA9200),
        Color(0x80D47800),
        Color(0x00A15D00),
      ],
      stops: [.04, .25, .5, .75, .96],
    ).createShader(Rect.fromLTWH(0, y - 2, 956, 4));
    canvas.drawLine(Offset(0, y), Offset(956, y), Paint()
      ..shader = shader..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
    canvas.drawLine(Offset(0, y), Offset(956, y), Paint()
      ..shader = shader..strokeWidth = 1.5);
  }
}

final _paths = <Path>[
'''
output += ',\n'.join('  ' + p for p in paths) + ',\n];\n'
(ROOT / 'lib/dashboard/site_cluster_geometry.dart').write_text(output, encoding='utf-8')
print(f'Compiled {len(paths)} native paths and {fuel_index} fuel cells.')
