// cac6a7818042a3c7
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> from_: array<f32>;
@group(0) @binding(3) var<storage, read_write> to: array<f32>;

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_glow(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var down: i32 = bitcast<i32>(tc_args[3][0]);
  var smallWidth: i32 = bitcast<i32>(tc_args[3][1]);
  var smallHeight: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var pixel: i32;
  var color: i32;
  var y: i32;
  var x: i32;
  var v7: bool;
  var i: i32;
  var all: f32;
  var sum: f32;
  var px: i32;
  var py: i32;
  var v14: f32;
  var weight: f32;
  var all_1: f32;
  var sum_1: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1508
  if (!(id >= ((3i * smallWidth) * smallHeight))) {
    pixel = id / 3i;  // Lens.java:1510
    color = id - (pixel * 3i);  // Lens.java:1511
    y = pixel / smallWidth;  // Lens.java:1512
    x = pixel - (y * smallWidth);  // Lens.java:1513
    v7 = down != 0i;  // Lens.java:1517
    i = -14i;
    all = 0.0f;
    sum = 0.0f;
    loop {
      if (i > 14i) {
        break;
      } else {
        if (v7) {
          px = x;
        } else {
          px = x + i;
        }
        if (v7) {
          py = y + i;
        } else {
          py = y;
        }
        v14 = f32(i);  // Lens.java:1519
        weight = (1.0f / (1.0f + ((0.45f * v14) * v14))) + 0.02f;  // Lens.java:1519
        all_1 = all + weight;  // Lens.java:1520
        if (px < 0i) {
          sum_1 = sum;
        } else {
          if (px >= smallWidth) {
            sum_1 = sum;
          } else {
            if (py < 0i) {
              sum_1 = sum;
            } else {
              if (py >= smallHeight) {
                sum_1 = sum;
              } else {
                sum_1 = sum + (weight * from_[u32(((3i * ((py * smallWidth) + px)) + color))]);  // Lens.java:1522
              }
            }
          }
        }
        i = i + 1i;  // Lens.java:1516
        all = all_1;
        sum = sum_1;
      }
    }
    to[u32(id)] = (sum / all);  // Lens.java:1525
  }
}
