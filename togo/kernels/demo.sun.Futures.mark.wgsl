// c5b7a4469503dbc9
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> futures: array<f32>;
@group(0) @binding(3) var<storage, read_write> now: array<f32>;
@group(0) @binding(4) var<storage, read_write> place: array<f32>;
@group(0) @binding(5) var<storage, read_write> view: array<f32>;
@group(0) @binding(6) var<storage, read_write> depth: array<f32>;
@group(0) @binding(7) var<storage, read_write> light: array<atomic<i32>>;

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
fn Futures_mark(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var x: f32;
  var y: f32;
  var z: f32;
  var wx: f32;
  var wy: f32;
  var wz: f32;
  var ahead: f32;
  var away: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var flat: f32;
  var r: f32;
  var bright: f32;
  var end: f32;
  var v138: bool;
  var red: f32;
  var green: f32;
  var blue: f32;
  var wide: i32;
  var j: i32;
  var v146: i32;
  var v147: i32;
  var v148: f32;
  var v150: f32;
  var j_1: i32;
  var py: i32;
  var v152: bool;
  var v153: bool;
  var gy: f32;
  var v158: f32;
  var v159: i32;
  var i: i32;
  var px: i32;
  var gx: f32;
  var s: f32;
  var pixel: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Futures.java:147
  if (!(id >= count)) {
    if (!((tc_isnan(now[0u]) || tc_isnan(0.0f)) || (now[0u] <= 0.0f))) {
      if (!((tc_isnan(now[16u]) || tc_isnan(0.0f)) || (now[16u] <= 0.0f))) {
        if (!((tc_isnan(place[0u]) || tc_isnan(0.0f)) || (place[0u] <= 0.0f))) {
          if (!((tc_isnan(futures[u32(((4i * id) + 3i))]) || tc_isnan(0.0f)) || (futures[u32(((4i * id) + 3i))] <= 0.0f))) {
            x = futures[u32((4i * id))] - now[13u];  // Futures.java:149
            y = futures[u32(((4i * id) + 1i))] - now[14u];  // Futures.java:150
            z = (futures[u32(((4i * id) + 2i))] + 0.15f) - now[15u];  // Futures.java:151
            wx = ((x * place[4u]) + (y * place[7u])) + (z * place[10u]);  // Futures.java:152
            wy = ((x * place[5u]) + (y * place[8u])) + (z * place[11u]);  // Futures.java:153
            wz = ((x * place[6u]) + (y * place[9u])) + (z * place[12u]);  // Futures.java:154
            ahead = ((wx * view[6u]) + (wy * view[7u])) + (wz * view[8u]);  // Futures.java:155
            away = sqrt(((x * x) + (y * y)) + (z * z));  // Futures.java:156
            if (!((tc_isnan(ahead) || tc_isnan(1.0f)) || (ahead <= 1.0f))) {
              scale = view[9u] / ahead;  // Futures.java:158
              fx = ((((wx * view[0u]) + (wy * view[1u])) + (wz * view[2u])) * scale) + view[10u];  // Futures.java:159
              fy = view[11u] - ((((wx * view[3u]) + (wy * view[4u])) + (wz * view[5u])) * scale);  // Futures.java:160
              flat = tc_fmax(0.18f, tc_fmin(1.0f, (-z) / away));  // Futures.java:161
              r = tc_fmax(0.9f, tc_fmin(9.0f, 0.7f * scale));  // Futures.java:162
              bright = tc_fmin(1.0f, 0.4f + (0.3f * scale)) * now[16u];  // Futures.java:163
              end = futures[u32(((4i * id) + 3i))];  // Futures.java:164
              v138 = (tc_isnan(end) || tc_isnan(1.0f)) || (end != 1.0f);  // Futures.java:165
              if (v138) {
                red = 1.1f;
              } else {
                red = 0.05f;
              }
              if (v138) {
                green = 0.16f;
              } else {
                green = 0.95f;
              }
              if (v138) {
                blue = 0.06f;
              } else {
                blue = 0.36f;
              }
              wide = tc_f2i(r) + 1i;  // Futures.java:168
              j = 0i - wide;  // Futures.java:169
              v146 = tc_f2i(fx);  // Futures.java:171
              v147 = tc_f2i(fy);  // Futures.java:172
              v148 = r * flat;  // Futures.java:175
              v150 = away * 0.001f;  // Futures.java:178
              j_1 = j;
              loop {
                if (j_1 > wide) {
                  break;
                } else {
                  py = v147 + j_1;  // Futures.java:172
                  v152 = py < 0i;  // Futures.java:173
                  v153 = py >= height;  // Futures.java:173
                  gy = ((f32(py) + 0.5f) - fy) / v148;  // Futures.java:175
                  v158 = gy * gy;  // Futures.java:176
                  v159 = py * width;  // Futures.java:177
                  i = j;
                  loop {
                    if (i > wide) {
                      break;
                    } else {
                      px = v146 + i;  // Futures.java:171
                      if (!(px < 0i)) {
                        if (!v152) {
                          if (!(px >= width)) {
                            if (!v153) {
                              gx = ((f32(px) + 0.5f) - fx) / r;  // Futures.java:174
                              s = tc_fmax(0.0f, tc_fmin(1.0f, ((1.0f - sqrt((gx * gx) + v158)) * r) + 0.5f)) * bright;  // Futures.java:176
                              pixel = v159 + px;  // Futures.java:177
                              if (!((tc_isnan(s) || tc_isnan(0.0f)) || (s <= 0.0f))) {
                                if (!((tc_isnan(v150) || tc_isnan(((depth[u32(pixel)] * 1.01f) + 4.0e-4f))) || (v150 >= ((depth[u32(pixel)] * 1.01f) + 4.0e-4f)))) {
                                  _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((s * red) * 2048.0f));  // Futures.java:179
                                  _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((s * green) * 2048.0f));  // Futures.java:180
                                  _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((s * blue) * 2048.0f));  // Futures.java:181
                                }
                              }
                            }
                          }
                        }
                      }
                      i = i + 1i;  // Futures.java:170
                    }
                  }
                  j_1 = j_1 + 1i;  // Futures.java:169
                }
              }
            }
          }
        }
      }
    }
  }
}
