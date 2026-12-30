// 60e88a7937e01298
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> stars: array<f32>;
@group(0) @binding(3) var<storage, read_write> view: array<f32>;
@group(0) @binding(4) var<storage, read_write> depth: array<f32>;
@group(0) @binding(5) var<storage, read_write> light: array<atomic<i32>>;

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
fn Lens_stars(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var v70: f32;
  var v74: f32;
  var px: i32;
  var py: i32;
  var strong: f32;
  var narrow: f32;
  var j: i32;
  var v103: i32;
  var gy: f32;
  var v105: f32;
  var v107: i32;
  var i: i32;
  var gx: f32;
  var much: f32;
  var pixel: i32;
  var v140: f32;
  var v141: f32;
  var v142: f32;
  var v144: f32;
  var v145: f32;
  var v146: f32;
  var j_1: i32;
  var v154: i32;
  var v155: bool;
  var i_1: i32;
  var pixel_1: i32;
  var v158: f32;
  var v159: f32;
  var part: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:378
  if (!(id >= count)) {
    if (!((tc_isnan(view[38u]) || tc_isnan(0.0f)) || (view[38u] <= 0.0f))) {
      x = stars[u32((6i * id))];  // Lens.java:380
      y = stars[u32(((6i * id) + 1i))];  // Lens.java:381
      z = stars[u32(((6i * id) + 2i))];  // Lens.java:382
      ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Lens.java:383
      if (!((tc_isnan(ahead) || tc_isnan(0.05f)) || (ahead <= 0.05f))) {
        scale = view[9u] / ahead;  // Lens.java:385
        fx = (((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u]) - 0.5f;  // Lens.java:386
        fy = (view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale)) - 0.5f;  // Lens.java:387
        if (!((tc_isnan(fx) || tc_isnan(0.0f)) || (fx <= 0.0f))) {
          if (!((tc_isnan(fy) || tc_isnan(0.0f)) || (fy <= 0.0f))) {
            v70 = f32(width);  // Lens.java:388
            if (!((tc_isnan(fx) || tc_isnan((v70 - 1.01f))) || (fx >= (v70 - 1.01f)))) {
              v74 = f32(height);  // Lens.java:388
              if (!((tc_isnan(fy) || tc_isnan((v74 - 1.01f))) || (fy >= (v74 - 1.01f)))) {
                px = tc_f2i(fx);  // Lens.java:389
                py = tc_f2i(fy);  // Lens.java:390
                strong = stars[u32(((6i * id) + 4i))];  // Lens.java:391
                if (!((tc_isnan(view[39u]) || tc_isnan(0.0f)) || (view[39u] <= 0.0f))) {
                  if (!((tc_isnan(strong) || tc_isnan(1.1f)) || (strong <= 1.1f))) {
                    if (!((tc_isnan(fx) || tc_isnan(5.0f)) || (fx <= 5.0f))) {
                      if (!((tc_isnan(fy) || tc_isnan(5.0f)) || (fy <= 5.0f))) {
                        if (!((tc_isnan(fx) || tc_isnan((v70 - 6.0f))) || (fx >= (v70 - 6.0f)))) {
                          if (!((tc_isnan(fy) || tc_isnan((v74 - 6.0f))) || (fy >= (v74 - 6.0f)))) {
                            narrow = 1.0f / (0.35f + (0.22f * strong));  // Lens.java:393
                            j = -4i;
                            loop {
                              if (j > 5i) {
                                break;
                              } else {
                                v103 = py + j;  // Lens.java:397
                                gy = f32(v103) - fy;  // Lens.java:397
                                v105 = gy * gy;  // Lens.java:398
                                v107 = (v103 * width) + px;  // Lens.java:399
                                i = -4i;
                                loop {
                                  if (i > 5i) {
                                    break;
                                  } else {
                                    gx = f32(px + i) - fx;  // Lens.java:396
                                    much = ((0.5f * exp((-((gx * gx) + v105)) * narrow)) * view[38u]) * 2048.0f;  // Lens.java:398
                                    pixel = v107 + i;  // Lens.java:399
                                    if (!((tc_isnan(depth[u32(pixel)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel)] < 1.0e20f))) {
                                      _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i(much * stars[u32(((6i * id) + 3i))]));  // Lens.java:401
                                      _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i(much * strong));  // Lens.java:402
                                      _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i(much * stars[u32(((6i * id) + 5i))]));  // Lens.java:403
                                    }
                                    i = i + 1i;  // Lens.java:395
                                  }
                                }
                                j = j + 1i;  // Lens.java:394
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
                v140 = f32(px);  // Lens.java:411
                v141 = (1.0f - fx) + v140;  // Lens.java:411
                v142 = fx - v140;  // Lens.java:411
                v144 = f32(py);  // Lens.java:411
                v145 = (1.0f - fy) + v144;  // Lens.java:411
                v146 = fy - v144;  // Lens.java:411
                j_1 = 0i;
                loop {
                  if (j_1 >= 2i) {
                    break;
                  } else {
                    v154 = ((py + j_1) * width) + px;  // Lens.java:410
                    v155 = j_1 != 0i;  // Lens.java:411
                    i_1 = 0i;
                    loop {
                      if (i_1 >= 2i) {
                        break;
                      } else {
                        pixel_1 = v154 + i_1;  // Lens.java:410
                        if (i_1 != 0i) {
                          v158 = v142;
                        } else {
                          v158 = v141;
                        }
                        if (v155) {
                          v159 = v146;
                        } else {
                          v159 = v145;
                        }
                        part = v158 * v159;  // Lens.java:411
                        if (!((tc_isnan(depth[u32(pixel_1)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel_1)] < 1.0e20f))) {
                          _ = atomicAdd(&light[u32((3i * pixel_1))], tc_f2i(((part * stars[u32(((6i * id) + 3i))]) * view[38u]) * 2048.0f));  // Lens.java:413
                          _ = atomicAdd(&light[u32(((3i * pixel_1) + 1i))], tc_f2i(((part * stars[u32(((6i * id) + 4i))]) * view[38u]) * 2048.0f));  // Lens.java:414
                          _ = atomicAdd(&light[u32(((3i * pixel_1) + 2i))], tc_f2i(((part * stars[u32(((6i * id) + 5i))]) * view[38u]) * 2048.0f));  // Lens.java:415
                        }
                        i_1 = i_1 + 1i;  // Lens.java:409
                      }
                    }
                    j_1 = j_1 + 1i;  // Lens.java:408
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
