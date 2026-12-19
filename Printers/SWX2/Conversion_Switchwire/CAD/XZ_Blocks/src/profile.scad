include <parameters.scad>

module profile(profile_size, length) {

    profile = [length, profile_size, profile_size];
    translate([
            profile_x,
            profile_y,
            profile_z
        ])

    rotate([0, -90, 0])
        linear_extrude(length, center=true) {
            profile_section(profile_size);
        }
}

module profile_section(profile_size) {
    slot_width  = 4;
    slot_depth  = 6;
    chamfer     = 0.9;
    
    difference() {
        square([profile_size, profile_size], center=true);
        for (angle = [0: 90: 270]) {
            rotate([0, 0, angle]) {
                translate([(profile_size - slot_width) / 2, 0])
                    square([slot_width, slot_depth], center=true);
                translate([profile_size / 2, profile_size / 2])
                    rotate([0, 0, 45])
                        square([chamfer, chamfer], center=true);
            }
        }
    }
}
