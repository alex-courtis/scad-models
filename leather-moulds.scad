include <BOSL2/std.scad>
include <lib/geom.scad>

h_outer = 25;
// inside
d_outer = 35;
t_outer = 6;
// from centre
l_outer = 20;
rounding_outer = 3;

d_inner = 20;
// from centre
l_inner = 40;

d_skirt = 35;
t_skirt = 0.8;
rounding_skirt = 0.8;

$fn = 200;

module outer() {
  translate(v=[0, 0, h_outer / 2]) {
    left_half()
      tube(
        id=d_outer,
        od=d_outer + t_outer * 2,
        h=h_outer,
        irounding1=rounding_outer,
      );

    for (i = [-1, 1])
      translate(v=[l_outer / 2, i * (d_outer + t_outer) / 2, 0])
        cuboid(
          size=[l_outer, t_outer, h_outer],
          rounding=rounding_outer,
          edges=[
            BOTTOM + i * FRONT,
            BOTTOM + RIGHT,
            RIGHT + i * FRONT,
          ],
        );
  }
}

module inner() {
  module top() {
    translate(v=[0, 0, d_inner / 2]) {
      translate(v=[l_inner / 2, 0, 0])
        rotate([0, 90, 0])
          cyl(d=d_inner, h=l_inner);

      sphere(d=d_inner);
    }
  }
  module bottom(d, h, rounding) {
    translate(v=[0, 0, h / 2]) {
      translate(v=[l_inner / 2, 0, 0])
        cuboid(
          size=[l_inner, d, h],
          rounding=rounding,
          edges=[
            TOP + FRONT,
            TOP + BACK,
          ],
        );

      cyl(d=d, h=h, rounding2=rounding);
    }
  }

  top();
  bottom(d=d_inner, h=d_inner / 2, rounding=0);
  bottom(d=d_skirt, h=t_skirt, rounding=rounding_skirt);
}

render() {
  outer();
  inner();
}
