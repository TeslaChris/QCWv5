#!/usr/bin/env python3
"""Parametric, copper-free motor mounting PCB for KiCad 8.

Generates a native .kicad_pcb with one rounded square external Edge.Cuts
contour and five circular internal Edge.Cuts contours. Coordinates are in mm,
with the motor/PCB centre at KiCad (0, 0). No third-party Python packages.
"""
from dataclasses import dataclass
from pathlib import Path
import argparse
import math


@dataclass(frozen=True)
class MotorPlate:
    frame_width: float = 86.0
    margin_per_side: float = 6.0
    corner_radius: float = 2.0
    mounting_pitch_x: float = 69.6
    mounting_pitch_y: float = 69.6
    mounting_clearance_diameter: float = 6.6
    central_opening_diameter: float = 73.2
    minimum_web: float = 1.0

    @property
    def board_width(self):
        return self.frame_width + 2 * self.margin_per_side


def validate(p: MotorPlate):
    values = vars(p)
    for name, value in values.items():
        if not math.isfinite(value) or value <= 0:
            raise ValueError(f'{name} must be finite and positive: {value}')
    side = p.board_width
    if p.corner_radius >= side / 2:
        raise ValueError('Corner radius is too large')
    r_c = p.central_opening_diameter / 2
    r_h = p.mounting_clearance_diameter / 2
    x = p.mounting_pitch_x / 2
    y = p.mounting_pitch_y / 2
    # Central hole to board edge; mounting holes to outer edges; between holes.
    checks = {
        'central opening to outer edge': side / 2 - r_c,
        'mounting holes to vertical edge': side / 2 - x - r_h,
        'mounting holes to horizontal edge': side / 2 - y - r_h,
        'central opening to mounting holes': math.hypot(x, y) - r_c - r_h,
        'adjacent mounting holes (X)': p.mounting_pitch_x - 2 * r_h,
        'adjacent mounting holes (Y)': p.mounting_pitch_y - 2 * r_h,
    }
    # Check rounded corners precisely, where the nearest outer boundary can
    # be a corner arc rather than a straight side.
    corner_center = side / 2 - p.corner_radius
    distance_to_corner_center = math.hypot(max(0, x - corner_center), max(0, y - corner_center))
    if x > corner_center and y > corner_center:
        checks['mounting holes to rounded corner'] = p.corner_radius - distance_to_corner_center - r_h
    for name, web in checks.items():
        if web < p.minimum_web - 1e-9:
            raise ValueError(f'{name}: {web:.3f} mm material, minimum {p.minimum_web:.3f} mm')
    return checks


def fmt(x):
    if abs(x) < 0.0000005:
        x = 0
    return f'{x:.6f}'.rstrip('0').rstrip('.') if x else '0'


def xy(pt):
    return f'{fmt(pt[0])} {fmt(pt[1])}'


def segment(a, b):
    return f'  (gr_line (start {xy(a)}) (end {xy(b)}) (stroke (width 0.05) (type default)) (layer "Edge.Cuts"))'


def arc(cx, cy, radius, a0, a1):
    def pt(a):
        angle = math.radians(a)
        return (cx + radius * math.cos(angle), cy + radius * math.sin(angle))
    a, m, b = pt(a0), pt((a0+a1)/2), pt(a1)
    return f'  (gr_arc (start {xy(a)}) (mid {xy(m)}) (end {xy(b)}) (stroke (width 0.05) (type default)) (layer "Edge.Cuts"))'


def circle(cx, cy, radius):
    return f'  (gr_circle (center {xy((cx,cy))}) (end {xy((cx+radius,cy))}) (stroke (width 0.05) (type default)) (fill none) (layer "Edge.Cuts"))'


def render(p):
    validate(p)
    h = p.board_width / 2
    r = p.corner_radius
    c = h - r
    geometry = [
        segment((-c,-h),(c,-h)),
        arc(c,-c,r,-90,0),
        segment((h,-c),(h,c)),
        arc(c,c,r,0,90),
        segment((c,h),(-c,h)),
        arc(-c,c,r,90,180),
        segment((-h,c),(-h,-c)),
        arc(-c,-c,r,180,270),
        circle(0,0,p.central_opening_diameter/2),
    ]
    for x in (-p.mounting_pitch_x/2, p.mounting_pitch_x/2):
        for y in (-p.mounting_pitch_y/2, p.mounting_pitch_y/2):
            geometry.append(circle(x,y,p.mounting_clearance_diameter/2))
    return '\n'.join([
        '(kicad_pcb (version 20221018) (generator "pcbnew")',
        '  (general (thickness 1.6))',
        '  (paper "A4")',
        '  (layers',
        '    (0 "F.Cu" signal)',
        '    (31 "B.Cu" signal)',
        '    (44 "Edge.Cuts" user)',
        '  )',
        '  (setup (pad_to_mask_clearance 0))',
        '  (net 0 "")',
        *geometry,
        ')', ''
    ])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for field, info in MotorPlate.__dataclass_fields__.items():
        ap.add_argument('--'+field.replace('_','-'), type=float, default=info.default)
    ap.add_argument('-o','--output', type=Path, default=Path('NEMA34_mounting_plate.kicad_pcb'))
    args = ap.parse_args()
    p = MotorPlate(**{k: getattr(args,k) for k in MotorPlate.__dataclass_fields__})
    checks = validate(p)
    args.output.write_text(render(p), encoding='utf-8')
    print(f'Created {args.output} ({fmt(p.board_width)} x {fmt(p.board_width)} mm)')
    print('Mounting hole centres: (±%s, ±%s) mm' % (fmt(p.mounting_pitch_x/2),fmt(p.mounting_pitch_y/2)))
    for name, web in checks.items():
        print(f'  {name}: {web:.3f} mm')


if __name__ == '__main__':
    main()
