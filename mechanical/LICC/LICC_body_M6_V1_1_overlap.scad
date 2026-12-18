include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// Parameters
height = 9.9;
fins = 5;
thread_diameter = 6;
thread_pitch = 1;
thread_slop = 0; // Adjust after manufacturing trials
clamp_exit_diameter = 7; // Cylindrical relief at castellated underside
clamp_exit_depth = 1.2; // From nominal bottom Y=0 into body
profile_height = 23;
cut_overrun = -0.5*thread_pitch; // Thread termination only
relief_overrun = 2; // Independent clearance below nominal underside
// Actual mounting tab upper face: SVG y=18.169019 mm.
tab_top = profile_height - 18.169019;
boolean_overlap = 0.020; // Positive axial overlap at cutter junctions
entry_chamfer = 0.5; // 45 degree lead-in, radial and axial
bottom_face = clamp_exit_depth;
thread_entry_diameter = thread_diameter + 2*entry_chamfer;
fin_clearance = thread_entry_diameter; // Match tapping access to M6 lead-in diameter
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

// Helical cutter length is adjusted independently of relief geometry.
module through_thread(x, y_low, y_high) {
    translate([x, (y_low+y_high)/2, height/2])
        m6_internal_cut(y_high-y_low+2*cut_overrun);
}

// Extend the 45 degree cones outside the finished faces without
// changing their nominal diameter at those faces. A short coaxial
// cylindrical bridge overlaps the natural thread cutter ends.
module lead_in(x, y_face, inward) {
    bridge_end = max(entry_chamfer, -cut_overrun) + boolean_overlap;
    translate([x, y_face-inward*boolean_overlap, height/2])
        rotate([-90*inward,0,0])
            cylinder(h=entry_chamfer+boolean_overlap,
                     d1=thread_entry_diameter+2*boolean_overlap,
                     d2=thread_diameter, $fn=96);
    // Use a bore smaller than the nominal thread minor diameter so
    // the bridge does not erase the first helical thread crest.
    bridge_d = thread_diameter-1.3*thread_pitch;
    translate([x, y_face+inward*(entry_chamfer-boolean_overlap), height/2])
        rotate([-90*inward,0,0])
            cylinder(h=bridge_end-entry_chamfer+boolean_overlap,
                     d=bridge_d, $fn=96);
}

module bottom_relief(x) {
    translate([x, -relief_overrun, height/2]) rotate([-90,0,0])
        cylinder(h=bottom_face+relief_overrun, d=clamp_exit_diameter, $fn=96);
    lead_in(x, bottom_face, 1);
}

module top_lead_in(x, y_top) {
    lead_in(x, y_top, -1);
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
            // Preserve existing fin-only access cut position and length.
            translate([tab_offset, 9, height/2])
                rotate([90, 0, 0]) cube([fin_clearance, fin_clearance, height], center=true);
        }
    }
    // Finished thread spans measured from the spotfaced underside.
    through_thread(tab_offset, bottom_face, tab_top);
    through_thread(screw_offset, bottom_face, profile_height);
    for (x = [tab_offset, screw_offset]) bottom_relief(x);
    top_lead_in(tab_offset, tab_top);
    top_lead_in(screw_offset, profile_height);
    // Keep the electrode seating surfaces unchanged; the clamp helix
    // remains continuous in phase across the interrupted pocket.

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
