//
// Lightweight SLM composite tube flange node
// Triangular constant-thickness ribs
//
// Units: mm
//

include <BOSL2/std.scad>


// ========================================
// PARAMETERS
// ========================================

// Tube
tube_OD_nom = 240;
tube_ID_nom = 236;

tube_OD_tol = 0.5;
tube_ID_tol = 0.5;

bond_gap = 0.20;


// Joint
joint_L = 30;


// Flange
flange_OD = 300;
flange_thickness = 2;


// Bolt pattern
hole_count = 12;
hole_diameter = 4.3;
bolt_circle = 270;


// Tube support
slm_min_wall = 1.2;
socket_root = 2.5;
spigot_wall = 1.2;


// Rib parameters
rib_width = slm_min_wall;          // width at flange
rib_root_width = 2*slm_min_wall;      // width at socket
rib_outer_radius = flange_OD/2;  // stop before bolt circle

// Tube end landing pads
pad_count = 3;
pad_diameter = 3;

$fn = 120;


// ========================================
// DERIVED VALUES
// ========================================

tube_OD =
    tube_OD_nom + tube_OD_tol + 2*bond_gap;

tube_ID =
    tube_ID_nom - tube_ID_tol - 2*bond_gap;



// ========================================
// FUNCTIONS
// ========================================

function taper(z,L,a,b)=
    a + (b-a)*(1+cos(180*z/L))/2;


// ========================================
// FLANGE
// ========================================

module flange()
{
    difference()
    {
        rotate([0,0,15])cylinder(
            d=flange_OD,
            h=flange_thickness,
            $fn=12
        );


        // central opening

        translate([0,0,-1])
        cylinder(
            d=tube_ID-2*spigot_wall,
            h=flange_thickness+2
        );


        // bolt holes

        for(i=[0:hole_count-1])
        rotate(i*360/hole_count)

        translate([bolt_circle/2,0,-1])

        cylinder(
            d=hole_diameter,
            h=flange_thickness+2
        );
    }
}



// ========================================
// OUTER SOCKET
// ========================================

module socket()
{
    difference()
    {

        union()
        {

            for(i=[0:24])
            {

                z1=i*joint_L/25;
                z2=(i+1)*joint_L/25;


                w1=taper(
                    z1,
                    joint_L,
                    slm_min_wall,
                    socket_root
                );

                w2=taper(
                    z2,
                    joint_L,
                    slm_min_wall,
                    socket_root
                );


                hull()
                {

                    translate([0,0,z1])

                    cylinder(
                        d=tube_OD+2*w1,
                        h=0.2
                    );


                    translate([0,0,z2])

                    cylinder(
                        d=tube_OD+2*w2,
                        h=0.2
                    );

                }
            }
        }


        translate([0,0,-1])

        cylinder(
            d=tube_OD,
            h=joint_L+2
        );
    }
}



// ========================================
// INNER SPIGOT
// ========================================

module spigot()
{
    difference()
    {

        cylinder(
            d=tube_ID,
            h=joint_L
        );


        translate([0,0,-1])

        cylinder(
            d=tube_ID-2*spigot_wall,
            h=joint_L+2
        );
    }
}



// ========================================
// TRIANGULAR RIB
// ========================================

module rib(angle)
{

    r_inner = tube_OD/2;

    rotate([0,0,angle])
    hull()
    {
    translate([0,0,0])
    linear_extrude(height=flange_thickness) polygon([
        // socket end
        [r_inner, -rib_root_width/2],

        // flange outer side
        [rib_outer_radius, -rib_width/2],

        [rib_outer_radius, rib_width/2],

        // socket end return
        [r_inner, rib_root_width/2]
    ]);
     translate([0,0,joint_L])
        linear_extrude(height=flange_thickness) polygon([
        // socket end
        [r_inner, -rib_root_width/2],

        // flange outer side
        [r_inner+slm_min_wall, -rib_width/2],

        [r_inner+slm_min_wall, rib_width/2],

        // socket end return
        [r_inner, rib_root_width/2]
    ]);
    }
}


// ========================================
// ALL RIBS
// ========================================

module ribs()
{
    for(i=[0:hole_count-1])
    {
        rib(
            (i+0.5)*360/hole_count
        );
    }
}

// ========================================
// TUBE LANDING PADS
// ========================================

module landing_pads()
{
    pad_radius =
        (tube_OD+tube_ID)/4;

    for(i=[0:pad_count-1])
    {
        rotate([0,0,i*360/pad_count])

        translate([pad_radius,0,0])

        cylinder(
            d=pad_diameter,
            h=flange_thickness+bond_gap,
            center=false
        );
    }
}

// ========================================
// COMPLETE NODE
// ========================================

union()
{

    flange();


    translate([0,0,flange_thickness])
        socket();


    translate([0,0,flange_thickness])
        spigot();


    ribs();
    
    translate([0,0,flange_thickness])
        landing_pads();

}



// ========================================
// DEBUG
// ========================================

echo("Tube OD design =",tube_OD);
echo("Tube ID design =",tube_ID);
echo("Rib count =",hole_count);
