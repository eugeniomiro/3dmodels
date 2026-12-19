include <dimensions.scad>

block_spacing    = 14.685;
profile_side     = 19.94;
profile_y        = (block_width - profile_width) / 2;
profile_z        = 7.375;
profile_x        = (block_length_a - profile_length ) / 2 - 6.078508;
block_b_z_offset = -0.1;
rail_z           = profile_z - profile_side / 2 - rail_height /2;
