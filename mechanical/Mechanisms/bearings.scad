include <BOSL2/std.scad>
include <BOSL2/ball_bearings.scad>

// ---------- Settings ----------
$fn = 72;
spacing_x = 40;
spacing_y = 40;

// ---------- Helper: labeled bearing ----------
module labeled_bearing(name, pos=[0,0]) {
    translate([pos[0], pos[1], 0]) {
        ball_bearing(name);
        // label underneath
        translate([0, -15, -5])
            linear_extrude(height=1)
                text(name, size=5, halign="center");
    }
}

// ---------- Row helper ----------
module row(names, y=0) {
    for (i = [0 : len(names)-1]) {
        labeled_bearing(names[i], [i*spacing_x, y]);
    }
}

// ---------- Catalogue ----------

// STANDARD SERIES
row(["6000","6200","6301","6403"], 0);

// THIN SECTION
row(["6800","6900","6803","6903"], -spacing_y);

// INCH SERIES
row(["R4","R8","R12","R16"], -2*spacing_y);

// SHIELDED (ZZ)
row(["608ZZ","6202ZZ","6303ZZ","6902ZZ"], -3*spacing_y);

// FLANGED MINI (MF)
row(["MF63ZZ","MF105ZZ","MF128ZZ","MF148ZZ"], -4*spacing_y);

// FLANGED METRIC (F series)
row(["F683ZZ","F688ZZ","F6902ZZ","F6003ZZ"], -5*spacing_y);

// MINIATURE
row(["608","629","635"], -6*spacing_y);