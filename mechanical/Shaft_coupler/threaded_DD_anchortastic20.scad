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

// GENERAL
L = length + thread_length;
R = 11;
N = 2;

$fn = 128;
$fa = 2;
$fs = 0.2;


// ============================================================
// Z POSITIONS
// ============================================================
//
// These are all expressed in the final/world coordinate system.
// The physical bottom of the part is z=0 and the top is z=L.
//

z_bottom    = 0;
z_thread    = 0;
z_doubleD   = L - length;
z_hole_1    = L - 3*length/14;
z_hole_2    = L - 11*length/14;
z_top       = L;


// Convert a physical Z position into the local coordinates
// used inside attachable(), whose geometry is centred at Z=0.
function body_z(z) = z - L/2;


// ============================================================
// GEOMETRY MODULES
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


// ------------------------------------------------------------
// Double-D cutting tool
//
// This is made attachable so it can be positioned using
// BOSL2's position()/attach() mechanisms.
//

module doubleD_cut(anchor=BOT, spin=0, orient=UP) {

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


// ------------------------------------------------------------
// Thread cutting tool
//
// BOT means the bottom of the thread is placed at the
// requested anchor position rather than centring the thread
// around the origin.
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
// The actual cylinder is centred internally because this is
// what attachable() expects.
//
// The default anchor is BOT, so externally the finished body
// occupies:
//
//     0 <= z <= L
//
// Named anchors are specified using the physical Z coordinate
// system and converted with body_z().
//

module body(
    anchor=BOT,
    spin=0,
    orient=UP
) {

    anchors = [

        // Main reference anchors
        named_anchor(
            "part-bottom",
            [0,0,body_z(z_bottom)],
            DOWN
        ),

        named_anchor(
            "part-top",
            [0,0,body_z(z_top)],
            UP
        ),

        // Thread
        named_anchor(
            "thread-start",
            [0,0,body_z(z_thread)],
            UP
        ),

        named_anchor(
            "thread-end",
            [0,0,body_z(z_thread + thread_length)],
            UP
        ),

        // Double-D
        named_anchor(
            "double-d-start",
            [0,0,body_z(z_doubleD)],
            UP
        ),

        named_anchor(
            "double-d-end",
            [0,0,body_z(z_top)],
            UP
        ),

        // Cross holes
        named_anchor(
            "cross-hole-1",
            [0,0,body_z(z_hole_1)],
            UP
        ),

        named_anchor(
            "cross-hole-2",
            [0,0,body_z(z_hole_2)],
            UP
        ),

        // Labels
        named_anchor(
            "label-size",
            [0,R-4,body_z(z_top) + L/2],
            UP
        ),

        named_anchor(
            "label-thread",
            [-(R-4),0,body_z(z_top) + L/2],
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
// diff() allows the various attachable children to be
// positioned relative to named anchors on the body and then
// subtracted from it.
//

diff("remove")

    body(anchor=BOT) {

        // ----------------------------------------------------
        // THREAD
        // ----------------------------------------------------

        tag("remove")
            position("thread-start")
                threaded(anchor=BOT);


        // ----------------------------------------------------
        // DOUBLE-D SECTION
        // ----------------------------------------------------

        tag("remove")
            position("double-d-start")
                doubleD_cut(anchor=BOT);


        // ----------------------------------------------------
        // CROSS HOLES
        // ----------------------------------------------------

        tag("remove")
            position("cross-hole-1") {
                // Original hole ran from the centre toward +X
                xcyl(
                    d=3.3,
                    l=R+2,
                    anchor=LEFT
                );

                // Original hole ran from the centre toward +Y
                ycyl(
                    d=3.3,
                    l=R+2,
                    anchor=FRONT
                );
            }


        tag("remove")
            position("cross-hole-2") {
                xcyl(
                    d=3.3,
                    l=R+2,
                    anchor=LEFT
                );

                ycyl(
                    d=3.3,
                    l=R+2,
                    anchor=FRONT
                );
            }


        // ----------------------------------------------------
        // TEXT
        // ----------------------------------------------------

        tag("remove")
            position("label-size")
                text3d(
                    str(N),
                    size=2.5,
                    font="Liberation Sans:style=Bold",
                    anchor=CENTER
                );


        tag("remove")
            position("label-thread")
                text3d(
                    str("M",thread_size),
                    size=2.5,
                    font="Liberation Sans:style=Bold",
                    anchor=CENTER,
                    spin=-90
                );
    }


// ============================================================
// DEBUGGING
// ============================================================
//
// Uncomment this instead of the main model if you want to
// inspect the named anchors:
//
 body(anchor=BOT)
     show_anchors(5);
//
