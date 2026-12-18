//
// 40 mm FAN -> SIX-LOBED OUTLET, 88.902–91.2 mm OD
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
//     2 mm plate thickness
//     Ø39 mm circular airflow opening
//     31.5 mm mounting-hole pitch
//
//   Outer manifold:
//     42 mm rounded square
//       -> six-lobed outlet, Ø88.902–91.2 mm
//     Outer corner radius parameter shared with mounting plate
//
//   Inner manifold:
//     Ø39 mm round
//       -> Ø84.9 mm round
//     Independent from outer loft
//     Variable wall thickness
//
//   Mounting:
//     M3 x 0.5 pilot holes
//     Ø2.5 mm tapping holes
//     M3 hex-nut pockets on manifold side
//
// Units: mm
//

include <BOSL2/std.scad>;

// V2.8: Add a pierced cable-management ear using the direct ear mesh.

// ============================================================
// INDEPENDENT INPUT PARAMETERS (mm)
// ============================================================

// Fan interface
fan_size = 40;
fan_plate_h = 2;
fan_plate_corner_r = 3;
fan_opening_d = 39;
fan_hole_pitch = 31.5;

// M3 mounting system
fan_tap_drill_d = 2.5;
m3_nut_af = 5.5;
m3_nut_clearance = 0.30;
m3_nut_thickness = 2.4;

// Round outlet
outlet_outer_d = 88.9; // Unmodulated reference OD
outlet_od_increase = 2; // Primary modulation diametric range
outlet_lobes = 6;
outlet_lobe_phase = 0; // Degrees; maximum on +X
outlet_wall = 2;
outlet_flange_h = 10;

// Torque ears (on the fan-facing exterior of the roof)
ear_count = 2;
ear_length = 18;
ear_thickness = 5;
ear_height = 8; // Axial projection toward fan side
ear_root_r = 2; // Root widening per side, not a true circular fillet
ear_corner_r = 2; // Rounded plan-view corners
ear_phase = 0;
ear_outer_r = 42; // Outer radial end of each ear

// Cable-management ear (fan corner, transverse cable-tie hole)
cable_ear_phase = 45;
cable_ear_length = 10;
cable_ear_thickness = 4;
cable_ear_height = 7;
cable_ear_root_r = 1;
cable_ear_corner_r = 1.5;
cable_ear_outer_r = 42;
cable_ear_hole_d = 3.5;

// Resolution and Boolean cutter overlap
ribs_per_lobe = 50;
rib_height = 0.15; // Radial peak-to-valley height
facets_per_rib = 8;
small_feature_fn = 240;
pilot_hole_fn = 60;
ear_fn = 24;
boolean_overlap = 0.1;

// ============================================================
// DERIVED PARAMETERS (dependency order)
// ============================================================
fan_plate_size = fan_size + 2;
transition_corner_r = fan_plate_corner_r;
outlet_inner_d = outlet_outer_d - 2*outlet_wall;
rib_count = outlet_lobes * ribs_per_lobe;
profile_points = rib_count * facets_per_rib;
outlet_outer_max_d = outlet_outer_d + outlet_od_increase + 2*rib_height;
transition_h = outlet_flange_h;
m3_nut_pocket_af = m3_nut_af + m3_nut_clearance;
m3_nut_pocket_depth = transition_h;
$fn = small_feature_fn;

ear_inner_r = ear_outer_r - ear_length;
cable_ear_inner_r = cable_ear_outer_r - cable_ear_length;
cable_ear_mid_r = (cable_ear_inner_r + cable_ear_outer_r)/2;

// Axial datums
transition_z = fan_plate_h;
outlet_z = transition_z + transition_h;
total_h = outlet_z + outlet_flange_h;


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
    m3_nut_pocket_af > m3_nut_af,
    "Nut pocket clearance is invalid."
);

assert(
    m3_nut_pocket_depth >= m3_nut_thickness,
    "Nut pocket is not deep enough for the nut."
);


// Additional parameter checks (current dimensions satisfy all checks).
assert(profile_points >= 4 && profile_points % 4 == 0,
       "Profile resolution must be a positive multiple of four.");
assert(fan_plate_corner_r >= 0 && 2*fan_plate_corner_r < fan_plate_size,
       "Invalid mounting plate corner radius.");
assert(fan_plate_h > 0 && transition_h > 0 && outlet_flange_h > 0,
       "Axial dimensions must be positive.");
assert(outlet_wall > 0, "Outlet wall must be positive.");
assert(outlet_od_increase >= 0, "OD modulation must only add material.");
assert(outlet_lobes >= 2 && outlet_lobes % 2 == 0,
       "Use a positive even lobe count for diametric symmetry.");
assert(ribs_per_lobe >= 1 && ribs_per_lobe == floor(ribs_per_lobe), "Invalid ribs per lobe.");
assert(facets_per_rib >= 4 && facets_per_rib % 4 == 0, "Use a multiple of four facets per rib.");
assert(rib_height >= 0, "Ribs must add material.");
assert(m3_nut_pocket_depth <= transition_h,
       "Nut pocket must not penetrate the mounting plate.");


assert(ear_count >= 1 && ear_count == floor(ear_count), "Invalid ear count.");
assert(ear_height > 0 && ear_length > 0 && ear_thickness > 0, "Invalid ear dimensions.");
assert(ear_corner_r > 0 && 2*ear_corner_r < min(ear_length, ear_thickness), "Invalid ear corner radius.");
assert(ear_root_r >= 0 && ear_inner_r > 0, "Invalid ear root.");
assert(sqrt(pow(ear_outer_r,2)+pow(ear_thickness/2+ear_root_r,2)) < outlet_outer_d/2,
       "Ear footprint must stay within reference outlet radius.");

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
// SINUSOIDAL OUTER OUTLET PROFILE
// ============================================================
function outlet_outer_profile(n=profile_points) =
    [for (i = [0:n-1])
        let(a = 360*i/n,
            t = a-outlet_lobe_phase,
            primary = (1 + cos(outlet_lobes*t))/2,
            // Independent additive ribbing; constant radial peak-to-valley height.
            secondary = rib_height * (1 + cos(rib_count*t))/2,
            r = outlet_outer_d/2 + outlet_od_increase/2 * primary + secondary)
        [r*cos(a), r*sin(a)]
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
// 42 x 42 x 2 mm
//
// Rounded corners.
// Ø39 mm circular opening.
// Four M3 pilot holes are cut in the final assembly.
//

module fan_mounting_plate() {

    difference() {

        // ----------------------------------------------------
        // 42 x 42 x 2 mm rounded plate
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

        translate([0,0,-boolean_overlap])
            cyl(
                d=fan_opening_d,
                h=fan_plate_h + 2*boolean_overlap,
                anchor=BOTTOM
            );


        // Pilot holes are cut once in the final assembly.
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
//   Six-lobed ribbed profile, Ø88.902–91.2 mm nominal
//
// The corner radius at the bottom is:
//
//   transition_corner_r
//
// which is explicitly:
//
//   fan_plate_corner_r
//
// The nominal corner radii match; tessellation may differ.
//

module outer_transition() {

    outer_bottom =
        profile_at_z(
            rounded_square_profile(
                fan_plate_size,
                transition_corner_r,
                profile_points
            ),
            transition_z
        );

    outer_top =
        profile_at_z(
            outlet_outer_profile(profile_points),
            outlet_z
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
//   Ø84.9 mm
//
// This intentionally produces a variable wall thickness.
//

module inner_transition() {

    inner_bottom =
        profile_at_z(
            circle_profile(
                fan_opening_d,
                small_feature_fn
            ),
            transition_z - boolean_overlap
        );

    inner_top =
        profile_at_z(
            circle_profile(
                outlet_inner_d,
                small_feature_fn
            ),
            outlet_z + boolean_overlap
        );

    skin(
        [inner_bottom, inner_top],
        slices=1,
        caps=true
    );
}


// ============================================================
// M3 MOUNTING CUTTERS
// ============================================================
// Hex pockets are cut directly into the manifold roof.

module fan_mounting_positions(z=0, orient_nut=false) {
    for (x = [-fan_hole_pitch/2, fan_hole_pitch/2])
        for (y = [-fan_hole_pitch/2, fan_hole_pitch/2])
            translate([x,y,z])
                rotate([0,0,orient_nut ? ((x+y==0) ? -15 : 15) : 0])
                    children();
}


// Pilot holes through the mounting plate only.
module tap_pilot_holes() {
    fan_mounting_positions(z=-boolean_overlap)
        cyl(d=fan_tap_drill_d,
            $fn=pilot_hole_fn,
            h=fan_plate_h + 2*boolean_overlap,
            anchor=BOTTOM);
}

// Full-depth hexagonal pockets, inserted from the manifold side.
// Preserve the original alternating +/-15 degree orientation.
module m3_nut_pockets() {
    fan_mounting_positions(
        z=outlet_z - m3_nut_pocket_depth,
        orient_nut=true
    )
        linear_extrude(height=m3_nut_pocket_depth + boolean_overlap)
            hexagon(id=m3_nut_pocket_af, realign=false);
}


// ============================================================
// ROUND OUTLET FLANGE
// ============================================================
//
// Outside diameter = 88.902–91.2 mm nominal
// Inside diameter  = 84.9 mm
//
// The outside diameter follows both independent modulations.
//

module outlet_flange() {

    z = outlet_z;

    difference() {

        // Same outer profile as the top of the roof loft.
        translate([0,0,z])
            linear_extrude(height=outlet_flange_h)
                polygon(points=outlet_outer_profile(profile_points));

        // Derived Ø84.9 mm inside
        translate([0,0,z-boolean_overlap])
            cyl(
                d=outlet_inner_d,
                $fn=small_feature_fn,
                h=outlet_flange_h + 2*boolean_overlap,
                anchor=BOTTOM
            );
    }
}


// ============================================================
// EXTERNAL ROOF TORQUE EARS
// ============================================================
// Direct low-resolution ear mesh. Nominal roof slope determines the
// exposed tip; the wide root extends to the outlet datum to guarantee
// overlap with the roof. Final airflow subtraction clears the bore.
function ear_plan(extra=0, length=ear_length, thickness=ear_thickness,
                  corner=ear_corner_r, outer=ear_outer_r) =
    let(hx=length/2, hy=thickness/2+extra,
        r=corner, mid=outer-length/2,
        centers=[[hx-r,hy-r],[-hx+r,hy-r],[-hx+r,-hy+r],[hx-r,-hy+r]])
    [for(c=[0:3], i=[0:ear_fn/4-1])
        let(a=90*c+90*i/(ear_fn/4-1))
        [mid+centers[c][0]+r*cos(a),centers[c][1]+r*sin(a)]];

// Approximate roof slope along the radial ear axis, including phase.
function ear_roof_z(p,angle) =
    let(t=angle-outlet_lobe_phase,
        rb=fan_plate_size/2/max(abs(cos(angle)),abs(sin(angle))),
        rt=outlet_outer_d/2+outlet_od_increase/4*(1+cos(outlet_lobes*t))
            +rib_height/2*(1+cos(rib_count*t)))
    transition_z+transition_h*min(1,max(0,(p[0]-rb)/(rt-rb)));

module direct_roof_ear(angle, length=ear_length, thickness=ear_thickness,
                       height=ear_height, root_extra=ear_root_r,
                       corner=ear_corner_r, outer=ear_outer_r) {
    mid=outer-length/2;
    tip=ear_plan(0,length,thickness,corner,outer);
    root=ear_plan(root_extra,length,thickness,corner,outer);
    n=len(tip);
    points=concat(
        [for(p=tip) [p[0],p[1],ear_roof_z(p,angle)-height]],
        [for(p=root) [p[0],p[1],min(outlet_z-boolean_overlap,ear_roof_z(p,angle)+1)]],
        [for(p=root) [p[0],p[1],outlet_z]],
        [[mid,0,ear_roof_z([mid,0],angle)-height],
         [mid,0,outlet_z]]);
    // OpenSCAD uses clockwise faces viewed from outside.
    faces=concat(
        [for(i=[0:n-1]) [3*n,i,(i+1)%n]],
        [for(k=[0:1],i=[0:n-1]) each
            [[k*n+i,(k+1)*n+i,(k+1)*n+(i+1)%n],
             [k*n+i,(k+1)*n+(i+1)%n,k*n+(i+1)%n]]],
        [for(i=[0:n-1]) [3*n+1,2*n+(i+1)%n,2*n+i]]);
    rotate([0,0,angle]) polyhedron(points=points,faces=faces,convexity=4);
}

module torque_ears() {
    for(i=[0:ear_count-1]) direct_roof_ear(ear_phase+360*i/ear_count);
}

// ============================================================
// CABLE MANAGEMENT
// ============================================================
module cable_ear() {
    direct_roof_ear(cable_ear_phase, cable_ear_length,
        cable_ear_thickness, cable_ear_height, cable_ear_root_r,
        cable_ear_corner_r, cable_ear_outer_r);
}

module cable_ear_piercing() {
    rotate([0,0,cable_ear_phase])
        translate([cable_ear_mid_r,0,
            ear_roof_z([cable_ear_mid_r,0],cable_ear_phase)-cable_ear_height/2])
            rotate([90,0,0])
                cylinder(d=cable_ear_hole_d,
                    h=cable_ear_thickness+2*cable_ear_root_r+2*boolean_overlap,
                    center=true,$fn=ear_fn);
}

assert(cable_ear_hole_d > 0 && cable_ear_hole_d < min(cable_ear_height,cable_ear_length),
       "Invalid cable ear piercing.");
assert(cable_ear_corner_r > 0 && 2*cable_ear_corner_r < min(cable_ear_length,cable_ear_thickness),
       "Invalid cable ear corner radius.");
assert(cable_ear_inner_r > fan_hole_pitch/sqrt(2)+m3_nut_pocket_af/sqrt(3),
       "Cable ear must clear the mounting pocket.");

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

        // Round outlet flange
        outlet_flange();

        // External torque ears
        torque_ears();

        // Cable-management ear
        cable_ear();
    }


    // ========================================================
    // SUBTRACTIVE GEOMETRY
    // ========================================================

    // Main Ø39 -> Ø84.9 airflow passage
    inner_transition();

    // M3 pilot holes through the mounting plate
    tap_pilot_holes();

    // Internal hexagonal nut pockets
    m3_nut_pockets();

    // Transverse cable-tie piercing
    cable_ear_piercing();
}
