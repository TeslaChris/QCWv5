// ================================
// Rectangular Inductor Bobbin
// With HV-safe Sloped Ramps Breaking Out of Flanges
// ================================

// -------------------------------
// Modules

module rounded_rect(w, h, r) {
    r = min(r, w/2, h/2);
    hull() {
        for (x = [r, w-r])
        for (y = [r, h-r])
            translate([x, y]) circle(r=r, $fn=48);
    }
}

module flange() {
    linear_extrude(height = flange_thickness)
        rounded_rect(external_width, external_breadth, flange_radius);
}

module ramp_positive() {
    linear_extrude(height = flange_thickness*2/3, scale=[1,0])
        square([tube_breadth, flange_radius], center=false);
}

module outer_body() {
    union() {
        // Tube
        cube([tube_width, tube_breadth, external_height]);

        // Flanges
        for (i=[0:num_flanges-1]) {
            translate([-(external_width-tube_width)/2,
                       -(external_breadth-tube_breadth)/2,
                       i*section_pitch])
                flange();
        }
    }
}

module inner_void() {
    union() {
        cube([internal_width, internal_breadth, external_height]);

        for (i=[0:num_sections-1]) {
            translate([0,0,i*section_pitch + flange_thickness])
                cube([internal_width, internal_breadth, section_height]);
        }
    }
}

// -------------------------------
// Parameters

internal_width = 35;
internal_breadth = 56;
external_width = 35+32;
external_height = 100;
wall_thickness = 2;
flange_thickness = 4;
num_sections = 1;


// -------------------------------
// Derived

tube_width = internal_width + 2*wall_thickness;
tube_breadth = internal_breadth + 2*wall_thickness;
external_breadth = external_width + internal_breadth - internal_width;
flange_radius = (external_width-tube_width)/2;

num_flanges = num_sections + 1;
section_height = (external_height - num_flanges*flange_thickness)/num_sections;
section_pitch = section_height + flange_thickness;

// -------------------------------
// Build

difference() {
    // Outer tube + flanges
    outer_body();

    // Inner void
    translate([wall_thickness, wall_thickness, 0])
        inner_void();
    {
    translate([-wall_thickness/2, -wall_thickness/2, num_sections*section_pitch]) cylinder(h = flange_thickness*2 , r = wall_thickness*0.707 , $fn=24);    
    }
}