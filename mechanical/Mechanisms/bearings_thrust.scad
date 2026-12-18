include <BOSL2/std.scad>
include <BOSL2/ball_bearings.scad>

// ---------------- SETTINGS ----------------
PREVIEW_MODE = true;   // ← set to false for final render
BASE_SIZE = 30;       // target visual size for all bearings
SPACING_X = 45;
SPACING_Y = 45;

// resolution control
$fn = PREVIEW_MODE ? 24 : 72;


// ---------------- THRUST BEARING ----------------
function thrust_bearing_info(size) =
    let(data = [
        ["51100", 10, 24, 9],
        ["51102", 15, 28, 9],
        ["51105", 25, 42, 11],
        ["51108", 40, 60, 13]
    ])
    let(found = search([size], data, 1)[0])
    assert(found!=[], str("Unsupported thrust bearing: ", size))
    [ data[found][1], data[found][2], data[found][3] ];

module thrust_bearing(size) {
    info = thrust_bearing_info(size);
    id = info[0];
    od = info[1];
    h  = info[2];

    washer_t = h * 0.3;
    gap = h * 0.4;

    // simplified in preview
    if (PREVIEW_MODE) {
        difference() {
            cylinder(d=od, h=h, center=true);
            cylinder(d=id, h=h+1, center=true);
        }
    } else {
        union() {
            // washers
            translate([0,0,-h/2 + washer_t/2])
                difference() {
                    cylinder(d=od, h=washer_t, center=true);
                    cylinder(d=id, h=washer_t+1, center=true);
                }
            translate([0,0,h/2 - washer_t/2])
                difference() {
                    cylinder(d=od, h=washer_t, center=true);
                    cylinder(d=id, h=washer_t+1, center=true);
                }

            // balls (reduced count even in render)
            ball_count = 10;
            pitch_d = (id + od)/2;
            for (i=[0:ball_count-1]) {
                rotate([0,0,i*360/ball_count])
                    translate([pitch_d/2,0,0])
                        sphere(d=gap*0.8);
            }
        }
    }
}


// ---------------- HELPERS ----------------

// get OD for scaling (works for both types)
function get_od(name) =
    (name[0] == "5")  // crude check for thrust series
        ? thrust_bearing_info(name)[1]
        : ball_bearing_info(name)[1];

// auto scale to normalize visual size
module scaled_item(name, is_thrust=false) {
    od = get_od(name);
    s = BASE_SIZE / od;

    scale([s,s,s]) {
        if (is_thrust)
            thrust_bearing(name);
        else
            ball_bearing(name);
    }

    // label
    translate([0, -BASE_SIZE*0.8, -2])
        linear_extrude(height=1)
            text(name, size=4, halign="center");
}


// row layout
module row(names, y=0, thrust=false) {
    for (i = [0:len(names)-1]) {
        translate([i*SPACING_X, y, 0])
            scaled_item(names[i], thrust);
    }
}


// ---------------- CATALOGUE ----------------

// Standard
row(["6000","6200","6301","6403"], 0);

// Thin
row(["6800","6900","6803","6903"], -SPACING_Y);

// Inch
row(["R4","R8","R12","R16"], -2*SPACING_Y);

// Shielded
row(["608ZZ","6202ZZ","6303ZZ","6902ZZ"], -3*SPACING_Y);

// Flanged mini
row(["MF63ZZ","MF105ZZ","MF128ZZ","MF148ZZ"], -4*SPACING_Y);

// Flanged metric
row(["F683ZZ","F688ZZ","F6902ZZ","F6003ZZ"], -5*SPACING_Y);

// Mini
row(["608","629","635"], -6*SPACING_Y);

// 🆕 Thrust bearings
row(["51100","51102","51105","51108"], -7*SPACING_Y, thrust=true);
