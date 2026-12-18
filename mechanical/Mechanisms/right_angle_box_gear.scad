include <BOSL2/std.scad>
include <BOSL2/gears.scad>


difference() {
        spur_gear2d(
            mod=2,
            teeth=13,
            pressure_angle=20,
            profile_shift=0.0
        );
        circle(d=14.6);
    
}