// b1ccbcef13e967d0
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> suns: array<f32>;
@group(0) @binding(3) var<storage, read_write> ties: array<i32>;
@group(0) @binding(4) var<storage, read_write> here: array<f32>;
@group(0) @binding(5) var<storage, read_write> view: array<f32>;
@group(0) @binding(6) var<storage, read_write> depth: array<f32>;
@group(0) @binding(7) var<storage, read_write> light: array<atomic<i32>>;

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
fn Deep_lines(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var v17: i32;
  var a: i32;
  var v21: i32;
  var b: i32;
  var v27: i32;
  var t: f32;
  var time: f32;
  var ax: f32;
  var ay: f32;
  var az: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var away: f32;
  var scale: f32;
  var right: f32;
  var up: f32;
  var fx: f32;
  var fy: f32;
  var px: i32;
  var py: i32;
  var deep: f32;
  var vx: f32;
  var vy: f32;
  var v188: i32;
  var v193: i32;
  var v200: f32;
  var much: f32;
  var v208: f32;
  var v209: f32;
  var v210: f32;
  var v212: f32;
  var v213: f32;
  var v214: f32;
  var j: i32;
  var v218: i32;
  var v219: bool;
  var i: i32;
  var pixel: i32;
  var v222: f32;
  var v223: f32;
  var v224: f32;
  var part: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Deep.java:442
  if (!(id >= (count * 2048i))) {
    if (!((tc_isnan(here[0u]) || tc_isnan(0.0f)) || (here[0u] <= 0.0f))) {
      if (!((tc_isnan((here[6u] + here[7u])) || tc_isnan(0.0f)) || ((here[6u] + here[7u]) <= 0.0f))) {
        v17 = id / 2048i;  // Deep.java:444
        a = 8i * ties[u32((2i * v17))];  // Deep.java:444
        v21 = id / 2048i;  // Deep.java:445
        b = 8i * ties[u32(((2i * v21) + 1i))];  // Deep.java:445
        v27 = id % 2048i;  // Deep.java:446
        t = (f32(v27) + 0.5f) * 4.8828125e-4f;  // Deep.java:446
        time = here[4u];  // Deep.java:447
        ax = (suns[u32(a)] + (suns[u32((a + 3i))] * time)) - here[1u];  // Deep.java:448
        ay = (suns[u32((a + 1i))] + (suns[u32((a + 4i))] * time)) - here[2u];  // Deep.java:449
        az = (suns[u32((a + 2i))] + (suns[u32((a + 5i))] * time)) - here[3u];  // Deep.java:450
        dx = ((suns[u32(b)] + (suns[u32((b + 3i))] * time)) - here[1u]) - ax;  // Deep.java:451
        dy = ((suns[u32((b + 1i))] + (suns[u32((b + 4i))] * time)) - here[2u]) - ay;  // Deep.java:452
        dz = ((suns[u32((b + 2i))] + (suns[u32((b + 5i))] * time)) - here[3u]) - az;  // Deep.java:453
        x = ax + (dx * t);  // Deep.java:454
        y = ay + (dy * t);  // Deep.java:455
        z = az + (dz * t);  // Deep.java:456
        ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Deep.java:457
        away = sqrt(((x * x) + (y * y)) + (z * z));  // Deep.java:458
        if (!((tc_isnan(ahead) || tc_isnan((0.05f * away))) || (ahead <= (0.05f * away)))) {
          if (!((tc_isnan(ahead) || tc_isnan(1.0e-4f)) || (ahead <= 1.0e-4f))) {
            scale = view[9u] / ahead;  // Deep.java:460
            right = ((x * view[0u]) + (y * view[1u])) + (z * view[2u]);  // Deep.java:461
            up = ((x * view[3u]) + (y * view[4u])) + (z * view[5u]);  // Deep.java:462
            fx = ((right * scale) + view[10u]) - 0.5f;  // Deep.java:463
            fy = (view[11u] - (up * scale)) - 0.5f;  // Deep.java:464
            if (!((tc_isnan(fx) || tc_isnan(0.0f)) || (fx <= 0.0f))) {
              if (!((tc_isnan(fy) || tc_isnan(0.0f)) || (fy <= 0.0f))) {
                if (!((tc_isnan(fx) || tc_isnan((f32(width) - 1.01f))) || (fx >= (f32(width) - 1.01f)))) {
                  if (!((tc_isnan(fy) || tc_isnan((f32(height) - 1.01f))) || (fy >= (f32(height) - 1.01f)))) {
                    switch (0i) {
                    default: {
                      px = tc_f2i(fx);  // Deep.java:466
                      py = tc_f2i(fy);  // Deep.java:467
                      deep = (((dx * view[6u]) + (dy * view[7u])) + (dz * view[8u])) / ahead;  // Deep.java:468
                      vx = (((((dx * view[0u]) + (dy * view[1u])) + (dz * view[2u])) - (right * deep)) * scale) * 4.8828125e-4f;  // Deep.java:469
                      vy = (((((dx * view[3u]) + (dy * view[4u])) + (dz * view[5u])) - (up * deep)) * scale) * 4.8828125e-4f;  // Deep.java:470
                      v188 = id / 2048i;  // Deep.java:471
                      if (!(v188 < tc_f2i(here[8u]))) {
                        v193 = id / 2048i;  // Deep.java:471
                        if (!(v193 >= tc_f2i(here[9u]))) {
                          v200 = here[7u];
                          break;
                        }
                      }
                      v200 = here[6u];
                    }
                    }
                    much = v200 * tc_fmin(1.0f, sqrt((vx * vx) + (vy * vy)));  // Deep.java:471
                    v208 = f32(px);  // Deep.java:475
                    v209 = (1.0f - fx) + v208;  // Deep.java:475
                    v210 = fx - v208;  // Deep.java:475
                    v212 = f32(py);  // Deep.java:475
                    v213 = (1.0f - fy) + v212;  // Deep.java:475
                    v214 = fy - v212;  // Deep.java:475
                    j = 0i;
                    loop {
                      if (j >= 2i) {
                        break;
                      } else {
                        v218 = ((py + j) * width) + px;  // Deep.java:474
                        v219 = j != 0i;  // Deep.java:475
                        i = 0i;
                        loop {
                          if (i >= 2i) {
                            break;
                          } else {
                            pixel = v218 + i;  // Deep.java:474
                            if (i != 0i) {
                              v222 = v210;
                            } else {
                              v222 = v209;
                            }
                            v223 = much * v222;  // Deep.java:475
                            if (v219) {
                              v224 = v214;
                            } else {
                              v224 = v213;
                            }
                            part = v223 * v224;  // Deep.java:475
                            if (!((tc_isnan(depth[u32(pixel)]) || tc_isnan(1.0e20f)) || (depth[u32(pixel)] < 1.0e20f))) {
                              _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((part * 0.42f) * 2048.0f));  // Deep.java:477
                              _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((part * 0.62f) * 2048.0f));  // Deep.java:478
                              _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((part * 1.05f) * 2048.0f));  // Deep.java:479
                            }
                            i = i + 1i;  // Deep.java:473
                          }
                        }
                        j = j + 1i;  // Deep.java:472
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
