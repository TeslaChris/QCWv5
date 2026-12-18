include <BOSL2/std.scad>
include <BOSL2/gears.scad>


//Likely configuration:
//4-pole motor (~1400 rpm)
//total reduction ≈ 7:1
//right-angle gearbox (bevel + spur or helical stage)


$fn = 128;
//circle(d=29.7);

difference() {

    // gear body
    spur_gear2d(
        mod=2,
        teeth=13,
        pressure_angle=20,
        profile_shift=0// or 0.2mm
    );
    {
    // shaft bore
        circle(d=14.6);

    // keyway (4 mm wide, radial slot)
    // positioned on +X axis for simplicity
    translate([0, -(14.5-4)/2-1.6])
        rect([4, 4], center=true,rounding=0.25);
    }
}