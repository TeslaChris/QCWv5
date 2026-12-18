include <BOSL2/std.scad>

$fn = 96;

// ---------------- PARAMETERS ----------------
planet_d = 80;
planet_r = planet_d/2;

planet_count = 4;   // 3 or 4 supported

clearance = 1.2;    // physical envelope clearance (mm)
compliance = 2.0;    // carrier shift magnitude (mm)
planet_flex = 1.0;   // radial float per planet (mm)

// load vector (direction of wire tension)
load_angle = 0;      // degrees
load_mag = 1;        // normalized (0..1)

// ---------------- DERIVED GEOMETRY ----------------
sun_r_min =
    (planet_r / sin(180/planet_count))
    - planet_r
    - clearance;

sun_r = sun_r_min;

// orbit radius (nominal)
orbit_r = sun_r + planet_r + clearance;

// ---------------- LOAD VECTOR ----------------
lx = load_mag * cos(load_angle);
ly = load_mag * sin(load_angle);

// carrier compliance shift (global system response)
carrier_dx = compliance * lx;
carrier_dy = compliance * ly;

// drum reacts opposite (equilibrium)
drum_dx = -0.6 * carrier_dx;
drum_dy = -0.6 * carrier_dy;

// ---------------- COMPONENTS ----------------
module sun() {
    color("gray")
    cylinder(r=sun_r, h=25, center=true);
}

module planet() {
    color("orange")
    difference() {
        cylinder(d=planet_d, h=18, center=true);
        cylinder(d=18, h=25, center=true);
    }
}

module drum() {
    color("silver")
    translate([drum_dx, drum_dy, 10])
    cylinder(r=orbit_r + planet_r + 6, h=30, center=true);
}

// ---------------- PLANET EQUILIBRIUM ----------------
module planets() {

    for (i = [0:planet_count-1]) {

        angle = i * 360 / planet_count;

        // nominal position
        px = orbit_r * cos(angle);
        py = orbit_r * sin(angle);

        // project load bias onto each planet
        load_projection =
            cos(angle - load_angle);

        // radial compliance shift (compressed on loaded side)
        r_shift = planet_flex * load_projection;

        // final position (compliance equilibrium)
        x = px + carrier_dx + r_shift * cos(angle);
        y = py + carrier_dy + r_shift * sin(angle);

        translate([x, y, 0])
        planet();
    }
}

// ---------------- ASSEMBLY ----------------
module assembly() {
    drum();
    planets();
    sun();
}

assembly();