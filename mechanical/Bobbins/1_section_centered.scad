// ================================
// Spider drive
// ================================
inch = 25.4;
function in(x) = x * inch;

outer_d = in(1 + 5/8);
center_d = in(1);
hole_d = in(1);
ref_d = in(3/8);

$fn = 96;

r = (hole_d/2) + (ref_d/2);

// full 2D profile
module profile2d() {
    difference() {
        circle(d = outer_d);
        circle(d = center_d);
        for (a = [0,120,240]) {
            rotate(a)
            translate([r,0]) circle(d = hole_d);
        }
    }
}

// isolate one lobe
module lobe2d() {
offset(0.3) intersection() {
    profile2d();
    translate([-ref_d,0]) circle(d = hole_d);
}
}

module spider2d() {
for (a = [0,120,240]) {
rotate(a) lobe2d();
}
}

module drive() {
    difference() {
    circle(d = outer_d);
    spider2d();
    circle(d = shaft_size);

}
}

// build drive plug
module drive_plug() {
    translate([0,0,0]) 
{
    difference() {
    linear_extrude(external_height/2+twall_thickness, scale=[(external_width+0.5)/external_width,(external_breadth+0.5)/external_breadth]) 
            rounded_rect(internal_width-0.5, internal_breadth-0.5, min_radius);
    cylinder(h=external_height, d=shaft_size);
    translate([-8.5,-18,0]) cylinder(h=external_height/2-flange_thickness, d=shaft_size);
    translate([-8.5,18,0]) cylinder(h=external_height/2-flange_thickness, d=shaft_size);
    translate([8.5,-18,0]) cylinder(h=external_height/2-flange_thickness, d=shaft_size);
    translate([8.5,18,0]) cylinder(h=external_height/2-flange_thickness, d=shaft_size);
    translate([-13,-6,0]) cylinder(h=external_height/2-flange_thickness, d=6.2);
    translate([-13,6,0]) cylinder(h=external_height/2-flange_thickness, d=6.2);
    translate([13,-6,0]) cylinder(h=external_height/2-flange_thickness, d=6.2);
    translate([13,6,0]) cylinder(h=external_height/2-flange_thickness, d=6.2);
    }
    translate([0,0,external_height/2+twall_thickness]) linear_extrude(17) drive();
}
}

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
        linear_extrude(external_height) //main tube 
            rounded_rect(tube_width, tube_breadth, wall_thickness + min_radius);
        translate([tube_width/2, tube_breadth/2, external_height]) 
            cylinder(r=tube_width/8, h=8, $fn=24 );//turret with perforation
        translate([tube_width/2, -tube_breadth/2, external_height]) 
            cylinder(r=tube_width/8, h=8, $fn=24 );//turret blank
        translate([0, internal_breadth/2+wall_thickness, external_height])//side 
            linear_extrude(height =  8, scale=[1,0.5])
                    rounded_rect(external_width-flange_radius, 2*wall_thickness, min_radius);
        translate([0, -internal_breadth/2-wall_thickness, external_height])//side
            linear_extrude(height =  8, scale=[1,0.5]) 
                    rounded_rect(external_width-flange_radius, 2*wall_thickness, min_radius);
        
        translate([-internal_width/2-wall_thickness, 0, external_height])//HVspacer
            linear_extrude(height =  twall_thickness) 
                    rounded_rect(wall_thickness, external_breadth-flange_radius, min_radius);
        
        translate([internal_width/2+wall_thickness, 0, external_height])//HVspacer
            linear_extrude(height =  twall_thickness) 
                    rounded_rect(wall_thickness, external_breadth-flange_radius, min_radius);
        
        translate([-internal_width/2-wall_thickness, 0, -twall_thickness])//HVspacer
            linear_extrude(height =  twall_thickness) 
                    rounded_rect(wall_thickness, external_breadth-flange_radius, min_radius);

        translate([internal_width/2+wall_thickness, 0, -twall_thickness])//HVspacer
            linear_extrude(height =  twall_thickness) 
                    rounded_rect(wall_thickness, external_breadth-flange_radius, min_radius);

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
internal_breadth = (55+1);             // core plus clearance
external_width = (33+2)+(34-2);      // core and the window span minus clearance

external_height = 102;
wall_thickness = 3.2;
twall_thickness = 1.5; // the thickness used on the 8 section bobbin
flange_thickness = wall_thickness;
num_sections = 1;
min_radius = 0.7;
shaft_size = 15.35;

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
echo("Turns per section:", floor(460/(num_sections*4.44*50*1.75*(internal_width-1)*(internal_breadth-1)*1e-6)));
echo("Gulley width:", section_height, "Gulley depth:", flange_radius-1);
echo("Gulley CSA:", round(section_height*(flange_radius-1)) );


// -------------------------------
// Build (X/Y centered only)
module bobbin() { 
difference() {
    // Outer tube + flanges
    outer_body();

    // Inner void
    translate([0, 0, -1])
        linear_extrude(external_height+2) 
            rounded_rect(internal_width, internal_breadth, min_radius);

    // Wire lead out hole
    translate([tube_width/2, tube_breadth/2, external_height-flange_thickness-0.01]) 
            cylinder(h = 21 , r1 = 1.4, $fn=24);
    translate([tube_width/2, -tube_breadth/2, external_height]) 
            cylinder(h = 21 , r = 1.4, $fn=24);
    
}
}
//bobbin();
//translate([0,0,external_height*0.5]) drive_plug();
drive_plug();
