inch = 25.4;
function in(x) = x * inch;

outer_d = in(1 + 5/8);
center_d = in(1);
hole_d = in(1);
ref_d = in(3/8);
KERF = in(0.032);  // 32 thou = 0.8128 mm

shaft_h=18;
shaft_d=14;
split_h=10;
HEAD_M4_ISO_4762_DIN_912 = 7.5;
M4_ISO_724_TAP_DRILL_ALUMINIUM = 3.4;
M4_ISO_4762_CLEARANCE_BORE = 4.3;
Balance_d=3.5;
ALUMINIUM = [0.75, 0.75, 0.78, 0.4];
SAW = in(5);
Y=[90,0,0];
TRI=[0,120,240];

$fn = 180;

r = (hole_d+ref_d)/2;

// full 2D profile
module profile2d() {
    difference() {
        circle(d = outer_d);
        circle(d = center_d);
        for (a = TRI) {
            rotate(a)
            translate([r,0]) circle(d = hole_d);
        }
    }
}

// isolate one lobe
module lobe2d() {
offset(0) intersection() {
    profile2d();
    translate([-ref_d,0]) circle(d = hole_d);
}
}

module spider2d() {
for (a = TRI) {
rotate(a) lobe2d();
}
}

module M4_fastener()
{
    head_h = 4.0;
    shank_h = 6.0;   // unthreaded portion approximation
    thread_h = 20 - head_h;  // remaining threaded engagement

    // head (ISO 4762)
    color("black") cylinder(d=7.0, h=head_h);

    // smooth shank (approx tip diameter)
    translate([0,0,-thread_h])
    color("black") cylinder(d=4.0, h=thread_h);
}

color(ALUMINIUM) difference()
    {
    union() 
        {
        translate([0,0,shaft_h]) linear_extrude(shaft_h) spider2d();
        cylinder(d=outer_d, h=shaft_h);
        }
    translate([0,0,shaft_h-0.5]) cylinder(d=hole_d, h=2);//scar
    translate([0,0,-1]) cylinder(d=shaft_d, h=shaft_h+2);
    //translate([7-outer_d/2,9,split_h]) cylinder(d=Balance_d, h=shaft_h+2);
    translate([SAW/2-outer_d/10,0,split_h]) cylinder(d=SAW,h=KERF);
    rotate(Y) 
        translate([outer_d/3,split_h+(KERF-SAW)/2,-KERF/2]) cylinder (d=SAW,h=KERF);
        translate([outer_d/3,outer_d/2,split_h/2]) rotate(Y) cylinder(d=M4_ISO_724_TAP_DRILL_ALUMINIUM,h=outer_d);
        translate([outer_d/3,-outer_d/8,split_h/2]) rotate(Y) cylinder(d=HEAD_M4_ISO_4762_DIN_912,h=outer_d);
        translate([outer_d/3,0,split_h/2]) rotate(Y) cylinder(d=M4_ISO_4762_CLEARANCE_BORE,h=outer_d/2);
        
        for (a = TRI) {
            rotate(a)
            translate([r,0,outer_d*5/4]) sphere(d = outer_d);}
            translate([0,0,outer_d*5/4]) sphere(d = outer_d);
            //translate([0,outer_d/2,0]) cube(outer_d, center = true);
 
    }
//translate([outer_d/3, -outer_d/8, split_h/2]) rotate(Y)M4_fastener();