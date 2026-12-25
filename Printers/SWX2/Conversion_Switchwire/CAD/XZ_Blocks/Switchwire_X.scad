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
        union() {
            color(part_color)
                translate([0, 0, block_b_z_offset])
                    import("models/xz_block_left_b.stl", center=true);
            if ($children > 0)
                children(0);    // Additive geometry
        }
        if ($children > 1)
            children(1);        // Substractive geometry
    }
}

module xz_block(side, colors=["red", "blue"]) {
    A = 0;
    B = 1;
    rotate([0, 0, 180]) {
    //    xz_block_a(side, colors[A]);
        xz_block_b(side, colors[B]){
            children(0);
            children(1);
        }
    }
}

//intersection() 
{
/*    translate([profile_x, profile_y, profile_z]) {
        profile(profile_side, profile_length);
    }*/
    xz_block(){
        rotate([0, 0, 180])
            color("green")
                translate([block_wall_center_x, profile_y, block_top_wall_center_z_b])
                    #cube([block_wall_length_x, 
                           16, 
                           block_top_wall_total_height_b], center=true);
        rotate([0, 0, 180])
            translate([cut_x_final, profile_y, cut_z_final ]) {
                rail(cut_length_final, 
                     rail_width + rail_fit_clearance, 
                     cut_height_final);
            }
    }/*
    translate([profile_x, profile_y, rail_z]) {
        rail(rail_length, rail_width, rail_height);
    }*/
}
