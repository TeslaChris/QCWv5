include <BOSL2/std.scad>;
include <BOSL2/paths.scad>;
include <BOSL2/shapes2d.scad>;

$fn = 48;

profile = rect([20,10], rounding=3);

path = rect([80,50], rounding=12);

//path_sweep(profile, path, closed=true);

dense_path = subdivide_path(path, 500);
path_sweep(profile, dense_path, closed=true);

