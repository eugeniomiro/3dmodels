module rail(length, width, height, part_color="grey") {
    color(part_color)
        cube([length, width, height], center=true);
}

