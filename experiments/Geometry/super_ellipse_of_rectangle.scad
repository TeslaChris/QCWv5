include <BOSL2/std.scad>

// -----------------------------
// superellipse path generator
// -----------------------------
function superellipse_pts(n=5, r=10, steps=120) =
[
  for (i=[0:steps])
    let(
      t = 360*i/steps,
      a = cos(t),
      b = sin(t),
      x = r * sign(a) * pow(abs(a), 2/n),
      y = r * sign(b) * pow(abs(b), 2/n)
    )
    [x,y,0]
];

// -----------------------------
// profile to sweep (rectangle)
// -----------------------------
profile = rect([2,1]);

// -----------------------------
// path
// -----------------------------
path = superellipse_pts(n=5, r=20, steps=200);

// -----------------------------
// sweep
// -----------------------------
path_sweep(profile, path);
