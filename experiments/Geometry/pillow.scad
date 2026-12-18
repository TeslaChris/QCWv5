include <BOSL2/std.scad>

function rotate_pt(pt, angle) = [
    pt[0]*cos(angle) - pt[1]*sin(angle),
    pt[0]*sin(angle) + pt[1]*cos(angle)
];

// ---------------------------
// Parameters
// ---------------------------
L = 50;       // side length
delta = L/12;   // tangent control distance
Nsteps = 5000;  // resolution
square(L*2 ,center=true);
// ---------------------------
// Base cubic Bézier along diagonal
// ---------------------------
base_curve = [
    [-L,-L],
    [-L+delta, -L-delta],
    [L-delta, -L-delta],
    [L, -L]
];

// ---------------------------
// Draw four rotated curves
// ---------------------------
for (i = [0:3]) {
    angle = i*90; // degrees
    pts = [ for (p = base_curve) rotate_pt(p, angle) ];
    debug_bezier(pts, N=3);
}