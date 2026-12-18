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
            translate([x - w/2, y - h/2])  // center X/Y only
                circle(r=r, $fn=24);
    }
}

module scallop() {
    linear_extrude(height = flange_thickness/2, scale=[1,0])
       rounded_rect(tube_breadth, 2*flange_radius, flange_radius);
    linear_extrude(height = flange_thickness+1)
        rounded_rect(tube_breadth, wall_thickness, wall_thickness);
}

module outer_body() {
    union() {
        // Tube (Z unchanged)
        linear_extrude(external_height) 
            rounded_rect(tube_width, tube_breadth, wall_thickness + min_radius);
        translate([tube_width/2, tube_breadth/2, external_height]) 
            cylinder(r=tube_width/8, h=10, $fn=24 );
        translate([tube_width/2, -tube_breadth/2, external_height]) 
            cylinder(r=tube_width/8, h=10, $fn=24 );
        translate([0, internal_breadth/2+wall_thickness, external_height]) 
            linear_extrude(height =  10, scale=[1,0.5]) 
                    rounded_rect(external_width-2*wall_thickness, 2*wall_thickness, min_radius);
        translate([0, -internal_breadth/2-wall_thickness, external_height]) 
            linear_extrude(height =  10, scale=[1,0.5]) 
                    rounded_rect(external_width-2*wall_thickness, 2*wall_thickness, min_radius);
        
        

        // Flanges
        for (i=[0:num_flanges-1]) {
            translate([0, 0, i*section_pitch])
                linear_extrude(height = flange_thickness) 
                    rounded_rect(external_width, external_breadth, flange_radius);
        }
    }
}

// -------------------------------
// Parameters

internal_width = (33+2);             // core plus band
internal_breadth = 55+1;             // core plus clearance
external_width = (33+2)+(34-2);      // core and the window span minus clearance

external_height = 100;
wall_thickness = 4;
flange_thickness = wall_thickness;
num_sections = 1;
min_radius = 0.7;

// -------------------------------
// Derived

tube_width = internal_width + 2*wall_thickness;
tube_breadth = internal_breadth + 2*wall_thickness;
external_breadth = external_width + internal_breadth - internal_width;
flange_radius = (external_width - tube_width)/2;

num_flanges = num_sections + 1;
section_height = (external_height - num_flanges*flange_thickness)/num_sections;
section_pitch = section_height + flange_thickness;

echo("Tube width:", internal_width, "Tube breadth:", internal_breadth);
echo("Core Sat V/t:", 4.44*50*1.85*(internal_width-2)*(internal_breadth-1)*1e-6);
echo("Turns per section:", floor(460/(num_sections*4.44*50*1.85*(internal_width-2)*(internal_breadth-1)*1e-6)));
echo("Gulley width:", section_height, "Gulley depth:", flange_radius-1);
echo("Gulley CSA:", round(section_height*(flange_radius-1)) );


// -------------------------------
// Build (X/Y centered only)
difference() {
    // Outer tube + flanges
    outer_body();

    // Inner void
    translate([0, 0, -1])
        linear_extrude(external_height+2) 
            rounded_rect(internal_width, internal_breadth, min_radius);

    // Wire lead out hole
    translate([tube_width/2, tube_breadth/2, external_height-flange_thickness-0.01]) 
            cylinder(h = 21 , r1 = min_radius, r2 = tube_width/8-2, $fn=24);
    translate([tube_width/2, -tube_breadth/2, external_height]) 
            cylinder(h = 21 , r = 1.4, $fn=24);
    

}