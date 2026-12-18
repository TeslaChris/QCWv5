include <BOSL2/std.scad>

// -----------------------------
// superellipse path generator
// -----------------------------
function superellipse_path(n, r, steps=200) =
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
// superellipse cross-section
// (2D profile in XY plane)
// -----------------------------
function superellipse_profile(n, r, steps=80) =
[
  for (i=[-steps/4:steps/4])
    let(
      t = 360*i/steps,
      a = cos(t),
      b = sin(t),
      x = r * sign(a) * pow(abs(a), 2/n),
      y = r * sign(b) * pow(abs(b), 2/n)
    )
    [x,y*(1-0.01*abs(x))]
];

// -----------------------------
// build geometry
// -----------------------------
path = superellipse_path(n=5, r=20);
profile = superellipse_profile(n=15, r=4);

// -----------------------------
// sweep
// -----------------------------
path_sweep(profile, path);