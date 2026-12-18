// Parameters
height = 9.9;
fins = 5;
hole_diameter = 5.7;
tap_diameter = 4.25;
tab_offset = 4.7+1.2;
screw_offset = 24;
screw_length = 13;
screw_diameter = 5;
electrode_length = 15;
electrode_diameter = 6;
electrode_height = 9.1;
facets = 48;
screw_height = electrode_height+electrode_diameter/2+screw_length/2;


// Main model
difference() {
    // Extruded SVG
    linear_extrude(height = height)
        import("LICC8_nominal_size.svg");
    
    {
    // Through hole tab
    translate([tab_offset, height/2, height/2])
        rotate([90, 0, 0]) cylinder(h = height, d = tap_diameter, center = true, $fn = facets);
                   
    // electrode screw
    translate([screw_offset, 17, height/2])
        rotate([90, 0, 0]) cylinder(h = 12, d = tap_diameter, center = true, $fn = facets);
     }
     
}


difference() {
for (i = [0 : fins-1]) 
    {
    translate([0, 4.5, i*(1+(height-fins)/(fins-1))]) hull() {
    translate([0, 0, 0]) cube([20, 17.5, 0.1]);
    translate([0, 0, 0.15]) cube([20, 18, 0.7]);
    translate([0, 0, 0.9]) cube([20, 17.5, 0.1]);
    }
    }
    // fin removal
    translate([tab_offset, 9, height/2])
        rotate([90, 0, 0]) cube([5.5,5.5,height], center = true);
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
