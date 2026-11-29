include <BOSL2/std.scad>
include <lib/geom.scad>

b_body = [170, 25, 20];
t_base = 2;
t_wall = 2;

rounding_outer = 5;

d_pin = 5.05;
t_rib = 2;
t_wall_pin = 2;

outset_pin = [25, 50, 75];

ri_pen = 5;
r_pen = ri_pen / cos(22.5);
h_pen = 60;

$fn = 120;

module mask_pin() {
  for (dx = concat(outset_pin, -outset_pin))
    translate(v=[dx, 0, 0])
      cyl(h=b_body.z * 2, d=d_pin);
}

module mask_pen() {
  rotate(a=[0, 0, 22.5])
    cyl(h=h_pen * 2, r=r_pen, $fn=8);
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
    rotate(a=[0, 0, 22.5])
      cyl(
        h=h_pen,
        r=b_body.y / 2 / cos(22.5),
        chamfer2=t_wall,
        $fn=8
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
