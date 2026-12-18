// ================================
// Parametric Rectangular Inductor Bobbin
// ================================

// --- Parameters ---
internal_width = 22;     // Width of the central pole including mechanical clearance
internal_breadth = 41;   // Breadth of the central pole including mechanical clearances
external_width = 50;     // Total external width including flanges
external_height = 100;   // Total height of bobbin
wall_thickness = 2;      // Thickness of tube walls
num_sections = 8;        // Number of separate winding sections
section_spacing = 1;     // Flange thickness

// --- Derived Dimensions ---
tube_width = internal_width + 2 * wall_thickness;
tube_breadth = internal_breadth + 2 * wall_thickness;
external_breadth = external_width + internal_breadth - internal_width;  
num_flanges = num_sections+1;
section_height = (external_height-num_flanges*wall_thickness)/num_sections;
section_pitch = section_height+wall_thickness;

// ================================
// Parametric Rectangular Inductor Bobbin
// With Flanges + Section Dividers
// ================================

// --- Parameters ---
internal_width = 22;     
internal_breadth = 41;   
external_width = 50;     
external_height = 100;   
wall_thickness = 2;      
num_sections = 8;        
section_spacing = 1;     // (not used directly; using wall_thickness for flanges)

// --- Derived Dimensions ---
tube_width = internal_width + 2 * wall_thickness;
tube_breadth = internal_breadth + 2 * wall_thickness;

// Outer flange footprint
external_breadth = external_width + internal_breadth - internal_width;

// Flanges = sections + 1 (top + bottom + dividers)
num_flanges = num_sections + 1;

// Height of each winding window
section_height = (external_height - num_flanges * wall_thickness) / num_sections;

// दूरी between repeating features
section_pitch = section_height + wall_thickness;


// ================================
// Modules
// ================================

// Outer solid (tube + flanges)
module outer_body() {
    union() {
        // Continuous tube
        cube([tube_width, tube_breadth, external_height], center=false);

        // Flanges (including top/bottom + dividers)
        for (i = [0:num_flanges-1]) {
            translate([
                -(external_width - tube_width)/2,
                -(external_breadth - tube_breadth)/2,
                i * section_pitch
            ])
            cube([external_width, external_breadth, wall_thickness], center=false);
        }
    }
}

// Inner void (center pole clearance + winding windows)
module inner_void() {
    union() {
        // Central pole clearance (full height)
        cube([internal_width, internal_breadth, external_height], center=false);

        // Window openings (leave divider walls intact)
        for (i = [0:num_sections-1]) {
            translate([0, 0, i * section_pitch + wall_thickness])
                cube([internal_width, internal_breadth, section_height], center=false);
        }
    }
}


// ================================
// Final Geometry
// ================================

difference() {
    outer_body();

    // Align inner cut with tube walls
    translate([wall_thickness, wall_thickness, 0])
        inner_void();
}