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
    circle(d = hole_d/2);

}
}
linear_extrude(17) drive();