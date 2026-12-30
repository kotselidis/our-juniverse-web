// 80dc0fef672a8d32
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> now: array<f32>;
@group(0) @binding(3) var<storage, read_write> light: array<i32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Bang_light(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var height: i32 = bitcast<i32>(tc_args[3][1]);
  var id: i32;
  var py: i32;
  var px: i32;
  var v21: f32;
  var x: f32;
  var y: f32;
  var d: f32;
  var size: f32;
  var v32: f32;
  var core: f32;
  var ray: f32;
  var white: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Bang.java:171
  if (!(id >= (width * height))) {
    if (!((tc_isnan(now[0u]) || tc_isnan(0.0f)) || (now[0u] <= 0.0f))) {
      if (!((tc_isnan((now[6u] + now[9u])) || tc_isnan(0.001f)) || ((now[6u] + now[9u]) <= 0.001f))) {
        py = id / width;  // Bang.java:173
        px = id - (py * width);  // Bang.java:174
        v21 = f32(height);  // Bang.java:175
        x = ((f32(px) + 0.5f) - (f32(width) * 0.5f)) / v21;  // Bang.java:175
        y = ((f32(py) + 0.5f) - (v21 * 0.5f)) / v21;  // Bang.java:176
        d = sqrt((x * x) + (y * y));  // Bang.java:177
        size = now[7u];  // Bang.java:178
        v32 = -d;  // Bang.java:179
        core = now[6u] * (exp((v32 * d) / (size * size)) + (0.22f * exp(v32 / (size * 2.6f))));  // Bang.java:179
        ray = (now[8u] * exp((-abs(y)) * 260.0f)) * exp((-abs(x)) * 5.0f);  // Bang.java:180
        white = now[9u];  // Bang.java:181
        light[u32((3i * id))] = (light[u32((3i * id))] + tc_f2i((((core * 1.25f) + (ray * 0.8f)) + white) * 2048.0f));  // Bang.java:182
        light[u32(((3i * id) + 1i))] = (light[u32(((3i * id) + 1i))] + tc_f2i((((core * 0.62f) + (ray * 0.9f)) + white) * 2048.0f));  // Bang.java:183
        light[u32(((3i * id) + 2i))] = (light[u32(((3i * id) + 2i))] + tc_f2i((((core * 0.22f) + (ray * 1.2f)) + white) * 2048.0f));  // Bang.java:184
      }
    }
  }
}
