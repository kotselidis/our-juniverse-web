// c904771bf4518337
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> rocks: array<f32>;
@group(0) @binding(3) var<storage, read_write> turns: array<i32>;
@group(0) @binding(4) var<storage, read_write> moment: array<i32>;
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

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_togoKernel(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var at: i32;
  var now: i32;
  var high: i32;
  var low: i32;
  var rest: i32;
  var v15: i32;
  var slow: i32;
  var mean: f32;
  var e: f32;
  var v40: f32;
  var a: f32;
  var s: f32;
  var c: f32;
  var f: f32;
  var g: f32;
  var a_1: f32;
  var s_1: f32;
  var c_1: f32;
  var f_1: f32;
  var g_1: f32;
  var a_2: f32;
  var s_2: f32;
  var c_2: f32;
  var f_2: f32;
  var g_2: f32;
  var a_3: f32;
  var s_3: f32;
  var c_3: f32;
  var f_3: f32;
  var g_3: f32;
  var a_4: f32;
  var s_4: f32;
  var c_4: f32;
  var f_4: f32;
  var g_4: f32;
  var a_5: f32;
  var s_5: f32;
  var c_5: f32;
  var f_5: f32;
  var g_5: f32;
  var a_6: f32;
  var c_6: f32;
  var s_6: f32;
  var wider: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var pixel: i32;
  var look: i32;
  var bright: f32;
  var kind: i32;
  var v209: bool;
  var r: f32;
  var g_6: f32;
  var b: f32;
  var more: f32;
  var bright_1: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:426
  if (!(id >= count)) {
    if (!((tc_isnan(view[18u]) || tc_isnan(0.0f)) || (view[18u] <= 0.0f))) {
      at = 8i * id;  // Lens.java:428
      now = moment[0u];  // Lens.java:429
      high = now >> 16u;  // Lens.java:430
      low = now & 65535i;  // Lens.java:431
      rest = turns[u32(((3i * id) + 2i))];  // Lens.java:432
      v15 = bitcast<i32>(bitcast<u32>(rest) >> 16u);  // Lens.java:433
      slow = ((v15 * high) + bitcast<i32>(bitcast<u32>((v15 * low)) >> 16u)) + (((rest & 65535i) * high) >> 16u);  // Lens.java:433
      mean = f32((turns[u32((3i * id))] + (turns[u32(((3i * id) + 1i))] * now)) + slow) * 1.4629181e-9f;  // Lens.java:434
      e = rocks[u32((at + 6i))];  // Lens.java:435
      if ((tc_isnan(mean) || tc_isnan(0.0f)) || (mean >= 0.0f)) {
        v40 = 0.85f;
      } else {
        v40 = -0.85f;
      }
      a = mean + (v40 * e);  // Lens.java:436
      s = e * sin(a);  // Lens.java:438
      c = e * cos(a);  // Lens.java:439
      f = (a - s) - mean;  // Lens.java:440
      g = 1.0f - c;  // Lens.java:441
      a_1 = a - (f / (g - (((0.5f * f) * s) / tc_fmax(1.0e-4f, g))));  // Lens.java:442
      s_1 = e * sin(a_1);  // Lens.java:438
      c_1 = e * cos(a_1);  // Lens.java:439
      f_1 = (a_1 - s_1) - mean;  // Lens.java:440
      g_1 = 1.0f - c_1;  // Lens.java:441
      a_2 = a_1 - (f_1 / (g_1 - (((0.5f * f_1) * s_1) / tc_fmax(1.0e-4f, g_1))));  // Lens.java:442
      s_2 = e * sin(a_2);  // Lens.java:438
      c_2 = e * cos(a_2);  // Lens.java:439
      f_2 = (a_2 - s_2) - mean;  // Lens.java:440
      g_2 = 1.0f - c_2;  // Lens.java:441
      a_3 = a_2 - (f_2 / (g_2 - (((0.5f * f_2) * s_2) / tc_fmax(1.0e-4f, g_2))));  // Lens.java:442
      s_3 = e * sin(a_3);  // Lens.java:438
      c_3 = e * cos(a_3);  // Lens.java:439
      f_3 = (a_3 - s_3) - mean;  // Lens.java:440
      g_3 = 1.0f - c_3;  // Lens.java:441
      a_4 = a_3 - (f_3 / (g_3 - (((0.5f * f_3) * s_3) / tc_fmax(1.0e-4f, g_3))));  // Lens.java:442
      s_4 = e * sin(a_4);  // Lens.java:438
      c_4 = e * cos(a_4);  // Lens.java:439
      f_4 = (a_4 - s_4) - mean;  // Lens.java:440
      g_4 = 1.0f - c_4;  // Lens.java:441
      a_5 = a_4 - (f_4 / (g_4 - (((0.5f * f_4) * s_4) / tc_fmax(1.0e-4f, g_4))));  // Lens.java:442
      s_5 = e * sin(a_5);  // Lens.java:438
      c_5 = e * cos(a_5);  // Lens.java:439
      f_5 = (a_5 - s_5) - mean;  // Lens.java:440
      g_5 = 1.0f - c_5;  // Lens.java:441
      a_6 = a_5 - (f_5 / (g_5 - (((0.5f * f_5) * s_5) / tc_fmax(1.0e-4f, g_5))));  // Lens.java:442
      c_6 = cos(a_6) - e;  // Lens.java:444
      s_6 = sin(a_6);  // Lens.java:445
      wider = view[25u];  // Lens.java:446
      x = (((rocks[u32(at)] * c_6) + (rocks[u32((at + 3i))] * s_6)) * wider) - view[20u];  // Lens.java:447
      y = (((rocks[u32((at + 1i))] * c_6) + (rocks[u32((at + 4i))] * s_6)) * wider) - view[21u];  // Lens.java:448
      z = (((rocks[u32((at + 2i))] * c_6) + (rocks[u32((at + 5i))] * s_6)) * wider) - view[22u];  // Lens.java:449
      ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Lens.java:450
      if (!((tc_isnan(ahead) || tc_isnan(1.0e-6f)) || (ahead <= 1.0e-6f))) {
        scale = view[9u] / ahead;  // Lens.java:452
        fx = ((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u];  // Lens.java:453
        fy = view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale);  // Lens.java:454
        if (!((tc_isnan(fx) || tc_isnan(0.0f)) || (fx < 0.0f))) {
          if (!((tc_isnan(fy) || tc_isnan(0.0f)) || (fy < 0.0f))) {
            if (!((tc_isnan(fx) || tc_isnan(f32(width))) || (fx >= f32(width)))) {
              if (!((tc_isnan(fy) || tc_isnan(f32(height))) || (fy >= f32(height)))) {
                pixel = (tc_f2i(fy) * width) + tc_f2i(fx);  // Lens.java:456
                if (!((tc_isnan((ahead * 1.4959787e8f)) || tc_isnan(depth[u32(pixel)])) || ((ahead * 1.4959787e8f) >= depth[u32(pixel)]))) {
                  look = tc_f2i(rocks[u32((at + 7i))]);  // Lens.java:458
                  bright = view[18u] * (0.25f + (0.05f * f32(look >> 3u)));  // Lens.java:459
                  kind = look & 7i;  // Lens.java:460
                  v209 = kind != 0i;  // Lens.java:461
                  if (v209) {
                    if (kind != 1i) {
                      if (kind != 2i) {
                        if (kind != 3i) {
                          r = 0.6f;
                        } else {
                          r = 0.5f;
                        }
                      } else {
                        r = 0.45f;
                      }
                    } else {
                      r = 1.6f;
                    }
                  } else {
                    r = 1.05f;
                  }
                  if (v209) {
                    if (kind != 1i) {
                      if (kind != 2i) {
                        if (kind != 3i) {
                          g_6 = 1.3f;
                        } else {
                          g_6 = 0.75f;
                        }
                      } else {
                        g_6 = 1.1f;
                      }
                    } else {
                      g_6 = 0.42f;
                    }
                  } else {
                    g_6 = 0.7f;
                  }
                  if (v209) {
                    if (kind != 1i) {
                      if (kind != 2i) {
                        if (kind != 3i) {
                          b = 1.5f;
                        } else {
                          b = 1.6f;
                        }
                      } else {
                        b = 0.62f;
                      }
                    } else {
                      b = 0.22f;
                    }
                  } else {
                    b = 0.36f;
                  }
                  if (v209) {
                    if (kind != 1i) {
                      if (kind != 2i) {
                        more = 7.0f;
                      } else {
                        more = 3.0f;
                      }
                    } else {
                      more = 2.2f;
                    }
                  } else {
                    more = 1.0f;
                  }
                  bright_1 = bright * more;  // Lens.java:465
                  _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((bright_1 * r) * 2048.0f));  // Lens.java:466
                  _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((bright_1 * g_6) * 2048.0f));  // Lens.java:467
                  _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((bright_1 * b) * 2048.0f));  // Lens.java:468
                }
              }
            }
          }
        }
      }
    }
  }
}
