include <src/parameters.scad>
use <src/profile.scad>
use <src/rail.scad>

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

module xz_block(side, colors=["red", "blue"]) {
    rotate([0, 0, 180]) {
        xz_block_a(side, colors[0]);
        xz_block_b(side, colors[1]);
    }
}

//intersection() 
{
    translate([profile_x, profile_y, profile_z]) {
        profile(profile_side, profile_length);
    }
    difference()
    {
        xz_block();
        translate([profile_x, profile_y, rail_z]) {
            rail(rail_length, rail_width, rail_height);
        }
    }
}

