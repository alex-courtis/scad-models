include <BOSL2/std.scad>
include <lib/geom.scad>

// b = [70, 50, 30];
b = [20, 35, 30];

a_needle = 45;

inset_needle = [0, 5, 5];

d_needle = 1;
l_needle = 54;

d_hole = 3;

spacing_hole = 10;

$fn = 200;

module needle(d) {
  for (dx = [spacing_hole / 2:spacing_hole:b.x - spacing_hole / 2])
    translate(v=[dx, 0, 0])
      translate(v=[0, b.y / 2 - inset_needle.y, -b.z / 2 + inset_needle.z])
        rotate(a=[90 - a_needle, 0, 0])
          translate(v=[0, 0, l_needle / 2])
            cyl(h=l_needle, d=d);
}

module body() {
  translate(v=[b.x / 2, 0, 0])
    cuboid(size=b);
}

module needles() {
  needle(d=d_needle);
}

module mask_holes() {
  needle(d=d_hole);
}

render() {
  // color(c="cyan")
  //   needles();
  difference() {
    body();
    color(c="yellow")
      mask_holes();
  }
}
