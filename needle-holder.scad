include <BOSL2/std.scad>
include <lib/geom.scad>
include <lib/joints.scad>

// b = [70, 50, 30];
b = [20, 35, 30];

dove_w = 5;
dove_l = 2;

// of y, to needle top
// dove_pos = 0.4;
dove_pos = 0.6;

dove_g_shoulder = 0.045; // [0:0.001:2]
dove_g_pin = 0.003; // [0:0.001:2]

a_needle = 45;

// from corner
inset_needle = [0, -5, 6];

d_needle = 1;
l_needle = 54;

d_hole = 3;

spacing_hole = 10;

// uses b.x
b_magnet = [0, 10.0, 2.0];
chamfer_magnet = 0.25;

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
  y0 = b.y * dove_pos - dove_w / 2;
  y1 = b.y * (1 - dove_pos) - dove_w / 2;

  // add a bit to allow for socket clearances
  // TODO add socket/joint mask modules so we can just define a tail and remove the socket
  l = dove_l + 1;

  module tail() {
    translate(v=[-l / 2, (y1 - y0) / 2, 0])
      rotate(a=[0, 180, 0])
        dove_tail(
          l=l,
          l_tail=dove_l,
          w=dove_w,
          w1=y0,
          w2=y1,
          t=b.z,
          l1=b.x / 2,
          ratio=0,
          g_shoulder=dove_g_shoulder,
        );
  }

  module socket() {
    translate(v=[-l / 2, (y1 - y0) / 2, 0]) {
      translate(v=[b.x, 0, 0])
        rotate(a=[0, 0, 90])
          dove_socket(
            l=dove_w,
            w=l,
            l_tail=dove_l,
            t=b.z,
            l1=y1,
            l2=y0,
            ratio=0,
            g_shoulder=dove_g_shoulder,
            g_pin=dove_g_pin,
          );
    }
  }

  module filler() {
    x = b.x / 2 - l;
    translate(v=[(x + b.x) / 2, 0, 0])
      cuboid(size=[x, b.y, b.z]);
  }

  tail();

  socket();

  filler();
}

module needles() {
  needle(d=d_needle);
}

module mask_holes() {
  needle(d=d_hole);
}

module mask_magnets() {
  translate(v=[b.x / 2, (b.y - b_magnet.y) / 2, ( -b.z + b_magnet.z) / 2])
    translate(v=inset_magnet) {
      cuboid(
        size=b_magnet + [b.x, 0, 0],
        chamfer=chamfer_magnet,
        edges=[
          BOTTOM + FRONT,
          BOTTOM + BACK,
        ],
      );
      translate(v=[0, 0, -inset_magnet.z / 2])
        cuboid(
          size=[b.x, b_magnet.y - chamfer_magnet * 2, b_magnet.z + inset_magnet.z],
        );
    }
}

render() {
  // color(c="cyan")
  //   needles();
  difference() {
    body();
    color(c="yellow")
      mask_holes();

    color(c="green")
      mask_magnets();
  }
}
