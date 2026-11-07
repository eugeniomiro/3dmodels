include<BOSL2/std.scad>

support_height=33.3;

module body() {
    cuboid([support_height, 12, 3], rounding=1, $fn=20, edges="Z");
    translate([-support_height/2 + 2.5, 0, 0])
        cuboid([5, 15, 3], rounding=1, $fn=20, edges="Z");
}
module screw_hole() {
    cylinder(h=4, d=3, $fn=20);
}

difference() {
    body();
    translate([support_height /2 - 5, 0, -2])
        screw_hole();
    translate([-support_height / 2 + 9, 0, -2])
        #hull() {
            screw_hole();
            translate([1.5<,0,0])
                screw_hole();
        }
}