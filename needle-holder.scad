include <BOSL2/std.scad>
include <lib/geom.scad>
include <lib/joints.scad>

show = "all"; // ["all", "body", "lettering", "outline", "needles"]

debug_holes = false;

// b = [42, 50, 30];
b = [22, 50, 30];

// n_holes = 4;
n_holes = 1;

dove_w = 5;
dove_l = 2;

// of y, towards needle top
dove_pos = 0.45;

dove_g_shoulder = 0.200; // [0:0.001:2]
dove_g_pin = 0.040; // [0:0.001:2]
dove_r_edge = 0.375; // [0:0.001:2]

a_needle = 42;

// from corner
inset_needle = [0, -5, 6];

d_hole = 3;

// uses b.x
b_magnet = [0, 10.0, 2.0];
chamfer_magnet = 0.25;

// from corner
inset_magnet = [0, -4, 1.2];

//
// John James size 2/0
//
d_needle = 1.42;
l_needle = 59;

text_needle_size = "";

font = "Inter:style=Bold";
font_size = 14;
font_spacing = 1.20;
t_outline = -0.8;
t_text = 0.84;

$fn = 200;

spacing_hole = b.x / n_holes;

module needle_array(d) {
  for (dx = [debug_holes ? 0 : spacing_hole / 2:spacing_hole:b.x - spacing_hole / 2])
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
          g_shoulder=0, // 2 * on socket
          r_edge=dove_r_edge,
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
            g_shoulder=dove_g_shoulder * 2,
            g_pin=dove_g_pin,
            r_edge=dove_r_edge,
          );
    }
  }

  module filler() {
    x = b.x / 2 - l;
    translate(v=[(x + b.x) / 2, 0, 0])
      cuboid(size=[x, b.y, b.z]);
  }

  difference() {
    union() {
      tail();

      socket();

      filler();
    }

    mask_holes();

    mask_magnets();

    lettering();

    outline();
  }
}

module mask_holes() {
  color(c="yellow")
    needle_array(d=d_hole);
}

module mask_magnets() {
  color(c="green")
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

module text_extrude(shell) {
  translate(v=[b.x / 2, b.y / 4, b.z / 2 - t_text / 2])
    linear_extrude(h=t_text, center=true)
      shell2d(thickness=shell ? -t_outline : -100)
        centred_text(
          font=font,
          size=font_size,
          spacing=font_spacing,
          t=t_text,
          text=text_needle_size,
        );
}

module lettering() {
  color(c="lightblue")
    text_extrude(shell=false);
}

module outline() {
  color(c="blue")
    text_extrude(shell=true);
}

module needles() {
  color(c="green")
    needle_array(d=d_needle);
}

render() {
  if (show == "body" || show == "all")
    body();
  if (show == "outline" || show == "all")
    outline();
  if (show == "lettering" || show == "all")
    lettering();
  if (show == "needles" || show == "all")
    needles();
}
