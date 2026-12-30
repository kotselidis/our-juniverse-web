// 1443e26712accdd2
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> lines: array<f32>;
@group(0) @binding(3) var<storage, read_write> air: array<f32>;
@group(0) @binding(4) var<storage, read_write> view: array<f32>;
@group(0) @binding(5) var<storage, read_write> depth: array<f32>;
@group(0) @binding(6) var<storage, read_write> light: array<atomic<i32>>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Sky_figures(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var v12: i32;
  var at: i32;
  var v13: i32;
  var t: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var px: i32;
  var py: i32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var close: f32;
  var much: f32;
  var v126: f32;
  var v127: f32;
  var v128: f32;
  var v130: f32;
  var v131: f32;
  var v132: f32;
  var j: i32;
  var v136: i32;
  var v137: bool;
  var i: i32;
  var pixel: i32;
  var v140: f32;
  var v141: f32;
  var v142: f32;
  var part: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Sky.java:209
  if (!(id >= (count * 1024i))) {
    if (!((tc_isnan(air[0u]) || tc_isnan(0.0f)) || (air[0u] <= 0.0f))) {
      if (!((tc_isnan(air[10u]) || tc_isnan(0.0f)) || (air[10u] <= 0.0f))) {
        v12 = id / 1024i;  // Sky.java:211
        at = 6i * v12;  // Sky.java:211
        v13 = id % 1024i;  // Sky.java:212
        t = (f32(v13) + 0.5f) * 9.765625e-4f;  // Sky.java:212
        x = lines[u32(at)] + ((lines[u32((at + 3i))] - lines[u32(at)]) * t);  // Sky.java:213
        y = lines[u32((at + 1i))] + ((lines[u32((at + 4i))] - lines[u32((at + 1i))]) * t);  // Sky.java:214
        z = lines[u32((at + 2i))] + ((lines[u32((at + 5i))] - lines[u32((at + 2i))]) * t);  // Sky.java:215
        ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Sky.java:216
        if (!((tc_isnan(ahead) || tc_isnan(0.05f)) || (ahead <= 0.05f))) {
          if (!((tc_isnan(t) || tc_isnan(0.07f)) || (t <= 0.07f))) {
            if (!((tc_isnan(t) || tc_isnan(0.93f)) || (t >= 0.93f))) {
              scale = view[9u] / ahead;  // Sky.java:218
              fx = (((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u]) - 0.5f;  // Sky.java:219
              fy = (view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale)) - 0.5f;  // Sky.java:220
              if (!((tc_isnan(fx) || tc_isnan(0.0f)) || (fx <= 0.0f))) {
                if (!((tc_isnan(fy) || tc_isnan(0.0f)) || (fy <= 0.0f))) {
                  if (!((tc_isnan(fx) || tc_isnan((f32(width) - 1.01f))) || (fx >= (f32(width) - 1.01f)))) {
                    if (!((tc_isnan(fy) || tc_isnan((f32(height) - 1.01f))) || (fy >= (f32(height) - 1.01f)))) {
                      px = tc_f2i(fx);  // Sky.java:222
                      py = tc_f2i(fy);  // Sky.java:223
                      dx = lines[u32((at + 3i))] - lines[u32(at)];  // Sky.java:224
                      dy = lines[u32((at + 4i))] - lines[u32((at + 1i))];  // Sky.java:225
                      dz = lines[u32((at + 5i))] - lines[u32((at + 2i))];  // Sky.java:226
                      close = (sqrt(((dx * dx) + (dy * dy)) + (dz * dz)) * scale) * 9.765625e-4f;  // Sky.java:227
                      much = air[10u] * tc_fmin(1.0f, close);  // Sky.java:228
                      v126 = f32(px);  // Sky.java:232
                      v127 = (1.0f - fx) + v126;  // Sky.java:232
                      v128 = fx - v126;  // Sky.java:232
                      v130 = f32(py);  // Sky.java:232
                      v131 = (1.0f - fy) + v130;  // Sky.java:232
                      v132 = fy - v130;  // Sky.java:232
                      j = 0i;
                      loop {
                        if (j >= 2i) {
                          break;
                        } else {
                          v136 = ((py + j) * width) + px;  // Sky.java:231
                          v137 = j != 0i;  // Sky.java:232
                          i = 0i;
                          loop {
                            if (i >= 2i) {
                              break;
                            } else {
                              pixel = v136 + i;  // Sky.java:231
                              if (i != 0i) {
                                v140 = v128;
                              } else {
                                v140 = v127;
                              }
                              v141 = much * v140;  // Sky.java:232
                              if (v137) {
                                v142 = v132;
                              } else {
                                v142 = v131;
                              }
                              part = v141 * v142;  // Sky.java:232
                              if (!((tc_isnan(depth[u32(pixel)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel)] < 1.0e20f))) {
                                _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((part * 0.42f) * 2048.0f));  // Sky.java:234
                                _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((part * 0.62f) * 2048.0f));  // Sky.java:235
                                _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((part * 1.05f) * 2048.0f));  // Sky.java:236
                              }
                              i = i + 1i;  // Sky.java:230
                            }
                          }
                          j = j + 1i;  // Sky.java:229
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
