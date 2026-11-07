include <BOSL2/std.scad>
include <OpenSCAD-Arduino-Mounting-Library/arduino.scad>

// Parameters
$fn=50;
base_height = 6;
hole_shiftz = -base_height / 2 - .05;
nut_size    = 6;

module nut(height, width) {
   cylinder(h = height, r = width / 2 / cos(30), $fn = 6);
}

module standoff(external_radius = 3, internal_radius = 1.75, height = base_height + 1) {
    cylinder(height, r = external_radius);
}

module hole(external_radius = 3, internal_radius = 2, top_radius= 1.75, height = base_height + 3) {
    cylinder(height + .1, r1 = internal_radius, r2 = top_radius);
}
module arduino_base() {
    unoDimensions = boardDimensions( UNO );
    // arduino base
    translate( [-unoDimensions[0] / 2, -20 -unoDimensions[1], 0] ) 
        union() {
            standoffs(UNO, height = 12, mountType = TAPHOLE);
            boardShape(UNO, offset = 3, height = base_height);
        }
}
module L298N_base() {
    // L298N base
    translate([0, 0, base_height / 2]) {
        difference() {
            translate_radio = 18.5;

            union() {
                translate([0, -2.5, 0])
                    cuboid([45, 50, base_height]);
                // corners
                translate([translate_radio, translate_radio, -1])
                    standoff();                
                translate([translate_radio, -translate_radio, -1])
                    standoff();
                translate([-translate_radio, translate_radio, -1])
                    standoff();
                translate([-translate_radio, -translate_radio, -1])
                    standoff();
            }
{            // center
            translate([0, 3.5, hole_shiftz])
                hole(height = base_height + 1);
            translate([0, -3.5, hole_shiftz])
                hole(height = base_height + 1);}
            // corners
            translate([translate_radio, translate_radio, hole_shiftz]){
                hole();
             //   nut(2, nut_size);
            }
            translate([translate_radio, -translate_radio, hole_shiftz]) {
                hole();
           //     nut(2, nut_size);
            }
            translate([-translate_radio, translate_radio, hole_shiftz]) {
                hole();
         //       nut(2, nut_size);
            }
            translate([-translate_radio, -translate_radio, hole_shiftz]) {
                hole();
       //         nut(2, nut_size);
            }
        }
    }    
}
module battery_pack() {
    // battery pack base
    translate([0, 52, base_height / 2]){
        difference() {
            cuboid([65, 60, base_height], rounding=2, edges="Z");
            translate([-22.5, 0, hole_shiftz]) {
                hole();
   //             nut(2, nut_size);
            }
            translate([22.5, 0, hole_shiftz]) {
                hole();
     //           nut(2, nut_size);
            }
        }
    }
}

union() {
    arduino_base();
    L298N_base();
    battery_pack();
}
