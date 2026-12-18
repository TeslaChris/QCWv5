include <BOSL2/std.scad>
include <BOSL2/gears.scad>

$fn = 128;

// parameters
m = 2;
z1 = 13;
z2 = 30;
a  = m * (z1 + z2) / 2;   // center distance = 43 mm

difference() {

    union() {

        // ---- Gear 1 (13T, output stage) ----
        spur_gear2d(
            mod=m,
            teeth=z1,
            pressure_angle=20,
            profile_shift=0
        );

        // ---- Gear 2 (mating gear) ----
        translate([0, -a])
            spur_gear2d(
                mod=m,
                teeth=z2,
                pressure_angle=20,
                profile_shift=0
            );
    }

    // shaft bore (gear 1)
    circle(d=14.6);
    // shaft bore (gear 2)
    translate([0,-a]) circle(d=6.1);

    // keyway (gear 1)
    translate([0, -(10.5/2 + 1.5)])
        rect([4, 4], center=true, rounding=0.25);
}