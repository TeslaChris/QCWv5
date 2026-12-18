include <BOSL2/std.scad>
include <BOSL2/screws.scad>


// ============================================================
// PARAMETERS
// ============================================================


R = 7.5;

// DOUBLE-D PARAMETERS
shaft  = 14;
flat   = 13;
length = 25;


// MAIN THREAD PARAMETERS
thread_length = 15;
thread_size   = 8;


// SIDE THREAD PARAMETERS
//
// The original side holes were Ø3.3 mm, which corresponds
// to the usual M4 tapping drill size.
//

side_thread_size = 5;

// Length of the side-thread cutter.
// This preserves the original R+2 hole depth.
side_thread_length = 5.5;

// Extend the side-thread cutter slightly outside the
// cylindrical surface to avoid coincident boolean surfaces.
side_thread_overrun = 3.75;


// BOTTOM THREAD BOOLEAN OVERRUN
//
// The finished part starts at Z=0, but the cutter starts
// below it so that the boolean operation conclusively
// breaches the bottom surface.
//

thread_overrun = 0.1;


// ============================================================
// DERIVED PARAMETERS
// ============================================================

L = length + thread_length;




// Computed overall length used for the "40" marking.
N = floor(L);


// Radius at which the side-hole attachment anchors are placed.
//
// They are deliberately 0.2 mm outside the actual surface.
//
side_thread_anchor_radius = R + side_thread_overrun;


// ============================================================
// RENDER SETTINGS
// ============================================================

$fn = 0;
$fa = 2;
$fs = 0.3;


// Set true to display the BOSL2 anchors.
show_debug_anchors = false;


// ============================================================
// PHYSICAL Z POSITIONS
// ============================================================

z_bottom = 0;
z_top    = L;


// Main thread
z_thread_start = 0;
z_thread_end   = thread_length;


// Double-D
z_doubleD_start = L - length;
z_doubleD_end   = L;


// Side holes
z_hole = L - 3*length/14;

// Bottom thread cutter starts below the part.
z_thread_cutter_start = z_thread_start - thread_overrun;


// ============================================================
// LOCAL Z CONVERSION
// ============================================================
//
// attachable() keeps the cylinder centred:
//
//     -L/2 <= local Z <= L/2
//
// The finished/world coordinate system is:
//
//      0 <= Z <= L
//
// ============================================================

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
// MAIN AXIAL THREAD CUTTER
// ============================================================
//
// This reproduces the original thread cutter geometry:
//
//     bottom = -0.2 mm
//     top    = +15.0 mm
//
// The cutter therefore breaches the bottom of the part.
//

module threaded(
    anchor=BOT,
    spin=0,
    orient=UP
) {

    screw_hole(
        str("M",thread_size),
        thread=true,
        length=thread_length + thread_overrun,
        tolerance="6H",
        bevel=true,
        blunt_start=true,
        anchor=anchor,
        spin=spin,
        orient=orient
    );
}


// ============================================================
// SIDE THREADED HOLE
// ============================================================
//
// This is a radial M5 internal thread.
//
// The screw_hole's TOP anchor is placed at the outer surface.
// The parent named anchor points outward, so attach() reverses
// the screw-hole axis and sends the cutter inward.
//
// bevel2=true creates the bevel at the exposed entrance.
// We deliberately do not bevel the inner end.
//

module side_threaded_hole() {

    screw_hole(
        str("M",side_thread_size),
        thread=true,
        length=side_thread_length,
        tolerance="6H",

        // Bevel the exposed entrance of the threaded hole.
        bevel1=true,
        bevel2=true,

        blunt_start=true,
        spin=-45,
        anchor=TOP
    );
}


// ============================================================
// MAIN BODY
// ============================================================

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
        // MAIN THREAD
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
            "thread-cutter-start",
            [0,0,local_z(z_thread_cutter_start)],
            DOWN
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
        // SIDE THREAD 1
        //
        // +X and +Y surfaces
        // ----------------------------------------------------

        named_anchor(
            "side-hole-1-x",
            [
                side_thread_anchor_radius,
                0,
                local_z(z_hole)
            ],
            RIGHT
        ),

        named_anchor(
            "side-hole-1-y",
            [
                0,
                side_thread_anchor_radius,
                local_z(z_hole)
            ],
            BACK
        ),

        // ----------------------------------------------------
        // TEXT
        // ----------------------------------------------------

        named_anchor(
            "label-size",
            [0,R,local_z(z_top)],
            UP
        ),

        // NOTE:
        // This is intentionally POSITIVE X.
        // This is the corrected position from the original
        // rotate(-90) + translate([0,R-4,L]) construction.
        named_anchor(
            "label-thread",
            [(R),0,local_z(z_top)],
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
            r1=R,
            r2=R+4,
            center=true
        );

        children();
    }
}


// ============================================================
// MAIN MODEL
// ============================================================

diff() {

    body(anchor=BOT) {


        // ====================================================
        // MAIN AXIAL THREAD
        // ====================================================

        tag("remove")
            position("thread-cutter-start")
                threaded(anchor=BOT);


        // ====================================================
        // DOUBLE-D
        // ====================================================

        tag("remove")
            position("double-d-start")
                doubleD_cut(anchor=BOT);


        // ====================================================
        // SIDE THREADED HOLE 1 - +X
        // ====================================================

        tag("remove")
            attach("side-hole-1-x")
                side_threaded_hole();


        // ====================================================
        // SIDE THREADED HOLE 1 - +Y
        // ====================================================

        tag("remove")
            attach("side-hole-1-y")
                side_threaded_hole();


        // ====================================================
        // LENGTH LABEL
        // ====================================================

        tag("remove")
            position("label-size")
                text3d(
                    str(N),
                    size=2.5,
                    font="Liberation Sans:style=Bold",
                    anchor=CENTER
                );


        // ====================================================
        // THREAD LABEL
        // ====================================================

        tag("remove")
            position("label-thread")
                zrot(-90)
                    text3d(
                        str("M",thread_size),
                        size=2.5,
                        font="Liberation Sans:style=Bold",
                        anchor=CENTER
                    );
    }
}


// ============================================================
// DEBUG ANCHORS
// ============================================================

if (show_debug_anchors)
    body(anchor=BOT)
        show_anchors(5);
