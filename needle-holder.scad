include <BOSL2/std.scad>
include <lib/geom.scad>

// b = [70, 50, 30];
b = [20, 35, 30];

a_needle = 45;

// from corner
inset_needle = [0, -5, 6];

d_needle = 1;
l_needle = 54;

d_hole = 3;

spacing_hole = 10;

// uses b.x
b_magnet = [0, 10.2, 2];

// from corner
inset_magnet = [0, -4, 1.2];

$fn = 200;

module needle(d) {
  for (dx = [spacing_hole / 2:spacing_hole:b.x - spacing_hole / 2])
    translate(v=[dx, b.y / 2, -b.z / 2] + inset_needle)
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

module mask_magnets() {
  translate(v=[b.x / 2, (b.y - b_magnet.y) / 2, ( -b.z + b_magnet.z) / 2]) {
    translate(v=inset_magnet)
      translate(v=[0, 0, -inset_magnet.z / 2])
        cuboid(
          size=b_magnet + [b.x, 0, inset_magnet.z],
          chamfer=inset_magnet.z,
          edges=[
            BOTTOM + FRONT,
            BOTTOM + BACK,
          ],
        );
  }
}

render() {
  color(c="cyan")
    needles();
  difference() {
    body();
    color(c="yellow")
      mask_holes();

    color(c="green")
      mask_magnets();
  }
}
