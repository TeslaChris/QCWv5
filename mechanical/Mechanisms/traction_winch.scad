include <BOSL2/std.scad>
include <BOSL2/attachments.scad>

$fn = 96;

// ---------------- HARDWARE ----------------
planet_d = 80;
planet_r = planet_d/2;

planet_count = 4;
assert(planet_count == 3 || planet_count == 4);

// ---------------- MATERIAL / CLEARANCE ----------------
clearance = 1.5;
deflection_allowance = 1.0;

// ---------------- SUN (AUTO-SIZED) ----------------
sun_r_min =
    (planet_r / sin(180/planet_count))
    - planet_r
    - clearance;

sun_r = sun_r_min + deflection_allowance;

// ---------------- GEOMETRY ----------------
orbit_r = sun_r + planet_r + clearance;

drum_contact_r = sun_r + 2*planet_r + 2*clearance;
drum_wall = 5;
drum_outer_r = drum_contact_r + drum_wall;

// ---------------- LOAD MODEL ----------------
// user-controlled "load direction"
load_angle = 60;          // degrees
load_shift = 4;          // mm (effective elastic displacement)

dx = load_shift * cos(load_angle);
dy = load_shift * sin(load_angle);

// ---------------- COMPONENTS ----------------
module sun() {
    color("gray")
    cylinder(r=sun_r, h=30, center=true);
}

module planet() {
    color("orange")
    difference() {
        cylinder(d=planet_d, h=20, center=true);
        cylinder(d=15, h=25, center=true);
    }
}

module drum() {
    color("silver")
    translate([dx, dy, 0])   // <<< key feature: loaded eccentricity
    difference() {
        cylinder(r=drum_outer_r, h=40, center=true);
        cylinder(r=drum_contact_r, h=45, center=true);
    }
}

// ---------------- PLACEMENT ----------------
module planets() {
    for(i = [0:planet_count-1]) {
        rotate([0,0,i*360/planet_count])
        translate([orbit_r,0,0])
        planet();
    }
}

// ---------------- ASSEMBLY ----------------
module assembly() {
    drum();
    translate([2*dx/3, 2*dy/3, 0])   // <<< key feature: loaded eccentricity
planets();
    sun();
}

assembly();