include <BOSL2/std.scad>
include <lib/geom.scad>

// b_body = [120, 20, 15];
b_body = [60, 20, 7.5];
// t_base = 3;
t_base = 2;
t_wall = 2;

rounding_outer = 5;

d_pin = 5.25;
t_rib = 2;
t_wall_pin = 2;

// outset_pin = [25, 50];
outset_pin = [20];

d_pen = 10.5 / sqrt(3) * 2;
// h_pen = 40;
h_pen = 20;

$fn = 120;

module mask_pin() {
  for (dx = concat(outset_pin, -outset_pin))
    translate(v=[dx, 0, 0])
      cyl(h=b_body.z * 2, d=d_pin);
}

module mask_pen() {
  cyl(h=h_pen * 2, d=d_pen, $fn=6);
}

module pins() {
  for (dx = concat(outset_pin, -outset_pin))
    translate(v=[dx, 0, 0]) {
      cuboid(size=[t_rib, b_body.y, b_body.z]);
      cyl(h=b_body.z, d=d_pin + 2 * t_wall_pin);
    }
}

module pen() {
  translate(v=[0, 0, (h_pen - b_body.z) / 2])
    cyl(
      h=h_pen,
      d=b_body.y * 2 / sqrt(3),
      chamfer2=t_wall,
      $fn=6
    );
}

module body() {
  difference() {
    cuboid(
      size=b_body,
      rounding=rounding_outer,
      except=[TOP, BOTTOM],
    );
    translate(v=[0, 0, t_base])
      cuboid(
        size=b_body - [2 * t_wall, 2 * t_wall, 0],
        rounding=rounding_outer - t_wall,
        except=[TOP, BOTTOM],
      );
  }

  cuboid(size=[b_body.x, t_rib, b_body.z]);
}

render() {
  difference() {
    union() {
      body();
      pins();
      pen();
    }
    mask_pin();
    mask_pen();
  }
}
