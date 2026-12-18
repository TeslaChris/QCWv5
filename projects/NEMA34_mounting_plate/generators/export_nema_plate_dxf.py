#!/usr/bin/env python3
"""Export the validated NEMA mounting plate as a 1:1 millimetre laser-cut DXF.

Uses the MotorPlate parameters and validation in generate_nema_mount.py.
Requires ezdxf: python3 -m pip install ezdxf
"""
import argparse
from pathlib import Path
import ezdxf
from generate_nema_mount import MotorPlate, validate


def export_dxf(p: MotorPlate, output: Path):
    validate(p)
    doc = ezdxf.new('R2010', setup=True)
    doc.header['$INSUNITS'] = 4  # millimetres
    doc.header['$MEASUREMENT'] = 1
    doc.layers.new('CUT', dxfattribs={'color': 7})
    msp = doc.modelspace()
    opts = {'dxfattribs': {'layer': 'CUT'}}
    half = p.board_width / 2
    r = p.corner_radius
    c = half - r
    # A single closed rounded-square boundary: four tangent lines and four true arcs.
    for a, b in [((-c,-half),(c,-half)), ((half,-c),(half,c)),
                 ((c,half),(-c,half)), ((-half,c),(-half,-c))]:
        msp.add_line(a, b, **opts)
    for cx,cy,start in [(c,-c,270),(c,c,0),(-c,c,90),(-c,-c,180)]:
        msp.add_arc((cx,cy), r, start_angle=start, end_angle=start+90, **opts)
    msp.add_circle((0,0), p.central_opening_diameter/2, **opts)
    for x in (-p.mounting_pitch_x/2, p.mounting_pitch_x/2):
        for y in (-p.mounting_pitch_y/2, p.mounting_pitch_y/2):
            msp.add_circle((x,y), p.mounting_clearance_diameter/2, **opts)
    doc.saveas(output)
    return doc


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for field, info in MotorPlate.__dataclass_fields__.items():
        ap.add_argument('--'+field.replace('_','-'), type=float, default=info.default)
    ap.add_argument('-o', '--output', type=Path, default=Path('NEMA34_mounting_plate_3mm_steel.dxf'))
    args = ap.parse_args()
    p = MotorPlate(**{k: getattr(args,k) for k in MotorPlate.__dataclass_fields__})
    export_dxf(p, args.output)
    print(f'Created {args.output}: {p.board_width:g} x {p.board_width:g} mm, origin at centre')

if __name__ == '__main__':
    main()
