// 373df75e06d3df8b
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> suns: array<f32>;
@group(0) @binding(3) var<storage, read_write> here: array<f32>;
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
fn Deep_stars(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var at: i32;
  var time: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var away: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var px: i32;
  var py: i32;
  var strong: f32;
  var min_: f32;
  var v124: f32;
  var strong_1: f32;
  var color: f32;
  var red: f32;
  var green: f32;
  var blue: f32;
  var narrow: f32;
  var j: i32;
  var v153: i32;
  var gy: f32;
  var v155: f32;
  var v157: i32;
  var i: i32;
  var gx: f32;
  var much: f32;
  var pixel: i32;
  var v184: f32;
  var v185: f32;
  var v186: f32;
  var v188: f32;
  var v189: f32;
  var v190: f32;
  var j_1: i32;
  var v194: i32;
  var v195: bool;
  var i_1: i32;
  var pixel_1: i32;
  var v198: f32;
  var v199: f32;
  var part: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Deep.java:386
  if (!(id >= count)) {
    if (!((tc_isnan(here[0u]) || tc_isnan(0.0f)) || (here[0u] <= 0.0f))) {
      at = 8i * id;  // Deep.java:388
      time = here[4u];  // Deep.java:389
      x = (suns[u32(at)] + (suns[u32((at + 3i))] * time)) - here[1u];  // Deep.java:390
      y = (suns[u32((at + 1i))] + (suns[u32((at + 4i))] * time)) - here[2u];  // Deep.java:391
      z = (suns[u32((at + 2i))] + (suns[u32((at + 5i))] * time)) - here[3u];  // Deep.java:392
      ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Deep.java:393
      away = ((x * x) + (y * y)) + (z * z);  // Deep.java:394
      if (!((tc_isnan(ahead) || tc_isnan(0.0f)) || (ahead <= 0.0f))) {
        if (!((tc_isnan((ahead * ahead)) || tc_isnan((0.0025f * away))) || ((ahead * ahead) <= (0.0025f * away)))) {
          scale = view[9u] / ahead;  // Deep.java:396
          fx = (((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u]) - 0.5f;  // Deep.java:397
          fy = (view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale)) - 0.5f;  // Deep.java:398
          if (!((tc_isnan(fx) || tc_isnan(5.0f)) || (fx <= 5.0f))) {
            if (!((tc_isnan(fy) || tc_isnan(5.0f)) || (fy <= 5.0f))) {
              if (!((tc_isnan(fx) || tc_isnan((f32(width) - 6.0f))) || (fx >= (f32(width) - 6.0f)))) {
                if (!((tc_isnan(fy) || tc_isnan((f32(height) - 6.0f))) || (fy >= (f32(height) - 6.0f)))) {
                  px = tc_f2i(fx);  // Deep.java:400
                  py = tc_f2i(fy);  // Deep.java:401
                  strong = (suns[u32((at + 6i))] * exp((-0.62f) * log(tc_fmax(1.0e-6f, away)))) * here[0u];  // Deep.java:402
                  min_ = tc_fmin(14.0f, strong);  // Deep.java:403
                  if (id != 0i) {
                    v124 = 1.0f;
                  } else {
                    v124 = here[5u];
                  }
                  strong_1 = min_ * v124;  // Deep.java:403
                  color = suns[u32((at + 7i))];  // Deep.java:404
                  red = (strong_1 * (0.66f + (0.4f * color))) * 2048.0f;  // Deep.java:405
                  green = (strong_1 * (0.9f - (0.1f * color))) * 2048.0f;  // Deep.java:406
                  blue = (strong_1 * (1.28f - (0.6f * color))) * 2048.0f;  // Deep.java:407
                  if (!((tc_isnan(strong_1) || tc_isnan(1.1f)) || (strong_1 <= 1.1f))) {
                    narrow = 1.0f / tc_fmin(3.6f, 0.35f + (0.22f * strong_1));  // Deep.java:409
                    j = -4i;
                    loop {
                      if (j > 5i) {
                        break;
                      } else {
                        v153 = py + j;  // Deep.java:413
                        gy = f32(v153) - fy;  // Deep.java:413
                        v155 = gy * gy;  // Deep.java:414
                        v157 = (v153 * width) + px;  // Deep.java:415
                        i = -4i;
                        loop {
                          if (i > 5i) {
                            break;
                          } else {
                            gx = f32(px + i) - fx;  // Deep.java:412
                            much = 0.5f * exp((-((gx * gx) + v155)) * narrow);  // Deep.java:414
                            pixel = v157 + i;  // Deep.java:415
                            if (!((tc_isnan(depth[u32(pixel)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel)] < 1.0e20f))) {
                              _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i(much * red));  // Deep.java:417
                              _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i(much * green));  // Deep.java:418
                              _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i(much * blue));  // Deep.java:419
                            }
                            i = i + 1i;  // Deep.java:411
                          }
                        }
                        j = j + 1i;  // Deep.java:410
                      }
                    }
                  }
                  v184 = f32(px);  // Deep.java:427
                  v185 = (1.0f - fx) + v184;  // Deep.java:427
                  v186 = fx - v184;  // Deep.java:427
                  v188 = f32(py);  // Deep.java:427
                  v189 = (1.0f - fy) + v188;  // Deep.java:427
                  v190 = fy - v188;  // Deep.java:427
                  j_1 = 0i;
                  loop {
                    if (j_1 >= 2i) {
                      break;
                    } else {
                      v194 = ((py + j_1) * width) + px;  // Deep.java:426
                      v195 = j_1 != 0i;  // Deep.java:427
                      i_1 = 0i;
                      loop {
                        if (i_1 >= 2i) {
                          break;
                        } else {
                          pixel_1 = v194 + i_1;  // Deep.java:426
                          if (i_1 != 0i) {
                            v198 = v186;
                          } else {
                            v198 = v185;
                          }
                          if (v195) {
                            v199 = v190;
                          } else {
                            v199 = v189;
                          }
                          part = v198 * v199;  // Deep.java:427
                          if (!((tc_isnan(depth[u32(pixel_1)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel_1)] < 1.0e20f))) {
                            _ = atomicAdd(&light[u32((3i * pixel_1))], tc_f2i(part * red));  // Deep.java:429
                            _ = atomicAdd(&light[u32(((3i * pixel_1) + 1i))], tc_f2i(part * green));  // Deep.java:430
                            _ = atomicAdd(&light[u32(((3i * pixel_1) + 2i))], tc_f2i(part * blue));  // Deep.java:431
                          }
                          i_1 = i_1 + 1i;  // Deep.java:425
                        }
                      }
                      j_1 = j_1 + 1i;  // Deep.java:424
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
