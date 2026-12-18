include <BOSL2/std.scad>
include <BOSL2/screws.scad>


// ============================================================
// PARAMETERS
// ============================================================

// DOUBLE-D PARAMETERS
shaft  = 14;
flat   = 13;
length = 25;

// THREAD PARAMETERS
thread_length = 15;
thread_size   = 8;

// GENERAL PARAMETERS
L = length + thread_length;
R = 11;

// Computed overall length used for the embossed/engraved text.
N = floor(L);


// ============================================================
// RENDER SETTINGS
// ============================================================

$fn = 128;
$fa = 2;
$fs = 0.2;


// Set true while developing if you want to see the anchors.
show_debug_anchors = false;


// ============================================================
// PHYSICAL Z POSITIONS
// ============================================================
//
// These positions are in the final/world coordinate system.
//
// The finished part therefore occupies:
//
//     0 <= Z <= L
//
// The internal coordinate system of an attachable is centred:
//
//     -L/2 <= local Z <= +L/2
//
// ============================================================

z_bottom = 0;
z_top    = L;

z_thread_start = 0;
z_thread_end   = thread_length;

z_doubleD_start = L - length;
z_doubleD_end   = L;

z_hole_1 = L - 3*length/14;
z_hole_2 = L - 11*length/14;


// Convert a physical/world Z coordinate into the local
// centred coordinate system used by attachable().
function local_z(z) = z - L/2;


// ============================================================
// DOUBLE-D PROFILE
// ============================================================

module doubleD_profile() {
    difference() {
        circle(d=shaft);

        translate([flat,0])
            square([shaft,shaft], center=true);

        translate([0,flat])
            square([shaft,shaft], center=true);
    }
}


// ============================================================
// DOUBLE-D CUTTER
// ============================================================
//
// This makes the Double-D cutter itself attachable.
//
// The cutter is centred internally, so anchor=BOT places its
// lower end at the selected parent anchor.
//

module doubleD_cut(
    anchor=BOT,
    spin=0,
    orient=UP
) {

    attachable(
        anchor,
        spin,
        orient,
        d=shaft+0.2,
        l=length+1
    ) {
        linear_extrude(
            height=length+1,
            center=true
        )
            offset(0.1)
                doubleD_profile();

        children();
    }
}


// ============================================================
// THREADED CUTTER
// ============================================================
//
// The thread cutter is anchored at its bottom.
//
// It is deliberately 0.2 mm longer than thread_length so
// that the cutter extends beyond the top of the body.
//
// Unlike the original centred cutter, it no longer extends
// below Z=0.
//

module threaded(
    anchor=BOT,
    spin=0,
    orient=UP
) {

    screw_hole(
        str("M",thread_size),
        thread=true,
        length=thread_length+0.2,
        tolerance="6H",
        bevel=true,
        blunt_start=true,
        anchor=anchor,
        spin=spin,
        orient=orient
    );
}


// ============================================================
// MAIN BODY
// ============================================================
//
// The physical cylinder is centred internally because
// attachable() expects its managed geometry to be centred.
//
// The named anchors, however, correspond to useful physical
// positions along the finished part.
//
// body(anchor=BOT) therefore puts physical Z=0 at the origin.
//

module body(
    anchor=BOT,
    spin=0,
    orient=UP
) {

    anchors = [

        // ----------------------------------------------------
        // BODY
        // ----------------------------------------------------

        named_anchor(
            "part-bottom",
            [0,0,local_z(z_bottom)],
            DOWN
        ),

        named_anchor(
            "part-top",
            [0,0,local_z(z_top)],
            UP
        ),


        // ----------------------------------------------------
        // THREAD
        // ----------------------------------------------------

        named_anchor(
            "thread-start",
            [0,0,local_z(z_thread_start)],
            DOWN
        ),

        named_anchor(
            "thread-end",
            [0,0,local_z(z_thread_end)],
            UP
        ),

        named_anchor(
            "thread-center",
            [0,0,local_z((z_thread_start+z_thread_end)/2)],
            UP
        ),


        // ----------------------------------------------------
        // DOUBLE-D
        // ----------------------------------------------------

        named_anchor(
            "double-d-start",
            [0,0,local_z(z_doubleD_start)],
            DOWN
        ),

        named_anchor(
            "double-d-end",
            [0,0,local_z(z_doubleD_end)],
            UP
        ),


        // ----------------------------------------------------
        // CROSS HOLES
        // ----------------------------------------------------

        named_anchor(
            "cross-hole-1",
            [0,0,local_z(z_hole_1)],
            UP
        ),

        named_anchor(
            "cross-hole-2",
            [0,0,local_z(z_hole_2)],
            UP
        ),


        // ----------------------------------------------------
        // LABELS
        //
        // These reproduce the original XY positions:
        //
        //   size:   [0, R-4]
        //   thread: [-(R-4), 0]
        //
        // They are located on the TOP face at Z=L.
        // ----------------------------------------------------

        named_anchor(
            "label-size",
            [0,R-4,local_z(z_top)],
            UP
        ),

        named_anchor(
            "label-thread",
            [-(R-4),0,local_z(z_top)],
            UP
        )
    ];


    attachable(
        anchor,
        spin,
        orient,
        r=R,
        l=L,
        anchors=anchors
    ) {

        // ----------------------------------------------------
        // MAIN CYLINDER
        // ----------------------------------------------------

        cylinder(
            h=L,
            r=R,
            center=true
        );

        children();
    }
}


// ============================================================
// MAIN MODEL
// ============================================================
//
// diff() uses BOSL2 tags to subtract all of the cutters from
// the body.
//
// Each cutter is positioned using one of the body's named
// anchors.
//

diff() {

    body(anchor=BOT) {

        // ----------------------------------------------------
        // THREAD
        // ----------------------------------------------------

        tag("remove")
            position("thread-start")
                threaded(anchor=BOT);


        // ----------------------------------------------------
        // DOUBLE-D
        // ----------------------------------------------------

        tag("remove")
            position("double-d-start")
                doubleD_cut(anchor=BOT);


        // ----------------------------------------------------
        // CROSS HOLE 1
        //
        // Equivalent to the original:
        //
        // rotate([-90,0,0]) cylinder(...)
        // rotate([0,90,0])  cylinder(...)
        //
        // These run from the centre toward +Y and +X.
        // ----------------------------------------------------

        tag("remove")
            position("cross-hole-1") {

                ycyl(
                    d=3.3,
                    l=R+2,
                    anchor=FRONT
                );

                xcyl(
                    d=3.3,
                    l=R+2,
                    anchor=LEFT
                );
            }


        // ----------------------------------------------------
        // CROSS HOLE 2
        // ----------------------------------------------------

        tag("remove")
            position("cross-hole-2") {

                ycyl(
                    d=3.3,
                    l=R+2,
                    anchor=FRONT
                );

                xcyl(
                    d=3.3,
                    l=R+2,
                    anchor=LEFT
                );
            }


        // ----------------------------------------------------
        // LENGTH LABEL
        //
        // This is subtracted from the top face, as in the
        // original model.
        // ----------------------------------------------------

        tag("remove")
            position("label-size")
                text3d(
                    str(N),
                    size=2.5,
                    font="Liberation Sans:style=Bold",
                    anchor=CENTER
                );


        // ----------------------------------------------------
        // THREAD LABEL
        // ----------------------------------------------------

        tag("remove")
            position("label-thread")
                text3d(
                    str("M",thread_size),
                    size=2.5,
                    font="Liberation Sans:style=Bold",
                    anchor=CENTER,
                    spin=0
                );
    }
}


// ============================================================
// OPTIONAL ANCHOR DISPLAY
// ============================================================
//
// Set:
//
//     show_debug_anchors = true;
//
// at the top of the file to inspect the anchors.
//
// This is deliberately separate from diff(), so the anchor
// graphics are not interpreted as subtractive geometry.
//

if (show_debug_anchors)
    body(anchor=BOT)
        show_anchors(5);

