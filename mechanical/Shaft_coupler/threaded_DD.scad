include <BOSL2/std.scad>
include <BOSL2/screws.scad>

// DOUBLE-D PARAMETERS
shaft = 14;
flat = 13;
length = 25;

// THREAD PARAMETERS
thread_length = 15;
thread_size = 8;
$fn = 128;
$fa = 2;
$fs = 0.2;

L=length+thread_length;
N=floor(L);
R=11;
// ------------------ GEOMETRY MODULES ------------------



module doubleD_profile() {
    difference() {
        circle(d=shaft);
        translate([flat,0]) square([shaft, shaft], center=true);
        translate([0,flat]) square([shaft, shaft], center=true);
    }
}

module body() { 
    cylinder(h=L, r=R);
    }
    
module threaded() {
    screw_hole(str("M",thread_size),thread=true, length=thread_length+0.2, tolerance="6H", bevel=true, blunt_start=true);
    }
        

// ------------------ MAIN BODY ------------------

difference() {

    // outer cylinder
    body();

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
    // ------------------ TEXT SECTION ------------------
    translate([0,R-4,L]) 
        text3d(str(N), size=2.5, font="Liberation Sans:style=Bold", anchor=CENTER);
    rotate([0,0,-90]) translate([0,R-4,L])  
        text3d(str("M",thread_size), size=2.5, font="Liberation Sans:style=Bold", anchor=CENTER);
    // ------------------ THREAD ------------------
    translate([0,0,thread_length/2-0.1]) threaded();
}