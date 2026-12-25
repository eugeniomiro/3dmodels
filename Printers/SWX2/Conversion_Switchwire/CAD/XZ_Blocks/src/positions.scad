include <dimensions.scad>

block_spacing                 = 14.685;
profile_side                  = 19.94;
profile_y                     = (block_width - profile_width) / 2;
profile_z                     = 7.375;
profile_x                     = (block_length_a - profile_length ) / 2 - 6.078508;
profile_contact_z             = profile_z - profile_side / 2;

rail_z                        = profile_contact_z - rail_height / 2;
rail_contact_z                = rail_z - rail_height / 2;
rail_first_hole_offset        = 12; // Approx. measured on physical rail
rail_start_x                  = profile_x + rail_length / 2;
rail_first_hole_x             = rail_start_x - rail_first_hole_offset;
rail_clearance_z              = 1;
cut_height                    = rail_height + rail_clearance_z;
cut_z                         = rail_z + rail_clearance_z / 2;
rail_fit_clearance            = 0.1;
rail_cut_extension_x          = 2; // Experimental
cut_height_final              = cut_height + rail_fit_clearance;
cut_z_final                   = cut_z - rail_fit_clearance / 2;
cut_length_final              = rail_length + rail_fit_clearance + rail_cut_extension_x;
cut_x_final                   = profile_x + rail_cut_extension_x / 2;

block_b_z_offset              = -0.1;
block_top_wall_outer_z_b      = rail_contact_z - block_top_wall_thickness_b;
block_top_wall_z_b            = rail_contact_z - block_top_wall_thickness_b / 2;
block_top_wall_extension_b    = profile_contact_z - rail_contact_z;
block_top_wall_total_height_b = block_top_wall_thickness_b + block_top_wall_extension_b;
block_top_wall_center_z_b     = block_top_wall_outer_z_b + block_top_wall_total_height_b / 2;
block_wall_min_x              = -13.5; // reference face of B
block_wall_max_x              = rail_first_hole_x + 12.5;
block_wall_length_x           = block_wall_max_x - block_wall_min_x;
block_wall_center_x           = (block_wall_min_x + block_wall_max_x) / 2;
