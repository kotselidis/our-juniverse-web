// 48140bf60268cc27
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> gas: array<f32>;
@group(0) @binding(4) var<storage, read_write> light: array<i32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_mix(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var height: i32 = bitcast<i32>(tc_args[3][1]);
  var id: i32;
  var y: i32;
  var x: i32;
  var smallWidth: i32;
  var smallHeight: i32;
  var sx: f32;
  var sy: f32;
  var left: i32;
  var top: i32;
  var fx: f32;
  var fy: f32;
  var at: i32;
  var below: i32;
  var v30: f32;
  var v31: f32;
  var a: f32;
  var b: f32;
  var c: f32;
  var d: f32;
  var through: f32;
  var more: f32;
  var more_1: f32;
  var more_2: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1462
  if (!(id >= (width * height))) {
    if (!((tc_isnan(view[32u]) || tc_isnan(0.0f)) || (view[32u] <= 0.0f))) {
      y = id / width;  // Lens.java:1464
      x = id - (y * width);  // Lens.java:1465
      smallWidth = width / 2i;  // Lens.java:1466
      smallHeight = height / 2i;  // Lens.java:1467
      sx = tc_fmax(0.0f, tc_fmin((f32(x) - 0.5f) * 0.5f, f32(smallWidth) - 1.01f));  // Lens.java:1468
      sy = tc_fmax(0.0f, tc_fmin((f32(y) - 0.5f) * 0.5f, f32(smallHeight) - 1.01f));  // Lens.java:1469
      left = tc_f2i(sx);  // Lens.java:1470
      top = tc_f2i(sy);  // Lens.java:1471
      fx = sx - f32(left);  // Lens.java:1472
      fy = sy - f32(top);  // Lens.java:1473
      at = 4i * ((top * smallWidth) + left);  // Lens.java:1474
      below = at + (4i * smallWidth);  // Lens.java:1475
      v30 = 1.0f - fx;  // Lens.java:1476
      v31 = 1.0f - fy;  // Lens.java:1476
      a = v30 * v31;  // Lens.java:1476
      b = fx * v31;  // Lens.java:1477
      c = v30 * fy;  // Lens.java:1478
      d = fx * fy;  // Lens.java:1479
      through = (((gas[u32((at + 3i))] * a) + (gas[u32((at + 7i))] * b)) + (gas[u32((below + 3i))] * c)) + (gas[u32((below + 7i))] * d);  // Lens.java:1480
      more = (((gas[u32(at)] * a) + (gas[u32((at + 4i))] * b)) + (gas[u32(below)] * c)) + (gas[u32((below + 4i))] * d);  // Lens.java:1482
      light[u32((3i * id))] = tc_f2i((f32(light[u32((3i * id))]) * through) + (more * 2048.0f));  // Lens.java:1483
      more_1 = (((gas[u32((at + 1i))] * a) + (gas[u32(((at + 4i) + 1i))] * b)) + (gas[u32((below + 1i))] * c)) + (gas[u32(((below + 4i) + 1i))] * d);  // Lens.java:1482
      light[u32(((3i * id) + 1i))] = tc_f2i((f32(light[u32(((3i * id) + 1i))]) * through) + (more_1 * 2048.0f));  // Lens.java:1483
      more_2 = (((gas[u32((at + 2i))] * a) + (gas[u32(((at + 4i) + 2i))] * b)) + (gas[u32((below + 2i))] * c)) + (gas[u32(((below + 4i) + 2i))] * d);  // Lens.java:1482
      light[u32(((3i * id) + 2i))] = tc_f2i((f32(light[u32(((3i * id) + 2i))]) * through) + (more_2 * 2048.0f));  // Lens.java:1483
    }
  }
}
