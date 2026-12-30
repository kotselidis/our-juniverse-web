// f37543b0930bca9d
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> light: array<i32>;
@group(0) @binding(3) var<storage, read_write> small: array<f32>;
@group(0) @binding(4) var<storage, read_write> picture: array<i32>;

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
fn Lens_develop(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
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
  var v34: i32;
  var v35: i32;
  var below: i32;
  var v39: f32;
  var v41: f32;
  var red: f32;
  var at: i32;
  var below_1: i32;
  var green: f32;
  var at_1: i32;
  var below_2: i32;
  var blue: f32;
  var most: f32;
  var less: f32;
  var white: f32;
  var white_1: f32;
  var h: i32;
  var h_1: i32;
  var grain: f32;
  var r8: i32;
  var g8: i32;
  var b8: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1542
  if (!(id >= (width * height))) {
    y = id / width;  // Lens.java:1544
    x = id - (y * width);  // Lens.java:1545
    smallWidth = width / 4i;  // Lens.java:1546
    smallHeight = height / 4i;  // Lens.java:1547
    sx = tc_fmax(0.0f, tc_fmin(((f32(x) + 0.5f) * 0.25f) - 0.5f, f32(smallWidth) - 1.01f));  // Lens.java:1530
    sy = tc_fmax(0.0f, tc_fmin(((f32(y) + 0.5f) * 0.25f) - 0.5f, f32(smallHeight) - 1.01f));  // Lens.java:1531
    left = tc_f2i(sx);  // Lens.java:1532
    top = tc_f2i(sy);  // Lens.java:1533
    fx = sx - f32(left);  // Lens.java:1534
    fy = sy - f32(top);  // Lens.java:1535
    v34 = 3i * ((top * smallWidth) + left);  // Lens.java:1536
    v35 = 3i * smallWidth;  // Lens.java:1537
    below = v34 + v35;  // Lens.java:1537
    v39 = 1.0f - fx;  // Lens.java:1538
    v41 = 1.0f - fy;  // Lens.java:1538
    red = (f32(light[u32((3i * id))]) * 4.8828125e-4f) + (0.6f * (((((small[u32(v34)] * v39) * v41) + ((small[u32((v34 + 3i))] * fx) * v41)) + ((small[u32(below)] * v39) * fy)) + ((small[u32((below + 3i))] * fx) * fy)));  // Lens.java:1548
    at = v34 + 1i;  // Lens.java:1536
    below_1 = at + v35;  // Lens.java:1537
    green = (f32(light[u32(((3i * id) + 1i))]) * 4.8828125e-4f) + (0.6f * (((((small[u32(at)] * v39) * v41) + ((small[u32((at + 3i))] * fx) * v41)) + ((small[u32(below_1)] * v39) * fy)) + ((small[u32((below_1 + 3i))] * fx) * fy)));  // Lens.java:1549
    at_1 = v34 + 2i;  // Lens.java:1536
    below_2 = at_1 + v35;  // Lens.java:1537
    blue = (f32(light[u32(((3i * id) + 2i))]) * 4.8828125e-4f) + (0.6f * (((((small[u32(at_1)] * v39) * v41) + ((small[u32((at_1 + 3i))] * fx) * v41)) + ((small[u32(below_2)] * v39) * fy)) + ((small[u32((below_2 + 3i))] * fx) * fy)));  // Lens.java:1550
    most = tc_fmax(red, tc_fmax(green, blue));  // Lens.java:1552
    less = 1.12f / (1.0f + (0.42f * most));  // Lens.java:1553
    white = tc_fmax(0.0f, (most * less) - 0.8f);  // Lens.java:1554
    white_1 = tc_fmin(1.0f, white) * 0.35f;  // Lens.java:1555
    h = (x * 374761393i) + ((y + 77i) * 668265263i);  // Lens.java:37
    h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Lens.java:38
    grain = ((f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f) - 0.5f) * 0.006f;  // Lens.java:1556
    r8 = tc_f2i(255.0f * tc_fmax(0.0f, tc_fmin(1.0f, sqrt((red * less) + white_1) + grain)));  // Lens.java:1557
    g8 = tc_f2i(255.0f * tc_fmax(0.0f, tc_fmin(1.0f, sqrt((green * less) + white_1) + grain)));  // Lens.java:1558
    b8 = tc_f2i(255.0f * tc_fmax(0.0f, tc_fmin(1.0f, sqrt((blue * less) + white_1) + grain)));  // Lens.java:1559
    picture[u32(id)] = ((((-16777216i) | (b8 << 16u)) | (g8 << 8u)) | r8);  // Lens.java:1560
  }
}
