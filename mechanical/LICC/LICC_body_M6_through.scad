include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// Parameters
height = 9.9;
fins = 5;
thread_diameter = 6;
thread_pitch = 1;
thread_slop = 0; // Adjust after manufacturing trials
fin_clearance = 6.6;
clamp_exit_diameter = 7; // Cylindrical relief at castellated underside
clamp_exit_depth = 1.2; // From nominal bottom Y=0 into body
profile_height = 23;
cut_overrun = 2;
tab_offset = 4.7+1.2;
screw_offset = 23.978891;
screw_length = 13;
screw_diameter = thread_diameter;
electrode_length = 15;
electrode_diameter = 5; // [5, 6]
profile_file = electrode_diameter == 5 ? "LICC8_5mm_round_roots.svg" : "LICC8_6mm_round_roots.svg";
electrode_height = profile_height - 13.883140;
facets = 48;
screw_height = electrode_height+electrode_diameter/2+screw_length/2;


assert(electrode_diameter == 5 || electrode_diameter == 6, "Select 5 or 6 mm electrode");

// Internal thread cutting tool, centred on the Y axis.
module m6_internal_cut(length) {
    rotate([90, 0, 0])
        threaded_rod(d=thread_diameter, l=length,
                     pitch=thread_pitch, internal=true,
                     anchor=CENTER, $slop=thread_slop, $fn=96);
}

// Cut threads after combining body and fins so no fin can refill a hole.
difference() {
    union() {
        linear_extrude(height=height) import(profile_file);
        difference() {
            for (i = [0 : fins-1]) {
                translate([0, 4.5, i*(1+(height-fins)/(fins-1))]) hull() {
                    cube([20, 17.5, 0.1]);
                    translate([0, 0, 0.15]) cube([20, 18, 0.7]);
                    translate([0, 0, 0.9]) cube([20, 17.5, 0.1]);
                }
            }
            translate([tab_offset, 9, height/2])
                rotate([90, 0, 0]) cube([fin_clearance, fin_clearance, height], center=true);
        }
    }
    // Mounting thread unchanged; clamp thread spans the entire profile.
    translate([tab_offset, height/2, height/2]) m6_internal_cut(height);
    translate([screw_offset, profile_height/2, height/2])
        m6_internal_cut(profile_height + 2*cut_overrun);
    // Coaxial counterbore: remove castellations at the underside exit.
    translate([screw_offset, -cut_overrun, height/2])
        rotate([-90, 0, 0])
            cylinder(h=clamp_exit_depth+cut_overrun,
                     d=clamp_exit_diameter, $fn=96);
}

//translate([screw_offset, screw_height, height/2])
//        rotate([90, 0, 0]) cylinder(h = screw_length, d = screw_diameter, center = true, $fn = facets);
//translate([screw_offset, electrode_height, height/2])
//        cylinder(h = electrode_length, d = electrode_diameter, center = true, $fn = facets);

//cube([30, 22, 10]);
//Kupferschiene Cu-flach blank mit gerundeten Kanten
//Cu-ETP, EN 13601-CW004A
//standard electrical copper; cheaper
//https://www.el-grosshandel.ch
//Flachstangen Kupfer EN CW004A (E-Cu) / 
//EN CW009A (Cu-OFE) H065 / R230 (halbhart) gezogen
//high-purity oxygen-free copper; premium 101.5% conductivity
//https://shop.d-a.ch
