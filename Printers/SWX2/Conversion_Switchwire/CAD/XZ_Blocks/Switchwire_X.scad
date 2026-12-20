include <src/parameters.scad>
use <src/profile.scad>
use <src/rail.scad>

module xz_block_a(side, part_color="red") {
    color(part_color)
        translate([0, 0, block_spacing])
            rotate([180, 0, 0])
                import("models/xz_block_left_a.stl", center=true);
}
module xz_block_b(side, part_color="blue") {
    difference() {
        color(part_color)
            translate([0, 0, block_b_z_offset])
                import("models/xz_block_left_b.stl", center=true);
        children();
    }
}

module xz_block(side, colors=["red", "blue"]) {
    A = 0;
    B = 1;
    rotate([0, 0, 180]) {
        xz_block_a(side, colors[A]);
        xz_block_b(side, colors[B])
            children();
    }
}

//intersection() 
{
    translate([profile_x, profile_y, profile_z]) {
        profile(profile_side, profile_length);
    }
    xz_block(){
        rotate([0, 0, 180])
            translate([profile_x, profile_y, rail_z]) {
                rail(rail_length, rail_width, rail_height);
            }
    }
    translate([profile_x, profile_y, rail_z]) {
        rail(rail_length, rail_width, rail_height);
    }
}

