include <BOSL2/std.scad>;

$fn = 24;

// --- Parameters ---
motor_body = 86;          // square body
shaft_hole = 73.2;        // shaft diameter
mount_hole = 5;           // diameter of mounting holes
mount_spacing = 69;       // center-to-center
bracket_thickness = 2;    // base plate thickness
bracket_height = motor_body/2; // upright bracket

// Side mounting holes
        mount_positions_side = [
            [-mount_spacing/2, (motor_body-mount_spacing)/2],
            [-mount_spacing/2, bracket_height - (motor_body-mount_spacing)/2],
            [ mount_spacing/2, (motor_body-mount_spacing)/2],
            [ mount_spacing/2, bracket_height - (motor_body-mount_spacing)/2],
            [ 0, (motor_body-mount_spacing)/2],
            [ 0, bracket_height - (motor_body-mount_spacing)/2]
        ];
//skeleton holes
        mount_positions_skeleton = [
            [ mount_spacing/4, bracket_height/2],
            [ -mount_spacing/4, bracket_height/2]
        ];
// Front mounting holes
        mount_positions_front = [
            [-mount_spacing/2, -mount_spacing/2],
            [-mount_spacing/2, mount_spacing/2],
            [ mount_spacing/2, -mount_spacing/2],
            [ mount_spacing/2, mount_spacing/2]
        ];

// --- Flattened bracket ---
difference() {

    // --- Base plate + uprights ---
    union() {
        //tube
        cylinder(h=bracket_height, r=shaft_hole/2+bracket_thickness, $fn = 192);
        // Base plate
            cuboid([motor_body, motor_body, bracket_thickness],                       rounding=1,anchor=BOTTOM);
         // Top plate
            translate ([0,0,bracket_height]) cuboid([motor_body, motor_body,            bracket_thickness], rounding=1,anchor=TOP);

        // Left upright, relative to center
        translate([-motor_body/2, 0, bracket_height/2])
            cuboid([bracket_thickness, motor_body, bracket_height],
                   rounding=1, anchor=LEFT);

        // Right upright, relative to center
        translate([motor_body/2, 0, bracket_height/2])
            cuboid([bracket_thickness, motor_body, bracket_height],
                   rounding=1, anchor=RIGHT);
        // Right upright, relative to center
        for(pos = mount_positions_front)
            translate([pos[0], pos[1], 0])
                cylinder(h=bracket_height, r=mount_hole, $fn = 96);
        for(pos = mount_positions_side)
            translate([-motor_body/2, pos[0], pos[1]])
                rotate([0,90,0])
                    cylinder(h=motor_body, r=mount_hole, $fn = 96);
       
    }

    // --- Holes to subtract ---
    union() {
        // Shaft hole
        translate([0,0,-1])
            cylinder(h=bracket_height+2, r=shaft_hole/2, $fn = 96);

        
        for(pos = mount_positions_front)
            translate([pos[0], pos[1], -1])
                cylinder(h=bracket_height+2, r=mount_hole/2);
        
        for(pos = mount_positions_side) {
            echo("height=",pos[1], "breadth=", pos[0]);
            translate([-motor_body/2-bracket_thickness-1, pos[0], pos[1]])
                rotate([0,90,0])
                    cylinder(h=2 + motor_body + 2*bracket_thickness, r=mount_hole/2);
        }
      
        for(pos = mount_positions_skeleton)
            translate([-motor_body/2-bracket_thickness-1, pos[0], pos[1]])
                rotate([0,90,0])
                    cylinder(h=2 + motor_body + 2*bracket_thickness, r=14, $fn = 48);
    }
}