include <BOSL2/std.scad>
include <BOSL2/screws.scad>

$fn = 96;

// ============================================================
// DIMENSIONS
// ============================================================

hub_bore       = 21.95;

insert_od      = 22.00;
insert_length  = 7.00;


thread_spec    = "M8x1.25";

lead_chamfer   = 0.40;
thread_chamfer = 0.50;

shoulder_len   = 1.00;
shoulder_od    = insert_od-2*lead_chamfer;



// Knurl
knurl_teeth    = 32;



// ============================================================
// AXIAL SERRATION
// ============================================================
//
// Shallow triangular serrations around the circumference.
// Crest remains at insert_od/2.

module knurled_body() {
    rotate_extrude($fn=knurl_teeth)
        polygon(concat(
            [
                [0, -insert_length/2],
                [insert_od/2-lead_chamfer, -insert_length/2],
                [insert_od/2, -insert_length/2+lead_chamfer]
            ],

            // Main cylindrical region
            [
                [insert_od/2, insert_length/2-lead_chamfer],
                [insert_od/2-lead_chamfer, insert_length/2]
            ],

            [
                [0, insert_length/2]
            ]
        ));
}


// ============================================================
// MAIN BODY
// ============================================================

difference() {

    union() {

        // 7 mm insertion section
        knurled_body();

        // 1 mm protruding shoulder
        translate([0,0,insert_length/2+shoulder_len])
            cyl(
                d = shoulder_od,
                h = shoulder_len,
                anchor = TOP
            );
    }

    // M8 x 1.25 through-thread
     translate([0,0,insert_length/2+shoulder_len])
        screw_hole(
            thread_spec,
            length = insert_length + shoulder_len+0.01,
            thread = true,
            tolerance = "6H",
            anchor = TOP
        );

    
}
