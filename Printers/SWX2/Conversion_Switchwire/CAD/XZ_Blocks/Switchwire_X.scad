include <src/parameters.scad>

module xz_block_a(side) {
    color("red")
        translate([0, 0, block_spacing])
            rotate([180, 0, 0])
                import("models/xz_block_left_a.stl", center=true);
}
module xz_block_b(side) {
    translate([0, 0, block_b_z_offset])
        color("blue")
            import("models/xz_block_left_b.stl", center=true);
}

module xz_block(side) {
    rotate([0, 0, 180]) {
        xz_block_a(side);
        xz_block_b(side);
    }
}
    
module profile2020() {

    profile = [profile_length, profile_width, profile_height];
    translate([
            profile_x,
            profile_y,
            profile_z
        ])

    rotate([0,-90,0])
        linear_extrude(profile_length, center=true) {
            profile_section();
        }
}

module profile_section() {
    slot_width  = 4;
    slot_depth  = 6;
    chamfer     = 0.9;
    
    difference() {
        square([profile_side, profile_side], center=true);
        for (angle = [0: 90: 270]) {
            rotate([0, 0, angle]) {
                translate([(profile_side-slot_width) / 2, 0])
                    square([slot_width, slot_depth], center=true);
                translate([profile_side / 2, profile_side / 2])
                    rotate([0, 0, 45])
                        square([chamfer, chamfer], center=true);
            }
        }
    }
}

module rail() {
    color("grey")
    translate([
            profile_x,
            profile_y,
            rail_z
        ])
        cube([rail_length, rail_width, rail_height], center=true);
}

//intersection() 
{
    profile2020();
    difference()
    {
        xz_block();
        rail();
    }
}

