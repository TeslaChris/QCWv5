//
// 40 mm fan -> 84 mm round manifold
//
// OpenSCAD + BOSL2
//
// PRINT ORIENTATION:
//   Fan mounting plate on build plate
//   Round outlet pointing upward
//
// Geometry:
//   OUTER: 42 mm rounded square -> 84 mm round
//   INNER: Ø39 mm round -> derived round outlet
//
// The outer and inner lofts are independent.
// Wall thickness is therefore intentionally variable.
//
// Units: mm
//

include <BOSL2/std.scad>;


// ============================================================
// PARAMETERS
// ============================================================

// ------------------------------------------------------------
// FAN INTERFACE
// ------------------------------------------------------------

// Nominal fan size
fan_size = 40;

// Mounting plate is 2 mm larger than fan on each axis
fan_plate_size = fan_size + 2;

// Fan mounting plate thickness
fan_plate_h = 6;

// Radius of external corners of mounting plate
fan_plate_corner_r = 3;

// Circular airflow opening
fan_opening_d = 39;

// Fan mounting hole pitch
fan_hole_pitch = 31.5;

// M3 x 0.5 tapping drill
fan_tap_drill_d = 2.5;

// Length of pilot hole extending into manifold
// beyond the 6 mm mounting plate.
//
// This gives approximately 12 mm of material depth
// available for tapping, subject to the local loft geometry.
tap_extension = 12;


// ------------------------------------------------------------
// ROUND OUTLET
// ------------------------------------------------------------

// This is the MASTER dimension.
//
// No part of the round outlet exceeds 84 mm.
outlet_outer_d = 84;

// Desired nominal wall thickness at round outlet.
//
// The actual wall thickness elsewhere is variable.
outlet_wall = 2;

// Derived internal outlet diameter.
outlet_inner_d =
    outlet_outer_d - 2*outlet_wall;


// ------------------------------------------------------------
// TRANSITION
// ------------------------------------------------------------

transition_h = 60;

// Radius of the corners of the outer square profile.
transition_corner_r = 4;


// ------------------------------------------------------------
// ROUND OUTLET FLANGE
// ------------------------------------------------------------

outlet_flange_h = 4;


// ------------------------------------------------------------
// LOFT RESOLUTION
// ------------------------------------------------------------

// Number of points in each profile.
// 64 gives a good STL approximation while remaining
// reasonably fast in OpenSCAD.
profile_points = 64;

$fn = 64;


// ============================================================
// DERIVED VALUES / CHECKS
// ============================================================

assert(
    fan_plate_size > fan_size,
    "Mounting plate must be larger than the fan."
);

assert(
    outlet_inner_d > 0,
    "Outlet wall thickness is too large."
);

assert(
    fan_opening_d < fan_plate_size,
    "Fan opening is too large."
);

assert(
    fan_tap_drill_d < 3,
    "M3 tapping drill should be smaller than 3 mm."
);


// ============================================================
// ROUNDED RECTANGLE PROFILE
// ============================================================
//
// Generates a rounded-square perimeter with a specified
// number of points.
//
// The profile is centered on X/Y = 0.
//

function rounded_square_profile(size, r, n=64) =
    let(
        h = size / 2,
        rr = min(r, h - 0.01),

        centers = [
            [ h-rr,  h-rr],
            [-h+rr,  h-rr],
            [-h+rr, -h+rr],
            [ h-rr, -h+rr]
        ]
    )
    [
        for (c = [0:3])
            for (i = [0:n/4-1])
                let(
                    a = 90*c + 90*i/(n/4)
                )
                [
                    centers[c][0] + rr*cos(a),
                    centers[c][1] + rr*sin(a)
                ]
    ];


// ============================================================
// CIRCULAR PROFILE
// ============================================================

function circle_profile(d, n=64) =
    [
        for (i = [0:n-1])
            [
                (d/2)*cos(360*i/n),
                (d/2)*sin(360*i/n)
            ]
    ];


// ============================================================
// PUT 2D PROFILE AT A GIVEN Z
// ============================================================

function profile_at_z(profile, z) =
    [
        for (p = profile)
            [p[0], p[1], z]
    ];


// ============================================================
// FAN MOUNTING PLATE
// ============================================================
//
// 42 x 42 x 6 mm
//
// Rounded external corners.
// Ø39 mm circular airflow opening.
// Four Ø2.5 mm pilot holes on 31.5 mm pitch.
//
// The M3 holes continue upward into the manifold.
// This provides material for tapping the holes after printing.
//

module fan_mounting_plate() {

    difference() {

        // ----------------------------------------------------
        // 42 x 42 x 6 mm rounded plate
        // ----------------------------------------------------

        linear_extrude(height=fan_plate_h)
            offset(r=fan_plate_corner_r)
                square(
                    [
                        fan_plate_size - 2*fan_plate_corner_r,
                        fan_plate_size - 2*fan_plate_corner_r
                    ],
                    center=true
                );


        // ----------------------------------------------------
        // Ø39 mm fan airflow opening
        // ----------------------------------------------------

        translate([0,0,-0.1])
            cyl(
                d=fan_opening_d,
                h=fan_plate_h + 0.2,
                anchor=BOTTOM
            );


        // ----------------------------------------------------
        // Four M3 tapping pilot holes
        // ----------------------------------------------------

        for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
            for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
                translate([x,y,-0.1])
                    cyl(
                        d=fan_tap_drill_d,
                        h=fan_plate_h + tap_extension + 0.2,
                        anchor=BOTTOM
                    );
    }
}


// ============================================================
// OUTER SURFACE
// ============================================================
//
// This is the sophisticated square-to-round transition.
//
// Bottom:
//   42 mm rounded square
//
// Top:
//   Ø84 mm circle
//
// NOTE:
// The Ø84 mm dimension is the OUTSIDE diameter.
// ============================================================

module outer_transition() {

    outer_bottom =
        profile_at_z(
            rounded_square_profile(
                fan_plate_size,
                transition_corner_r,
                profile_points
            ),
            fan_plate_h
        );

    outer_top =
        profile_at_z(
            circle_profile(
                outlet_outer_d,
                profile_points
            ),
            fan_plate_h + transition_h
        );

    skin(
        [outer_bottom, outer_top],
        slices=1,
        caps=true
    );
}


// ============================================================
// INNER AIR PASSAGE
// ============================================================
//
// IMPORTANT:
//
// Unlike the outer surface, this is NOT square-to-round.
//
// It is:
//
//       Ø39 mm
//          |
//          |
//          V
//       Ø80 mm
//
// Both ends are circular.
//
// This means the wall thickness is intentionally variable,
// particularly around the square-to-round outer transition.
//
// ============================================================

module inner_transition() {

    inner_bottom =
        profile_at_z(
            circle_profile(
                fan_opening_d,
                profile_points
            ),
            fan_plate_h - 0.1
        );

    inner_top =
        profile_at_z(
            circle_profile(
                outlet_inner_d,
                profile_points
            ),
            fan_plate_h + transition_h + 0.1
        );

    skin(
        [inner_bottom, inner_top],
        slices=1,
        caps=true
    );
}


// ============================================================
// ROUND OUTLET FLANGE
// ============================================================
//
// Outside diameter is EXACTLY 84 mm.
//
// Inside diameter is derived:
//
//   84 - 2*2 = 80 mm
//
// ============================================================

module outlet_flange() {

    z = fan_plate_h + transition_h;

    difference() {

        // Ø84 mm outside
        translate([0,0,z])
            cyl(
                d=outlet_outer_d,
                h=outlet_flange_h,
                anchor=BOTTOM
            );

        // Derived Ø80 mm inside
        translate([0,0,z-0.1])
            cyl(
                d=outlet_inner_d,
                h=outlet_flange_h+0.2,
                anchor=BOTTOM
            );
    }
}


// ============================================================
// COMPLETE MANIFOLD
// ============================================================

difference() {

    union() {

        // Fan interface
        fan_mounting_plate();

        // Square-to-round external surface
        outer_transition();

        // Round outlet flange
        outlet_flange();
    }

    // Independent round-to-round internal air passage
    inner_transition();
}