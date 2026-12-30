// efe3da8b7984f564
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> air: array<f32>;
@group(0) @binding(3) var<storage, read_write> view: array<f32>;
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
fn Sky_air(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var height: i32 = bitcast<i32>(tc_args[3][1]);
  var id: i32;
  var py: i32;
  var px: i32;
  var sx: f32;
  var sy: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var n: f32;
  var dx_1: f32;
  var dy_1: f32;
  var dz_1: f32;
  var ux: f32;
  var uy: f32;
  var uz: f32;
  var high: f32;
  var ex: f32;
  var ey: f32;
  var ez: f32;
  var east: f32;
  var north: f32;
  var around: f32;
  var hills: f32;
  var v127: f32;
  var edge: f32;
  var day: f32;
  var dusk: f32;
  var max_: f32;
  var thick: f32;
  var toward: f32;
  var side: f32;
  var v148: f32;
  var band: f32;
  var glow: f32;
  var haze: f32;
  var near: f32;
  var moon: f32;
  var v179: f32;
  var red: f32;
  var green: f32;
  var blue: f32;
  var below: f32;
  var grass: f32;
  var v241: f32;
  var r: f32;
  var light_val: i32;
  var g: f32;
  var light_val_1: i32;
  var b: f32;
  var lit: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Sky.java:247
  if (!(id >= (width * height))) {
    if (!((tc_isnan(air[0u]) || tc_isnan(0.0f)) || (air[0u] <= 0.0f))) {
      py = id / width;  // Sky.java:249
      px = id - (py * width);  // Sky.java:250
      sx = ((f32(px) + 0.5f) - view[10u]) / view[9u];  // Sky.java:251
      sy = ((view[11u] - f32(py)) - 0.5f) / view[9u];  // Sky.java:252
      dx = (view[6u] + (view[0u] * sx)) + (view[3u] * sy);  // Sky.java:253
      dy = (view[7u] + (view[1u] * sx)) + (view[4u] * sy);  // Sky.java:254
      dz = (view[8u] + (view[2u] * sx)) + (view[5u] * sy);  // Sky.java:255
      n = inverseSqrt(((dx * dx) + (dy * dy)) + (dz * dz));  // Sky.java:256
      dx_1 = dx * n;  // Sky.java:257
      dy_1 = dy * n;  // Sky.java:258
      dz_1 = dz * n;  // Sky.java:259
      ux = air[1u];  // Sky.java:260
      uy = air[2u];  // Sky.java:261
      uz = air[3u];  // Sky.java:262
      high = ((dx_1 * ux) + (dy_1 * uy)) + (dz_1 * uz);  // Sky.java:263
      ex = air[11u];  // Sky.java:264
      ey = air[12u];  // Sky.java:265
      ez = air[13u];  // Sky.java:266
      east = ((dx_1 * ex) + (dy_1 * ey)) + (dz_1 * ez);  // Sky.java:267
      north = ((dx_1 * ((uy * ez) - (uz * ey))) + (dy_1 * ((uz * ex) - (ux * ez)))) + (dz_1 * ((ux * ey) - (uy * ex)));  // Sky.java:268
      around = atan2(east, north);  // Sky.java:269
      hills = ((((0.016f + (0.01f * sin((around * 3.0f) + 0.7f))) + (0.007f * sin((around * 7.0f) + 2.1f))) + (0.004f * sin(around * 17.0f))) + (0.0022f * sin((around * 41.0f) + 1.0f))) + (0.0011f * sin(around * 97.0f));  // Sky.java:271
      v127 = high - hills;  // Sky.java:272
      edge = tc_fmax(0.0f, tc_fmin(1.0f, (v127 * view[9u]) + 0.5f));  // Sky.java:272
      day = air[7u];  // Sky.java:273
      dusk = air[8u];  // Sky.java:274
      max_ = tc_fmax(0.0f, high);  // Sky.java:275
      thick = 1.0f / (max_ + 0.045f);  // Sky.java:275
      toward = ((dx_1 * air[4u]) + (dy_1 * air[5u])) + (dz_1 * air[6u]);  // Sky.java:276
      side = 0.5f + (0.5f * toward);  // Sky.java:277
      v148 = -max_;  // Sky.java:278
      band = exp(v148 * 7.0f);  // Sky.java:278
      glow = (dusk * band) * (0.12f + (((0.88f * side) * side) * side));  // Sky.java:279
      haze = exp(v148 * 5.0f);  // Sky.java:280
      near = day * exp((toward - 1.0f) * 90.0f);  // Sky.java:281
      moon = air[9u];  // Sky.java:282
      v179 = 0.3f + moon;  // Sky.java:283
      red = ((((((day * (0.085f + (0.34f * haze))) + (0.95f * glow)) + (0.8f * near)) + 0.0018f) + ((0.004f * haze) * v179)) + (0.0025f * moon)) + (0.012f * dusk);  // Sky.java:283
      green = ((((((day * (0.21f + (0.35f * haze))) + (0.38f * glow)) + (0.7f * near)) + 0.0024f) + ((0.005f * haze) * v179)) + (0.0042f * moon)) + (0.02f * dusk);  // Sky.java:284
      blue = ((((((day * (0.56f + (0.2f * haze))) + (0.12f * glow)) + (0.55f * near)) + 0.0042f) + ((0.006f * haze) * v179)) + (0.01f * moon)) + (0.055f * dusk);  // Sky.java:285
      below = 1.0f - edge;  // Sky.java:286
      grass = (0.05f + (0.95f * tc_fmin(1.0f, ((-v127) * 5.0f) + 0.3f))) * below;  // Sky.java:287
      v241 = thick - 1.0f;  // Sky.java:288
      r = (f32(light[u32((3i * id))]) * 4.8828125e-4f) * exp((-0.05f) * v241);  // Sky.java:288
      light_val = light[u32(((3i * id) + 1i))];  // Sky.java:289
      g = (f32(light_val) * 4.8828125e-4f) * exp((-0.09f) * v241);  // Sky.java:289
      light_val_1 = light[u32(((3i * id) + 2i))];  // Sky.java:290
      b = (f32(light_val_1) * 4.8828125e-4f) * exp((-0.17f) * v241);  // Sky.java:290
      lit = ((day * 0.16f) + (dusk * 0.01f)) + (moon * 0.004f);  // Sky.java:291
      light[u32((3i * id))] = tc_f2i((((r + red) * edge) + (grass * ((0.55f * lit) + 8.0e-4f))) * 2048.0f);  // Sky.java:292
      light[u32(((3i * id) + 1i))] = tc_f2i((((g + green) * edge) + (grass * ((0.75f * lit) + 0.0011f))) * 2048.0f);  // Sky.java:293
      light[u32(((3i * id) + 2i))] = tc_f2i((((b + blue) * edge) + (grass * ((0.4f * lit) + 0.0018f))) * 2048.0f);  // Sky.java:294
    }
  }
}
