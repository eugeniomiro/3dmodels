include<BOSL2/std.scad>;


difference() {
    
    union() {
        // hexagon
        cylinder(h=5, d=14, $fn=6);
        // axle body
        cylinder(h=21, d=9, $fn=50);
    }
    // axle channel
    translate([0,0,-.5]) {
        // insert hole
        cylinder(h=4, d=5, $fn=50);
        cylinder(h=22, d=4, $fn=50);
    }
    // wheel connector
    translate([0,0,19])
        cuboid([4.3, 5.3, 5], rounding=2, edges="Z", $fn=50);
}