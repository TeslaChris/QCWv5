//
// 40 mm FAN -> 84 mm ROUND MANIFOLD
//
// OpenSCAD + BOSL2
//
// PRINT ORIENTATION:
//   Fan mounting plate on build plate
//   Round outlet pointing upward
//
// FEATURES:
//
//   Fan interface:
//     42 x 42 mm rounded mounting plate
//     6 mm plate thickness
//     Ø39 mm circular airflow opening
//     31.5 mm mounting-hole pitch
//
//   Outer manifold:
//     42 mm rounded square
//       -> Ø84 mm round
//     Outer corner radius matched to mounting plate
//
//   Inner manifold:
//     Ø39 mm round
//       -> Ø80 mm round
//     Independent from outer loft
//     Variable wall thickness
//
//   Mounting:
//     M3 x 0.5 pilot holes
//     Ø2.5 mm tapping holes
//     Integrated bosses
//     M3 hex-nut pockets on manifold side
//
// Units: mm
//

include <BOSL2/std.scad>;


// ============================================================
// FAN INTERFACE
// ============================================================

// Nominal fan size
fan_size = 40;

// Mounting plate is 2 mm larger than the fan
fan_plate_size = fan_size + 2;

// Mounting plate thickness
fan_plate_h = 2;

// External corner radius of mounting plate
fan_plate_corner_r = 3;

// The manifold uses EXACTLY the same radius.
//
// This is deliberately derived rather than independently
// specified so the two profiles can never become mismatched.
transition_corner_r = fan_plate_corner_r;


// Circular airflow opening
fan_opening_d = 39;

// Fan mounting-hole pitch
fan_hole_pitch = 31.5;


// ============================================================
// M3 MOUNTING SYSTEM
// ============================================================

// M3 x 0.5 tapping drill
fan_tap_drill_d = 2.5;


// Diameter of material provided around each mounting hole
tap_boss_d = 7;


// Height of the boss extending into the manifold
tap_boss_h = 20;


// Standard M3 nut dimensions
//
// Typical M3 hex nut:
//   5.5 mm across flats
//   ~2.4 mm thick
//

m3_nut_af = 5.5;

// Additional clearance for 3D printing
m3_nut_clearance = 0.30;

// Actual pocket across-flats dimension
m3_nut_pocket_af =
    m3_nut_af + m3_nut_clearance;


// Nut pocket depth
m3_nut_thickness = 2.4;
m3_nut_pocket_depth = tap_boss_h;


// ============================================================
// ROUND OUTLET
// ============================================================
//
// MASTER DIMENSION:
//
// The outside of the round outlet must never exceed 84 mm.
//

outlet_outer_d = 88.9;


// Wall thickness at the round outlet
outlet_wall = 2;


// Derived internal outlet diameter
outlet_inner_d =
    outlet_outer_d - 2*outlet_wall;


// ============================================================
// TRANSITION
// ============================================================

transition_h = 20;


// ============================================================
// ROUND OUTLET FLANGE
// ============================================================

outlet_flange_h = 10;


// ============================================================
// RESOLUTION
// ============================================================

profile_points = 256;

$fn = profile_points;


// ============================================================
// BASIC CHECKS
// ============================================================

assert(
    fan_plate_size > fan_size,
    "Fan mounting plate must be larger than the fan."
);

assert(
    fan_opening_d < fan_plate_size,
    "Fan opening is too large for the mounting plate."
);

assert(
    outlet_inner_d > 0,
    "Outlet wall thickness is too large."
);

assert(
    fan_tap_drill_d < tap_boss_d,
    "M3 pilot hole is too large for the tapping boss."
);

assert(
    m3_nut_pocket_af > m3_nut_af,
    "Nut pocket clearance is invalid."
);

assert(
    m3_nut_pocket_depth >= m3_nut_thickness,
    "Nut pocket is not deep enough for the nut."
);


// ============================================================
// ROUNDED-SQUARE PROFILE
// ============================================================
//
// Generates a rounded-square perimeter.
//
// The profile is centered on X/Y = 0.
//

function rounded_square_profile(size, r, n=64) =
    let(
        h = size/2,
        rr = min(r, h-0.01),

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
// PROFILE AT Z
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
// Rounded corners.
// Ø39 mm circular opening.
// Four M3 pilot holes at 31.5 mm pitch.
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
        // Ø39 mm circular airflow opening
        // ----------------------------------------------------

        translate([0,0,-0.1])
            cyl(
                d=fan_opening_d,
                h=fan_plate_h + 0.2,
                anchor=BOTTOM
            );


        // ----------------------------------------------------
        // M3 pilot holes through the mounting plate
        // ----------------------------------------------------

        for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
            for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
                translate([x,y,-0.1])
                    cyl(
                        d=fan_tap_drill_d,
                        h=fan_plate_h + 0.2,
                        anchor=BOTTOM
                    );
    }
}


// ============================================================
// OUTER SQUARE -> ROUND TRANSITION
// ============================================================
//
// Bottom:
//   42 mm rounded square
//
// Top:
//   Ø84 mm circle
//
// The corner radius at the bottom is:
//
//   transition_corner_r
//
// which is explicitly:
//
//   fan_plate_corner_r
//
// Therefore the plate and manifold have matching corner
// geometry.
//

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
// INNER ROUND -> ROUND TRANSITION
// ============================================================
//
// IMPORTANT:
//
// This surface is independent from the outer surface.
//
// Inlet:
//   Ø39 mm
//
// Outlet:
//   Ø80 mm
//
// This intentionally produces a variable wall thickness.
//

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
// M3 TAPPING BOSSES
// ============================================================
//
// Four solid bosses are integrated into the manifold.
//
// They provide a straight cylindrical region in which an M3
// thread can be cut.
//
// The bosses are added BEFORE the pilot holes and nut pockets
// are subtracted.
//

module tap_bosses() {

    for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
        for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
            translate([
                x,
                y,
                fan_plate_h
            ])
                cyl(
                    d=tap_boss_d,
                    h=tap_boss_h,
                    anchor=BOTTOM
                );
}


// ============================================================
// M3 PILOT HOLES
// ============================================================
//
// Continuous Ø2.5 mm pilot hole.
//
// It passes through:
//
//   6 mm mounting plate
//   14 mm tapping boss
//
// The hole is intentionally open on both ends.
//

module tap_pilot_holes() {

    for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
        for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
            translate([
                x,
                y,
                -0.1
            ])
                cyl(
                    d=fan_tap_drill_d,
                    h=fan_plate_h + tap_boss_h + 0.2,
                    anchor=BOTTOM
                );
}


// ============================================================
// M3 HEX-NUT POCKETS
// ============================================================
//
// An M3 hex nut is inserted from the MANIFOLD side.
//
// The hexagonal pocket prevents the nut from rotating.
//
// The pocket is deliberately slightly larger than the nominal
// 5.5 mm across-flats nut dimension to allow for:
//
//   - 3D-printing tolerance
//   - insertion of the nut
//   - minor dimensional variation between manufacturers
//
// The pocket is NOT a through-hole.
//

module m3_nut_pockets() {

    for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
        for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
            translate([
                x,
                y,
                fan_plate_h + tap_boss_h - m3_nut_pocket_depth
            ])
                linear_extrude(
                    height=m3_nut_pocket_depth + 0.1
                )
                rotate([0,0,(x+y==0) ? -15: 15])
                hexagon(
                id=m3_nut_pocket_af,
                realign=false
    );

                }


// ============================================================
// ROUND OUTLET FLANGE
// ============================================================
//
// Outside diameter = 84 mm
// Inside diameter  = 80 mm
//
// The 84 mm dimension is the controlling dimension.
//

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
                h=outlet_flange_h + 0.2,
                anchor=BOTTOM
            );
    }
}


// ============================================================
// COMPLETE MANIFOLD
// ============================================================

difference() {

    // ========================================================
    // ADDITIVE GEOMETRY
    // ========================================================

    union() {

        // Fan interface
        fan_mounting_plate();

        // Main external square -> round transition
        outer_transition();

        // Integrated M3 mounting bosses
        tap_bosses();

        // Round outlet flange
        outlet_flange();
    }


    // ========================================================
    // SUBTRACTIVE GEOMETRY
    // ========================================================

    // Main Ø39 -> Ø80 airflow passage
    inner_transition();

    // Continuous M3 pilot holes
    tap_pilot_holes();

    // Internal hexagonal nut pockets
    m3_nut_pockets();
}
