include <dimensions.scad>

block_spacing                 = 14.685;
profile_side                  = 19.94;
profile_y                     = (block_width - profile_width) / 2;
profile_z                     = 7.375;
profile_x                     = (block_length_a - profile_length ) / 2 - 6.078508;
block_b_z_offset              = -0.1;
rail_z                        = profile_z - profile_side / 2 - rail_height /2;
rail_contact_z                = rail_z - rail_height / 2;

block_top_wall_outer_z_b      = rail_contact_z - block_top_wall_thickness_b;
block_top_wall_z_b            = rail_contact_z - block_top_wall_thickness_b / 2;
rail_first_hole_offset        = 12; // Approx. measured on physical rail
rail_start_x                  = profile_x + rail_length / 2;
rail_first_hole_x             = rail_start_x - rail_first_hole_offset;
block_top_wall_extension_b    = 4;
block_top_wall_total_height_b = block_top_wall_thickness_b + block_top_wall_extension_b;
block_top_wall_center_z_b     = block_top_wall_outer_z_b + block_top_wall_total_height_b / 2;