include <src/parameters.scad>
include <src/profile.scad>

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
    translate([profile_x, profile_y, profile_z]) {
        profile(profile_side, profile_length);
    }
    difference()
    {
        xz_block();
        rail();
    }
}

