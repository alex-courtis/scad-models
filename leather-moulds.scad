include <BOSL2/std.scad>
include <lib/geom.scad>

rounding_outer = 2.5;

gap_outer = 3.5;
t_outer = 12;

d_inners = [20, 14, 17, 19];
// from d_inners[i - 1] to d_inners[i]
l_inners = [0, 40, 35, 75];

// from centre of d_inners
h_inner = 17;

// total
h_outer = 24;

t_brace = 4;
w_brace = 20;

flat_top_inner = 0.2;

d_screw_outer = 3.2;
d_screw_inner = 2.9;
// inside body
l_screw = 10;
// split then solid
w_clamp = [8, 12];

$fn = 200;

module mask_screws(d, h, a_teardrop) {
  dy = d_inners[len(d_inners) - 1] / 2 + gap_outer + t_outer / 2;

  for (side = [-1, 0, 1])
    translate(v=[0, side * dy, 0]) {
      if (is_undef(a_teardrop)) {
        rotate(a=[0, 90, 0])
          cyl(h=h, d=d);
      } else {
        rotate(a=[a_teardrop, 0, 0])
          rotate(a=[0, 0, 90])
            teardrop(h=h, d=d);
      }
    }
}

module mask_end() {
  d_end = max(d_inners) * 8;
  b = [d_end, d_end, h_outer];
  translate(v=[vector_sum(l_inners) + d_end / 2, 0, 0])
    cuboid(size=b);
}

module clamp() {
  module body() {
    translate(v=[vector_sum(l_inners) + w_clamp[0] / 2, 0, 0]) {
      dy = d_inners[len(d_inners) - 1] / 2 + gap_outer + t_outer / 2;

      for (side = [-1, 0, 1])
        translate(v=[0, side * dy, 0])
          rotate(a=[0, 90, 0])
            cyl(h=w_clamp[0], d=t_outer);

      hull() {
        for (side = [-1, 1])
          translate(v=[(w_clamp[0] + w_clamp[1]) / 2, side * dy, 0])
            rotate(a=[0, 90, 0])
              cyl(h=w_clamp[1], d=t_outer);
      }
    }
  }
  difference() {
    body();
    translate(v=[vector_sum(l_inners) + (w_clamp[0] + w_clamp[1]) / 2, 0, 0])
      mask_screws(h=w_clamp[0] + w_clamp[1], d=d_screw_outer, a_teardrop=undef);
  }
}

module inner(i = 0) {
  module domed_cyl(d) {
    intersection() {
      sphere(d=d);
      b = [d, d, d / 2 - flat_top_inner];
      translate(v=[0, 0, b.z / 2])
        cuboid(size=b);
    }
    translate(v=[0, 0, -h_inner / 4])
      cyl(h=h_inner / 2, d=d);
  }

  module body(i = 0) {
    translate(v=[l_inners[i], 0, 0]) {
      hull() {
        domed_cyl(d=d_inners[i]);

        translate(v=[l_inners[i + 1], 0, 0])
          domed_cyl(d=d_inners[i + 1]);
      }

      if (i < len(d_inners) - 2)
        body(i + 1);
    }
  }

  difference() {
    body();
    mask_end();
    translate(v=[vector_sum(l_inners) - l_screw / 2, 0, 0])
      mask_screws(h=l_screw, d=d_screw_inner, a_teardrop=0);
  }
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

      for (side = [-1, 1])
        translate(v=[0, side * d0 / 2, 0])
          rotate(a=[0, 0, side * -a])
            translate(v=[l_inners[i + 1] / 2, 0, -h_outer / 2])
              rotate(a=[0, 0, side == -1 ? 180 : 0])
                rotate(a=[0, -90, 0])
                  rounding_edge_mask(
                    l=l_inners[i + 1],
                    r=rounding_outer,
                  );

      if (i < len(d_inners) - 2)
        mask_chamfer_linear(i + 1);
    }
  }

  module braces() {
    d_end = d_inners[len(d_inners) - 1] + dd * 2;
    intersection() {
      union() {
        translate(v=[vector_sum(l_inners) - w_brace / 2, 0, (h_outer - t_brace) / 2])
          cuboid(size=[w_brace, d_end, t_brace]);
        translate(v=[(vector_sum(l_inners) - w_brace) / 2, 0, (h_outer - t_brace) / 2])
          cuboid(size=[w_brace, d_end, t_brace]);
      }
      body();
    }
  }

  difference() {
    translate(v=[0, 0, h_outer / 2 - h_inner / 2]) {
      difference() {
        body();
        mask_hollow();
        mask_chamfer_round();
        mask_chamfer_linear();
        mask_end();
      }
      braces();
    }
    translate(v=[vector_sum(l_inners) - l_screw / 2, 0, 0])
      mask_screws(h=l_screw, d=d_screw_inner, a_teardrop=180);
  }
}

render() {
  color(c="green")
    inner();
  color(c="orange")
    outer();
  translate(v=[10, 0, 0])
    color(c="pink")
      clamp();
}
