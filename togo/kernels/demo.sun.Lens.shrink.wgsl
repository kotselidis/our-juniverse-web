// af0eab3d3489d766
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> light: array<i32>;
@group(0) @binding(3) var<storage, read_write> small: array<f32>;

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

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_shrink(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var smallWidth: i32 = bitcast<i32>(tc_args[3][1]);
  var smallHeight: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var pixel: i32;
  var color: i32;
  var y: i32;
  var x: i32;
  var y_off: i32;
  var x_off: i32;
  var v11: i32;
  var sum: f32;
  var sum_1: f32;
  var sum_2: f32;
  var sum_3: f32;
  var v56: i32;
  var sum_4: f32;
  var sum_5: f32;
  var sum_6: f32;
  var sum_7: f32;
  var v98: i32;
  var sum_8: f32;
  var sum_9: f32;
  var sum_10: f32;
  var sum_11: f32;
  var v140: i32;
  var sum_12: f32;
  var sum_13: f32;
  var sum_14: f32;
  var sum_15: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1490
  if (!(id >= ((3i * smallWidth) * smallHeight))) {
    pixel = id / 3i;  // Lens.java:1492
    color = id - (pixel * 3i);  // Lens.java:1493
    y = pixel / smallWidth;  // Lens.java:1494
    x = pixel - (y * smallWidth);  // Lens.java:1495
    y_off = y * 4i;  // Lens.java:1499
    x_off = x * 4i;  // Lens.java:1499
    v11 = (y_off * width) + x_off;  // Lens.java:1499
    sum = 0.0f + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * v11) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_1 = sum + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v11 + 1i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_2 = sum_1 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v11 + 2i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_3 = sum_2 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v11 + 3i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    v56 = ((y_off + 1i) * width) + x_off;  // Lens.java:1499
    sum_4 = sum_3 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * v56) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_5 = sum_4 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v56 + 1i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_6 = sum_5 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v56 + 2i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_7 = sum_6 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v56 + 3i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    v98 = ((y_off + 2i) * width) + x_off;  // Lens.java:1499
    sum_8 = sum_7 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * v98) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_9 = sum_8 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v98 + 1i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_10 = sum_9 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v98 + 2i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_11 = sum_10 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v98 + 3i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    v140 = ((y_off + 3i) * width) + x_off;  // Lens.java:1499
    sum_12 = sum_11 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * v140) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_13 = sum_12 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v140 + 1i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_14 = sum_13 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v140 + 2i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    sum_15 = sum_14 + tc_fmax(0.0f, tc_fmin(12.0f, f32(light[u32(((3i * (v140 + 3i)) + color))]) * 4.8828125e-4f) - 0.75f);  // Lens.java:1499
    small[u32(id)] = (sum_15 * 0.0625f);  // Lens.java:1502
  }
}
