include<BOSL2/std.scad>
include<BOSL2/rounding.scad>

$fn = 72;

bez = [[15,0], [60,40], [-25,50], [25,80]];
path = offset_stroke(bezier_curve(bez, splinesteps = 32), [2,0]);
back_half(s = 200) rotate_sweep(path,360);