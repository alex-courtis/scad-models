include <BOSL2/std.scad>
include <lib/geom.scad>

// TODO
// flatten top of inner a little
// open end of outer

rounding_outer = 4;

gap_outer = 7.5;
t_outer = 15;

d_inners = [20, 14, 17, 19];
// from d_inners[i - 1] to d_inners[i]
l_inners = [0, 40, 35, 75];

// from centre of d_inners
h_inner = 17;

// total
h_outer = 25;

$fn = 200;

module domed_cyl(d, h) {
  top_half()
    sphere(d=d);
  translate(v=[0, 0, -h / 2])
    cyl(h=h, d=d);
}

module inner() {
  module piece(i = 0) {
    translate(v=[l_inners[i], 0, 0]) {
      hull() {
        domed_cyl(d=d_inners[i], h=h_inner / 2);

        translate(v=[l_inners[i + 1], 0, 0])
          domed_cyl(d=d_inners[i + 1], h=h_inner / 2);
      }

      if (i < len(d_inners) - 2)
        piece(i + 1);
    }
  }

  piece();
}

module outer() {
  dd = gap_outer * 2 + t_outer * 2;

  module body(i = 0) {
    d0 = d_inners[i] + dd;
    d1 = d_inners[i + 1] + dd;

    translate(v=[l_inners[i], 0, 0]) {
      hull() {
        cyl(h=h_outer, d=d0);
        translate(v=[l_inners[i + 1], 0, 0]) {
          cyl(h=h_outer, d=d1);
        }
      }

      if (i < len(d_inners) - 2)
        body(i + 1);
    }
  }

  module mask_hollow(i = 0) {
    d0 = d_inners[i] + gap_outer * 2;
    d1 = d_inners[i + 1] + gap_outer * 2;
    translate(v=[l_inners[i], 0, 0]) {
      hull() {
        cyl(h=h_outer, d=d0);

        translate(v=[l_inners[i + 1], 0, 0])
          cyl(h=h_outer, d=d1);
      }

      if (i < len(d_inners) - 2)
        mask_hollow(i + 1);
    }
  }

  module mask_chamfer_round(i = 0) {
    d0 = d_inners[i] + gap_outer * 2;
    d1 = d_inners[i + 1] + gap_outer * 2;
    translate(v=[l_inners[i], 0, 0]) {
      translate(v=[0, 0, -h_outer / 2]) {
        rounding_hole_mask(d=d0, rounding=rounding_outer, orient=DOWN);

        translate(v=[l_inners[i + 1], 0, 0])
          rounding_hole_mask(d=d1, rounding=rounding_outer, orient=DOWN);
      }

      if (i < len(d_inners) - 2)
        mask_chamfer_round(i + 1);
    }
  }

  module mask_chamfer_linear(i = 0) {
    d0 = d_inners[i] + gap_outer * 2;
    d1 = d_inners[i + 1] + gap_outer * 2;
    translate(v=[l_inners[i], 0, 0]) {
      a = atan(( (d0 - d1) / 2) / l_inners[i + 1]);

      for (side = [-1, 1]) {
        translate(v=[0, side * d0 / 2, 0]) {
          rotate(a=[0, 0, side * -a]) {
            translate(v=[l_inners[i + 1] / 2, 0, -h_outer / 2]) {
              rotate(a=[0, 0, side == -1 ? 180 : 0])
                rotate(a=[0, -90, 0])
                  rounding_edge_mask(
                    l=l_inners[i + 1],
                    r=rounding_outer,
                  );
            }
          }
        }
      }

      if (i < len(d_inners) - 2)
        mask_chamfer_linear(i + 1);
    }
  }

  translate(v=[0, 0, h_outer / 2 - h_inner / 2])
    difference() {
      body();
      mask_hollow();
      mask_chamfer_round();
      mask_chamfer_linear();
    }
}

render() {
  color(c="green")
    inner();
  color(c="orange")
    outer();
}
