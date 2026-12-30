// 4f6813ba618c280f
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> lines: array<f32>;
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

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_lines(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var most: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var line: i32;
  var at: i32;
  var step_: i32;
  var strong: f32;
  var v31: f32;
  var v32: f32;
  var end: i32;
  var fromA: f32;
  var fromX: f32;
  var fromY: f32;
  var s: f32;
  var d: f32;
  var v78: f32;
  var half_: f32;
  var middle: f32;
  var p: f32;
  var q: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var gx: f32;
  var gy: f32;
  var far: f32;
  var steps: i32;
  var v144: f32;
  var v155: f32;
  var bright: f32;
  var v156: f32;
  var v157: f32;
  var i: i32;
  var t: f32;
  var lx: f32;
  var ly: f32;
  var pixel: i32;
  var fromA_1: f32;
  var fromX_1: f32;
  var fromY_1: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:477
  line = id / 2048i;  // Lens.java:478
  if (!(id >= (most * 2048i))) {
    if (!(line >= tc_f2i(view[23u]))) {
      at = line * 16i;  // Lens.java:480
      step_ = id - (line * 2048i);  // Lens.java:481
      strong = lines[u32((at + 14i))];  // Lens.java:485
      v31 = f32(width);  // Lens.java:515
      v32 = f32(height);  // Lens.java:515
      end = 0i;
      fromA = 0.0f;
      fromX = 0.0f;
      fromY = 0.0f;
      loop {
        if (end >= 2i) {
          break;
        } else {
          s = ((2.0f * f32(step_ + end)) * 4.8828125e-4f) - 1.0f;  // Lens.java:487
          d = (((3.1415927f * s) * abs(s)) * s) * s;  // Lens.java:488
          v78 = d * 0.5f;  // Lens.java:489
          half_ = sin(v78);  // Lens.java:489
          middle = lines[u32((at + 10i))] + v78;  // Lens.java:490
          p = ((-2.0f) * sin(middle)) * half_;  // Lens.java:491
          q = (2.0f * cos(middle)) * half_;  // Lens.java:492
          x = (lines[u32(at)] + (lines[u32((at + 3i))] * p)) + (lines[u32((at + 6i))] * q);  // Lens.java:493
          y = (lines[u32((at + 1i))] + (lines[u32((at + 4i))] * p)) + (lines[u32((at + 7i))] * q);  // Lens.java:494
          z = (lines[u32((at + 2i))] + (lines[u32((at + 5i))] * p)) + (lines[u32((at + 8i))] * q);  // Lens.java:495
          ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Lens.java:496
          scale = view[9u] / tc_fmax(ahead, 0.001f);  // Lens.java:497
          fx = ((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u];  // Lens.java:498
          fy = view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale);  // Lens.java:499
          if (end != 0i) {
            if ((tc_isnan(ahead) || tc_isnan(0.0f)) || (ahead <= 0.0f)) {
              fromA_1 = fromA;
              fromX_1 = fromX;
              fromY_1 = fromY;
            } else {
              if ((tc_isnan(fromA) || tc_isnan(0.0f)) || (fromA <= 0.0f)) {
                fromA_1 = fromA;
                fromX_1 = fromX;
                fromY_1 = fromY;
              } else {
                gx = fx - fromX;  // Lens.java:505
                gy = fy - fromY;  // Lens.java:506
                far = tc_fmax(abs(gx), abs(gy));  // Lens.java:507
                if ((tc_isnan(far) || tc_isnan(4000.0f)) || (far >= 4000.0f)) {
                  fromA_1 = fromA;
                  fromX_1 = fromX;
                  fromY_1 = fromY;
                } else {
                  steps = 1i + tc_f2i(tc_fmin(400.0f, far));  // Lens.java:509
                  v144 = strong * tc_fmin(1.0f, far);  // Lens.java:510
                  if ((tc_isnan(d) || tc_isnan(0.0f)) || (d >= 0.0f)) {
                    v155 = 0.22f;
                  } else {
                    v155 = 0.22f + (0.78f * tc_pow(1.0f + (d / 3.1415927f), 3.0f));
                  }
                  bright = v144 * v155;  // Lens.java:510
                  v156 = f32(steps);  // Lens.java:512
                  v157 = ahead - fromA;  // Lens.java:517
                  i = 0i;
                  loop {
                    if (i >= steps) {
                      fromA_1 = fromA;
                      fromX_1 = fromX;
                      fromY_1 = fromY;
                      break;
                    } else {
                      t = (f32(i) + 0.5f) / v156;  // Lens.java:512
                      lx = fromX + (gx * t);  // Lens.java:513
                      ly = fromY + (gy * t);  // Lens.java:514
                      if (!((tc_isnan(lx) || tc_isnan(0.0f)) || (lx < 0.0f))) {
                        if (!((tc_isnan(ly) || tc_isnan(0.0f)) || (ly < 0.0f))) {
                          if (!((tc_isnan(lx) || tc_isnan(v31)) || (lx >= v31))) {
                            if (!((tc_isnan(ly) || tc_isnan(v32)) || (ly >= v32))) {
                              pixel = (tc_f2i(ly) * width) + tc_f2i(lx);  // Lens.java:516
                              if (!((tc_isnan((fromA + (v157 * t))) || tc_isnan(depth[u32(pixel)])) || ((fromA + (v157 * t)) >= depth[u32(pixel)]))) {
                                _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((bright * lines[u32((at + 11i))]) * 2048.0f));  // Lens.java:518
                                _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((bright * lines[u32((at + 12i))]) * 2048.0f));  // Lens.java:519
                                _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((bright * lines[u32((at + 13i))]) * 2048.0f));  // Lens.java:520
                              }
                            }
                          }
                        }
                      }
                      i = i + 1i;  // Lens.java:511
                    }
                  }
                }
              }
            }
          } else {
            fromA_1 = ahead;
            fromX_1 = fx;
            fromY_1 = fy;
          }
          end = end + 1i;  // Lens.java:486
          fromA = fromA_1;
          fromX = fromX_1;
          fromY = fromY_1;
        }
      }
    }
  }
}
