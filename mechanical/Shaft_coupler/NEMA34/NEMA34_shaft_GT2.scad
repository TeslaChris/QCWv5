include <BOSL2/std.scad>

// HEX PARAMETERS
AF = 19;
hexR = AF / sqrt(3);

// DOUBLE-D PARAMETERS
shaft = 14;
flat = 13;
length = 25;

// GT2 PARAMETERS
p = 2;
N = 36;
tooth_h = 0.8;
tooth_w = 1.8;
tooth_th = 6.2;

// BODY PARAMETERS
L = 42;
R = N*p/(3.141592654*2);
h = 12;

// ------------------ GEOMETRY MODULES ------------------

module gt2_tooth() {
    linear_extrude(height=tooth_th, center=true)
         polygon(points=[
            [-tooth_w/2, 0],
            [-0.3*tooth_w, -tooth_h],
            [0.3*tooth_w, -tooth_h],
            [tooth_w/2, 0]
        ]);
}

module hex_profile() {
    polygon(points=[
        [ hexR, 0 ],
        [ hexR/2, hexR*sqrt(3)/2 ],
        [ -hexR/2, hexR*sqrt(3)/2 ],
        [ -hexR, 0 ],
        [ -hexR/2, -hexR*sqrt(3)/2 ],
        [ hexR/2, -hexR*sqrt(3)/2 ]
    ]);
}

module doubleD_profile() {
    difference() {
        circle(d=shaft, $fn=96);
        translate([flat,0]) square([shaft, shaft], center=true);
        translate([0,flat]) square([shaft, shaft], center=true);
    }
}

module body() { 
    cylinder(h=L, r=R, $fn=N);
    cyl(h=L-(length+tooth_th)/2, r=R+1.5, rounding=0.5, anchor=BOTTOM, $fn=N*3);
    translate([0,0,L]) cyl(h=(length-tooth_th)/2, r=R+1.5, rounding=0.5, anchor=TOP, $fn=N*3);
    }
    

// ------------------ MAIN BODY ------------------

difference() {

    // outer cylinder
    body();

    // ------------------ GT2 SECTION ------------------

    for (i = [0:N-1]) {
        rotate([0,0,i * 360/N])
            translate([R,0,L-length/2])
                rotate([0,0,-90]) gt2_tooth();
    }

    // ------------------ DOUBLE-D SECTION ------------------
    translate([0,0,L-length])
        linear_extrude(height=length+1)
            offset(0.1) doubleD_profile();
    translate([0,0,L-3*length/14]) { 
        rotate([-90,0,0]) cylinder (d=3.3, h=R+2, $fn=24);
        rotate([0,90,0]) cylinder (d=3.3, h=R+2, $fn=24);
        }
    translate([0,0,L-11*length/14]) { 
        rotate([-90,0,0]) cylinder (d=3.3, h=R+2, $fn=24);
        rotate([0,90,0]) cylinder (d=3.3, h=R+2, $fn=24);
        }
    // ------------------ HEX SECTION ------------------
    hull() {
        linear_extrude(height=h)
            offset(0.15) hex_profile();
        linear_extrude(height=h)
            rotate(30) offset(0.15) hex_profile();
        translate([0,0,L-length])
            linear_extrude(height=0.01)
                doubleD_profile();
    }
    // ------------------ TEXT SECTION ------------------
    translate([0,R-3.5,L]) 
        text3d(str(N), size=3, font="Liberation Sans:style=Bold", anchor=CENTER);
    rotate([0,0,-90]) translate([0,R-4,L])  
        text3d("GT2", size=3, font="Liberation Sans:style=Bold", anchor=CENTER);

}