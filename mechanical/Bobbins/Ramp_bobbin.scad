// ================================
// Rectangular Inductor Bobbin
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

module scallop() {
    linear_extrude(height = flange_thickness+1, scale=[1,0])
        rounded_rect(tube_breadth, 2*flange_radius, flange_radius);
    linear_extrude(height = flange_thickness+1)
        rounded_rect(tube_breadth, 1.1*flange_radius, wall_thickness);
    
}

module outer_body() {
    union() {
        // Tube
        linear_extrude(external_height) rounded_rect(tube_width, tube_breadth, wall_thickness + min_radius);
        // Flanges
        for (i=[0:num_flanges-1]) {
            translate([-(external_width-tube_width)/2,
                       -(external_breadth-tube_breadth)/2,
                       i*section_pitch])
            linear_extrude(height = flange_thickness) 
                rounded_rect(external_width, external_breadth, flange_radius);
        }
    }
}


// -------------------------------
// Parameters

internal_width = 35;
internal_breadth = 56;
external_width = 35+32;
external_height = 100;
wall_thickness = 1.5;
flange_thickness = 1.2;
num_sections = 8;
min_radius = 0.7;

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
    translate([wall_thickness, wall_thickness,-1])
        linear_extrude(external_height+2) 
            rounded_rect(internal_width, internal_breadth,min_radius);
    {
    //wire lead out hole
        translate([0,0,external_height-flange_thickness-0.01]) 
         cylinder(h = flange_thickness*2 , r1 = min_radius , r2 = 0, $fn=24);  
    // material removed from walls to allow the wire to make layer changes
    for (i=[1:num_sections-1]) {
        translate([
            -2*flange_radius, tube_breadth, i*section_pitch-0.01])
                rotate([0,0,-90]) scallop();
        }
    }
}