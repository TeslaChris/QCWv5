include <BOSL2/std.scad>
include <BOSL2/gears.scad>

$fn = 128;

// --- Gear parameters ---
rteeth = 68;   // ring
pteeth = 24;   // planet
cteeth = 20;   // sun

ratio = rteeth/cteeth;
echo(str("ring/sun ratio = ", ratio));
echo(str("closure check (ring - sun - 2*planet) = ", rteeth - cteeth - 2*pteeth));

circ_pitch = 2;
thick = 20;
pa = 20;

helix = 30;        // helix angle
backlash = 0.06;   // tooth clearance (safe for FDM)

// --- Correct center distance (NO backlash here!) ---
gd = gear_dist(
    circ_pitch=circ_pitch,
    teeth1=cteeth,
    teeth2=pteeth,
    helical=helix
    
);

// --- Ring gear (internal) ---
color("lightgray")
ring_gear(
    circ_pitch=circ_pitch,
    teeth=rteeth,
    thickness=thick,
    pressure_angle=pa,
    helical=helix,
    slices=16,
    backlash=backlash,
    herringbone=true 
);

// --- Planets ---
for (a = [0:3]) {
    zrot($t*90 + a*90)
    back(gd) {

        color("green")
        spur_gear(
            circ_pitch=circ_pitch,
            teeth=pteeth,
            thickness=thick,
            shaft_diam=5,
            pressure_angle=pa,
            helical=-helix,     // opposite hand
            slices=16,
            backlash=backlash,
            herringbone=true,

            // correct kinematics
            spin = -$t*90 * rteeth/pteeth
        );
    }
}

// --- Sun gear ---
color("orange")
zrot($t*90*rteeth/cteeth + $t*90 + 180/cteeth)
spur_gear(
    circ_pitch=circ_pitch,
    teeth=cteeth,
    thickness=thick,
    shaft_diam=5,
    pressure_angle=pa,
    helical=helix,
    slices=16,
    backlash=backlash,
    herringbone=true
);