thickness = 0.5;

module EI150_200_E()
{
    linear_extrude(height=thickness)
    polygon(points=[
        [0,0],
        [150,0],
        [150,25],
        [100,25],
        [100,75],
        [150,75],
        [150,100],
        [100,100],
        [100,150],
        [150,150],
        [150,175],
        [0,175],
        [0,150],
        [50,150],
        [50,100],
        [0,100],
        [0,75],
        [50,75],
        [50,25],
        [0,25]
    ]);
}

module EI150_200_I()
{
    linear_extrude(height=thickness)
        square([150,25]);
}

EI150_200_E();