thickness = 0.5;

module EI150_200_E()
{
    linear_extrude(height=thickness)
   difference() {
    square([150,175]);

    // Upper slot
    translate([50,25])
        square([100,50]);

    // Lower slot
    translate([50,100])
        square([100,50]);
   }
}

module EI150_200_I()
{
    linear_extrude(height=thickness)
        square([150,25]);
}

module EI150N_E()
{
    linear_extrude(height=thickness)
    difference()
    {
        square([150,100]);

        // Upper window
        translate([50,25])
            square([50,25]);

        // Lower window
        translate([50,50])
            square([50,25]);

        // Air gap in centre limb
        translate([50,46])
            square([50,8]);
    }
}

EI150_200_E();
//EI150N_E();
